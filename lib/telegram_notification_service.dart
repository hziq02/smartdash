import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'dart:convert';

class TelegramNotificationService {
  // Your bot token (keep this secret in production)
  static const String _botToken =
      '8048991272:AAFN2Ls3INTMl276vvEiDZjLVnEW4lQwgjc';
  // Set your chat ID here (see instructions below)
  static const String _chatId = '443392125'; // <-- Updated with your chat ID

  // Configuration
  static const Duration _timeout = Duration(seconds: 10);
  static const int _maxRetries = 3;

  /// Sends a notification message to the configured Telegram chat.
  /// Returns true if successful, false otherwise.
  static Future<bool> sendNotification(String message) async {
    debugPrint('📱 Telegram: Attempting to send notification...');
    debugPrint('📱 Telegram: Message length: ${message.length} characters');

    // Validate configuration
    if (!_isConfigurationValid()) {
      debugPrint(
        '❌ Telegram: Invalid configuration - bot token or chat ID missing',
      );
      return false;
    }

    // Validate message
    if (message.isEmpty) {
      debugPrint('❌ Telegram: Empty message provided');
      return false;
    }

    // Truncate message if too long (Telegram limit is 4096 characters)
    final truncatedMessage =
        message.length > 4000
            ? '${message.substring(0, 4000)}...\n[Message truncated]'
            : message;

    for (int attempt = 1; attempt <= _maxRetries; attempt++) {
      try {
        debugPrint('📱 Telegram: Attempt $attempt/$_maxRetries');

        final url = Uri.parse(
          'https://api.telegram.org/bot$_botToken/sendMessage',
        );

        final response = await http
            .post(
              url,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'chat_id': _chatId,
                'text': truncatedMessage,
                'parse_mode': 'HTML', // Enable HTML formatting
                'disable_web_page_preview': true,
              }),
            )
            .timeout(_timeout);

        debugPrint('📱 Telegram: Response status: ${response.statusCode}');
        debugPrint('📱 Telegram: Response body: ${response.body}');

        if (response.statusCode == 200) {
          final responseData = response.body;
          if (responseData.contains('"ok":true')) {
            debugPrint('✅ Telegram: Notification sent successfully');
            return true;
          } else {
            debugPrint('❌ Telegram: API returned error: $responseData');
          }
        } else {
          debugPrint(
            '❌ Telegram: HTTP error ${response.statusCode}: ${response.body}',
          );
        }

        // If this wasn't the last attempt, wait before retrying
        if (attempt < _maxRetries) {
          final waitTime = Duration(
            seconds: attempt * 2,
          ); // Exponential backoff
          debugPrint(
            '📱 Telegram: Waiting ${waitTime.inSeconds}s before retry...',
          );
          await Future.delayed(waitTime);
        }
      } catch (e) {
        debugPrint('❌ Telegram: Exception on attempt $attempt: $e');

        // If this wasn't the last attempt, wait before retrying
        if (attempt < _maxRetries) {
          final waitTime = Duration(seconds: attempt * 2);
          debugPrint(
            '📱 Telegram: Waiting ${waitTime.inSeconds}s before retry...',
          );
          await Future.delayed(waitTime);
        }
      }
    }

    debugPrint('❌ Telegram: All attempts failed');
    return false;
  }

  /// Test the Telegram configuration by sending a test message
  static Future<bool> testConnection() async {
    debugPrint('🧪 Telegram: Testing connection...');

    final testMessage = '''
🧪 SMARTDash Telegram Test

This is a test message to verify Telegram integration.

✅ If you receive this, Telegram notifications are working!
⏰ Test time: ${DateTime.now().toString()}

Bot Token: ${_botToken.substring(0, 10)}...
Chat ID: $_chatId
''';

    return await sendNotification(testMessage);
  }

  /// Validate the Telegram configuration
  static bool _isConfigurationValid() {
    if (_botToken.isEmpty || _botToken == 'YOUR_BOT_TOKEN') {
      debugPrint('❌ Telegram: Bot token not configured');
      return false;
    }

    if (_chatId.isEmpty || _chatId == 'YOUR_CHAT_ID') {
      debugPrint('❌ Telegram: Chat ID not configured');
      return false;
    }

    // Validate bot token format (should be like: 123456789:ABCdefGHIjklMNOpqrsTUVwxyz)
    if (!_botToken.contains(':')) {
      debugPrint('❌ Telegram: Invalid bot token format');
      return false;
    }

    // Validate chat ID format (should be numeric)
    if (!RegExp(r'^-?\d+$').hasMatch(_chatId)) {
      debugPrint('❌ Telegram: Invalid chat ID format');
      return false;
    }

    debugPrint('✅ Telegram: Configuration appears valid');
    return true;
  }

  /// Get the current configuration status
  static Map<String, dynamic> getConfigurationStatus() {
    return {
      'botTokenConfigured':
          _botToken.isNotEmpty && _botToken != 'YOUR_BOT_TOKEN',
      'chatIdConfigured': _chatId.isNotEmpty && _chatId != 'YOUR_CHAT_ID',
      'botTokenFormat': _botToken.contains(':'),
      'chatIdFormat': RegExp(r'^-?\d+$').hasMatch(_chatId),
      'botToken':
          _botToken.substring(
            0,
            _botToken.length > 10 ? 10 : _botToken.length,
          ) +
          '...',
      'chatId': _chatId,
    };
  }
}

/// How to get your chat ID:
/// 1. Start a chat with your bot (@SmartDashPartnerBot) on Telegram.
/// 2. Send any message to the bot.
/// 3. Visit: https://api.telegram.org/bot8048991272:AAFN2Ls3INTMl276vvEiDZjLVnEW4lQwgjc/getUpdates
/// 4. Look for "chat":{"id":...} in the JSON response. That number is your chat ID.
/// 5. Replace <YOUR_CHAT_ID> above with that number (e.g., '123456789').
///
/// Troubleshooting:
/// - Make sure you've started a conversation with the bot
/// - Check that the bot token is correct
/// - Verify the chat ID is numeric and correct
/// - Ensure you have internet connectivity
/// - Check the debug logs for detailed error messages
