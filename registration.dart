import 'package:flutter/material.dart';

import 'theme.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _hidePassword = true;
  bool _hideConfirm = true;
  UserRole _role = UserRole.tenant;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _register() {
    if (!_formKey.currentState!.validate()) return;

    AuthStore.register(_name.text, _email.text, _password.text, _role);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Account created! You can now log in.')),
    );
    Navigator.pop(context); // back to Login
  }

  // One of the "I am a" toggle buttons (Tenant / Staff only)
  Widget _roleButton(UserRole role, String label) {
    final selected = _role == role;
    return Expanded(
      child: Padding(
        // no gap after the last button (Staff)
        padding: EdgeInsets.only(right: role == UserRole.staff ? 0 : 8),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => setState(() => _role = role),
          child: Container(
            height: 44,
            decoration: BoxDecoration(
              color: selected ? SH.soft : Colors.white,
              border: Border.all(color: selected ? SH.primary : SH.line),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  selected
                      ? Icons.check_circle_outline
                      : Icons.radio_button_unchecked,
                  size: 16,
                  color: selected ? SH.primary : SH.muted,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: selected ? SH.primary : SH.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SH.bg,
      body: Stack(
        children: [
          Container(
            height: 300,
            decoration: const BoxDecoration(gradient: SH.headerGradient),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Back arrow + brand
                  Row(
                    children: [
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(Icons.arrow_back, size: 20),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.spa_outlined,
                        size: 16,
                        color: SH.primary,
                      ),
                      const SizedBox(width: 6),
                      Text('Selah Haven', style: SH.serif(13)),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Create your haven.',
                    style: SH.serif(30, weight: FontWeight.w900),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'One account. A more restful rental experience.',
                    style: TextStyle(fontSize: 12, color: SH.muted),
                  ),
                  const SizedBox(height: 20),

                  // White form card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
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
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SHField(
                            label: 'Full name',
                            hint: 'Enter your full name',
                            controller: _name,
                            capitalization: TextCapitalization.words,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Enter your full name'
                                : null,
                          ),
                          const SizedBox(height: 14),
                          SHField(
                            label: 'Email address',
                            hint: 'you@example.com',
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            suffix: const Icon(
                              Icons.email_outlined,
                              size: 20,
                              color: SH.muted,
                            ),
                            validator: (v) {
                              final value = v?.trim() ?? '';
                              if (value.isEmpty) return 'Enter your email';
                              final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                  .hasMatch(value);
                              if (!ok) return 'Enter a valid email';
                              if (AuthStore.exists(value)) {
                                return 'This email is already registered';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          SHField(
                            label: 'Password',
                            hint: 'Create a password',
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
                            validator: (v) {
                              if (v == null || v.isEmpty) {
                                return 'Enter a password';
                              }
                              if (v.length < 6) return 'At least 6 characters';
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          SHField(
                            label: 'Confirm password',
                            hint: 'Re-enter your password',
                            controller: _confirm,
                            obscure: _hideConfirm,
                            suffix: IconButton(
                              icon: Icon(
                                _hideConfirm
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: 20,
                                color: SH.muted,
                              ),
                              onPressed: () =>
                                  setState(() => _hideConfirm = !_hideConfirm),
                            ),
                            validator: (v) => v != _password.text
                                ? 'Passwords do not match'
                                : null,
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'I am a',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: SH.ink,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              _roleButton(UserRole.tenant, 'Tenant'),
                              _roleButton(UserRole.staff, 'Staff'),
                            ],
                          ),
                          const SizedBox(height: 20),
                          SHButton(
                            label: 'Create account',
                            icon: Icons.arrow_forward,
                            onPressed: _register,
                          ),
                          const SizedBox(height: 8),
                          Center(
                            child: TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text.rich(
                                TextSpan(
                                  text: 'Already have an account? ',
                                  style: TextStyle(
                                    color: SH.muted,
                                    fontSize: 12,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: 'Log in',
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
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Roles + in-memory accounts (demo only: lost when the app restarts)
// ---------------------------------------------------------------------------
enum UserRole { admin, staff, tenant }

String roleLabel(UserRole role) {
  switch (role) {
    case UserRole.admin:
      return 'Admin / Owner';
    case UserRole.staff:
      return 'Staff / Caretaker';
    case UserRole.tenant:
      return 'Tenant';
  }
}

class AppUser {
  final String name;
  final String email;
  final String password;
  final UserRole role;
  AppUser(this.name, this.email, this.password, this.role);
}

class AuthStore {
  static final Map<String, AppUser> _users = {
    'admin@selahhaven.com': AppUser(
      'Admin',
      'admin@selahhaven.com',
      'admin123',
      UserRole.admin,
    ),
    'staff@selahhaven.com': AppUser(
      'Staff Juan',
      'staff@selahhaven.com',
      'staff123',
      UserRole.staff,
    ),
    'tenant@selahhaven.com': AppUser(
      'Maria Santos',
      'tenant@selahhaven.com',
      'tenant123',
      UserRole.tenant,
    ),
  };

  /// The user who is currently logged in.
  static AppUser? currentUser;

  static List<AppUser> get users => _users.values.toList();

  static bool exists(String email) =>
      _users.containsKey(email.trim().toLowerCase());

  static void register(
    String name,
    String email,
    String password,
    UserRole role,
  ) {
    final key = email.trim().toLowerCase();
    _users[key] = AppUser(name.trim(), key, password, role);
  }

  /// Returns the user if the login is correct, otherwise null.
  static AppUser? login(String email, String password) {
    final user = _users[email.trim().toLowerCase()];
    if (user != null && user.password == password) {
      currentUser = user;
      return user;
    }
    return null;
  }

  static void logout() => currentUser = null;

  static void remove(String email) => _users.remove(email.toLowerCase());
}
