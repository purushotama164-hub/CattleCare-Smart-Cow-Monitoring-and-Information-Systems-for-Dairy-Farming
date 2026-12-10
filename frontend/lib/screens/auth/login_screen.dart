import 'package:flutter/material.dart';
import 'package:frontend/core/api_client.dart';
import 'package:frontend/core/app_translations.dart';
import 'package:frontend/core/constants.dart';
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
    },
    {
      'value': 'field_worker',
      'label': 'Field Worker (Field Vet)',
      'role_key': 'role_field_worker',
    },
    {
      'value': 'farmer',
      'label': 'Farmer',
      'role_key': 'role_farmer',
    },
    {
      'value': 'insurance_agent',
      'label': 'Insurance People',
      'role_key': 'role_insurance_agent',
    },
    {
      'value': 'dairy_person',
      'label': 'Dairy People',
      'role_key': 'role_dairy_person',
    },
  ];

  @override
  void initState() {
    super.initState();
    // Ensure API client loads any saved server host
    ApiClient.init();
  }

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
      email: _identifierController.text.trim(),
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
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'Server IP',
            textColor: Colors.white,
            onPressed: _showServerSettingsDialog,
          ),
        ),
      );
    }
  }

  void _showServerSettingsDialog() {
    final controller = TextEditingController(text: AppConstants.apiBaseUrl);
    bool isTesting = false;
    bool? testOk;
    String? testMessage;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.dns, color: CattleCareTheme.dairyGreen),
              SizedBox(width: 8),
              Expanded(
                child: Text('Server Host Settings', style: TextStyle(fontSize: 17)),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'CattleCare backend runs on port 8000 (not 5000).\n'
                  '• Real Mobile (Wi-Fi / Hotspot): Use PC IP (e.g. 10.150.167.223:8000)\n'
                  '• USB Phone (adb reverse): Use 127.0.0.1:8000\n'
                  '• Android Emulator: Use 10.0.2.2:8000',
                  style: TextStyle(fontSize: 12, height: 1.35),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: controller,
                  decoration: const InputDecoration(
                    labelText: 'PC IP or Backend API URL',
                    hintText: 'http://10.150.167.223:8000/api/v1',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    ActionChip(
                      label: const Text('PC Wi-Fi (10.150.167.223:8000)',
                          style: TextStyle(fontSize: 11)),
                      onPressed: () {
                        controller.text = AppConstants.defaultLanBaseUrl;
                        setDialogState(() {
                          testOk = null;
                          testMessage = null;
                        });
                      },
                    ),
                    ActionChip(
                      label: const Text('USB / Local (127.0.0.1:8000)',
                          style: TextStyle(fontSize: 11)),
                      onPressed: () {
                        controller.text = 'http://127.0.0.1:8000/api/v1';
                        setDialogState(() {
                          testOk = null;
                          testMessage = null;
                        });
                      },
                    ),
                    ActionChip(
                      label: const Text('Emulator (10.0.2.2:8000)',
                          style: TextStyle(fontSize: 11)),
                      onPressed: () {
                        controller.text = 'http://10.0.2.2:8000/api/v1';
                        setDialogState(() {
                          testOk = null;
                          testMessage = null;
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    OutlinedButton.icon(
                      onPressed: isTesting
                          ? null
                          : () async {
                              setDialogState(() {
                                isTesting = true;
                                testMessage = null;
                              });
                              final res = await ApiClient().testConnection(controller.text);
                              if (!ctx.mounted) return;
                              setDialogState(() {
                                isTesting = false;
                                testOk = res['ok'] == true;
                                testMessage = res['message']?.toString();
                                if (res['normalizedUrl'] != null) {
                                  controller.text = res['normalizedUrl'] as String;
                                }
                              });
                            },
                      icon: isTesting
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.network_check, size: 18),
                      label: Text(isTesting ? 'Testing...' : 'Test Connection'),
                    ),
                    OutlinedButton.icon(
                      onPressed: isTesting
                          ? null
                          : () async {
                              setDialogState(() {
                                isTesting = true;
                                testMessage = 'Scanning local Wi-Fi/Hotspot for port 8000...';
                                testOk = null;
                              });
                              final found = await ApiClient().discoverWorkingServer();
                              if (!ctx.mounted) return;
                              setDialogState(() {
                                isTesting = false;
                                if (found != null) {
                                  controller.text = found;
                                  testOk = true;
                                  testMessage = 'Found CattleCare server at $found!';
                                } else {
                                  testOk = false;
                                  testMessage =
                                      'No CattleCare server found on this Wi-Fi. If using college Wi-Fi, connect PC & phone via Mobile Hotspot or USB cable.';
                                }
                              });
                            },
                      icon: const Icon(Icons.wifi_find, size: 18),
                      label: const Text('Auto-Find PC'),
                    ),
                  ],
                ),
                if (testMessage != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: testOk == true
                          ? Colors.green.shade50
                          : Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: testOk == true
                            ? Colors.green.shade300
                            : Colors.red.shade300,
                      ),
                    ),
                    child: Text(
                      testMessage!,
                      style: TextStyle(
                        fontSize: 12,
                        color: testOk == true
                            ? Colors.green.shade900
                            : Colors.red.shade900,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final normalized = AppConstants.normalizeBaseUrl(controller.text);
                if (normalized.isNotEmpty) {
                  await ApiClient().saveWorkingUrl(normalized);
                  if (ctx.mounted) Navigator.pop(ctx);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Server URL set to: $normalized'),
                        backgroundColor: CattleCareTheme.dairyGreen,
                      ),
                    );
                  }
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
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
                  // Top Controls: Server settings button & Language Switcher
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.dns_outlined,
                          size: 22,
                          color: Colors.grey.shade600,
                        ),
                        tooltip: 'Server Connection Settings',
                        onPressed: _showServerSettingsDialog,
                      ),
                      const LanguageSwitchPill(),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Application Logo (Uploaded Emblem)
                  const Center(
                    child: MotherCalfLogo(size: 96),
                  ),
                  const SizedBox(height: 14),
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

                  // Role Selector Dropdown (Does NOT auto-fill credentials)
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
                            (r['role_key'] ?? '').tr,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedRole = val);
                    },
                  ),
                  const SizedBox(height: 16),

                  // User ID or Email Field (User enters their own credentials)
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
                  const SizedBox(height: 16),

                  // Password Field (No default password helper)
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: 'password_label'.tr,
                      prefixIcon: const Icon(Icons.lock_outline),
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
                  const SizedBox(height: 24),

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

                  const SizedBox(height: 20),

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
                  const SizedBox(height: 6),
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