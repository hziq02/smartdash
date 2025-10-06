import 'package:shared_preferences/shared_preferences.dart';

class EmailService {
  static const String _adminEmailKey = 'admin_email';

  // Get admin email from settings
  static Future<String> getAdminEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_adminEmailKey) ?? 'admin@smartdash.com';
  }

  // Set admin email in settings
  static Future<void> setAdminEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_adminEmailKey, email);
  }

  // Get password reset email content for manual sending
  static Future<String> getPasswordResetEmailContent({
    required String userEmail,
    required String userName,
  }) async {
    final adminEmail = await getAdminEmail();

    return '''
To: $adminEmail
Subject: Password Reset Request - SMARTDash

Dear Admin,

A password reset has been requested for the SMARTDash application.

User Details:
- Email: $userEmail
- Name: $userName
- Request Time: ${DateTime.now().toString()}

Please reset the password for this user and provide them with the new credentials.

Best regards,
SMARTDash System
    '''.trim();
  }

  // Get admin email for display
  static Future<String> getAdminEmailForDisplay() async {
    return await getAdminEmail();
  }
}
