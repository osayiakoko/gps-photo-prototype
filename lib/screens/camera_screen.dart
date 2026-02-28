import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:async';
import '../services/permission_manager.dart';
import '../services/camera_module.dart';
import '../services/location_service.dart';
import '../services/image_processor.dart';
import '../models/location_data.dart';
import '../models/photo_capture_result.dart';
import '../widgets/error_dialog.dart';
import 'preview_screen.dart';

/// Camera screen for capturing photos with embedded GPS location.
///
/// Handles permission requests, camera initialization, location acquisition,
/// photo capture, and navigation to preview screen.
class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  // Services
  final PermissionManager _permissionManager = PermissionManager();
  final CameraModule _cameraModule = CameraModule();
  final LocationService _locationService = LocationService();
  final ImageProcessor _imageProcessor = ImageProcessor();

  // State variables
  bool _isInitializing = true;
  bool _hasPermissions = false;
  bool _isCapturing = false;
  String? _errorMessage;
  String? _permissionError;
  bool _isPermanentlyDenied = false;
  String _locationStatus = '';
  bool _isOffline = false;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  @override
  void initState() {
    super.initState();
    _initializeScreen();
    _initializeConnectivityListener();
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    _cameraModule.dispose();
    super.dispose();
  }

  /// Initialize connectivity listener for offline indicator
  Future<void> _initializeConnectivityListener() async {
    // Check initial connectivity
    final connectivityResult = await Connectivity().checkConnectivity();
    setState(() {
      _isOffline = connectivityResult.contains(ConnectivityResult.none);
    });

    // Listen for connectivity changes
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen(
      (List<ConnectivityResult> results) {
        setState(() {
          _isOffline = results.contains(ConnectivityResult.none);
        });
      },
    );
  }

  /// Initialize screen by requesting permissions and setting up camera
  Future<void> _initializeScreen() async {
    setState(() {
      _isInitializing = true;
      _errorMessage = null;
      _permissionError = null;
      _isPermanentlyDenied = false;
    });

    try {
      // Request camera permission
      final cameraStatus = await _permissionManager.requestCameraPermission();
      
      // Request location permission
      final locationStatus = await _permissionManager.requestLocationPermission();

      // Check if permissions are granted
      if (cameraStatus == PermissionStatus.granted &&
          locationStatus == PermissionStatus.granted) {
        setState(() {
          _hasPermissions = true;
        });
        await _initializeCamera();
      } else {
        // Handle permission denial
        _handlePermissionDenial(cameraStatus, locationStatus);
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to initialize: ${e.toString()}';
        _isInitializing = false;
      });
    }
  }

  /// Handle permission denial scenarios
  void _handlePermissionDenial(
    PermissionStatus cameraStatus,
    PermissionStatus locationStatus,
  ) {
    final deniedPermissions = <String>[];
    bool isPermanent = false;

    if (cameraStatus != PermissionStatus.granted) {
      deniedPermissions.add('Camera');
      if (cameraStatus == PermissionStatus.permanentlyDenied) {
        isPermanent = true;
      }
    }

    if (locationStatus != PermissionStatus.granted) {
      deniedPermissions.add('Location');
      if (locationStatus == PermissionStatus.permanentlyDenied) {
        isPermanent = true;
      }
    }

    setState(() {
      _hasPermissions = false;
      _isPermanentlyDenied = isPermanent;
      _permissionError = isPermanent
          ? '${deniedPermissions.join(' and ')} access is required. Please grant permissions in settings.'
          : '${deniedPermissions.join(' and ')} access is required to capture photos with location information.';
      _isInitializing = false;
    });
  }

  /// Initialize camera module
  Future<void> _initializeCamera() async {
    try {
      await _cameraModule.initialize();
      setState(() {
        _isInitializing = false;
        _errorMessage = null;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Unable to access camera. Please ensure no other app is using the camera.';
        _isInitializing = false;
      });
    }
  }

  /// Capture photo with location embedding
  Future<void> _capturePhoto() async {
    if (_isCapturing) return;

    setState(() {
      _isCapturing = true;
      _errorMessage = null;
      _locationStatus = 'Acquiring GPS...';
    });

    try {
      // Get current location
      LocationData locationData;
      try {
        locationData = await _locationService.getCurrentLocation();
        setState(() {
          _locationStatus = 'GPS acquired. Looking up address...';
        });
      } on LocationServiceDisabledException {
        // Location services are disabled
        setState(() {
          _isCapturing = false;
          _locationStatus = '';
        });
        
        if (mounted) {
          await ErrorDialog.showLocationServicesDisabled(
            context,
            onOpenSettings: () async {
              await _permissionManager.openAppSettings();
            },
            onCancel: () {
              // Proceed without location
              _capturePhotoWithoutLocation();
            },
          );
        }
        return;
      } on TimeoutException {
        // GPS timeout
        setState(() {
          _isCapturing = false;
          _locationStatus = '';
        });
        
        if (mounted) {
          await ErrorDialog.showLocationTimeout(
            context,
            onRetry: _capturePhoto,
            onProceedWithoutLocation: () {
              _capturePhotoWithoutLocation();
            },
          );
        }
        return;
      } catch (e) {
        // Other location errors - proceed without location
        setState(() {
          _locationStatus = 'Location unavailable';
        });
        locationData = LocationData(
          latitude: 0.0,
          longitude: 0.0,
          accuracy: 0.0,
          timestamp: DateTime.now(),
          address: null,
        );
      }

      // Capture photo
      final photoBytes = await _cameraModule.capturePhoto();

      setState(() {
        _locationStatus = 'Processing image...';
      });

      // Embed location on photo
      final embeddedPhotoBytes = await _imageProcessor.embedLocationOnPhoto(
        photoBytes: photoBytes,
        locationData: locationData,
      );

      // Create result
      final result = PhotoCaptureResult(
        photoBytes: embeddedPhotoBytes,
        locationData: locationData,
      );

      // Navigate to preview screen
      if (mounted) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PreviewScreen(result: result),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to capture photo: ${e.toString()}';
      });
      
      if (mounted) {
        await ErrorDialog.showCaptureError(
          context,
          onRetry: _capturePhoto,
        );
      }
    } finally {
      setState(() {
        _isCapturing = false;
        _locationStatus = '';
      });
    }
  }

  /// Capture photo without location (fallback)
  Future<void> _capturePhotoWithoutLocation() async {
    setState(() {
      _isCapturing = true;
      _locationStatus = 'Capturing without location...';
    });

    try {
      // Create fallback location data
      final locationData = LocationData(
        latitude: 0.0,
        longitude: 0.0,
        accuracy: 0.0,
        timestamp: DateTime.now(),
        address: null,
      );

      // Capture photo
      final photoBytes = await _cameraModule.capturePhoto();

      setState(() {
        _locationStatus = 'Processing image...';
      });

      // Embed location on photo
      final embeddedPhotoBytes = await _imageProcessor.embedLocationOnPhoto(
        photoBytes: photoBytes,
        locationData: locationData,
      );

      // Create result
      final result = PhotoCaptureResult(
        photoBytes: embeddedPhotoBytes,
        locationData: locationData,
      );

      // Navigate to preview screen
      if (mounted) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PreviewScreen(result: result),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to capture photo: ${e.toString()}';
      });
      
      if (mounted) {
        await ErrorDialog.showCaptureError(
          context,
          onRetry: _capturePhotoWithoutLocation,
        );
      }
    } finally {
      setState(() {
        _isCapturing = false;
        _locationStatus = '';
      });
    }
  }

  /// Switch between front and rear cameras
  Future<void> _switchCamera() async {
    try {
      await _cameraModule.switchCamera();
      setState(() {
        _errorMessage = null;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Unable to switch camera.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GPS Photo Capture'),
        backgroundColor: Colors.black87,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    // Show loading indicator during initialization
    if (_isInitializing) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    // Show permission error
    if (!_hasPermissions) {
      return _buildPermissionError();
    }

    // Show camera error with retry
    if (_errorMessage != null && !_cameraModule.isInitialized) {
      return _buildCameraError();
    }

    // Show camera preview
    return _buildCameraPreview();
  }

  Widget _buildPermissionError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              size: 64,
              color: Colors.orange,
            ),
            const SizedBox(height: 24),
            Text(
              _permissionError ?? 'Permissions required',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),
            if (_isPermanentlyDenied)
              ElevatedButton.icon(
                onPressed: () async {
                  await _permissionManager.openAppSettings();
                },
                icon: const Icon(Icons.settings),
                label: const Text('Open Settings'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              )
            else
              ElevatedButton.icon(
                onPressed: _initializeScreen,
                icon: const Icon(Icons.refresh),
                label: const Text('Grant Permissions'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 24),
            Text(
              _errorMessage ?? 'Camera error',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _initializeCamera,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraPreview() {
    final controller = _cameraModule.controller;
    
    if (controller == null || !controller.value.isInitialized) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return Stack(
      children: [
        // Camera preview
        SizedBox.expand(
          child: CameraPreview(controller),
        ),

        // Offline indicator
        if (_isOffline)
          Positioned(
            top: 16,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.cloud_off,
                      size: 16,
                      color: Colors.white,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Offline - using GPS coordinates only',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

        // Error message overlay
        if (_errorMessage != null && _cameraModule.isInitialized)
          Positioned(
            top: _isOffline ? 56 : 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              color: Colors.red.withValues(alpha: 0.9),
              child: Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
            ),
          ),

        // Location status overlay
        if (_locationStatus.isNotEmpty)
          Positioned(
            top: _isOffline ? 56 : 16,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        _locationStatus,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

        // Camera controls
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.8),
                  Colors.transparent,
                ],
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Camera switch button
                if (_cameraModule.hasMultipleCameras)
                  IconButton(
                    onPressed: _isCapturing ? null : _switchCamera,
                    icon: const Icon(Icons.flip_camera_ios),
                    iconSize: 32,
                    color: Colors.white,
                  )
                else
                  const SizedBox(width: 48),

                // Capture button
                GestureDetector(
                  onTap: _isCapturing ? null : _capturePhoto,
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white,
                        width: 4,
                      ),
                      color: _isCapturing
                          ? Colors.grey
                          : Colors.white.withValues(alpha: 0.3),
                    ),
                    child: _isCapturing
                        ? const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : null,
                  ),
                ),

                // Spacer for symmetry
                const SizedBox(width: 48),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
