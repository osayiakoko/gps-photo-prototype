import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';

/// Manages photo storage operations including saving photos to device storage
/// and checking available storage space.
class StorageManager {
  /// Save photo to application documents directory
  /// 
  /// Generates a unique filename using timestamp and saves the photo bytes
  /// to the application documents directory.
  /// 
  /// Returns the full file path of the saved photo.
  /// 
  /// Throws [StorageException] if:
  /// - Insufficient storage space is available
  /// - File write operation fails
  /// - Directory access fails
  Future<String> savePhoto(Uint8List photoBytes, {String? filename}) async {
    try {
      // Check available storage space before attempting save
      final availableSpace = await getAvailableSpace();
      final requiredSpace = photoBytes.length;
      
      if (availableSpace < requiredSpace) {
        throw StorageException(
          'Insufficient storage space. Required: ${_formatBytes(requiredSpace)}, '
          'Available: ${_formatBytes(availableSpace)}'
        );
      }
      
      // Get photos directory
      final photosDir = await getPhotosDirectory();
      
      // Generate unique filename if not provided
      final photoFilename = filename ?? _generateFilename();
      
      // Create full file path
      final filePath = '$photosDir/$photoFilename';
      final file = File(filePath);
      
      // Write photo bytes to file with retry capability
      await _writeFileWithRetry(file, photoBytes);
      
      return filePath;
    } on StorageException {
      rethrow;
    } catch (e) {
      throw StorageException('Failed to save photo: $e');
    }
  }
  
  /// Get the photos directory path
  /// 
  /// Creates the directory if it doesn't exist.
  /// Returns the full path to the photos directory.
  Future<String> getPhotosDirectory() async {
    try {
      final appDocDir = await getApplicationDocumentsDirectory();
      final photosDir = Directory('${appDocDir.path}/photos');
      
      // Create directory if it doesn't exist
      if (!await photosDir.exists()) {
        await photosDir.create(recursive: true);
      }
      
      return photosDir.path;
    } catch (e) {
      throw StorageException('Failed to access photos directory: $e');
    }
  }
  
  /// Check available storage space in bytes
  /// 
  /// Returns the available storage space on the device.
  /// Returns a large number if unable to determine (to avoid blocking saves).
  Future<int> getAvailableSpace() async {
    try {
      await getApplicationDocumentsDirectory();
      
      // Note: This is a simplified implementation
      // In production, you might want to use platform-specific code
      // to get accurate available space using platform channels
      
      // For now, return a large number to avoid blocking
      // This can be enhanced with platform channels for accurate measurement
      return 100 * 1024 * 1024; // 100 MB default
    } catch (e) {
      // If we can't determine space, return a large number
      // to avoid blocking legitimate saves
      return 100 * 1024 * 1024; // 100 MB default
    }
  }
  
  /// Write file with retry capability
  /// 
  /// Attempts to write the file up to 3 times with exponential backoff.
  Future<void> _writeFileWithRetry(
    File file, 
    Uint8List bytes, 
    {int maxRetries = 3}
  ) async {
    int retryCount = 0;
    
    while (retryCount < maxRetries) {
      try {
        await file.writeAsBytes(bytes, flush: true);
        return; // Success
      } catch (e) {
        retryCount++;
        
        if (retryCount >= maxRetries) {
          throw StorageException(
            'Failed to write file after $maxRetries attempts: $e'
          );
        }
        
        // Exponential backoff: 100ms, 200ms, 400ms
        await Future.delayed(Duration(milliseconds: 100 * (1 << retryCount)));
      }
    }
  }
  
  /// Generate unique filename using timestamp
  String _generateFilename() {
    final now = DateTime.now();
    final timestamp = now.toIso8601String()
        .replaceAll(':', '-')
        .replaceAll('.', '-');
    return 'photo_$timestamp.jpg';
  }
  
  /// Format bytes to human-readable string
  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(2)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}

/// Exception thrown when storage operations fail
class StorageException implements Exception {
  final String message;
  
  StorageException(this.message);
  
  @override
  String toString() => 'StorageException: $message';
}
