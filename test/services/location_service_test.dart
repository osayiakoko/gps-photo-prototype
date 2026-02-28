import 'package:flutter_test/flutter_test.dart';
import 'package:gps_photo_prototype/services/location_service.dart';

void main() {
  group('LocationService Exceptions', () {
    test('LocationServiceDisabledException has message', () {
      final exception = LocationServiceDisabledException('Test message');
      expect(exception.toString(), 'Test message');
      expect(exception.message, 'Test message');
    });

    test('PermissionDeniedException has message', () {
      final exception = PermissionDeniedException('Test message');
      expect(exception.toString(), 'Test message');
      expect(exception.message, 'Test message');
    });

    test('TimeoutException has message', () {
      final exception = TimeoutException('Test message');
      expect(exception.toString(), 'Test message');
      expect(exception.message, 'Test message');
    });
  });

  group('LocationService', () {
    test('can be instantiated', () {
      final locationService = LocationService();
      expect(locationService, isA<LocationService>());
    });
  });
}
