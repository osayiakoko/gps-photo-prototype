# API Documentation

This document provides detailed API documentation for the GPS Photo Capture application's public interfaces.

## Table of Contents

- [Services](#services)
  - [PermissionManager](#permissionmanager)
  - [CameraModule](#cameramodule)
  - [LocationService](#locationservice)
  - [ImageProcessor](#imageprocessor)
  - [StorageManager](#storagemanager)
- [Models](#models)
  - [LocationData](#locationdata)
  - [PhotoCaptureResult](#photocaptureresult)
- [Widgets](#widgets)
  - [ErrorDialog](#errordialog)

---

## Services

### PermissionManager

Manages camera and location permissions across Android and iOS platforms.

#### Methods

##### `requestCameraPermission()`

Requests camera permission from the user.

**Returns:** `Future<PermissionStatus>`
- `PermissionStatus.granted` - Permission granted
- `PermissionStatus.denied` - Permission denied (can request again)
- `PermissionStatus.permanentlyDenied` - Permission permanently denied (must use settings)
- `PermissionStatus.restricted` - Permission restricted (iOS only)

**Example:**
```dart
final permissionManager = PermissionManager();
final status = await permissionManager.requestCameraPermission();

if (status == PermissionStatus.granted) {
  // Proceed with camera access
} else if (status == PermissionStatus.permanentlyDenied) {
  // Direct user to settings
  await permissionManager.openAppSettings();
}
```

##### `requestLocationPermission()`

Requests location permission from the user.

**Returns:** `Future<PermissionStatus>`

**Example:**
```dart
final status = await permissionManager.requestLocationPermission();
```

##### `hasAllPermissions()`

Checks if both camera and location permissions are granted.

**Returns:** `Future<bool>`

**Example:**
```dart
final hasPermissions = await permissionManager.hasAllPermissions();
if (hasPermissions) {
  // Initialize camera and location services
}
```

##### `openAppSettings()`

Opens the device's app settings page for manual permission management.

**Returns:** `Future<void>`

**Example:**
```dart
await permissionManager.openAppSettings();
```

---

### CameraModule

Manages camera initialization, preview, and photo capture.

#### Properties

##### `controller`

Gets the camera controller for use in preview widgets.

**Type:** `CameraController?`

**Example:**
```dart
final controller = cameraModule.controller;
if (controller != null && controller.value.isInitialized) {
  return CameraPreview(controller);
}
```

##### `isInitialized`

Checks if the camera is initialized and ready to use.

**Type:** `bool`

##### `hasMultipleCameras`

Checks if the device has multiple cameras (front and rear).

**Type:** `bool`

#### Methods

##### `initialize({ResolutionPreset preset})`

Initializes the camera with the specified resolution preset.

**Parameters:**
- `preset` (optional): Resolution preset (default: `ResolutionPreset.high`)

**Returns:** `Future<void>`

**Throws:** `Exception` if camera initialization fails

**Example:**
```dart
final cameraModule = CameraModule();
try {
  await cameraModule.initialize(preset: ResolutionPreset.high);
} catch (e) {
  print('Camera initialization failed: $e');
}
```

##### `capturePhoto()`

Captures a photo and returns it as bytes.

**Returns:** `Future<Uint8List>`

**Throws:** `Exception` if capture fails

**Example:**
```dart
final photoBytes = await cameraModule.capturePhoto();
```

##### `switchCamera()`

Switches between front and rear cameras.

**Returns:** `Future<void>`

**Throws:** `Exception` if camera switch fails

**Example:**
```dart
await cameraModule.switchCamera();
```

##### `dispose()`

Disposes camera resources. Must be called when done using the camera.

**Returns:** `Future<void>`

**Example:**
```dart
@override
void dispose() {
  cameraModule.dispose();
  super.dispose();
}
```

---

### LocationService

Retrieves GPS coordinates and converts them to human-readable addresses.

#### Methods

##### `getCurrentLocation({Duration timeout})`

Gets the current GPS location with optional timeout.

**Parameters:**
- `timeout` (optional): Maximum time to wait (default: 15 seconds)

**Returns:** `Future<LocationData>`

**Throws:**
- `TimeoutException` - GPS retrieval exceeded timeout
- `LocationServiceDisabledException` - Location services are disabled
- `PermissionDeniedException` - Location permission not granted

**Example:**
```dart
final locationService = LocationService();
try {
  final location = await locationService.getCurrentLocation(
    timeout: Duration(seconds: 15),
  );
  print('Latitude: ${location.latitude}');
  print('Longitude: ${location.longitude}');
  print('Address: ${location.address}');
} on TimeoutException {
  print('GPS timeout - please try again');
} on LocationServiceDisabledException {
  print('Please enable location services');
}
```

##### `getAddressFromCoordinates(latitude, longitude, {Duration timeout})`

Converts GPS coordinates to a human-readable address.

**Parameters:**
- `latitude`: Latitude in degrees (-90 to 90)
- `longitude`: Longitude in degrees (-180 to 180)
- `timeout` (optional): Maximum time to wait (default: 10 seconds)

**Returns:** `Future<String?>` - Address string or null if geocoding fails

**Example:**
```dart
final address = await locationService.getAddressFromCoordinates(
  37.7749,
  -122.4194,
  timeout: Duration(seconds: 10),
);
print('Address: ${address ?? "Not available"}');
```

##### `isLocationServiceEnabled()`

Checks if location services are enabled on the device.

**Returns:** `Future<bool>`

**Example:**
```dart
final enabled = await locationService.isLocationServiceEnabled();
if (!enabled) {
  // Prompt user to enable location services
}
```

##### `requestLocationPermission()`

Requests location permission from the user.

**Returns:** `Future<bool>` - true if granted, false otherwise

---

### ImageProcessor

Processes images and embeds location information as pixel data.

#### Methods

##### `embedLocationOnPhoto({required photoBytes, required locationData})`

Embeds location information onto a photo.

**Parameters:**
- `photoBytes`: Raw image data as `Uint8List`
- `locationData`: Location information to embed

**Returns:** `Future<Uint8List>` - Processed image as JPEG bytes

**Throws:** `Exception` if image processing fails

**Details:**
- Overlays GPS coordinates, address, and timestamp
- Uses semi-transparent black background (70% opacity)
- White text for maximum contrast
- Positioned at bottom-left with 20px padding
- Font size scales with image resolution
- JPEG quality: 85% (reduced to 70% if over 2MB)

**Example:**
```dart
final imageProcessor = ImageProcessor();
final locationData = LocationData(
  latitude: 37.7749,
  longitude: -122.4194,
  accuracy: 10.0,
  timestamp: DateTime.now(),
  address: 'San Francisco, CA',
);

final embeddedPhoto = await imageProcessor.embedLocationOnPhoto(
  photoBytes: originalPhotoBytes,
  locationData: locationData,
);
```

---

### StorageManager

Manages saving photos to device storage.

#### Methods

##### `savePhoto(photoBytes, {String? filename})`

Saves a photo to device storage.

**Parameters:**
- `photoBytes`: Image data as `Uint8List`
- `filename` (optional): Custom filename (default: auto-generated with timestamp)

**Returns:** `Future<String>` - Full path to saved file

**Throws:** `StorageException` if save fails

**Example:**
```dart
final storageManager = StorageManager();
try {
  final path = await storageManager.savePhoto(photoBytes);
  print('Photo saved to: $path');
} on StorageException catch (e) {
  print('Save failed: ${e.message}');
}
```

##### `getPhotosDirectory()`

Gets the directory path where photos are stored.

**Returns:** `Future<String>`

**Throws:** `StorageException` if directory access fails

**Example:**
```dart
final directory = await storageManager.getPhotosDirectory();
print('Photos directory: $directory');
```

##### `getAvailableSpace()`

Gets available storage space in bytes.

**Returns:** `Future<int>`

**Example:**
```dart
final availableBytes = await storageManager.getAvailableSpace();
final availableMB = availableBytes / (1024 * 1024);
print('Available space: ${availableMB.toStringAsFixed(2)} MB');
```

---

## Models

### LocationData

Represents GPS location information with timestamp and optional address.

#### Properties

- `latitude` (double): Latitude in degrees (-90 to 90)
- `longitude` (double): Longitude in degrees (-180 to 180)
- `accuracy` (double): GPS accuracy in meters
- `timestamp` (DateTime): When the location was captured
- `address` (String?): Human-readable address (null if unavailable)

#### Getters

##### `formattedCoordinates`

Returns coordinates formatted as "latitude, longitude" with 6 decimal places.

**Type:** `String`

**Example:** `"37.774900, -122.419400"`

##### `formattedTimestamp`

Returns timestamp formatted as "YYYY-MM-DD HH:MM:SS".

**Type:** `String`

**Example:** `"2024-01-15 14:30:45"`

#### Methods

##### `getOverlayText()`

Returns formatted text for image overlay including timestamp, coordinates, and address.

**Returns:** `String`

**Example:**
```dart
final locationData = LocationData(
  latitude: 37.7749,
  longitude: -122.4194,
  accuracy: 10.0,
  timestamp: DateTime.now(),
  address: 'San Francisco, CA',
);

print(locationData.getOverlayText());
// Output:
// 2024-01-15 14:30:45
// 37.774900, -122.419400
// San Francisco, CA
```

---

### PhotoCaptureResult

Represents the result of a photo capture operation.

#### Properties

- `photoBytes` (Uint8List): Embedded photo data
- `locationData` (LocationData): Location information used in embedding
- `savedPath` (String?): File path if photo has been saved

#### Constructor

```dart
PhotoCaptureResult({
  required Uint8List photoBytes,
  required LocationData locationData,
  String? savedPath,
});
```

---

## Widgets

### ErrorDialog

Provides static methods for displaying various error dialogs.

#### Methods

##### `showLocationServicesDisabled(context, {onOpenSettings, onCancel})`

Shows dialog when location services are disabled.

**Parameters:**
- `context`: BuildContext
- `onOpenSettings`: Callback to open device settings
- `onCancel`: Callback when user cancels

**Returns:** `Future<void>`

**Example:**
```dart
await ErrorDialog.showLocationServicesDisabled(
  context,
  onOpenSettings: () async {
    await permissionManager.openAppSettings();
  },
  onCancel: () {
    // Handle cancellation
  },
);
```

##### `showLocationTimeout(context, {onRetry, onProceedWithoutLocation})`

Shows dialog when GPS acquisition times out.

**Parameters:**
- `context`: BuildContext
- `onRetry`: Callback to retry GPS acquisition
- `onProceedWithoutLocation`: Callback to proceed without location

**Returns:** `Future<void>`

##### `showCaptureError(context, {onRetry})`

Shows dialog when photo capture fails.

**Parameters:**
- `context`: BuildContext
- `onRetry`: Callback to retry capture

**Returns:** `Future<void>`

##### `showStorageError(context, {message, onRetry})`

Shows dialog when photo save fails.

**Parameters:**
- `context`: BuildContext
- `message`: Error message to display
- `onRetry`: Callback to retry save

**Returns:** `Future<void>`

##### `showInsufficientStorage(context, {onRetry})`

Shows dialog when device storage is insufficient.

**Parameters:**
- `context`: BuildContext
- `onRetry`: Callback to retry after freeing space

**Returns:** `Future<void>`

---

## Exception Types

### LocationServiceDisabledException

Thrown when location services are disabled on the device.

**Properties:**
- `message` (String): Error description

### PermissionDeniedException

Thrown when required permissions are denied.

**Properties:**
- `message` (String): Error description

### TimeoutException

Thrown when an operation exceeds its timeout duration.

**Properties:**
- `message` (String): Error description

### StorageException

Thrown when storage operations fail.

**Properties:**
- `message` (String): Error description

---

## Constants

### Timeouts

- GPS acquisition: 15 seconds
- Address lookup: 10 seconds

### Image Settings

- Resolution: 1920x1080 (ResolutionPreset.high)
- JPEG quality: 85% (70% if over 2MB)
- Target file size: < 2MB
- Font size: 24px (scaled by resolution)
- Overlay position: Bottom-left with 20px padding
- Background opacity: 70%

### Permissions Required

#### Android
- `android.permission.CAMERA`
- `android.permission.ACCESS_FINE_LOCATION`
- `android.permission.ACCESS_COARSE_LOCATION`
- `android.permission.INTERNET`
- `android.permission.WRITE_EXTERNAL_STORAGE` (Android 12 and below)

#### iOS
- `NSCameraUsageDescription`
- `NSLocationWhenInUseUsageDescription`
- `NSPhotoLibraryUsageDescription`
- `NSPhotoLibraryAddUsageDescription`

---

## Usage Examples

### Complete Photo Capture Flow

```dart
// 1. Initialize services
final permissionManager = PermissionManager();
final cameraModule = CameraModule();
final locationService = LocationService();
final imageProcessor = ImageProcessor();
final storageManager = StorageManager();

// 2. Request permissions
final hasPermissions = await permissionManager.hasAllPermissions();
if (!hasPermissions) {
  await permissionManager.requestCameraPermission();
  await permissionManager.requestLocationPermission();
}

// 3. Initialize camera
await cameraModule.initialize();

// 4. Get location
final locationData = await locationService.getCurrentLocation();

// 5. Capture photo
final photoBytes = await cameraModule.capturePhoto();

// 6. Embed location
final embeddedPhoto = await imageProcessor.embedLocationOnPhoto(
  photoBytes: photoBytes,
  locationData: locationData,
);

// 7. Save photo
final savedPath = await storageManager.savePhoto(embeddedPhoto);

// 8. Cleanup
await cameraModule.dispose();
```

### Error Handling Example

```dart
try {
  final locationData = await locationService.getCurrentLocation();
  // Process location...
} on TimeoutException {
  // Show retry dialog
  await ErrorDialog.showLocationTimeout(
    context,
    onRetry: () => _capturePhoto(),
    onProceedWithoutLocation: () => _captureWithoutLocation(),
  );
} on LocationServiceDisabledException {
  // Show enable location services dialog
  await ErrorDialog.showLocationServicesDisabled(
    context,
    onOpenSettings: () => permissionManager.openAppSettings(),
    onCancel: () => Navigator.pop(context),
  );
} catch (e) {
  // Handle other errors
  print('Unexpected error: $e');
}
```

---

## Best Practices

1. **Always dispose camera resources** when done to prevent memory leaks
2. **Handle all exception types** for robust error recovery
3. **Use timeouts** to prevent indefinite waiting for GPS/geocoding
4. **Check permissions** before accessing camera or location
5. **Provide user feedback** during long operations (GPS acquisition, image processing)
6. **Test offline scenarios** to ensure graceful degradation
7. **Verify storage space** before saving large files
8. **Use appropriate resolution** to balance quality and file size

---

## Version History

### v1.0.0
- Initial API release
- Camera, location, and image processing services
- Permission management
- Error handling and recovery
- Offline support
