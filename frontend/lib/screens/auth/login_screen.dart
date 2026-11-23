import 'package:flutter/material.dart';
import 'package:frontend/core/app_translations.dart';
import 'package:frontend/core/theme.dart';
import 'package:frontend/models/user_model.dart';
import 'package:frontend/screens/auth/register_screen.dart';
import 'package:frontend/services/auth_service.dart';
import 'package:frontend/widgets/language_switch_button.dart';
import 'package:frontend/widgets/mother_calf_logo.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();

  String? _selectedRole;
  bool _isLoading = false;
  bool _obscurePassword = true;

  static const List<Map<String, String>> _roles = [
    {
      'value': 'veterinarian',
      'label': 'Veterinary Doctor',
      'role_key': 'role_veterinarian',
      'uid': 'VET-001',
      'email': 'vet@cattlecare.com',
    },
    {
      'value': 'field_worker',
      'label': 'Field Worker (Field Vet)',
      'role_key': 'role_field_worker',
      'uid': 'FLD-001',
      'email': 'field@cattlecare.com',
    },
    {
      'value': 'farmer',
      'label': 'Farmer',
      'role_key': 'role_farmer',
      'uid': 'FRM-001',
      'email': 'farmer@cattlecare.com',
    },
    {
      'value': 'insurance_agent',
      'label': 'Insurance People',
      'role_key': 'role_insurance_agent',
      'uid': 'INS-001',
      'email': 'insurance@cattlecare.com',
    },
    {
      'value': 'dairy_person',
      'label': 'Dairy People',
      'role_key': 'role_dairy_person',
      'uid': 'DRY-001',
      'email': 'dairy@cattlecare.com',
    },
  ];

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final result = await _authService.login(
      email: _identifierController.text,
      password: _passwordController.text,
      role: _selectedRole,
    );

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (result['success'] == true) {
      final user = result['user'] as UserModel?;
      if (user != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Welcome ${user.fullName} (${user.uniqueId ?? user.role.toUpperCase()})',
            ),
            backgroundColor: CattleCareTheme.dairyGreen,
          ),
        );
      }
      Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Login failed'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 18.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Language Switcher (English / Kannada)
                  const Align(
                    alignment: Alignment.centerRight,
                    child: LanguageSwitchPill(),
                  ),
                  const SizedBox(height: 10),

                  // Mother Cow with Small Calf Logo
                  const Center(
                    child: MotherCalfLogo(size: 92),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'app_name'.tr,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: CattleCareTheme.dairyGreen,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'app_subtitle'.tr,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 24),

                  // Role Selector Dropdown
                  DropdownButtonFormField<String?>(
                    initialValue: _selectedRole,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'select_role'.tr,
                      prefixIcon: const Icon(Icons.badge_outlined),
                    ),
                    items: [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text(
                          'auto_detect_role'.tr,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      ..._roles.map(
                        (r) => DropdownMenuItem<String?>(
                          value: r['value'],
                          child: Text(
                            '${(r['role_key'] ?? '').tr} (${r['uid']})',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedRole = val);
                    },
                  ),
                  const SizedBox(height: 14),

                  // User ID or Email Field
                  TextFormField(
                    controller: _identifierController,
                    decoration: InputDecoration(
                      labelText: 'user_id_label'.tr,
                      prefixIcon: const Icon(Icons.badge_rounded, color: CattleCareTheme.dairyGreen),
                      hintText: 'user_id_hint'.tr,
                      helperText: 'user_id_helper'.tr,
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'enter_user_id_error'.tr;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  // Password Field
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: 'password_label'.tr,
                      prefixIcon: const Icon(Icons.lock_outline),
                      helperText: 'Default password is password123',
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword ? Icons.visibility_off : Icons.visibility,
                        ),
                        onPressed: () {
                          setState(() => _obscurePassword = !_obscurePassword);
                        },
                      ),
                    ),
                    validator: (val) {
                      if (val == null || val.isEmpty) {
                        return 'enter_password_error'.tr;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),

                  // Quick Role Login Selector Card (Tap to auto-fill User ID)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: CattleCareTheme.dairyGreen.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: CattleCareTheme.dairyGreen.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.touch_app, size: 16, color: CattleCareTheme.dairyGreen),
                            const SizedBox(width: 6),
                            Text(
                              'quick_credentials_title'.tr,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                                color: CattleCareTheme.dairyGreen,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _roles.map((r) {
                            final isSelected = _identifierController.text == r['uid'];
                            return ChoiceChip(
                              avatar: CircleAvatar(
                                radius: 10,
                                backgroundColor: isSelected ? Colors.white : CattleCareTheme.dairyGreen,
                                child: Text(
                                  r['uid']!.substring(0, 1),
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected ? CattleCareTheme.dairyGreen : Colors.white,
                                  ),
                                ),
                              ),
                              label: Text('${(r['role_key'] ?? '').tr} (${r['uid']})'),
                              selected: isSelected,
                              selectedColor: CattleCareTheme.dairyGreen,
                              labelStyle: TextStyle(
                                fontSize: 11.5,
                                color: isSelected ? Colors.white : Colors.black87,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                              onSelected: (_) {
                                setState(() {
                                  _selectedRole = r['value'];
                                  _identifierController.text = r['uid']!;
                                  _passwordController.text = 'password123';
                                });
                              },
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Submit Button
                  ElevatedButton(
                    onPressed: _isLoading ? null : _handleLogin,
                    child: _isLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text('sign_in'.tr),
                  ),

                  const SizedBox(height: 16),

                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Staff Registration (Vet / Field / Dairy / Insurance): ',
                        style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const RegisterScreen()),
                          );
                        },
                        child: const Text(
                          'Register',
                          style: TextStyle(
                            color: CattleCareTheme.dairyGreen,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Note: Farmers are registered exclusively by Dairy People.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontStyle: FontStyle.italic,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}