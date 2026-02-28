import 'dart:typed_data';
import 'package:image/image.dart' as img;
import '../models/location_data.dart';

/// Service class for processing images and embedding location information.
///
/// Handles overlaying location data (GPS coordinates, address, timestamp)
/// onto captured photos with proper formatting and readability.
class ImageProcessor {
  /// Embed location information onto a photo.
  ///
  /// Takes raw photo bytes and location data, overlays the location information
  /// on the image with a semi-transparent background, and returns the processed
  /// image as JPEG bytes.
  ///
  /// Parameters:
  /// - [photoBytes]: Raw image data as bytes
  /// - [locationData]: Location information to embed
  ///
  /// Returns: Processed image as JPEG bytes with embedded location overlay
  ///
  /// Throws: Exception if image processing fails
  Future<Uint8List> embedLocationOnPhoto({
    required Uint8List photoBytes,
    required LocationData locationData,
  }) async {
    try {
      // Load image from bytes
      final image = img.decodeImage(photoBytes);
      if (image == null) {
        throw Exception('Failed to decode image');
      }

      // Get overlay text from location data
      final overlayText = locationData.getOverlayText();

      // Calculate font size based on image resolution (24px base for 1920x1080)
      final baseFontSize = 24.0;
      final scaleFactor = image.width / 1920.0;
      final fontSize = (baseFontSize * scaleFactor).round().clamp(16, 48);

      // Draw text with background
      _drawTextWithBackground(
        image: image,
        text: overlayText,
        fontSize: fontSize,
      );

      // Encode as JPEG with 85% quality
      final jpegBytes = img.encodeJpg(image, quality: 85);

      // Check if output is under 2MB
      if (jpegBytes.length > 2 * 1024 * 1024) {
        // If over 2MB, re-encode with lower quality
        final reducedQualityBytes = img.encodeJpg(image, quality: 70);
        return Uint8List.fromList(reducedQualityBytes);
      }

      return Uint8List.fromList(jpegBytes);
    } catch (e) {
      throw Exception('Failed to embed location on photo: $e');
    }
  }

  /// Draw text with semi-transparent background on image.
  ///
  /// Positions text at bottom-left with 20px padding and draws a
  /// semi-transparent black background behind white text for readability.
  ///
  /// Parameters:
  /// - [image]: Image to draw on
  /// - [text]: Multi-line text to draw
  /// - [fontSize]: Font size in pixels
  void _drawTextWithBackground({
    required img.Image image,
    required String text,
    required int fontSize,
  }) {
    // Split text into lines
    final lines = text.split('\n');

    // Calculate text dimensions
    final lineHeight = (fontSize * 1.5).round();
    final textPadding = 10;
    final imagePadding = 20;

    // Estimate text width (approximate, as we don't have exact font metrics)
    final maxLineLength = lines.map((line) => line.length).reduce((a, b) => a > b ? a : b);
    final estimatedCharWidth = (fontSize * 0.6).round();
    final textWidth = maxLineLength * estimatedCharWidth;

    // Calculate background rectangle dimensions
    final bgWidth = textWidth + (textPadding * 2);
    final bgHeight = (lines.length * lineHeight) + (textPadding * 2);

    // Calculate position (bottom-left with padding)
    final bgX = imagePadding;
    final bgY = image.height - bgHeight - imagePadding;

    // Draw semi-transparent black background (0.7 opacity)
    final backgroundColor = img.ColorRgba8(0, 0, 0, (255 * 0.7).round());
    img.fillRect(
      image,
      x1: bgX,
      y1: bgY,
      x2: bgX + bgWidth,
      y2: bgY + bgHeight,
      color: backgroundColor,
    );

    // Draw white text on top of background
    final textColor = img.ColorRgba8(255, 255, 255, 255);
    final textX = bgX + textPadding;
    var textY = bgY + textPadding;

    for (final line in lines) {
      img.drawString(
        image,
        line,
        font: img.arial48,
        x: textX,
        y: textY,
        color: textColor,
      );
      textY += lineHeight;
    }
  }
}
