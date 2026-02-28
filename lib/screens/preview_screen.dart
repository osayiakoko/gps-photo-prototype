import 'package:flutter/material.dart';
import '../models/photo_capture_result.dart';

/// Preview screen for displaying captured photo with embedded location.
///
/// This is a placeholder implementation. Full implementation will be done in task 11.
class PreviewScreen extends StatelessWidget {
  final PhotoCaptureResult result;

  const PreviewScreen({
    super.key,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Preview'),
        backgroundColor: Colors.black87,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Preview Screen',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'Full implementation coming in task 11',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Back to Camera'),
            ),
          ],
        ),
      ),
    );
  }
}
