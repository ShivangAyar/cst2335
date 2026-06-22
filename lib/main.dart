import 'package:flutter/material.dart';
import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const MyApp());
}

/// ==========================================
/// DATA REPOSITORY LAYER
/// ==========================================
class ProfileRepository {
  final EncryptedSharedPreferences _encryptedPrefs = EncryptedSharedPreferences();

  // Cached data fields
  String username = '';
  String firstName = '';
  String lastName = '';
  String phoneNumber = '';
  String emailAddress = '';

  // Singleton pattern to ensure the same instance is shared across pages
  static final ProfileRepository _instance = ProfileRepository._internal();
  factory ProfileRepository() => _instance;
  ProfileRepository._internal();

  /// Loads all stored variables from EncryptedSharedPreferences
  Future<void> loadData() async {
    try {
      username = await _encryptedPrefs.getString('username') ?? '';
      firstName = await _encryptedPrefs.getString('firstName') ?? '';
      lastName = await _encryptedPrefs.getString('lastName') ?? '';
      phoneNumber = await _encryptedPrefs.getString('phoneNumber') ?? '';
      emailAddress = await _encryptedPrefs.getString('emailAddress') ?? '';
    } catch (e) {
      debugPrint("Error loading repository data: $e");
    }
  }

  /// Saves individual key-value pairs to EncryptedSharedPreferences
  Future<void> saveData(String key, String value) async {
    try {
      await _encryptedPrefs.setString(key, value);
      // Keep runtime cache synced
      if (key == 'username') username = value;
      if (key == 'firstName') firstName = value;
      if (key == 'lastName') lastName = value;
      if (key == 'phoneNumber') phoneNumber = value;
      if (key == 'emailAddress') emailAddress = value;
    } catch (e) {
      debugPrint("Error saving repository data for $key: $e");
    }
  }

  /// Completely wipes storage (used if user hits "No" to saving login credentials)
  Future<void> clearCredentials() async {
    await _encryptedPrefs.remove('username');
    await _encryptedPrefs.remove('password');
    username = '';
  }
}

/// ==========================================
/// MAIN APP ENTRY
/// ==========================================
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lab 5 - Profile Integration',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}

/// ==========================================
/// PAGE 1: LOGIN PAGE
/// ==========================================
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final ProfileRepository _repository = ProfileRepository();

  String _imageSource = 'images/question-mark.png';
  String _imageDescription = 'A question mark indicating you need to login.';

  @override
  void initState() {
    super.initState();
    _initialAsyncLoad();
  }

  /// Loads both credentials AND profile fields at app startup
  Future<void> _initialAsyncLoad() async {
    await _repository.loadData();

    // Attempt to pull password specifically for login matching
    final EncryptedSharedPreferences encryptedPrefs = EncryptedSharedPreferences();
    final String? savedPass = await encryptedPrefs.getString('password');

    if (_repository.username.isNotEmpty && savedPass != null && savedPass.isNotEmpty) {
      setState(() {
        _usernameController.text = _repository.username;
        _passwordController.text = savedPass;
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Previous login name and passwords have been loaded.'),
            duration: Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
          ),
        );
      });
    } else {
      setState(() {
        _usernameController.clear();
        _passwordController.clear();
      });
    }
  }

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
                await _repository.clearCredentials();
                if (!mounted) return;
                Navigator.of(dialogContext).pop();
                _handleLogin();
              },
              child: const Text('No'),
            ),
            ElevatedButton(
              onPressed: () async {
                await _repository.saveData('username', _usernameController.text);
                final EncryptedSharedPreferences prefs = EncryptedSharedPreferences();
                await prefs.setString('password', _passwordController.text);
                if (!mounted) return;
                Navigator.of(dialogContext).pop();
                _handleLogin();
              },
              child: const Text('Ok'),
            ),
          ],
        );
      },
    );
  }

  void _handleLogin() {
    String enteredPassword = _passwordController.text;

    if (enteredPassword == 'ASDF') {
      setState(() {
        _imageSource = 'images/idea.png';
        _imageDescription = 'A glowing light bulb indicating successful login.';
      });

      // Show welcome SnackBar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Welcome Back ${_usernameController.text}'),
          duration: const Duration(seconds: 4),
          behavior: SnackBarBehavior.floating,
        ),
      );

      // Navigate to the second page (ProfilePage)
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => ProfilePage(loginName: _usernameController.text),
        ),
      );
    } else {
      setState(() {
        _imageSource = 'images/stop.png';
        _imageDescription = 'A red stop sign indicating incorrect password.';
      });
    }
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
                decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'Login name'),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'Password'),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: ElevatedButton(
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

/// ==========================================
/// PAGE 2: PROFILE PAGE
/// ==========================================
class ProfilePage extends StatefulWidget {
  final String loginName;
  const ProfilePage({super.key, required this.loginName});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ProfileRepository _repository = ProfileRepository();

  // Text Editing Controllers for all 4 profile fields
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  @override
  void initState() {
    super.initState();

    // Populate controllers immediately using preloaded data from repo cache
    _firstNameController.text = _repository.firstName;
    _lastNameController.text = _repository.lastName;
    _phoneController.text = _repository.phoneNumber;
    _emailController.text = _repository.emailAddress;

    // Attach listeners to trigger automatic saves to encrypted storage as user types
    _firstNameController.addListener(() {
      _repository.saveData('firstName', _firstNameController.text);
    });
    _lastNameController.addListener(() {
      _repository.saveData('lastName', _lastNameController.text);
    });
    _phoneController.addListener(() {
      _repository.saveData('phoneNumber', _phoneController.text);
    });
    _emailController.addListener(() {
      _repository.saveData('emailAddress', _emailController.text);
    });
  }

  /// Utility to handle external platform intent routing with error handling dialogs
  Future<void> _launchURL(String urlString) async {
    final Uri url = Uri.parse(urlString);
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url);
      } else {
        _showUnsupportedDialog(urlString);
      }
    } catch (e) {
      _showUnsupportedDialog(urlString);
    }
  }

  void _showUnsupportedDialog(String url) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Not Supported'),
        content: Text('The URL intent "$url" is not supported on this device ecosystem.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Profile'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Header displaying text parameter from login page
            Center(
              child: Text(
                'Welcome Back ${widget.loginName}',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.deepPurple),
              ),
            ),
            const SizedBox(height: 24),

            // 1. First Name Field
            TextField(
              controller: _firstNameController,
              decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'First Name'),
            ),
            const SizedBox(height: 16),

            // 2. Last Name Field
            TextField(
              controller: _lastNameController,
              decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'Last Name'),
            ),
            const SizedBox(height: 16),

            // 3. Phone Number with Call & SMS buttons inside a Row layout
            Row(
              children: [
                // Flexible widget used here to keep the expanding text container from crashing the UI boundary
                Flexible(
                  child: TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'Phone Number'),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => _launchURL('tel:${_phoneController.text}'),
                  child: const Icon(Icons.phone),
                ),
                const SizedBox(width: 4),
                ElevatedButton(
                  onPressed: () => _launchURL('sms:${_phoneController.text}'),
                  child: const Icon(Icons.message),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 4. Email Address with Mailto button layout
            Row(
              children: [
                Flexible(
                  child: TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'Email Address'),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => _launchURL('mailto:${_emailController.text}'),
                  child: const Icon(Icons.mail),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }
}