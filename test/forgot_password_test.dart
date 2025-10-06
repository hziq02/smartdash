import 'package:flutter_test/flutter_test.dart';
import 'package:smartdash/services/email_service.dart';

void main() {
  group('EmailService Tests', () {
    test('should get default admin email when none is set', () async {
      // Clear any existing admin email
      await EmailService.setAdminEmail('');

      final adminEmail = await EmailService.getAdminEmail();
      expect(adminEmail, equals('admin@smartdash.com'));
    });

    test('should set and get admin email', () async {
      const testEmail = 'test@example.com';

      await EmailService.setAdminEmail(testEmail);
      final adminEmail = await EmailService.getAdminEmail();

      expect(adminEmail, equals(testEmail));
    });

    test('should generate password reset email content', () async {
      const userEmail = 'user@example.com';
      const userName = 'John Doe';
      const adminEmail = 'admin@smartdash.com';

      // Set admin email
      await EmailService.setAdminEmail(adminEmail);

      final content = await EmailService.getPasswordResetEmailContent(
        userEmail: userEmail,
        userName: userName,
      );

      expect(content, contains('To: $adminEmail'));
      expect(content, contains('Subject: Password Reset Request - SMARTDash'));
      expect(content, contains('Email: $userEmail'));
      expect(content, contains('Name: $userName'));
      expect(content, contains('Dear Admin'));
      expect(content, contains('SMARTDash System'));
    });

    test('should get admin email for display', () async {
      const testEmail = 'display@example.com';

      await EmailService.setAdminEmail(testEmail);
      final displayEmail = await EmailService.getAdminEmailForDisplay();

      expect(displayEmail, equals(testEmail));
    });
  });
}
