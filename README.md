# GPS Photo Capture

A Flutter application that enables sales agents to capture photos with embedded GPS location information. The location data (GPS coordinates, address, and timestamp) is permanently burned into the image pixels, eliminating the need for separate metadata storage.

## Features

- 📷 **Camera Integration**: Capture high-quality photos using device camera
- 📍 **GPS Location**: Automatically retrieve GPS coordinates with each photo
- 🗺️ **Address Lookup**: Convert GPS coordinates to human-readable addresses
- 🖼️ **Location Embedding**: Permanently overlay location information on photos
- 💾 **Local Storage**: Save embedded photos to device storage
- 🔄 **Preview & Retake**: Review photos before saving with option to retake
- 📡 **Offline Support**: Works without internet connectivity (GPS coordinates only)
- ⚡ **Error Recovery**: Graceful handling of permission denials, timeouts, and failures

## Requirements

- Flutter SDK 3.0 or higher
- Dart 3.0 or higher
- Android SDK 21+ (Android 5.0 Lollipop) or iOS 12.0+
- Device with camera and GPS capabilities

## Installation

### 1. Clone the Repository

```bash
git clone <repository-url>
cd gps_photo_prototype
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Configure Permissions

#### Android Configuration

Edit `android/app/src/main/AndroidManifest.xml` and ensure the following permissions are present:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- Camera permission -->
    <uses-permission android:name="android.permission.CAMERA" />
    
    <!-- Location permissions -->
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
    
    <!-- Internet for address lookup -->
    <uses-permission android:name="android.permission.INTERNET" />
    
    <!-- Storage permission (Android 12 and below) -->
    <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"
        android:maxSdkVersion="32" />
    
    <!-- Camera feature -->
    <uses-feature android:name="android.hardware.camera" android:required="false" />
    <uses-feature android:name="android.hardware.camera.autofocus" android:required="false" />
    
    <application>
        <!-- Your app configuration -->
    </application>
</manifest>
```

Ensure minimum SDK version in `android/app/build.gradle`:

```gradle
android {
    defaultConfig {
        minSdkVersion 21
        targetSdkVersion 34
    }
}
```

#### iOS Configuration

Edit `ios/Runner/Info.plist` and add the following permission descriptions:

```xml
<dict>
    <!-- Camera permission -->
    <key>NSCameraUsageDescription</key>
    <string>This app requires camera access to capture photos of customers and stores.</string>
    
    <!-- Location permission -->
    <key>NSLocationWhenInUseUsageDescription</key>
    <string>This app requires location access to embed GPS coordinates on captured photos.</string>
    
    <!-- Photo library permission -->
    <key>NSPhotoLibraryUsageDescription</key>
    <string>This app requires photo library access to save captured photos.</string>
    
    <!-- Photo library add permission (iOS 11+) -->
    <key>NSPhotoLibraryAddUsageDescription</key>
    <string>This app requires permission to save photos to your photo library.</string>
</dict>
```

Ensure minimum iOS version in `ios/Podfile`:

```ruby
platform :ios, '12.0'
```

### 4. Run the Application

```bash
# Run on connected device or emulator
flutter run

# Run in release mode
flutter run --release
```

## Usage

### Basic Flow

1. **Launch App**: Open the GPS Photo Capture application
2. **Grant Permissions**: Allow camera and location access when prompted
3. **Capture Photo**: Tap the capture button to take a photo
4. **Wait for Location**: The app automatically retrieves GPS coordinates and address
5. **Preview**: Review the photo with embedded location information
6. **Save or Retake**: Choose to save the photo or retake if needed

### Offline Mode

The app works without internet connectivity:
- GPS coordinates are retrieved using device GPS (no internet required)
- Address lookup requires internet; falls back to coordinates only when offline
- Camera and photo processing work completely offline
- Photos can be saved to device storage offline

### Error Handling

The app handles various error scenarios:
- **Permission Denied**: Prompts user to grant permissions in settings
- **GPS Timeout**: Offers retry or proceed without location options
- **Location Services Disabled**: Prompts user to enable location services
- **Storage Errors**: Allows retry with error messages
- **Camera Errors**: Provides retry option with clear error messages

## Architecture

### Core Components

- **PermissionManager**: Handles camera and location permission requests
- **CameraModule**: Manages camera initialization, preview, and photo capture
- **LocationService**: Retrieves GPS coordinates and converts to addresses
- **ImageProcessor**: Embeds location information onto photos
- **StorageManager**: Saves embedded photos to device storage

### Data Flow

```
User → Camera Screen → Capture Photo → Location Service
                    ↓
              Image Processor (Embed Location)
                    ↓
              Preview Screen → Save → Storage Manager
```

## Testing

### Run All Tests

```bash
flutter test
```

### Run Specific Test Suites

```bash
# Unit tests
flutter test test/services/
flutter test test/models/

# Property-based tests
flutter test test/property_tests/

# Integration tests
flutter test test/integration/
```

### Test Coverage

```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
│   ├── location_data.dart
│   └── photo_capture_result.dart
├── screens/                  # UI screens
│   ├── camera_screen.dart
│   └── preview_screen.dart
├── services/                 # Business logic
│   ├── camera_module.dart
│   ├── image_processor.dart
│   ├── location_service.dart
│   ├── permission_manager.dart
│   └── storage_manager.dart
└── widgets/                  # Reusable widgets
    └── error_dialog.dart

test/
├── integration/              # Integration tests
├── models/                   # Model tests
├── property_tests/           # Property-based tests
├── services/                 # Service tests
└── widgets/                  # Widget tests
```

## Dependencies

### Core Dependencies

- `camera: ^0.10.5+5` - Camera access and photo capture
- `geolocator: ^10.1.0` - GPS location retrieval
- `geocoding: ^2.1.1` - Address lookup from coordinates
- `image: ^4.1.3` - Image processing and text overlay
- `permission_handler: ^11.0.1` - Permission management
- `path_provider: ^2.1.1` - Device storage access
- `connectivity_plus: ^5.0.2` - Network connectivity detection

### Dev Dependencies

- `flutter_test` - Testing framework
- `flutter_lints` - Linting rules

## Configuration

### Image Quality Settings

Edit `lib/services/image_processor.dart` to adjust:
- Font size: Default 24px
- JPEG quality: Default 85%
- Overlay position: Default bottom-left with 20px padding
- Background opacity: Default 0.7

### Timeout Settings

Edit `lib/services/location_service.dart` to adjust:
- GPS timeout: Default 15 seconds
- Address lookup timeout: Default 10 seconds

### Camera Resolution

Edit `lib/services/camera_module.dart` to adjust:
- Resolution preset: Default `ResolutionPreset.high` (1920x1080)

## Troubleshooting

### Camera Not Working

- Ensure camera permissions are granted in device settings
- Check that no other app is using the camera
- Verify camera hardware is functional
- Try restarting the app

### Location Not Available

- Enable location services in device settings
- Ensure location permissions are granted
- Move to an area with clear sky view for better GPS signal
- Check that device has GPS hardware

### Photos Not Saving

- Verify storage permissions are granted
- Check available storage space on device
- Ensure app has write access to storage
- Try clearing app cache and data

### Address Lookup Failing

- Check internet connectivity
- Verify geocoding service is accessible
- App will fall back to GPS coordinates only if address lookup fails

## Performance Considerations

- Photos are processed asynchronously to avoid UI blocking
- Image compression balances quality and file size (target < 2MB)
- Location acquisition has timeouts to prevent indefinite waiting
- Camera resources are properly disposed to prevent memory leaks

## Security & Privacy

- Location data is embedded in image pixels, not stored separately
- No location data is transmitted to external servers
- All processing happens locally on device
- Users must explicitly grant camera and location permissions

## License

[Add your license information here]

## Support

For issues, questions, or contributions, please [add contact information or repository links].

## Changelog

### Version 1.0.0
- Initial release
- Camera integration with GPS location embedding
- Offline support
- Error recovery flows
- Comprehensive testing suite
