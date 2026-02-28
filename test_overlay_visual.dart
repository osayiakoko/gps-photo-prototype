/// Quick visual test to see how the overlay looks
/// Run with: dart run test_overlay_visual.dart
/// 
/// This will create a test image with the overlay and save it to test_output.jpg

import 'dart:io';
import 'dart:typed_data';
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
  
  // Draw overlay
  final lines = locationText.split('\n');
  
  // Select font based on image size
  final font = img.arial48; // For 1920x1080
  final lineHeight = font.lineHeight;
  final charWidth = lineHeight ~/ 2;
  
  // Padding and spacing
  final textPadding = 20;
  final imagePadding = 20;
  final lineSpacing = 8;
  
  // Calculate text width
  final maxLineLength = lines.map((line) => line.length).reduce((a, b) => a > b ? a : b);
  final textWidth = maxLineLength * charWidth;
  
  // Calculate total height
  final totalHeight = (lines.length * lineHeight) + ((lines.length - 1) * lineSpacing) + (textPadding * 2);
  
  // Background dimensions
  final bgWidth = textWidth + (textPadding * 2);
  final bgHeight = totalHeight;
  
  // Position (bottom-left)
  final bgX = imagePadding;
  final bgY = image.height - bgHeight - imagePadding;
  
  print('Overlay dimensions: ${bgWidth}x$bgHeight');
  print('Overlay position: ($bgX, $bgY)');
  
  // Draw semi-transparent black background
  final backgroundColor = img.ColorRgba8(0, 0, 0, (255 * 0.8).round());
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
  print('Open this file to see how the overlay looks!');
}
