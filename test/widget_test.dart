// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';

import 'package:smartdash/main.dart';
import 'package:smartdash/user_service.dart';
import 'package:smartdash/theme_provider.dart';

void main() {
  group('SMARTDash App Tests', () {
    setUpAll(() async {
      // Initialize SharedPreferences for testing
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets('App should show login page when no user is logged in', (
      WidgetTester tester,
    ) async {
      // Clear any existing user data
      await UserService.clearCurrentUser();
      await UserService.clearSavedCredentials();

      // Build our app and trigger a frame.
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(),
          child: const MyApp(),
        ),
      );

      // Wait for the FutureBuilder to complete
      await tester.pumpAndSettle();

      // Verify that login page is shown
      expect(find.text('SMARTDash'), findsOneWidget);
      expect(find.text('Environment Monitoring System'), findsOneWidget);
      expect(find.text('Login'), findsOneWidget);
      expect(find.text('Remember me'), findsOneWidget);
    });

    testWidgets('Remember Me checkbox should work correctly', (
      WidgetTester tester,
    ) async {
      // Clear any existing user data
      await UserService.clearCurrentUser();
      await UserService.clearSavedCredentials();

      // Build our app and trigger a frame.
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(),
          child: const MyApp(),
        ),
      );

      // Wait for the FutureBuilder to complete
      await tester.pumpAndSettle();

      // Find the Remember Me checkbox
      final checkbox = find.byType(Checkbox);
      expect(checkbox, findsOneWidget);

      // Initially, checkbox should be unchecked
      expect(tester.widget<Checkbox>(checkbox).value, false);

      // Tap the checkbox to check it
      await tester.tap(checkbox);
      await tester.pump();

      // Now checkbox should be checked
      expect(tester.widget<Checkbox>(checkbox).value, true);

      // Tap again to uncheck
      await tester.tap(checkbox);
      await tester.pump();

      // Now checkbox should be unchecked again
      expect(tester.widget<Checkbox>(checkbox).value, false);
    });

    test(
      'UserService should handle Remember Me functionality correctly',
      () async {
        // Test setting and getting Remember Me preference
        await UserService.setRememberMe(true);
        expect(await UserService.getRememberMe(), true);

        await UserService.setRememberMe(false);
        expect(await UserService.getRememberMe(), false);

        // Test saving and getting credentials
        await UserService.saveCredentials(
          email: 'test@example.com',
          password: 'password123',
        );

        final credentials = await UserService.getSavedCredentials();
        expect(credentials['email'], 'test@example.com');
        expect(credentials['password'], 'password123');

        // Test hasValidSavedCredentials
        await UserService.setRememberMe(true);
        expect(await UserService.hasValidSavedCredentials(), true);

        await UserService.setRememberMe(false);
        expect(await UserService.hasValidSavedCredentials(), false);

        // Test clearing credentials
        await UserService.clearSavedCredentials();
        final clearedCredentials = await UserService.getSavedCredentials();
        expect(clearedCredentials['email'], null);
        expect(clearedCredentials['password'], null);
        expect(await UserService.getRememberMe(), false);
      },
    );

    test('UserService should handle user login state correctly', () async {
      // Test setting and getting current user
      await UserService.setCurrentUser(
        email: 'user@example.com',
        name: 'Test User',
        role: 'user',
      );

      expect(await UserService.getCurrentUserEmail(), 'user@example.com');
      expect(await UserService.getCurrentUserName(), 'Test User');
      expect(await UserService.getCurrentUserRole(), 'user');
      expect(await UserService.isUserLoggedIn(), true);

      // Test admin role
      await UserService.setCurrentUser(
        email: 'admin@example.com',
        name: 'Admin User',
        role: 'admin',
      );

      expect(await UserService.isAdmin(), true);

      // Test clearing user
      await UserService.clearCurrentUser();
      expect(await UserService.isUserLoggedIn(), false);
      expect(await UserService.getCurrentUserEmail(), null);
    });

    test(
      'SensorDataRepository should handle basic functionality correctly',
      () async {
        final repo = SensorDataRepository();

        // Test initial state
        expect(repo.isStreaming, false);
        expect(repo.lastUpdateTime, null);
        expect(repo.getReadings(SensorType.co2), isEmpty);
        expect(repo.getReadings(SensorType.temperature), isEmpty);
        expect(repo.getReadings(SensorType.humidity), isEmpty);

        // Test disposal (should not throw)
        repo.dispose();
        expect(repo.isStreaming, false);
      },
    );
  });
}
