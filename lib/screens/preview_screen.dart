import 'package:flutter/material.dart';
import '../models/photo_capture_result.dart';
import '../services/storage_manager.dart';
import '../widgets/error_dialog.dart';

/// Preview screen for displaying captured photo with embedded location.
///
/// Allows users to review the photo with embedded location information
/// and choose to save or retake the photo.
class PreviewScreen extends StatefulWidget {
  final PhotoCaptureResult result;

  const PreviewScreen({
    super.key,
    required this.result,
  });

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  final StorageManager _storageManager = StorageManager();
  bool _isSaving = false;
  String? _savedPath;
  String? _errorMessage;

  @override
  void dispose() {
    // Dispose photo data when leaving the screen
    super.dispose();
  }

  /// Save the embedded photo to device storage
  Future<void> _savePhoto() async {
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final path = await _storageManager.savePhoto(widget.result.photoBytes);
      
      setState(() {
        _savedPath = path;
        _isSaving = false;
      });

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Photo saved successfully!\n$path'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } on StorageException catch (e) {
      setState(() {
        _errorMessage = e.message;
        _isSaving = false;
      });

      // Show specific error dialog based on error type
      if (mounted) {
        if (e.message.contains('Insufficient storage')) {
          await ErrorDialog.showInsufficientStorage(
            context,
            onRetry: _savePhoto,
          );
        } else {
          await ErrorDialog.showStorageError(
            context,
            message: e.message,
            onRetry: _savePhoto,
          );
        }
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isSaving = false;
      });

      // Show generic storage error
      if (mounted) {
        await ErrorDialog.showStorageError(
          context,
          message: 'Failed to save photo: $e',
          onRetry: _savePhoto,
        );
      }
    }
  }

  /// Navigate back to camera screen (retake)
  void _retakePhoto() {
    // Dispose photo data and navigate back
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Preview'),
        backgroundColor: Colors.black87,
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          // Photo preview
          Expanded(
            child: Center(
              child: InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: Image.memory(
                  widget.result.photoBytes,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),

          // Action buttons
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.black87,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Success message display
                if (_savedPath != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle, color: Colors.green),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Photo saved successfully!',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _savedPath!,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                // Error message display with retry button
                if (_errorMessage != null && _savedPath == null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error, color: Colors.red),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Buttons row
                Row(
                  children: [
                    // Retake button
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _isSaving ? null : _retakePhoto,
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('Retake'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),

                    const SizedBox(width: 16),

                    // Save or Retry button
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isSaving || _savedPath != null
                            ? null
                            : _savePhoto,
                        icon: _isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : Icon(
                                _errorMessage != null
                                    ? Icons.refresh
                                    : Icons.save,
                              ),
                        label: Text(
                          _isSaving
                              ? 'Saving...'
                              : _errorMessage != null
                                  ? 'Retry'
                                  : _savedPath != null
                                      ? 'Saved'
                                      : 'Save',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _savedPath != null
                              ? Colors.green
                              : Colors.blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
