import 'package:flutter/material.dart';

/// Reusable error dialog widget for displaying various error types
/// with appropriate actions (retry, open settings, cancel).
class ErrorDialog extends StatelessWidget {
  final String title;
  final String message;
  final ErrorType errorType;
  final VoidCallback? onRetry;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onCancel;

  const ErrorDialog({
    super.key,
    required this.title,
    required this.message,
    required this.errorType,
    this.onRetry,
    this.onOpenSettings,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(
            _getIconForErrorType(),
            color: _getColorForErrorType(),
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 18),
            ),
          ),
        ],
      ),
      content: Text(message),
      actions: _buildActions(context),
    );
  }

  IconData _getIconForErrorType() {
    switch (errorType) {
      case ErrorType.permission:
        return Icons.lock_outline;
      case ErrorType.locationTimeout:
        return Icons.location_off;
      case ErrorType.locationDisabled:
        return Icons.location_disabled;
      case ErrorType.camera:
        return Icons.camera_alt_outlined;
      case ErrorType.storage:
        return Icons.storage;
      case ErrorType.network:
        return Icons.wifi_off;
      case ErrorType.general:
        return Icons.error_outline;
    }
  }

  Color _getColorForErrorType() {
    switch (errorType) {
      case ErrorType.permission:
        return Colors.orange;
      case ErrorType.locationTimeout:
      case ErrorType.locationDisabled:
        return Colors.amber;
      case ErrorType.camera:
      case ErrorType.storage:
      case ErrorType.network:
      case ErrorType.general:
        return Colors.red;
    }
  }

  List<Widget> _buildActions(BuildContext context) {
    final actions = <Widget>[];

    // Cancel button (always available)
    if (onCancel != null) {
      actions.add(
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            onCancel?.call();
          },
          child: const Text('Cancel'),
        ),
      );
    }

    // Open Settings button (for permission errors)
    if (onOpenSettings != null) {
      actions.add(
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            onOpenSettings?.call();
          },
          style: TextButton.styleFrom(
            foregroundColor: Colors.blue,
          ),
          child: const Text('Open Settings'),
        ),
      );
    }

    // Retry button (for recoverable errors)
    if (onRetry != null) {
      actions.add(
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop();
            onRetry?.call();
          },
          child: const Text('Retry'),
        ),
      );
    }

    // If no actions provided, add a simple OK button
    if (actions.isEmpty) {
      actions.add(
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('OK'),
        ),
      );
    }

    return actions;
  }

  /// Show camera permission denied error
  static Future<void> showCameraPermissionError(
    BuildContext context, {
    required VoidCallback onOpenSettings,
  }) {
    return showDialog(
      context: context,
      builder: (context) => ErrorDialog(
        title: 'Camera Permission Required',
        message:
            'Camera access is required to capture photos. Please grant camera permission in settings.',
        errorType: ErrorType.permission,
        onOpenSettings: onOpenSettings,
      ),
    );
  }

  /// Show location permission denied error
  static Future<void> showLocationPermissionError(
    BuildContext context, {
    required VoidCallback onOpenSettings,
  }) {
    return showDialog(
      context: context,
      builder: (context) => ErrorDialog(
        title: 'Location Permission Required',
        message:
            'Location access is required to embed GPS information on photos. Please grant location permission in settings.',
        errorType: ErrorType.permission,
        onOpenSettings: onOpenSettings,
      ),
    );
  }

  /// Show location services disabled error
  static Future<void> showLocationServicesDisabled(
    BuildContext context, {
    required VoidCallback onOpenSettings,
    VoidCallback? onCancel,
  }) {
    return showDialog(
      context: context,
      builder: (context) => ErrorDialog(
        title: 'Location Services Disabled',
        message:
            'Location services are disabled on your device. Please enable location services to continue.',
        errorType: ErrorType.locationDisabled,
        onOpenSettings: onOpenSettings,
        onCancel: onCancel,
      ),
    );
  }

  /// Show location timeout warning
  static Future<void> showLocationTimeout(
    BuildContext context, {
    required VoidCallback onRetry,
    VoidCallback? onProceedWithoutLocation,
  }) {
    return showDialog(
      context: context,
      builder: (context) => ErrorDialog(
        title: 'Location Timeout',
        message:
            'Unable to retrieve GPS location. Please ensure you are outdoors with clear sky view.',
        errorType: ErrorType.locationTimeout,
        onRetry: onRetry,
        onCancel: onProceedWithoutLocation,
      ),
    );
  }

  /// Show camera initialization error
  static Future<void> showCameraError(
    BuildContext context, {
    required VoidCallback onRetry,
  }) {
    return showDialog(
      context: context,
      builder: (context) => ErrorDialog(
        title: 'Camera Error',
        message:
            'Unable to access camera. Please ensure no other app is using the camera.',
        errorType: ErrorType.camera,
        onRetry: onRetry,
      ),
    );
  }

  /// Show camera capture error
  static Future<void> showCaptureError(
    BuildContext context, {
    required VoidCallback onRetry,
  }) {
    return showDialog(
      context: context,
      builder: (context) => ErrorDialog(
        title: 'Capture Failed',
        message: 'Failed to capture photo. Please try again.',
        errorType: ErrorType.camera,
        onRetry: onRetry,
      ),
    );
  }

  /// Show storage error
  static Future<void> showStorageError(
    BuildContext context, {
    required String message,
    required VoidCallback onRetry,
  }) {
    return showDialog(
      context: context,
      builder: (context) => ErrorDialog(
        title: 'Storage Error',
        message: message,
        errorType: ErrorType.storage,
        onRetry: onRetry,
      ),
    );
  }

  /// Show insufficient storage error
  static Future<void> showInsufficientStorage(
    BuildContext context, {
    required VoidCallback onRetry,
  }) {
    return showDialog(
      context: context,
      builder: (context) => ErrorDialog(
        title: 'Insufficient Storage',
        message:
            'Insufficient storage space available. Please free up space and try again.',
        errorType: ErrorType.storage,
        onRetry: onRetry,
      ),
    );
  }

  /// Show generic error with custom message
  static Future<void> showGenericError(
    BuildContext context, {
    required String title,
    required String message,
    VoidCallback? onRetry,
  }) {
    return showDialog(
      context: context,
      builder: (context) => ErrorDialog(
        title: title,
        message: message,
        errorType: ErrorType.general,
        onRetry: onRetry,
      ),
    );
  }
}

/// Types of errors that can be displayed
enum ErrorType {
  permission,
  locationTimeout,
  locationDisabled,
  camera,
  storage,
  network,
  general,
}
