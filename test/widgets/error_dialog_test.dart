import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gps_photo_prototype/widgets/error_dialog.dart';

void main() {
  group('ErrorDialog Widget Tests', () {
    testWidgets('displays error dialog with title and message', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => const ErrorDialog(
                      title: 'Test Error',
                      message: 'This is a test error message',
                      errorType: ErrorType.general,
                    ),
                  );
                },
                child: const Text('Show Dialog'),
              ),
            ),
          ),
        ),
      );

      // Tap button to show dialog
      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      // Verify dialog is displayed
      expect(find.text('Test Error'), findsOneWidget);
      expect(find.text('This is a test error message'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });

    testWidgets('displays retry button when onRetry is provided', (tester) async {
      bool retryPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => ErrorDialog(
                      title: 'Test Error',
                      message: 'Test message',
                      errorType: ErrorType.camera,
                      onRetry: () {
                        retryPressed = true;
                      },
                    ),
                  );
                },
                child: const Text('Show Dialog'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      // Verify retry button exists
      expect(find.text('Retry'), findsOneWidget);

      // Tap retry button
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      // Verify callback was called
      expect(retryPressed, true);
    });

    testWidgets('displays open settings button when onOpenSettings is provided', (tester) async {
      bool settingsPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => ErrorDialog(
                      title: 'Permission Error',
                      message: 'Permission required',
                      errorType: ErrorType.permission,
                      onOpenSettings: () {
                        settingsPressed = true;
                      },
                    ),
                  );
                },
                child: const Text('Show Dialog'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      // Verify open settings button exists
      expect(find.text('Open Settings'), findsOneWidget);

      // Tap open settings button
      await tester.tap(find.text('Open Settings'));
      await tester.pumpAndSettle();

      // Verify callback was called
      expect(settingsPressed, true);
    });

    testWidgets('shows camera permission error dialog', (tester) async {
      // ignore: unused_local_variable
      bool settingsPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  ErrorDialog.showCameraPermissionError(
                    context,
                    onOpenSettings: () {
                      settingsPressed = true;
                    },
                  );
                },
                child: const Text('Show Dialog'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      // Verify dialog content
      expect(find.text('Camera Permission Required'), findsOneWidget);
      expect(
        find.text(
          'Camera access is required to capture photos. Please grant camera permission in settings.',
        ),
        findsOneWidget,
      );
      expect(find.text('Open Settings'), findsOneWidget);
    });

    testWidgets('shows location timeout dialog with retry and cancel', (tester) async {
      bool retryPressed = false;
      // ignore: unused_local_variable
      bool cancelPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  ErrorDialog.showLocationTimeout(
                    context,
                    onRetry: () {
                      retryPressed = true;
                    },
                    onProceedWithoutLocation: () {
                      cancelPressed = true;
                    },
                  );
                },
                child: const Text('Show Dialog'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      // Verify dialog content
      expect(find.text('Location Timeout'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);

      // Test retry button
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(retryPressed, true);
    });

    testWidgets('shows storage error dialog', (tester) async {
      // ignore: unused_local_variable
      bool retryPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  ErrorDialog.showStorageError(
                    context,
                    message: 'Failed to write file',
                    onRetry: () {
                      retryPressed = true;
                    },
                  );
                },
                child: const Text('Show Dialog'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      // Verify dialog content
      expect(find.text('Storage Error'), findsOneWidget);
      expect(find.text('Failed to write file'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('shows correct icon for each error type', (tester) async {
      final errorTypes = [
        (ErrorType.permission, Icons.lock_outline),
        (ErrorType.locationTimeout, Icons.location_off),
        (ErrorType.locationDisabled, Icons.location_disabled),
        (ErrorType.camera, Icons.camera_alt_outlined),
        (ErrorType.storage, Icons.storage),
        (ErrorType.network, Icons.wifi_off),
        (ErrorType.general, Icons.error_outline),
      ];

      for (final (errorType, expectedIcon) in errorTypes) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => ErrorDialog(
                        title: 'Test',
                        message: 'Test',
                        errorType: errorType,
                      ),
                    );
                  },
                  child: const Text('Show Dialog'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Show Dialog'));
        await tester.pumpAndSettle();

        // Verify correct icon is displayed
        expect(find.byIcon(expectedIcon), findsOneWidget);

        // Close dialog
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
      }
    });
  });
}
