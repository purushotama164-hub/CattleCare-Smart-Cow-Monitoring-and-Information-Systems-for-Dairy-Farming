import 'package:flutter/material.dart';
import 'package:frontend/core/constants.dart';
import 'package:frontend/core/theme.dart';
import 'package:frontend/screens/auth/login_screen.dart';
//import 'package:frontend/screens/cattle/add_cattle_screen.dart';
import 'package:frontend/screens/cattle/cattle_detail_screen.dart';
import 'package:frontend/screens/cattle/cattle_list_screen.dart';
import 'package:frontend/services/auth_service.dart';
import 'package:frontend/services/cattle_service.dart';
import 'package:frontend/services/dashboard_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CattleCareApp());
}

class CattleCareApp extends StatelessWidget {
  const CattleCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appTitle,
      debugShowCheckedModeBanner: false,
      theme: CattleCareTheme.themeData,
      home: const AuthGate(),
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
  String _userName = 'Farmer';

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final loggedIn = await _authService.isLoggedIn();
    String name = 'Farmer';
    if (loggedIn) {
      name = await _authService.getUserName();
    }
    setState(() {
      _isLoggedIn = loggedIn;
      _userName = name;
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
      return MainDashboardScreen(userName: _userName);
    }

    return const LoginScreen();
  }
}

// Live CattleCare Main Dashboard
class MainDashboardScreen extends StatefulWidget {
  final String userName;
  const MainDashboardScreen({super.key, required this.userName});

  @override
  State<MainDashboardScreen> createState() => _MainDashboardScreenState();
}

class _MainDashboardScreenState extends State<MainDashboardScreen> {
  final _dashboardService = DashboardService();
  final _cattleService = CattleService();
  Map<String, dynamic>? _summaryData;
  bool _isLoading = true;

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

  // Quick Tag ID / QR Search Dialog (Phase 14)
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
          children: [
            TextField(
              controller: tagCtrl,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Enter Ear-Tag ID',
                hintText: 'e.g., CC-101 or 1111',
                prefixIcon: Icon(Icons.qr_code),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Enter tag ID or value from QR scanner to immediately open cattle profile.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final tag = tagCtrl.text.trim().toUpperCase();
              if (tag.isEmpty) return;
              Navigator.pop(ctx);

              final cow = await _cattleService.getCattleByTag(tag);
              if (cow != null && mounted) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => CattleDetailScreen(cattle: cow)),
                );
              } else if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('No cow found with Ear-Tag ID "$tag"'),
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
    final reminders = _summaryData?['reminders'] as List<dynamic>? ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('CattleCare Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            tooltip: 'Quick Tag / QR Lookup',
            onPressed: _showTagSearchDialog,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _fetchSummary,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              await AuthService().logout();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
              }
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: CattleCareTheme.dairyGreen))
          : RefreshIndicator(
              onRefresh: _fetchSummary,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Welcome Banner
                    Text(
                      'Welcome back, ${widget.userName}!',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Smart Cow Monitoring & Dairy Health',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                    ),
                    const SizedBox(height: 18),

                    // KPI Stats Grid
                    Row(
                      children: [
                        _buildStatCard(
                          'Total Cattle',
                          '${stats['total_cattle'] ?? 0}',
                          Icons.pets,
                          CattleCareTheme.dairyGreen,
                        ),
                        const SizedBox(width: 12),
                        _buildStatCard(
                          'Active Herd',
                          '${stats['active_cattle'] ?? 0}',
                          Icons.check_circle_outline,
                          Colors.teal,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _buildStatCard(
                          'Vaccines Due',
                          '${stats['vaccinations_due'] ?? 0}',
                          Icons.vaccines,
                          Colors.deepOrange,
                        ),
                        const SizedBox(width: 12),
                        _buildStatCard(
                          'Calving Expected',
                          '${stats['pregnant_cows'] ?? 0}',
                          Icons.favorite,
                          Colors.purple,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Quick Action Buttons
                    const Text(
                      'Quick Actions',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: CattleCareTheme.dairyGreen,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            icon: const Icon(Icons.list_alt),
                            label: const Text('View Cattle'),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const CattleListScreen()),
                              ).then((_) => _fetchSummary());
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: CattleCareTheme.dairyGreen,
                              side: const BorderSide(color: CattleCareTheme.dairyGreen, width: 1.5),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            icon: const Icon(Icons.qr_code_scanner),
                            label: const Text('Scan Tag'),
                            onPressed: _showTagSearchDialog,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Reminders & Upcoming Events Feed
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Reminders & Upcoming Events',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.orange.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${reminders.length} Active',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepOrange,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    if (reminders.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Center(
                            child: Column(
                              children: [
                                const Icon(Icons.done_all, color: Colors.green, size: 36),
                                const SizedBox(height: 8),
                                Text(
                                  'No urgent reminders! All vaccines and breeding up to date.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      ...reminders.map((rem) => _buildReminderCard(rem)),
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
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                  Icon(icon, color: color, size: 22),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                value,
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReminderCard(Map<String, dynamic> rem) {
    final isVaccine = rem['reminder_type'] == 'vaccination';
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isVaccine
              ? Colors.orange.withValues(alpha: 0.15)
              : Colors.purple.withValues(alpha: 0.15),
          child: Icon(
            isVaccine ? Icons.vaccines : Icons.favorite,
            color: isVaccine ? Colors.deepOrange : Colors.purple,
          ),
        ),
        title: Text(rem['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Text(rem['description'], style: const TextStyle(fontSize: 12)),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            'In ${rem['days_remaining']}d',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ),
      ),
    );
  }
}