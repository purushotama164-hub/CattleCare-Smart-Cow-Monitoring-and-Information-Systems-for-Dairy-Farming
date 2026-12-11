import 'package:flutter/material.dart';
import 'package:frontend/core/app_translations.dart';
import 'package:frontend/core/theme.dart';
import 'package:frontend/services/auth_service.dart';
import 'package:frontend/widgets/language_switch_button.dart';

class RegisteredUsersScreen extends StatefulWidget {
  const RegisteredUsersScreen({super.key});

  @override
  State<RegisteredUsersScreen> createState() => _RegisteredUsersScreenState();
}

class _RegisteredUsersScreenState extends State<RegisteredUsersScreen> {
  final _authService = AuthService();
  bool _isLoading = true;
  String _selectedRoleFilter = 'all';
  String _searchQuery = '';
  final _searchController = TextEditingController();

  Map<String, dynamic> _stats = {};
  List<dynamic> _users = [];

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchUsers() async {
    setState(() => _isLoading = true);
    final res = await _authService.getUsersDirectory();
    if (!mounted) return;

    if (res['success'] == true) {
      final data = res['data'] as Map<String, dynamic>;
      setState(() {
        _stats = (data['stats'] as Map<String, dynamic>?) ?? {};
        _users = (data['users'] as List<dynamic>?) ?? [];
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message'] ?? 'directory_load_failed'.tr),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  List<dynamic> get _filteredUsers {
    return _users.where((user) {
      final role = (user['role'] ?? '').toString().toLowerCase();
      final name = (user['full_name'] ?? '').toString().toLowerCase();
      final email = (user['email'] ?? '').toString().toLowerCase();
      final uid = (user['unique_id'] ?? '').toString().toLowerCase();
      final farm = (user['farm_name'] ?? '').toString().toLowerCase();

      final matchesRole = _selectedRoleFilter == 'all' || role == _selectedRoleFilter;
      final q = _searchQuery.toLowerCase().trim();
      final matchesSearch = q.isEmpty ||
          name.contains(q) ||
          email.contains(q) ||
          uid.contains(q) ||
          farm.contains(q);

      return matchesRole && matchesSearch;
    }).toList();
  }

  Color _getRoleColor(String role) {
    switch (role.toLowerCase()) {
      case 'farmer':
        return Colors.green.shade700;
      case 'field_worker':
        return Colors.teal.shade700;
      case 'veterinarian':
        return Colors.blue.shade700;
      case 'insurance_agent':
        return Colors.deepPurple.shade700;
      case 'dairy_person':
        return CattleCareTheme.dairyGreen;
      case 'admin':
        return Colors.red.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  String _formatRoleLabel(String role) {
    return AppTranslations.translateRole(role);
  }

  // Edit Farmer Details Dialog (Dairy People Exclusive)
  void _showEditFarmerDialog(Map<String, dynamic> farmer) {
    final formKey = GlobalKey<FormState>();
    final farmerId = farmer['id'] as int;
    final nameCtrl = TextEditingController(text: farmer['full_name'] ?? '');
    final phoneCtrl = TextEditingController(text: farmer['phone_number'] ?? '');
    final emailCtrl = TextEditingController(text: farmer['email'] ?? '');
    final farmNameCtrl = TextEditingController(text: farmer['farm_name'] ?? '');
    final farmLocCtrl = TextEditingController(text: farmer['farm_location'] ?? '');
    final passCtrl = TextEditingController();
    bool isActive = farmer['is_active'] ?? true;
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.edit_note, color: CattleCareTheme.dairyGreen),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${'edit_farmer_title'.tr}: ${farmer['unique_id'] ?? ''}',
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: CattleCareTheme.dairyGreen.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${'permanent_uid_label'.tr}: ${farmer['unique_id'] ?? 'na'.tr} (${'permanent_word'.tr})',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                        color: CattleCareTheme.dairyGreen,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: 'farmer_full_name_req'.tr,
                      prefixIcon: const Icon(Icons.person_outline),
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'required_field'.tr : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: phoneCtrl,
                    decoration: InputDecoration(
                      labelText: 'phone_number'.tr,
                      prefixIcon: const Icon(Icons.phone_outlined),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: emailCtrl,
                    decoration: InputDecoration(
                      labelText: 'email_address_req'.tr,
                      prefixIcon: const Icon(Icons.email_outlined),
                    ),
                    validator: (v) =>
                        v == null || !v.contains('@') ? 'valid_email'.tr : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: farmNameCtrl,
                    decoration: InputDecoration(
                      labelText: 'dairy_farm_name'.tr,
                      prefixIcon: const Icon(Icons.agriculture_outlined),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: farmLocCtrl,
                    decoration: InputDecoration(
                      labelText: 'farm_location_sector'.tr,
                      prefixIcon: const Icon(Icons.location_on_outlined),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: passCtrl,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'reset_password_opt'.tr,
                      prefixIcon: const Icon(Icons.lock_reset),
                    ),
                    validator: (v) {
                      if (v != null && v.isNotEmpty && v.length < 6) {
                        return 'password_min6_err'.tr;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        '${'account_status'.tr}:',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const Spacer(),
                      Switch(
                        value: isActive,
                        activeThumbColor: CattleCareTheme.dairyGreen,
                        activeTrackColor: CattleCareTheme.dairyGreen.withValues(alpha: 0.5),
                        onChanged: (val) {
                          setDialogState(() => isActive = val);
                        },
                      ),
                      Text(
                        isActive ? 'active'.tr : 'inactive'.tr,
                        style: TextStyle(
                          color: isActive ? Colors.green.shade700 : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(ctx),
              child: Text('cancel'.tr),
            ),
            ElevatedButton(
              onPressed: isSaving
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setDialogState(() => isSaving = true);

                      final res = await _authService.updateFarmerDetails(
                        farmerId: farmerId,
                        fullName: nameCtrl.text,
                        phoneNumber: phoneCtrl.text,
                        email: emailCtrl.text,
                        farmName: farmNameCtrl.text,
                        farmLocation: farmLocCtrl.text,
                        isActive: isActive,
                        newPassword: passCtrl.text.isNotEmpty ? passCtrl.text : null,
                      );

                      setDialogState(() => isSaving = false);
                      if (!ctx.mounted) return;
                      Navigator.pop(ctx);

                      if (!mounted) return;
                      if (res['success'] == true) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${farmer['unique_id']} - ${'farmer_updated_ok'.tr}',
                            ),
                            backgroundColor: CattleCareTheme.dairyGreen,
                          ),
                        );
                        _fetchUsers();
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(res['message'] ?? 'directory_load_failed'.tr),
                            backgroundColor: Colors.red.shade700,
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
                  : Text('save_changes'.tr),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, int count, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                title,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppTranslations.currentLocale,
      builder: (context, _, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text('registered_users_title'.tr),
            actions: [
              const LanguageAppBarAction(),
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'refresh'.tr,
                onPressed: _fetchUsers,
              ),
            ],
          ),
          body: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: CattleCareTheme.dairyGreen),
                )
              : RefreshIndicator(
                  onRefresh: _fetchUsers,
                  child: Column(
                    children: [
                      // Analytics Overview Bar
                      Container(
                        color: Colors.grey.shade50,
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildSummaryCard(
                                'total_users'.tr,
                                _stats['total_users'] ?? 0,
                                Icons.groups,
                                CattleCareTheme.dairyGreen,
                              ),
                              const SizedBox(width: 8),
                              _buildSummaryCard(
                                'farmers_word'.tr,
                                _stats['farmers_count'] ?? 0,
                                Icons.agriculture,
                                Colors.green.shade700,
                              ),
                              const SizedBox(width: 8),
                              _buildSummaryCard(
                                'role_field_worker'.tr,
                                _stats['field_workers_count'] ?? 0,
                                Icons.engineering,
                                Colors.teal.shade700,
                              ),
                              const SizedBox(width: 8),
                              _buildSummaryCard(
                                'role_veterinarian'.tr,
                                _stats['veterinarians_count'] ?? 0,
                                Icons.medical_services,
                                Colors.blue.shade700,
                              ),
                              const SizedBox(width: 8),
                              _buildSummaryCard(
                                'role_insurance_agent'.tr,
                                _stats['insurance_agents_count'] ?? 0,
                                Icons.security,
                                Colors.deepPurple.shade700,
                              ),
                              const SizedBox(width: 8),
                              _buildSummaryCard(
                                'role_dairy_person'.tr,
                                _stats['dairy_people_count'] ?? 0,
                                Icons.local_shipping,
                                CattleCareTheme.dairyGreen,
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Search and Role Filter
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'search_users_hint'.tr,
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _searchQuery.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() => _searchQuery = '');
                                    },
                                  )
                                : null,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 0,
                              horizontal: 12,
                            ),
                          ),
                          onChanged: (val) => setState(() => _searchQuery = val),
                        ),
                      ),

                      // Role Filter Chips
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: Row(
                          children: [
                            ChoiceChip(
                              label: Text('${'all'.tr} (${_users.length})'),
                              selected: _selectedRoleFilter == 'all',
                              onSelected: (_) =>
                                  setState(() => _selectedRoleFilter = 'all'),
                            ),
                            const SizedBox(width: 6),
                            ChoiceChip(
                              label: Text('${'farmers_word'.tr} (${_stats['farmers_count'] ?? 0})'),
                              selected: _selectedRoleFilter == 'farmer',
                              onSelected: (_) =>
                                  setState(() => _selectedRoleFilter = 'farmer'),
                            ),
                            const SizedBox(width: 6),
                            ChoiceChip(
                              label: Text('${'role_field_worker'.tr} (${_stats['field_workers_count'] ?? 0})'),
                              selected: _selectedRoleFilter == 'field_worker',
                              onSelected: (_) =>
                                  setState(() => _selectedRoleFilter = 'field_worker'),
                            ),
                            const SizedBox(width: 6),
                            ChoiceChip(
                              label: Text('${'role_veterinarian'.tr} (${_stats['veterinarians_count'] ?? 0})'),
                              selected: _selectedRoleFilter == 'veterinarian',
                              onSelected: (_) =>
                                  setState(() => _selectedRoleFilter = 'veterinarian'),
                            ),
                            const SizedBox(width: 6),
                            ChoiceChip(
                              label: Text('${'role_insurance_agent'.tr} (${_stats['insurance_agents_count'] ?? 0})'),
                              selected: _selectedRoleFilter == 'insurance_agent',
                              onSelected: (_) =>
                                  setState(() => _selectedRoleFilter = 'insurance_agent'),
                            ),
                            const SizedBox(width: 6),
                            ChoiceChip(
                              label: Text('${'role_dairy_person'.tr} (${_stats['dairy_people_count'] ?? 0})'),
                              selected: _selectedRoleFilter == 'dairy_person',
                              onSelected: (_) =>
                                  setState(() => _selectedRoleFilter = 'dairy_person'),
                            ),
                          ],
                        ),
                      ),

                      // Users Directory List
                      Expanded(
                        child: _filteredUsers.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.person_search, size: 54, color: Colors.grey.shade400),
                                    const SizedBox(height: 10),
                                    Text(
                                      'no_users_found'.tr,
                                      style: TextStyle(color: Colors.grey.shade600),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.all(16),
                                itemCount: _filteredUsers.length,
                                separatorBuilder: (context, index) => const SizedBox(height: 10),
                                itemBuilder: (context, index) {
                                  final u = _filteredUsers[index] as Map<String, dynamic>;
                                  final role = (u['role'] ?? '').toString();
                                  final isFarmer = role == 'farmer';
                                  final roleColor = _getRoleColor(role);
                                  final isActive = u['is_active'] ?? true;

                                  return Card(
                                    elevation: 1.5,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      side: BorderSide(
                                        color: roleColor.withValues(alpha: 0.25),
                                      ),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(14),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          // Top Header Row
                                          Row(
                                            children: [
                                              CircleAvatar(
                                                backgroundColor: roleColor,
                                                radius: 20,
                                                child: Text(
                                                  (u['full_name'] ?? 'U').toString().substring(0, 1).toUpperCase(),
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 16,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        Expanded(
                                                          child: Text(
                                                            u['full_name'] ?? 'na'.tr,
                                                            style: const TextStyle(
                                                              fontSize: 16,
                                                              fontWeight: FontWeight.bold,
                                                            ),
                                                          ),
                                                        ),
                                                        Container(
                                                          padding: const EdgeInsets.symmetric(
                                                            horizontal: 8,
                                                            vertical: 3,
                                                          ),
                                                          decoration: BoxDecoration(
                                                            color: roleColor.withValues(alpha: 0.12),
                                                            borderRadius: BorderRadius.circular(6),
                                                          ),
                                                          child: Text(
                                                            u['unique_id'] ?? 'na'.tr,
                                                            style: TextStyle(
                                                              color: roleColor,
                                                              fontWeight: FontWeight.bold,
                                                              fontSize: 12,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    const SizedBox(height: 2),
                                                    Row(
                                                      children: [
                                                        Text(
                                                          _formatRoleLabel(role),
                                                          style: TextStyle(
                                                            color: roleColor,
                                                            fontWeight: FontWeight.w600,
                                                            fontSize: 12,
                                                          ),
                                                        ),
                                                        const SizedBox(width: 8),
                                                        Icon(
                                                          isActive ? Icons.check_circle : Icons.cancel,
                                                          size: 13,
                                                          color: isActive ? Colors.green : Colors.red,
                                                        ),
                                                        const SizedBox(width: 3),
                                                        Text(
                                                          isActive ? 'active'.tr : 'inactive'.tr,
                                                          style: TextStyle(
                                                            fontSize: 11,
                                                            color: isActive ? Colors.green.shade800 : Colors.red,
                                                            fontWeight: FontWeight.w500,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                          const Divider(height: 18),

                                          // Contact and Profile Info
                                          Row(
                                            children: [
                                              const Icon(Icons.email_outlined, size: 15, color: Colors.grey),
                                              const SizedBox(width: 6),
                                              Expanded(
                                                child: Text(
                                                  u['email'] ?? 'na'.tr,
                                                  style: TextStyle(fontSize: 13, color: Colors.grey.shade800),
                                                ),
                                              ),
                                            ],
                                          ),
                                          if (u['phone_number'] != null && u['phone_number'].toString().isNotEmpty) ...[
                                            const SizedBox(height: 4),
                                            Row(
                                              children: [
                                                const Icon(Icons.phone_outlined, size: 15, color: Colors.grey),
                                                const SizedBox(width: 6),
                                                Text(
                                                  u['phone_number'],
                                                  style: TextStyle(fontSize: 13, color: Colors.grey.shade800),
                                                ),
                                              ],
                                            ),
                                          ],

                                          // Farmer Specific Details
                                          if (isFarmer) ...[
                                            const SizedBox(height: 8),
                                            Container(
                                              padding: const EdgeInsets.all(10),
                                              decoration: BoxDecoration(
                                                color: Colors.green.shade50,
                                                borderRadius: BorderRadius.circular(8),
                                                border: Border.all(color: Colors.green.shade200),
                                              ),
                                              child: Row(
                                                children: [
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text(
                                                          '${'dairy_farm_name'.tr}: ${u['farm_name'] ?? 'registered_dairy_farm'.tr}',
                                                          style: TextStyle(
                                                            fontWeight: FontWeight.bold,
                                                            fontSize: 12.5,
                                                            color: Colors.green.shade900,
                                                          ),
                                                        ),
                                                        if (u['farm_location'] != null)
                                                          Text(
                                                            '${'farm_location_sector'.tr}: ${u['farm_location']}',
                                                            style: TextStyle(
                                                              fontSize: 11.5,
                                                              color: Colors.green.shade800,
                                                            ),
                                                          ),
                                                      ],
                                                    ),
                                                  ),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                    decoration: BoxDecoration(
                                                      color: Colors.white,
                                                      borderRadius: BorderRadius.circular(6),
                                                    ),
                                                    child: Text(
                                                      '${u['cattle_count'] ?? 0} ${'cow_prefix'.tr}',
                                                      style: TextStyle(
                                                        fontWeight: FontWeight.bold,
                                                        fontSize: 12,
                                                        color: Colors.green.shade900,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),

                                            // Action Button: Edit Farmer Details
                                            const SizedBox(height: 10),
                                            Align(
                                              alignment: Alignment.centerRight,
                                              child: ElevatedButton.icon(
                                                onPressed: () => _showEditFarmerDialog(u),
                                                icon: const Icon(Icons.edit, size: 16),
                                                label: Text('edit_farmer_title'.tr),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: CattleCareTheme.dairyGreen,
                                                  minimumSize: const Size(0, 36),
                                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                                  textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
