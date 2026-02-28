// ignore_for_file: avoid_print

/// Quick visual test to see how the overlay looks.
/// 
/// Run with: dart run test_overlay_visual.dart
/// 
/// This will create a test image with the overlay and save it to test_output.jpg
library;

import 'dart:io';
import 'package:image/image.dart' as img;

void main() async {
  print('Creating test image with location overlay...');
  
  // Create a test image (1920x1080)
  final image = img.Image(width: 1920, height: 1080);
  
  // Fill with a gradient background (simulating a photo)
  for (int y = 0; y < image.height; y++) {
    for (int x = 0; x < image.width; x++) {
      final brightness = ((y / image.height) * 255).toInt();
      image.setPixelRgba(x, y, brightness, brightness ~/ 2, 255 - brightness, 255);
    }
  }
  
  // Create test location data text
  final locationText = '''Ikeja, Lagos, Nigeria
48/50 Isaac John St, Lagos, Ikeja, Lagos 101233, Nigeria
Lat 6.58408° Long 3.357861°
Friday, 27/02/2026 02:39 PM GMT +01:00''';
  
  // Draw overlay with new larger settings
  final lines = locationText.split('\n');
  
  // Always use largest font for better readability
  final font = img.arial48;
  final lineHeight = font.lineHeight;
  final charWidth = lineHeight ~/ 2;
  
  // Increased padding and spacing
  final textPadding = 30; // Increased from 20
  final imagePadding = 20;
  final lineSpacing = 12; // Increased from 8
  
  // Calculate text width
  final maxLineLength = lines.map((line) => line.length).reduce((a, b) => a > b ? a : b);
  final textWidth = maxLineLength * charWidth;
  
  // Make overlay span 80% of screen width
  final targetWidth = (image.width * 0.8).round();
  final bgWidth = textWidth > targetWidth ? textWidth + (textPadding * 2) : targetWidth;
  
  // Calculate total height with increased spacing
  final totalHeight = (lines.length * lineHeight) + ((lines.length - 1) * lineSpacing) + (textPadding * 2);
  final bgHeight = totalHeight;
  
  // Position (bottom-left)
  final bgX = imagePadding;
  final bgY = image.height - bgHeight - imagePadding;
  
  print('Overlay dimensions: ${bgWidth}x$bgHeight');
  print('Overlay position: ($bgX, $bgY)');
  print('Overlay spans ${((bgWidth / image.width) * 100).toStringAsFixed(1)}% of screen width');
  
  // Draw semi-transparent black background (85% opacity)
  final backgroundColor = img.ColorRgba8(0, 0, 0, (255 * 0.85).round());
  img.fillRect(
    image,
    x1: bgX,
    y1: bgY,
    x2: bgX + bgWidth,
    y2: bgY + bgHeight,
    color: backgroundColor,
  );
  
  // Draw white text
  final textColor = img.ColorRgba8(255, 255, 255, 255);
  final textX = bgX + textPadding;
  var textY = bgY + textPadding;
  
  for (final line in lines) {
    img.drawString(
      image,
      line,
      font: font,
      x: textX,
      y: textY,
      color: textColor,
    );
    textY += lineHeight + lineSpacing;
  }
  
  // Save to file
  final jpegBytes = img.encodeJpg(image, quality: 85);
  final file = File('test_output.jpg');
  await file.writeAsBytes(jpegBytes);
  
  print('✓ Test image saved to: ${file.absolute.path}');
  print('Open this file to see how the larger overlay looks!');
  print('The text should now be much more visible and span most of the screen width.');
}
