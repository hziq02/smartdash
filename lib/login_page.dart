import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme_provider.dart';
import 'main.dart';
import 'user_service.dart';
import 'forgot_password_page.dart';
import 'package:firebase_database/firebase_database.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  bool _rememberMe = false;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );

    _animationController.forward();

    // Load saved credentials if "Remember Me" was enabled
    _loadSavedCredentials();
  }

  Future<void> _loadSavedCredentials() async {
    final rememberMe = await UserService.getRememberMe();
    if (rememberMe) {
      final credentials = await UserService.getSavedCredentials();
      setState(() {
        _rememberMe = true;
        _emailController.text = credentials['email'] ?? '';
        _passwordController.text = credentials['password'] ?? '';
      });

      // Show a subtle message that credentials were loaded
      if (mounted && credentials['email']?.isNotEmpty == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Credentials loaded from "Remember Me"'),
            duration: const Duration(seconds: 2),
            backgroundColor: Colors.green.withValues(alpha: 0.8),
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Simulate login process
    await Future.delayed(const Duration(seconds: 2));

    final input = _emailController.text.trim();
    String name = 'User';
    String role = 'user';
    String email = input;

    // Fetch user info from Firebase by email or username
    final usersRef = FirebaseDatabase.instance.ref().child('users');
    final snapshot = await usersRef.get();
    if (snapshot.exists) {
      final Map<dynamic, dynamic> data =
          snapshot.value as Map<dynamic, dynamic>;
      for (final entry in data.entries) {
        final userData = Map<String, dynamic>.from(entry.value);
        final userEmail = userData['email']?.toString().toLowerCase() ?? '';
        final userName = userData['name']?.toString().toLowerCase() ?? '';
        if (userEmail == input.toLowerCase() ||
            userName == input.toLowerCase()) {
          email = userData['email']?.toString() ?? email;
          role = userData['role']?.toString() ?? 'user';
          name = userData['name']?.toString() ?? name;
          break;
        }
      }
    }

    await UserService.setCurrentUser(email: email, name: name, role: role);

    // Handle "Remember Me" functionality
    await UserService.setRememberMe(_rememberMe);
    if (_rememberMe) {
      await UserService.saveCredentials(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
    } else {
      await UserService.clearSavedCredentials();
    }

    setState(() {
      _isLoading = false;
    });

    // Navigate to main app
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const MainScreen()),
      );
    }
  }

  Future<void> _handleSignUp() async {
    final result = await showDialog<_SignUpData>(
      context: context,
      builder: (context) => const _SignUpDialog(),
    );
    if (result != null) {
      final usersRef = FirebaseDatabase.instance.ref().child('users');
      // Check if email already exists
      final snapshot = await usersRef.get();
      bool exists = false;
      if (snapshot.exists) {
        final Map<dynamic, dynamic> data =
            snapshot.value as Map<dynamic, dynamic>;
        for (final entry in data.entries) {
          final userData = Map<String, dynamic>.from(entry.value);
          final userEmail = userData['email']?.toString().toLowerCase() ?? '';
          if (userEmail == result.email.toLowerCase()) {
            exists = true;
            break;
          }
        }
      }
      if (exists) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Email already registered.'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }
      // Add new user
      final newUserRef = usersRef.push();
      await newUserRef.set({
        'id': newUserRef.key!,
        'email': result.email,
        'name': result.name,
        'role': 'user',
        'createdAt': DateTime.now().toIso8601String(),
        'password': result.password,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registration successful! You can now log in.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.height < 700;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: themeProvider.getBackgroundGradient(),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isSmallScreen ? 20 : 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(height: isSmallScreen ? 40 : 80),

                    // Logo and Title Section
                    _buildLogoSection(themeProvider, isSmallScreen),

                    SizedBox(height: isSmallScreen ? 40 : 60),

                    // Login Form
                    _buildLoginForm(themeProvider, isSmallScreen),

                    SizedBox(height: isSmallScreen ? 30 : 40),

                    // Login Button
                    _buildLoginButton(themeProvider, isSmallScreen),

                    SizedBox(height: isSmallScreen ? 20 : 30),

                    // Forgot Password
                    _buildForgotPassword(themeProvider),

                    SizedBox(height: isSmallScreen ? 40 : 60),

                    _buildSignUpButton(themeProvider, isSmallScreen),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoSection(ThemeProvider themeProvider, bool isSmallScreen) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(isSmallScreen ? 20 : 24),
          decoration: BoxDecoration(
            gradient: themeProvider.getAppBarGradient(),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Image.asset(
            'assets/app_icon.png',
            width: isSmallScreen ? 48 : 56,
            height: isSmallScreen ? 48 : 56,
            fit: BoxFit.contain,
          ),
        ),
        SizedBox(height: isSmallScreen ? 16 : 24),
        Text(
          'SMARTDash',
          style: TextStyle(
            fontSize: isSmallScreen ? 28 : 32,
            fontWeight: FontWeight.bold,
            color:
                themeProvider.isDarkMode
                    ? Colors.white
                    : const Color(0xFF2D3748),
          ),
        ),
        SizedBox(height: isSmallScreen ? 8 : 12),
        Text(
          'Environment Monitoring System',
          style: TextStyle(
            fontSize: isSmallScreen ? 14 : 16,
            color:
                themeProvider.isDarkMode ? Colors.grey[300] : Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildLoginForm(ThemeProvider themeProvider, bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 20 : 24),
      decoration: BoxDecoration(
        color:
            themeProvider.isDarkMode ? const Color(0xFF2D2D2D) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            // Email or Name Field
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.text,
              style: TextStyle(
                color: themeProvider.isDarkMode ? Colors.white : Colors.black87,
                fontSize: isSmallScreen ? 14 : 16,
              ),
              decoration: InputDecoration(
                labelText: 'Email or Name',
                hintText: 'Enter your email or name',
                prefixIcon: Icon(
                  Icons.email_outlined,
                  color:
                      themeProvider.isDarkMode
                          ? Colors.grey[400]
                          : Colors.grey[600],
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.grey[600]!
                            : Colors.grey[300]!,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.grey[600]!
                            : Colors.grey[300]!,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: themeProvider.getSensorThemeColor(
                      SensorType.co2,
                      isDark: themeProvider.isDarkMode,
                    ),
                    width: 2,
                  ),
                ),
                labelStyle: TextStyle(
                  color:
                      themeProvider.isDarkMode
                          ? Colors.grey[400]
                          : Colors.grey[600],
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your email or name';
                }
                return null;
              },
            ),

            SizedBox(height: isSmallScreen ? 16 : 20),

            // Password Field
            TextFormField(
              controller: _passwordController,
              obscureText: !_isPasswordVisible,
              style: TextStyle(
                color: themeProvider.isDarkMode ? Colors.white : Colors.black87,
                fontSize: isSmallScreen ? 14 : 16,
              ),
              decoration: InputDecoration(
                labelText: 'Password',
                hintText: 'Enter your password',
                prefixIcon: Icon(
                  Icons.lock_outlined,
                  color:
                      themeProvider.isDarkMode
                          ? Colors.grey[400]
                          : Colors.grey[600],
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    _isPasswordVisible
                        ? Icons.visibility_off
                        : Icons.visibility,
                    color:
                        themeProvider.isDarkMode
                            ? Colors.grey[400]
                            : Colors.grey[600],
                  ),
                  onPressed: () {
                    setState(() {
                      _isPasswordVisible = !_isPasswordVisible;
                    });
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.grey[600]!
                            : Colors.grey[300]!,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.grey[600]!
                            : Colors.grey[300]!,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: themeProvider.getSensorThemeColor(
                      SensorType.co2,
                      isDark: themeProvider.isDarkMode,
                    ),
                    width: 2,
                  ),
                ),
                labelStyle: TextStyle(
                  color:
                      themeProvider.isDarkMode
                          ? Colors.grey[400]
                          : Colors.grey[600],
                ),
                hintStyle: TextStyle(
                  color:
                      themeProvider.isDarkMode
                          ? Colors.grey[500]
                          : Colors.grey[400],
                ),
                filled: true,
                fillColor:
                    themeProvider.isDarkMode
                        ? const Color(0xFF1E1E1E)
                        : Colors.grey[50],
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your password';
                }
                if (value.length < 6) {
                  return 'Password must be at least 6 characters';
                }
                return null;
              },
            ),

            SizedBox(height: isSmallScreen ? 16 : 20),

            // Remember Me Checkbox
            Row(
              children: [
                Checkbox(
                  value: _rememberMe,
                  onChanged: (value) {
                    setState(() {
                      _rememberMe = value ?? false;
                    });
                  },
                  activeColor: themeProvider.getSensorThemeColor(
                    SensorType.co2,
                    isDark: themeProvider.isDarkMode,
                  ),
                ),
                Text(
                  'Remember me',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.white
                            : Colors.black87,
                    fontSize: isSmallScreen ? 14 : 16,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginButton(ThemeProvider themeProvider, bool isSmallScreen) {
    return SizedBox(
      width: double.infinity,
      height: isSmallScreen ? 50 : 56,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleLogin,
        style: ElevatedButton.styleFrom(
          backgroundColor: themeProvider.getSensorThemeColor(
            SensorType.co2,
            isDark: themeProvider.isDarkMode,
          ),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
          shadowColor: themeProvider
              .getSensorThemeColor(
                SensorType.co2,
                isDark: themeProvider.isDarkMode,
              )
              .withValues(alpha: 0.3),
        ),
        child:
            _isLoading
                ? SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
                : Text(
                  'Login',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 16 : 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
      ),
    );
  }

  Widget _buildForgotPassword(ThemeProvider themeProvider) {
    return TextButton(
      onPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => const ForgotPasswordPage()),
        );
      },
      child: Text(
        'Forgot Password?',
        style: TextStyle(
          color: themeProvider.getSensorThemeColor(
            SensorType.co2,
            isDark: themeProvider.isDarkMode,
          ),
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildSignUpButton(ThemeProvider themeProvider, bool isSmallScreen) {
    return TextButton(
      onPressed: _handleSignUp,
      child: Text(
        'Don\'t have an account? Sign Up',
        style: TextStyle(
          color: themeProvider.getSensorThemeColor(
            SensorType.temperature,
            isDark: themeProvider.isDarkMode,
          ),
          fontWeight: FontWeight.bold,
          fontSize: isSmallScreen ? 14 : 16,
        ),
      ),
    );
  }
}

class _SignUpData {
  final String name;
  final String email;
  final String password;
  _SignUpData({
    required this.name,
    required this.email,
    required this.password,
  });
}

class _SignUpDialog extends StatefulWidget {
  const _SignUpDialog({Key? key}) : super(key: key);
  @override
  State<_SignUpDialog> createState() => _SignUpDialogState();
}

class _SignUpDialogState extends State<_SignUpDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return AlertDialog(
      backgroundColor:
          themeProvider.isDarkMode ? const Color(0xFF2D2D2D) : Colors.white,
      title: Text('Sign Up', style: TextStyle(fontWeight: FontWeight.bold)),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              validator:
                  (value) =>
                      value == null || value.isEmpty
                          ? 'Please enter your name'
                          : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty)
                  return 'Please enter your email';
                if (!value.contains('@')) return 'Email must contain @ symbol';
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _passwordController,
              obscureText: !_isPasswordVisible,
              decoration: InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    _isPasswordVisible
                        ? Icons.visibility_off
                        : Icons.visibility,
                  ),
                  onPressed: () {
                    setState(() {
                      _isPasswordVisible = !_isPasswordVisible;
                    });
                  },
                ),
              ),
              validator:
                  (value) =>
                      value == null || value.isEmpty
                          ? 'Please enter a password'
                          : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.of(context).pop(
                _SignUpData(
                  name: _nameController.text.trim(),
                  email: _emailController.text.trim(),
                  password: _passwordController.text,
                ),
              );
            }
          },
          child: const Text('Register'),
        ),
      ],
    );
  }
}
