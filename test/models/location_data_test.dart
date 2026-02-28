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

    test('getOverlayText includes location name, address, coordinates, and timestamp', () {
      final locationData = LocationData(
        latitude: 37.7749,
        longitude: -122.4194,
        accuracy: 10.0,
        timestamp: DateTime(2024, 1, 15, 14, 30, 45),
        address: '123 Main St, San Francisco, CA, USA',
      );

      final overlayText = locationData.getOverlayText();

      // Should include location name (last parts of address)
      expect(overlayText, contains('San Francisco, CA, USA'));
      // Should include full address
      expect(overlayText, contains('123 Main St, San Francisco, CA, USA'));
      // Should include labeled coordinates (lat: 5 decimals, long: 6 decimals)
      expect(overlayText, contains('Lat 37.77490°'));
      expect(overlayText, contains('Long -122.419400°'));
      // Should include day of week and formatted date/time
      expect(overlayText, contains('Monday'));
      expect(overlayText, contains('15/01/2024'));
    });

    test('getOverlayText shows "Location Unavailable" when address is null', () {
      final locationData = LocationData(
        latitude: 37.7749,
        longitude: -122.4194,
        accuracy: 10.0,
        timestamp: DateTime(2024, 1, 15, 14, 30, 45),
      );

      final overlayText = locationData.getOverlayText();

      expect(overlayText, contains('Location Unavailable'));
      // Should still include coordinates and timestamp (lat: 5 decimals, long: 6 decimals)
      expect(overlayText, contains('Lat 37.77490°'));
      expect(overlayText, contains('Long -122.419400°'));
      expect(overlayText, contains('Monday'));
    });

    test('getOverlayText returns properly formatted multi-line string', () {
      final locationData = LocationData(
        latitude: 37.7749,
        longitude: -122.4194,
        accuracy: 10.0,
        timestamp: DateTime(2024, 1, 15, 14, 30, 45),
        address: '123 Main St, San Francisco, CA',
      );

      final overlayText = locationData.getOverlayText();
      final lines = overlayText.split('\n');

      // Should have 4 lines: location name, full address, coordinates, date/time
      expect(lines.length, 4);
      // First line: location name (last 2-3 parts of address)
      expect(lines[0], contains('San Francisco'));
      // Second line: full address
      expect(lines[1], '123 Main St, San Francisco, CA');
      // Third line: labeled coordinates (lat: 5 decimals, long: 6 decimals)
      expect(lines[2], 'Lat 37.77490° Long -122.419400°');
      // Fourth line: day of week + date/time
      expect(lines[3], contains('Monday'));
      expect(lines[3], contains('15/01/2024'));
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
