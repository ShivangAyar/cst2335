import 'package:flutter/material.dart';
import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CST2335 Labs',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Lab Rule: The constructor for EncryptedSharedPreferences is SYNCHRONOUS
  final EncryptedSharedPreferences _encryptedPrefs = EncryptedSharedPreferences();

  @override
  void initState() {
    super.initState();
    _loadSavedCredentials();
  }

  // Lab Rule: Retrieving stored Strings is ASYNCHRONOUS
  Future<void> _loadSavedCredentials() async {
    try {
      // Compatibility fixed for package version 3.0.1
      final String? savedUser = await _encryptedPrefs.getString('username');
      final String? savedPass = await _encryptedPrefs.getString('password');

      if (savedUser != null && savedUser.isNotEmpty &&
          savedPass != null && savedPass.isNotEmpty) {
        setState(() {
          _usernameController.text = savedUser;
          _passwordController.text = savedPass;
        });

        // Requirement: Show a SnackBar confirming data reload
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Previous login name and passwords have been loaded.'),
              duration: Duration(seconds: 3),
            ),
          );
        });
      }
    } catch (e) {
      debugPrint("No credentials stored yet.");
    }
  }

  // Action: Save credentials if user selects Ok
  Future<void> _saveCredentials() async {
    await _encryptedPrefs.setString('username', _usernameController.text);
    await _encryptedPrefs.setString('password', _passwordController.text);
  }

  // Action: Clear credentials if user selects No (ensures empty fields next run)
  Future<void> _clearCredentials() async {
    await _encryptedPrefs.setString('username', '');
    await _encryptedPrefs.setString('password', '');
  }

  // Requirement: Show AlertDialog asking to save data on login button click
  void _showSaveDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Save Credentials?'),
          content: const Text('Would you like to save your username and password for the next time you run the application?'),
          actions: [
            TextButton(
              onPressed: () async {
                await _clearCredentials();
                if (!mounted) return; // Guard against async framework context issues
                Navigator.of(dialogContext).pop();
                _proceedToApp();
              },
              child: const Text('No'),
            ),
            ElevatedButton(
              onPressed: () async {
                await _saveCredentials();
                if (!mounted) return; // Guard against async framework context issues
                Navigator.of(dialogContext).pop();
                _proceedToApp();
              },
              child: const Text('Ok'),
            ),
          ],
        );
      },
    );
  }

  void _proceedToApp() {
    debugPrint("Login action completed successfully.");
  }

  Widget createLayout() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch, // Corrected from Alignment.stretch
        children: [
          const Text(
            'Welcome Back',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(height: 8),
          const Text(
            'Please log in to your account',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
          const SizedBox(height: 40),

          // Username Input Field linked to our Controller
          TextField(
            controller: _usernameController,
            decoration: InputDecoration(
              labelText: 'Username',
              prefixIcon: const Icon(Icons.person_outline),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 16),

          // Password Input Field linked to our Controller
          TextField(
            controller: _passwordController,
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 32),

          // Login Trigger Button
          ElevatedButton(
            onPressed: _showSaveDialog,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Login', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Login',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 24),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: createLayout(),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.grey,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        currentIndex: 4,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.crop_square), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: ""),
        ],
      ),
    );
  }
}