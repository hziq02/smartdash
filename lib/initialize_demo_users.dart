import 'package:firebase_database/firebase_database.dart';

class DemoUserInitializer {
  static final DatabaseReference _usersRef = FirebaseDatabase.instance
      .ref()
      .child('users');

  static Future<void> initializeDemoUsers() async {
    try {
      // Check if users already exist
      final snapshot = await _usersRef.get();
      if (snapshot.exists) {
        print('Users already exist in Firebase. Skipping initialization.');
        return;
      }

      // Create demo users
      final demoUsers = [
        {
          'email': 'demo@smartdash.com',
          'name': 'Admin User',
          'role': 'admin',
          'createdAt': DateTime.now().toIso8601String(),
        },
        {
          'email': 'john.doe@smartdash.com',
          'name': 'John Doe',
          'role': 'user',
          'createdAt': DateTime.now().toIso8601String(),
        },
        {
          'email': 'jane.smith@smartdash.com',
          'name': 'Jane Smith',
          'role': 'user',
          'createdAt': DateTime.now().toIso8601String(),
        },
        {
          'email': 'mike.wilson@smartdash.com',
          'name': 'Mike Wilson',
          'role': 'user',
          'createdAt': DateTime.now().toIso8601String(),
        },
      ];

      // Add users to Firebase
      for (final user in demoUsers) {
        final newUserRef = _usersRef.push();
        await newUserRef.set(user);
        print('Added user: ${user['name']} (${user['email']})');
      }

      print('Demo users initialized successfully!');
    } catch (e) {
      print('Error initializing demo users: $e');
    }
  }

  static Future<void> clearAllUsers() async {
    try {
      await _usersRef.remove();
      print('All users cleared from Firebase.');
    } catch (e) {
      print('Error clearing users: $e');
    }
  }
}
