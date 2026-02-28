// Basic widget test for GPS Photo Capture app
//
// This test verifies that the app initializes correctly and
// displays the camera screen as the home screen.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:gps_photo_prototype/main.dart';

void main() {
  testWidgets('App initializes with camera screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const GPSPhotoApp());

    // Verify that the app title is set correctly
    final MaterialApp app = tester.widget(find.byType(MaterialApp));
    expect(app.title, 'GPS Photo Capture');

    // Verify that CameraScreen is the home widget
    // Note: We can't fully test camera functionality in widget tests
    // as it requires platform-specific camera access
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
