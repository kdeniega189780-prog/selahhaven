import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dashboard.dart';
import 'registration.dart'; // contains AuthStore + roles
import 'theme.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  static const _secureStorage = FlutterSecureStorage();
  static const _rememberKey = 'remember';
  static const _emailKey = 'email';
  static const _passwordKey = 'password';

  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hidePassword = true;
  bool _remember = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  // Load saved login (if "Remember me" was ticked last time)
  Future<void> _loadSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final remember = prefs.getBool(_rememberKey) ?? false;
      final legacyPassword = prefs.getString(_passwordKey);
      String? password;

      if (remember) {
        password = await _secureStorage.read(key: _passwordKey);
        if (password == null && legacyPassword != null) {
          password = legacyPassword;
          await _secureStorage.write(key: _passwordKey, value: password);
        }
      }

      if (legacyPassword != null && !await prefs.remove(_passwordKey)) {
        throw Exception('Could not remove the legacy saved password.');
      }
      if (!mounted) return;
      setState(() {
        _remember = remember;
        if (remember) {
          _email.text = prefs.getString(_emailKey) ?? '';
          _password.text = password ?? '';
        }
      });
    } on Exception {
      if (!mounted) return;
      setState(
        () => _error = 'Unable to load saved credentials. Enter them manually.',
      );
    }
  }

  // Save or clear the login depending on the checkbox
  Future<void> _saveOrClear() async {
    final prefs = await SharedPreferences.getInstance();
    if (_remember) {
      await prefs.remove(_rememberKey);
      if (!await prefs.setString(_emailKey, _email.text.trim())) {
        throw Exception('Could not save the email address.');
      }
      await _secureStorage.write(key: _passwordKey, value: _password.text);
      if (prefs.containsKey(_passwordKey) &&
          !await prefs.remove(_passwordKey)) {
        throw Exception('Could not remove the legacy saved password.');
      }
      if (!await prefs.setBool(_rememberKey, true)) {
        throw Exception('Could not save the remember preference.');
      }
    } else {
      await _secureStorage.delete(key: _passwordKey);
      await prefs.remove(_rememberKey);
      await prefs.remove(_emailKey);
      await prefs.remove(_passwordKey);
    }
  }

  Future<void> _onRememberChanged(bool? value) async {
    final remember = value ?? false;
    setState(() => _remember = remember);
    if (remember) return;

    try {
      await _saveOrClear();
    } on Exception {
      if (!mounted) return;
      setState(
        () => _error = 'Unable to clear saved credentials from this device.',
      );
    }
  }

  Future<void> _login() async {
    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _error = 'Enter your email and password');
      return;
    }
    if (AuthStore.login(_email.text, _password.text) == null) {
      setState(() => _error = 'Invalid email or password');
      return;
    }

    try {
      await _saveOrClear();
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Login succeeded, but credentials could not be saved securely.',
          ),
        ),
      );
    }
    if (!mounted) return;
    setState(() => _error = null);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const DashboardPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SH.bg,
      body: Stack(
        children: [
          // Green gradient behind the top of the screen
          Container(
            height: 380,
            decoration: const BoxDecoration(gradient: SH.headerGradient),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xB3FFFFFF),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Image.asset(
                        'assets/logo.png',
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(
                              Icons.spa_outlined,
                              size: 38,
                              color: SH.primary,
                            ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.spa_outlined,
                          size: 22,
                          color: SH.primary,
                        ),
                        const SizedBox(width: 8),
                        Text('Selah Haven', style: SH.serif(30)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Easy rent, restful stay',
                      style: TextStyle(fontSize: 12, color: SH.muted),
                    ),
                    const SizedBox(height: 28),

                    // White login card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x14000000),
                            blurRadius: 20,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Welcome home.', style: SH.serif(26)),
                          const SizedBox(height: 2),
                          const Text(
                            'Log in to your little haven.',
                            style: TextStyle(fontSize: 12, color: SH.muted),
                          ),
                          const SizedBox(height: 18),

                          // Email field with the account picker inside it
                          SHField(
                            label: 'Email address',
                            hint: 'you@example.com',
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            suffix: PopupMenuButton<AppUser>(
                              icon: const Icon(
                                Icons.email_outlined,
                                size: 20,
                                color: SH.muted,
                              ),
                              tooltip: 'Choose account',
                              onSelected: (u) => setState(() {
                                _email.text = u.email;
                                _password.text = u.password;
                              }),
                              itemBuilder: (_) => AuthStore.users
                                  .map(
                                    (u) => PopupMenuItem<AppUser>(
                                      value: u,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            roleLabel(u.role),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          Text(
                                            u.email,
                                            style: const TextStyle(
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                          const SizedBox(height: 14),
                          SHField(
                            label: 'Password',
                            hint: 'Enter your password',
                            controller: _password,
                            obscure: _hidePassword,
                            suffix: IconButton(
                              icon: Icon(
                                _hidePassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: 20,
                                color: SH.muted,
                              ),
                              onPressed: () => setState(
                                () => _hidePassword = !_hidePassword,
                              ),
                            ),
                          ),

                          // Remember me
                          Material(
                            color: Colors.transparent,
                            child: CheckboxListTile(
                              value: _remember,
                              onChanged: _onRememberChanged,
                              title: const Text(
                                'Remember email and password',
                                style: TextStyle(fontSize: 12),
                              ),
                              activeColor: SH.primary,
                              controlAffinity: ListTileControlAffinity.leading,
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                            ),
                          ),

                          if (_error != null) ...[
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: SH.errBg,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.error_outline,
                                    size: 16,
                                    color: SH.errFg,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _error!,
                                      style: const TextStyle(
                                        color: SH.errFg,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 4),
                          ],
                          const SizedBox(height: 12),
                          SHButton(
                            label: 'Log in',
                            icon: Icons.arrow_forward,
                            onPressed: _login,
                          ),
                          const SizedBox(height: 8),
                          Center(
                            child: TextButton(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const RegisterPage(),
                                ),
                              ),
                              child: const Text.rich(
                                TextSpan(
                                  text: 'New to Selah Haven? ',
                                  style: TextStyle(
                                    color: SH.muted,
                                    fontSize: 12,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: 'Create account',
                                      style: TextStyle(
                                        color: SH.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'A calmer place to manage your stay.',
                      style: TextStyle(fontSize: 11, color: SH.muted),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
