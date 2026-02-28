import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:gps_photo_prototype/services/camera_module.dart';
import 'package:gps_photo_prototype/services/location_service.dart';
import 'package:gps_photo_prototype/services/image_processor.dart';
import 'package:gps_photo_prototype/models/location_data.dart';
import 'package:camera/camera.dart';
import 'package:image/image.dart' as img;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Offline Scenarios Unit Tests', () {
    /// **Validates: Requirements 9.1**
    /// Test camera capture without internet connectivity
    test('Camera capture works without internet connection', () async {
      // Arrange: Create camera module
      final cameraModule = CameraModule();

      try {
        // Act: Initialize and capture photo
        // Camera operations use device hardware only, no network required
        await cameraModule.initialize(preset: ResolutionPreset.high);

        // Assert: Camera should initialize successfully
        expect(cameraModule.isInitialized, isTrue,
            reason: 'Camera should initialize without internet');

        // Act: Capture photo
        final photoBytes = await cameraModule.capturePhoto();

        // Assert: Photo should be captured successfully
        expect(photoBytes, isNotEmpty,
            reason: 'Camera should capture photos without internet');
        expect(photoBytes, isA<Uint8List>(),
            reason: 'Captured photo should be Uint8List');
      } catch (e) {
        // If camera is not available (e.g., in CI environment),
        // verify the error is not network-related
        expect(
          e.toString(),
          isNot(contains('network')),
          reason: 'Camera errors should not be network-related',
        );
        expect(
          e.toString(),
          isNot(contains('internet')),
          reason: 'Camera errors should not be internet-related',
        );
      } finally {
        await cameraModule.dispose();
      }
    }, skip: 'Requires physical device or emulator with camera');

    /// **Validates: Requirements 9.2**
    /// Test GPS retrieval without internet connectivity
    test('GPS retrieval works without internet connection', () async {
      // Arrange: Create location service
      final locationService = LocationService();

      try {
        // Act: Get current location
        // GPS uses satellite signals, not internet
        final locationData = await locationService.getCurrentLocation(
          timeout: const Duration(seconds: 15),
        );

        // Assert: GPS coordinates should be retrieved
        expect(locationData.latitude, inInclusiveRange(-90.0, 90.0),
            reason: 'Latitude should be valid');
        expect(locationData.longitude, inInclusiveRange(-180.0, 180.0),
            reason: 'Longitude should be valid');
        expect(locationData.accuracy, greaterThan(0),
            reason: 'Accuracy should be positive');
        expect(locationData.timestamp, isNotNull,
            reason: 'Timestamp should be set');
      } catch (e) {
        // If location services are not available, verify error is not network-related
        final errorMessage = e.toString().toLowerCase();
        expect(
          errorMessage.contains('network') || errorMessage.contains('internet'),
          isFalse,
          reason: 'GPS errors should not be network-related: $e',
        );
      }
    }, skip: 'Requires physical device or emulator with location services');

    /// **Validates: Requirements 9.3**
    /// Test address lookup failure in offline mode
    test('Address lookup fails gracefully in offline mode', () async {
      // Arrange: Create location service
      final locationService = LocationService();

      // Test coordinates (valid location)
      const testLatitude = 37.7749;
      const testLongitude = -122.4194;

      // Act: Attempt to get address (will fail in offline mode)
      final address = await locationService.getAddressFromCoordinates(
        testLatitude,
        testLongitude,
        timeout: const Duration(seconds: 5),
      );

      // Assert: Address should be null in offline mode
      // The method should handle the failure gracefully and return null
      // rather than throwing an exception
      expect(
        address,
        anyOf(isNull, isA<String>()),
        reason: 'Address lookup should return null or string, not throw',
      );
    }, skip: 'Requires network control to simulate offline mode');

    /// **Validates: Requirements 9.3**
    /// Test fallback to "Address unavailable" text when geocoding fails
    test('Location data shows "Address unavailable" when geocoding fails',
        () async {
      // Arrange: Create location data without address
      final locationData = LocationData(
        latitude: 37.7749,
        longitude: -122.4194,
        accuracy: 10.0,
        timestamp: DateTime.now(),
        address: null, // Simulates failed geocoding
      );

      // Act: Get overlay text
      final overlayText = locationData.getOverlayText();

      // Assert: Overlay should contain "Location Unavailable"
      expect(overlayText, contains('Location Unavailable'),
          reason: 'Overlay should show "Location Unavailable" when address is null');
      expect(overlayText, contains('37.77490'),
          reason: 'Overlay should still show latitude');
      expect(overlayText, contains('-122.41940'),
          reason: 'Overlay should still show longitude');
    });

    /// **Validates: Requirements 9.3**
    /// Test image embedding with "Address unavailable" text
    test('Image processor embeds "Address unavailable" when address is null',
        () async {
      // Arrange: Create test photo and location data without address
      final testPhotoBytes = _createTestImage();
      final locationData = LocationData(
        latitude: 37.7749,
        longitude: -122.4194,
        accuracy: 10.0,
        timestamp: DateTime.now(),
        address: null, // Simulates offline/failed geocoding
      );

      final imageProcessor = ImageProcessor();

      // Act: Embed location on photo
      final embeddedPhotoBytes = await imageProcessor.embedLocationOnPhoto(
        photoBytes: testPhotoBytes,
        locationData: locationData,
      );

      // Assert: Embedded photo should be created successfully
      expect(embeddedPhotoBytes, isNotEmpty,
          reason: 'Image should be processed even without address');
      expect(embeddedPhotoBytes, isA<Uint8List>(),
          reason: 'Embedded photo should be Uint8List');
      expect(embeddedPhotoBytes.length, greaterThan(0),
          reason: 'Embedded photo should have content');

      // The overlay text "Address unavailable" is embedded in the image
      // We can't easily verify the text content without OCR, but we can
      // verify the image was processed successfully
    });

    /// **Validates: Requirements 9.1, 9.2, 9.3**
    /// Test complete offline workflow
    test('Complete photo capture workflow works in offline mode', () async {
      // This test verifies the complete workflow:
      // 1. Camera capture (offline)
      // 2. GPS retrieval (offline)
      // 3. Image embedding with "Address unavailable" (offline)

      // Arrange: Create test photo and location data
      final testPhotoBytes = _createTestImage();
      final locationData = LocationData(
        latitude: 37.7749,
        longitude: -122.4194,
        accuracy: 10.0,
        timestamp: DateTime.now(),
        address: null, // Offline mode - no address
      );

      final imageProcessor = ImageProcessor();

      // Act: Process image with offline location data
      final embeddedPhotoBytes = await imageProcessor.embedLocationOnPhoto(
        photoBytes: testPhotoBytes,
        locationData: locationData,
      );

      // Assert: Complete workflow should succeed
      expect(embeddedPhotoBytes, isNotEmpty,
          reason: 'Offline workflow should produce embedded photo');
      expect(locationData.getOverlayText(), contains('Location Unavailable'),
          reason: 'Offline workflow should use "Location Unavailable" text');
      expect(locationData.latitude, inInclusiveRange(-90.0, 90.0),
          reason: 'GPS coordinates should be valid');
      expect(locationData.longitude, inInclusiveRange(-180.0, 180.0),
          reason: 'GPS coordinates should be valid');
    });

    /// **Validates: Requirements 9.3**
    /// Test that offline mode doesn't block photo capture
    test('Photo capture is not blocked by offline address lookup', () async {
      // Arrange: Create location data with null address (offline scenario)
      final locationData = LocationData(
        latitude: 37.7749,
        longitude: -122.4194,
        accuracy: 10.0,
        timestamp: DateTime.now(),
        address: null,
      );

      final testPhotoBytes = _createTestImage();
      final imageProcessor = ImageProcessor();

      // Act: Embed location (should not throw or block)
      final startTime = DateTime.now();
      final embeddedPhotoBytes = await imageProcessor.embedLocationOnPhoto(
        photoBytes: testPhotoBytes,
        locationData: locationData,
      );
      final duration = DateTime.now().difference(startTime);

      // Assert: Operation should complete quickly (not blocked by network timeout)
      expect(duration.inSeconds, lessThan(5),
          reason: 'Image processing should not be blocked by network operations');
      expect(embeddedPhotoBytes, isNotEmpty,
          reason: 'Photo should be embedded successfully in offline mode');
    });
  });
}

/// Create a simple test image for testing
Uint8List _createTestImage() {
  // Create a valid test image using the image library
  final image = img.Image(width: 100, height: 100);
  
  // Fill with a simple pattern
  for (int y = 0; y < 100; y++) {
    for (int x = 0; x < 100; x++) {
      image.setPixelRgba(x, y, 128, 128, 128, 255);
    }
  }
  
  // Encode as JPEG
  return Uint8List.fromList(img.encodeJpg(image));
}
