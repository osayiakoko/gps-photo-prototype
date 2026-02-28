/// Model class representing location information for GPS photo capture.
///
/// Contains GPS coordinates, accuracy, timestamp, and optional address.
/// Provides formatted output methods for display and image overlay.
class LocationData {
  /// Latitude in degrees (-90 to 90)
  final double latitude;

  /// Longitude in degrees (-180 to 180)
  final double longitude;

  /// Accuracy of the location in meters
  final double accuracy;

  /// Timestamp when the location was captured
  final DateTime timestamp;

  /// Human-readable address (null if geocoding failed or unavailable)
  final String? address;

  LocationData({
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.timestamp,
    this.address,
  });

  /// Format coordinates for display with 6 decimal places
  String get formattedCoordinates =>
      '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}';

  /// Format timestamp as "YYYY-MM-DD HH:MM:SS"
  String get formattedTimestamp =>
      '${timestamp.year}-${timestamp.month.toString().padLeft(2, '0')}-${timestamp.day.toString().padLeft(2, '0')} '
      '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}:${timestamp.second.toString().padLeft(2, '0')}';

  /// Get display text for image overlay
  ///
  /// Returns a multi-line string containing:
  /// - Formatted timestamp
  /// - Formatted coordinates
  /// - Address (or "Address unavailable" if null)
  String getOverlayText() {
    final buffer = StringBuffer();
    buffer.writeln(formattedTimestamp);
    buffer.writeln(formattedCoordinates);
    if (address != null) {
      buffer.writeln(address);
    } else {
      buffer.writeln('Address unavailable');
    }
    return buffer.toString().trim();
  }
}
