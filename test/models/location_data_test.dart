import 'package:flutter_test/flutter_test.dart';
import 'package:gps_photo_prototype/models/location_data.dart';

void main() {
  group('LocationData', () {
    test('formattedCoordinates returns coordinates with 6 decimal places', () {
      final locationData = LocationData(
        latitude: 37.7749295,
        longitude: -122.4194155,
        accuracy: 10.0,
        timestamp: DateTime(2024, 1, 15, 14, 30, 45),
      );

      expect(locationData.formattedCoordinates, '37.774929, -122.419415');
    });

    test('formattedTimestamp returns YYYY-MM-DD HH:MM:SS format', () {
      final locationData = LocationData(
        latitude: 37.7749,
        longitude: -122.4194,
        accuracy: 10.0,
        timestamp: DateTime(2024, 1, 15, 14, 30, 45),
      );

      expect(locationData.formattedTimestamp, '2024-01-15 14:30:45');
    });

    test('formattedTimestamp pads single-digit values with zeros', () {
      final locationData = LocationData(
        latitude: 37.7749,
        longitude: -122.4194,
        accuracy: 10.0,
        timestamp: DateTime(2024, 3, 5, 9, 8, 7),
      );

      expect(locationData.formattedTimestamp, '2024-03-05 09:08:07');
    });

    test('getOverlayText includes timestamp, coordinates, and address', () {
      final locationData = LocationData(
        latitude: 37.7749,
        longitude: -122.4194,
        accuracy: 10.0,
        timestamp: DateTime(2024, 1, 15, 14, 30, 45),
        address: '123 Main St, San Francisco, CA, USA',
      );

      final overlayText = locationData.getOverlayText();

      expect(overlayText, contains('2024-01-15 14:30:45'));
      expect(overlayText, contains('37.774900, -122.419400'));
      expect(overlayText, contains('123 Main St, San Francisco, CA, USA'));
    });

    test('getOverlayText shows "Address unavailable" when address is null', () {
      final locationData = LocationData(
        latitude: 37.7749,
        longitude: -122.4194,
        accuracy: 10.0,
        timestamp: DateTime(2024, 1, 15, 14, 30, 45),
      );

      final overlayText = locationData.getOverlayText();

      expect(overlayText, contains('Address unavailable'));
    });

    test('getOverlayText returns trimmed multi-line string', () {
      final locationData = LocationData(
        latitude: 37.7749,
        longitude: -122.4194,
        accuracy: 10.0,
        timestamp: DateTime(2024, 1, 15, 14, 30, 45),
        address: '123 Main St',
      );

      final overlayText = locationData.getOverlayText();
      final lines = overlayText.split('\n');

      expect(lines.length, 3);
      expect(lines[0], '2024-01-15 14:30:45');
      expect(lines[1], '37.774900, -122.419400');
      expect(lines[2], '123 Main St');
    });

    test('handles extreme latitude values', () {
      final locationData = LocationData(
        latitude: -90.0,
        longitude: 180.0,
        accuracy: 10.0,
        timestamp: DateTime(2024, 1, 15, 14, 30, 45),
      );

      expect(locationData.formattedCoordinates, '-90.000000, 180.000000');
    });

    test('handles midnight timestamp', () {
      final locationData = LocationData(
        latitude: 0.0,
        longitude: 0.0,
        accuracy: 10.0,
        timestamp: DateTime(2024, 1, 1, 0, 0, 0),
      );

      expect(locationData.formattedTimestamp, '2024-01-01 00:00:00');
    });
  });
}
