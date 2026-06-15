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
      title: 'Lab 4 - Secure Login',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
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

  // Preserved image states from previous lab requirements
  String _imageSource = 'images/question-mark.png';
  String _imageDescription = 'A question mark indicating you need to login.';

  // Lab 4 Requirement: The constructor for EncryptedSharedPreferences is SYNCHRONOUS
  final EncryptedSharedPreferences _encryptedPrefs = EncryptedSharedPreferences();

  @override
  void initState() {
    super.initState();
    // Lab 4 Requirement: Check for stored credentials immediately on startup
    _loadSavedCredentials();
  }

  // Lab 4 Requirement: Retrieving stored Strings is ASYNCHRONOUS
  Future<void> _loadSavedCredentials() async {
    try {
      final String? savedUser = await _encryptedPrefs.getString('username');
      final String? savedPass = await _encryptedPrefs.getString('password');

      // Verify keys exist and are not empty
      if (savedUser != null && savedUser.isNotEmpty &&
          savedPass != null && savedPass.isNotEmpty) {
        setState(() {
          _usernameController.text = savedUser;
          _passwordController.text = savedPass;
        });

        // Lab 4 Requirement: Show a SnackBar if reloaded strings from shared preferences
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          ScaffoldflMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Previous login name and passwords have been loaded.'),
              duration: Duration(seconds: 3),
              behavior: SnackBarBehavior.floating,
            ),
          );
        });
      } else {
        // FORCE CLEAR: If no credentials are saved (or they were cleared), ensure fields stay empty
        setState(() {
          _usernameController.clear();
          _passwordController.clear();
        });
      }
    } catch (e) {
      debugPrint("No saved credentials found yet.");
    }
  }

  // Lab 4 Action: Save strings securely when user selects "Ok"
  Future<void> _saveCredentials() async {
    await _encryptedPrefs.setString('username', _usernameController.text);
    await _encryptedPrefs.setString('password', _passwordController.text);
  }

  // Lab 4 Action: Completely wipe strings out of secure storage if user taps "No"
  Future<void> _clearCredentials() async {
    await _encryptedPrefs.remove('username');
    await _encryptedPrefs.remove('password');
  }

  // Lab 4 Requirement: Show AlertDialog asking to save credentials on Login click
  void _showSaveDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Save Credentials?'),
          content: const Text('Would you like to save your username and password for the next time you run the application?'),
          actions: [
            // CRITERION 5: Tapping "No" clears out stored preferences completely
            TextButton(
              onPressed: () async {
                await _clearCredentials();
                if (!mounted) return;
                Navigator.of(dialogContext).pop(); // Close dialog box
                _handleLogin(); // Run dynamic image swapping logic
              },
              child: const Text('No'),
            ),
            // CRITERION 2 & 3: Tapping "Ok" saves credentials for next boot
            ElevatedButton(
              onPressed: () async {
                await _saveCredentials();
                if (!mounted) return;
                Navigator.of(dialogContext).pop(); // Close dialog box
                _handleLogin(); // Run dynamic image swapping logic
              },
              child: const Text('Ok'),
            ),
          ],
        );
      },
    );
  }

  // Preserved from Lab 2: Unique validation logic processing the images
  void _handleLogin() {
    String enteredPassword = _passwordController.text;

    setState(() {
      if (enteredPassword == 'ASDF') {
        _imageSource = 'images/idea.png';
        _imageDescription = 'A glowing light bulb indicating successful login.';
      } else {
        _imageSource = 'images/stop.png';
        _imageDescription = 'A red stop sign indicating incorrect password.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CST2335 Login Lab'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.all(12.0),
              child: TextField(
                controller: _usernameController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Login name',
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(12.0),
              child: TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Password',
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: ElevatedButton(
                // Intercept the click event to show the AlertDialog verification layout first
                onPressed: _showSaveDialog,
                child: const Text('Login'),
              ),
            ),

            const SizedBox(height: 20),

            Semantics(
              label: _imageDescription,
              child: Image.asset(
                _imageSource,
                width: 300,
                height: 300,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  // Fallback layout block if local assets are missing from pubspec.yaml
                  return Container(
                    padding: const EdgeInsets.all(16),
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    color: Colors.grey[200],
                    child: Text(
                      '[_imageSource Target]: $_imageSource\n\n[Semantics Description]:\n$_imageDescription',
                      textAlign: TextAlign.center,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}