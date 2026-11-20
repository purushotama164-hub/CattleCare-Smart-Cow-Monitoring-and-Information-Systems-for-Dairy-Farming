import 'package:flutter/material.dart';
import 'package:frontend/core/app_translations.dart';
import 'package:frontend/core/theme.dart';
import 'package:frontend/models/user_model.dart';
import 'package:frontend/screens/auth/login_screen.dart';
import 'package:frontend/screens/cattle/add_cattle_screen.dart';
import 'package:frontend/screens/cattle/cattle_detail_screen.dart';
import 'package:frontend/screens/cattle/cattle_list_screen.dart';
import 'package:frontend/screens/dairy/registered_users_screen.dart';
import 'package:frontend/services/auth_service.dart';
import 'package:frontend/services/cattle_service.dart';
import 'package:frontend/services/dashboard_service.dart';
import 'package:frontend/widgets/language_switch_button.dart';
import 'package:frontend/widgets/mother_calf_logo.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppTranslations.init();
  runApp(const CattleCareApp());
}

class CattleCareApp extends StatelessWidget {
  const CattleCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppTranslations.currentLocale,
      builder: (context, locale, _) {
        return MaterialApp(
          title: 'app_name'.tr,
          debugShowCheckedModeBanner: false,
          theme: CattleCareTheme.themeData,
          home: const AuthGate(),
        );
      },
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _authService = AuthService();
  bool _isLoading = true;
  bool _isLoggedIn = false;
  String _userName = 'User';
  String _userRole = 'farmer';
  String _userUniqueId = '';

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final loggedIn = await _authService.isLoggedIn();
    String name = 'User';
    String role = 'farmer';
    String uid = '';
    if (loggedIn) {
      name = await _authService.getUserName();
      role = await _authService.getUserRole();
      uid = await _authService.getUserUniqueId();
    }
    if (!mounted) return;
    setState(() {
      _isLoggedIn = loggedIn;
      _userName = name;
      _userRole = role;
      _userUniqueId = uid;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: CattleCareTheme.dairyGreen),
        ),
      );
    }

    if (_isLoggedIn) {
      return MainDashboardScreen(
        userName: _userName,
        userRole: _userRole,
        userUniqueId: _userUniqueId,
      );
    }

    return const LoginScreen();
  }
}

class MainDashboardScreen extends StatefulWidget {
  final String userName;
  final String userRole;
  final String userUniqueId;

  const MainDashboardScreen({
    super.key,
    required this.userName,
    this.userRole = 'farmer',
    this.userUniqueId = '',
  });

  @override
  State<MainDashboardScreen> createState() => _MainDashboardScreenState();
}

class _MainDashboardScreenState extends State<MainDashboardScreen> {
  final _dashboardService = DashboardService();
  final _cattleService = CattleService();
  final _authService = AuthService();
  Map<String, dynamic>? _summaryData;
  bool _isLoading = true;

  bool get _canAddCow =>
      widget.userRole == 'field_worker' ||
      widget.userRole == 'veterinarian' ||
      widget.userRole == 'admin';

  bool get _canRegisterFarmer =>
      widget.userRole == 'dairy_person' || widget.userRole == 'admin';

  String _formatRoleLabel(String role) {
    switch (role) {
      case 'veterinarian':
        return 'role_veterinarian'.tr;
      case 'field_worker':
        return 'role_field_worker'.tr;
      case 'farmer':
        return 'role_farmer'.tr;
      case 'insurance_agent':
        return 'role_insurance_agent'.tr;
      case 'dairy_person':
        return 'role_dairy_person'.tr;
      default:
        return role.toUpperCase();
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchSummary();
  }

  Future<void> _fetchSummary() async {
    setState(() => _isLoading = true);
    final data = await _dashboardService.getDashboardSummary();
    if (mounted) {
      setState(() {
        _summaryData = data;
        _isLoading = false;
      });
    }
  }

  // Dairy People Exclusive: Register a New Farmer Dialog
  void _showRegisterFarmerDialog() {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final uidCtrl = TextEditingController();
    final passCtrl = TextEditingController(text: 'password123');
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.person_add_alt_1, color: CattleCareTheme.dairyGreen),
              SizedBox(width: 8),
              Expanded(child: Text('Register Farmer (Dairy Only)')),
            ],
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Farmer Full Name *',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: emailCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Farmer Email *',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (v) =>
                        v == null || !v.contains('@') ? 'Valid email required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: phoneCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: uidCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Custom Farmer ID (Blank = Auto FRM-XXX)',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: passCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Initial Password *',
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                    validator: (v) =>
                        v == null || v.length < 6 ? 'Min 6 chars' : null,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: isSaving
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setDialogState(() => isSaving = true);
                      final res = await _authService.registerFarmerByDairy(
                        email: emailCtrl.text,
                        password: passCtrl.text,
                        fullName: nameCtrl.text,
                        phoneNumber: phoneCtrl.text,
                        uniqueId: uidCtrl.text,
                      );
                      setDialogState(() => isSaving = false);
                      if (!mounted || !ctx.mounted) return;
                      if (res['success'] == true && res['data'] is UserModel) {
                        final farmer = res['data'] as UserModel;
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Farmer Registered! Unique ID: ${farmer.uniqueId}',
                            ),
                            backgroundColor: CattleCareTheme.dairyGreen,
                            duration: const Duration(seconds: 6),
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              res['message']?.toString() ?? 'Failed to register farmer',
                            ),
                            backgroundColor: Colors.redAccent,
                          ),
                        );
                      }
                    },
              child: isSaving
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Register Farmer'),
            ),
          ],
        ),
      ),
    );
  }

  void _showTagSearchDialog() {
    final tagCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.qr_code_scanner, color: CattleCareTheme.dairyGreen),
            SizedBox(width: 8),
            Text('Quick Ear-Tag Lookup'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter the cow\'s unique Ear-Tag ID to jump directly to its health & breeding profile:',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: tagCtrl,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Ear-Tag ID',
                hintText: 'e.g., CC-101 or 1111',
                prefixIcon: Icon(Icons.tag),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (tagCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);

              final cow = await _cattleService.getCattleByTag(tagCtrl.text);
              if (!mounted) return;

              if (cow != null) {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => CattleDetailScreen(cattle: cow)),
                );
                _fetchSummary();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('No cow found with Ear-Tag "${tagCtrl.text.toUpperCase()}"'),
                    backgroundColor: Colors.red.shade700,
                  ),
                );
              }
            },
            child: const Text('Open Profile'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stats = _summaryData?['stats'] ?? {};
    final reminders = (_summaryData?['reminders'] as List<dynamic>?) ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text('app_name'.tr),
        actions: [
          const LanguageAppBarAction(),
          if (_canRegisterFarmer)
            IconButton(
              icon: const Icon(Icons.manage_accounts_outlined),
              tooltip: 'Registered Users & Farmers',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegisteredUsersScreen()),
                );
              },
            ),
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            tooltip: 'Quick Tag Lookup',
            onPressed: _showTagSearchDialog,
          ),

          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh Dashboard',
            onPressed: _fetchSummary,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              await AuthService().logout();
              if (!context.mounted) return;
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchSummary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Banner with Mother Cow & Small Calf Logo + Role & Unique ID
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      const MotherCalfLogo(size: 62),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${'namaste'.tr}, ${widget.userName}!',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: CattleCareTheme.dairyGreen.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${_formatRoleLabel(widget.userRole)}'
                                '${widget.userUniqueId.isNotEmpty ? ' • ID: ${widget.userUniqueId}' : ''}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: CattleCareTheme.dairyGreen,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Live KPI Summary Grid
              Text(
                'live_herd_overview'.tr,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              if (_isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24.0),
                    child: CircularProgressIndicator(color: CattleCareTheme.dairyGreen),
                  ),
                )
              else ...[
                Row(
                  children: [
                    _buildStatCard(
                      'total_herd'.tr,
                      '${stats['total_cattle'] ?? 0}',
                      Icons.format_list_numbered,
                      CattleCareTheme.dairyGreen,
                    ),
                    const SizedBox(width: 10),
                    _buildStatCard(
                      'active_cows'.tr,
                      '${stats['active_cattle'] ?? 0}',
                      Icons.check_circle_outline,
                      Colors.green.shade700,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _buildStatCard(
                      'vaccines_due'.tr,
                      '${stats['vaccinations_due'] ?? 0}',
                      Icons.vaccines_outlined,
                      Colors.orange.shade800,
                    ),
                    const SizedBox(width: 10),
                    _buildStatCard(
                      'pregnant'.tr,
                      '${stats['pregnant_cows'] ?? 0}',
                      Icons.favorite_outline,
                      Colors.purple.shade700,
                    ),
                    const SizedBox(width: 10),
                    _buildStatCard(
                      'in_treatment'.tr,
                      '${stats['under_treatment'] ?? 0}',
                      Icons.medical_services_outlined,
                      Colors.red.shade700,
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 20),

              // Quick Actions Row (Role-Aware)
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const CattleListScreen()),
                        );
                        _fetchSummary();
                      },
                      icon: const Icon(Icons.pets),
                      label: Text('view_cattle'.tr, textAlign: TextAlign.center),
                    ),
                  ),
                  if (_canAddCow) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final added = await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const AddCattleScreen()),
                          );
                          if (added == true) _fetchSummary();
                        },
                        icon: const Icon(Icons.add_circle_outline),
                        label: Text('add_cow'.tr, textAlign: TextAlign.center),
                      ),
                    ),
                  ],
                  if (_canRegisterFarmer) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _showRegisterFarmerDialog,
                        icon: const Icon(Icons.person_add_alt_1),
                        label: Text('add_farmer'.tr, textAlign: TextAlign.center),
                      ),
                    ),
                  ],
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _showTagSearchDialog,
                      icon: const Icon(Icons.qr_code_scanner),
                      label: Text('scan_tag'.tr),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: CattleCareTheme.dairyGreen,
                        side: const BorderSide(color: CattleCareTheme.dairyGreen),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
              if (_canRegisterFarmer) ...[
                const SizedBox(height: 14),
                Card(
                  elevation: 2,
                  color: CattleCareTheme.dairyGreen.withValues(alpha: 0.08),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: CattleCareTheme.dairyGreen.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.groups_outlined,
                          color: CattleCareTheme.dairyGreen,
                          size: 34,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'dairy_member_directory'.tr,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14.5,
                                  color: CattleCareTheme.dairyGreen,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'dairy_directory_sub'.tr,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const RegisteredUsersScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.arrow_forward, size: 16),
                          label: Text('view_users'.tr),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: CattleCareTheme.dairyGreen,
                            minimumSize: const Size(110, 38),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            textStyle: const TextStyle(fontSize: 12.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),

              // Automated Reminders & Alerts Feed (Vaccination, 70-85d Pregnancy Check, Calving)
              Row(
                children: [
                  const Icon(Icons.notifications_active_outlined, color: CattleCareTheme.dairyGreen),
                  const SizedBox(width: 8),
                  Text(
                    'scheduled_reminders'.tr,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (reminders.isEmpty && !_isLoading)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Row(
                      children: [
                        Icon(Icons.verified_outlined, color: Colors.green.shade600, size: 32),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'All vaccinations, 70–85 day pregnancy checks, and schedules are up to date!',
                            style: TextStyle(color: Colors.black87),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...reminders.map((r) => _buildReminderCard(r)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          child: Column(
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(height: 6),
              Text(
                value,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReminderCard(dynamic r) {
    final type = r['reminder_type']?.toString() ?? 'vaccination';
    final isVac = type == 'vaccination';
    final isPregCheck = type == 'pregnancy_check';

    final Color badgeColor = isPregCheck
        ? Colors.pink.shade700
        : (isVac ? Colors.orange.shade800 : Colors.purple.shade700);
    final IconData badgeIcon = isPregCheck
        ? Icons.notification_important_outlined
        : (isVac ? Icons.vaccines : Icons.child_friendly);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: badgeColor.withValues(alpha: 0.12),
          child: Icon(badgeIcon, color: badgeColor),
        ),
        title: Text(
          r['title'] ?? '',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        subtitle: Text('${r['description']}\nTarget Date: ${r['due_date']}'),
        isThreeLine: true,
        trailing: Chip(
          label: Text(
            '${r['days_remaining']}d',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ),
      ),
    );
  }
}