import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Required dependency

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
      home: const LoginPage(), // Updated to point to the new LoginPage
    );
  }
}

// Converted to StatefulWidget to handle lifecycle methods and text controllers
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Input controllers for the form fields
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Automatically check and load credentials on app startup
    _loadSavedCredentials();
  }

  // Requirement: Retrieving stored Strings from EncryptedSharedPreferences is Asynchronous
  Future<void> _loadSavedCredentials() async {
    final SharedPreferencesAsync asyncPrefs = SharedPreferencesAsync();

    // Enabling strict Android EncryptedSharedPreferences options
    const SharedPreferencesOptions options = SharedPreferencesOptions(
      androidOptions: AndroidSharedPreferencesOptions(
        sharedPreferencesMode: AndroidSharedPreferencesMode.encrypted,
      ),
    );

    final String? savedUser = await asyncPrefs.getString('username', options: options);
    final String? savedPass = await asyncPrefs.getString('password', options: options);

    if (savedUser != null && savedPass != null) {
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
  }

  // Action: Save credentials if user says Yes/Ok
  Future<void> _saveCredentials() async {
    final SharedPreferencesAsync asyncPrefs = SharedPreferencesAsync();
    const SharedPreferencesOptions options = SharedPreferencesOptions(
      androidOptions: AndroidSharedPreferencesOptions(
        sharedPreferencesMode: AndroidSharedPreferencesMode.encrypted,
      ),
    );

    await asyncPrefs.setString('username', _usernameController.text, options: options);
    await asyncPrefs.setString('password', _passwordController.text, options: options);
  }

  // Action: Clear data if user says No/Cancel
  Future<void> _clearCredentials() async {
    final SharedPreferencesAsync asyncPrefs = SharedPreferencesAsync();
    const SharedPreferencesOptions options = SharedPreferencesOptions(
      androidOptions: AndroidSharedPreferencesOptions(
        sharedPreferencesMode: AndroidSharedPreferencesMode.encrypted,
      ),
    );

    await asyncPrefs.remove('username', options: options);
    await asyncPrefs.remove('password', options: options);
  }

  // Requirement: Show AlertDialog asking to save credentials on click
  void _showSaveDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Save Credentials?'),
          content: const Text('Would you like to save your username and password for the next time you run the application?'),
          actions: [
            TextButton(
              onPressed: () async {
                await _clearCredentials();
                if (mounted) Navigator.of(context).pop();
                _proceedToApp();
              },
              child: const Text('No'),
            ),
            ElevatedButton(
              onPressed: () async {
                await _saveCredentials();
                if (mounted) Navigator.of(context).pop();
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
    // Placeholder for login success execution
    debugPrint("Login action executed fully.");
  }

  // Layout function mapping fields and clean spacing blocks
  Widget createLayout() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: Alignment.stretch,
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

          // Username Input Field
          TextField(
            controller: _usernameController,
            decoration: InputDecoration(
              labelText: 'Username',
              prefixIcon: const Icon(Icons.person_outline),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 16),

          // Password Input Field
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

          // Primary Action Button targeting our popup workflow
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
        currentIndex: 4, // Highlights the profile/login icon item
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