import 'dart:typed_data';
import 'package:camera/camera.dart';

/// Camera module for handling camera access, photo capture, and camera switching
class CameraModule {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  int _currentCameraIndex = 0;
  bool _isInitialized = false;
  ResolutionPreset _currentPreset = ResolutionPreset.high;

  /// Get the camera controller for preview widget
  CameraController? get controller => _controller;

  /// Check if camera is initialized
  bool get isInitialized => _isInitialized;

  /// Initialize camera with specified resolution
  Future<void> initialize({
    ResolutionPreset preset = ResolutionPreset.high,
    int maxRetries = 3,
  }) async {
    try {
      // Get available cameras
      _cameras = await availableCameras();

      if (_cameras == null || _cameras!.isEmpty) {
        throw CameraException(
          'noCamerasAvailable',
          'No cameras found on this device',
        );
      }

      // Store the preset
      _currentPreset = preset;

      // Initialize with rear camera (index 0) by default
      await _initializeCamera(_currentCameraIndex, preset);
      _isInitialized = true;
    } catch (e) {
      // Retry logic for initialization failures
      if (maxRetries > 0) {
        await Future.delayed(const Duration(milliseconds: 500));
        return initialize(preset: preset, maxRetries: maxRetries - 1);
      }
      rethrow;
    }
  }

  /// Internal method to initialize a specific camera
  Future<void> _initializeCamera(
    int cameraIndex,
    ResolutionPreset preset,
  ) async {
    if (_cameras == null || _cameras!.isEmpty) {
      throw CameraException(
        'noCamerasAvailable',
        'No cameras available',
      );
    }

    // Dispose existing controller if any
    await _controller?.dispose();

    // Create new controller
    _controller = CameraController(
      _cameras![cameraIndex],
      preset,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    // Initialize the controller
    await _controller!.initialize();
  }

  /// Capture photo and return as bytes
  Future<Uint8List> capturePhoto() async {
    if (_controller == null || !_controller!.value.isInitialized) {
      throw CameraException(
        'cameraNotInitialized',
        'Camera must be initialized before capturing photos',
      );
    }

    try {
      // Capture the image
      final XFile imageFile = await _controller!.takePicture();

      // Read the file as bytes
      final Uint8List imageBytes = await imageFile.readAsBytes();

      return imageBytes;
    } catch (e) {
      throw CameraException(
        'captureFailure',
        'Failed to capture photo: ${e.toString()}',
      );
    }
  }

  /// Switch between front and rear cameras
  Future<void> switchCamera() async {
    if (_cameras == null || _cameras!.length < 2) {
      throw CameraException(
        'insufficientCameras',
        'Device does not have multiple cameras',
      );
    }

    if (!_isInitialized) {
      throw CameraException(
        'cameraNotInitialized',
        'Camera must be initialized before switching',
      );
    }

    try {
      // Toggle camera index
      _currentCameraIndex = (_currentCameraIndex + 1) % _cameras!.length;

      // Reinitialize with new camera using current preset
      await _initializeCamera(_currentCameraIndex, _currentPreset);
    } catch (e) {
      // Revert to previous camera on failure
      _currentCameraIndex = (_currentCameraIndex - 1) % _cameras!.length;
      if (_currentCameraIndex < 0) {
        _currentCameraIndex = _cameras!.length - 1;
      }
      throw CameraException(
        'switchFailure',
        'Failed to switch camera: ${e.toString()}',
      );
    }
  }

  /// Dispose camera resources
  Future<void> dispose() async {
    _isInitialized = false;
    await _controller?.dispose();
    _controller = null;
  }

  /// Get current camera description
  CameraDescription? get currentCamera {
    if (_cameras == null || _cameras!.isEmpty) return null;
    return _cameras![_currentCameraIndex];
  }

  /// Check if device has multiple cameras
  bool get hasMultipleCameras {
    return _cameras != null && _cameras!.length > 1;
  }
}
