import 'package:flutter/material.dart';
import 'package:frontend/core/app_translations.dart';
import 'package:frontend/core/constants.dart';
import 'package:frontend/core/theme.dart';
import 'package:frontend/models/cattle_model.dart';
import 'package:frontend/screens/cattle/add_cattle_screen.dart';
import 'package:frontend/screens/cattle/cattle_detail_screen.dart';
import 'package:frontend/services/auth_service.dart';
import 'package:frontend/services/cattle_service.dart';
import 'package:frontend/widgets/language_switch_button.dart';
import 'package:frontend/widgets/mother_calf_logo.dart';

class CattleListScreen extends StatefulWidget {
  const CattleListScreen({super.key});

  @override
  State<CattleListScreen> createState() => _CattleListScreenState();
}

class _CattleListScreenState extends State<CattleListScreen> {
  final _cattleService = CattleService();
  final _authService = AuthService();
  final _searchController = TextEditingController();

  List<CattleModel> _cattleList = [];
  bool _isLoading = true;
  String _selectedStatus = 'all';
  String _userRole = 'farmer';

  bool get _canAddCow =>
      _userRole == 'field_worker' ||
      _userRole == 'veterinarian' ||
      _userRole == 'admin';

  @override
  void initState() {
    super.initState();
    _initScreen();
  }

  Future<void> _initScreen() async {
    final role = await _authService.getUserRole();
    if (mounted) {
      setState(() => _userRole = role);
    }
    await _fetchCattle();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchCattle() async {
    setState(() => _isLoading = true);
    try {
      final list = await _cattleService.getCattle(
        search: _searchController.text,
        status: _selectedStatus,
      );
      if (mounted) {
        setState(() {
          _cattleList = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${'network_error'.tr}: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppTranslations.currentLocale,
      builder: (context, _, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text('cattle_directory_title'.tr),
            actions: [
              const LanguageAppBarAction(),
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'refresh'.tr,
                onPressed: _fetchCattle,
              ),
            ],
          ),
          body: Column(
            children: [
              // Search Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'search_cattle_hint'.tr,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _fetchCattle();
                            },
                          )
                        : null,
                  ),
                  onSubmitted: (_) => _fetchCattle(),
                ),
              ),

              // Filter Chips (All, Active, Quarantined, Sold)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Row(
                  children: [
                    _buildFilterChip('all'.tr, 'all'),
                    const SizedBox(width: 8),
                    _buildFilterChip('active'.tr, 'active'),
                    const SizedBox(width: 8),
                    _buildFilterChip('quarantined'.tr, 'quarantined'),
                    const SizedBox(width: 8),
                    _buildFilterChip('sold'.tr, 'sold'),
                  ],
                ),
              ),
              const Divider(height: 1),

              // Cattle List Content
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: CattleCareTheme.dairyGreen),
                      )
                    : _cattleList.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const MotherCalfLogo(size: 72),
                                const SizedBox(height: 12),
                                Text(
                                  'no_cattle_found'.tr,
                                  style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                                ),
                                if (_canAddCow) ...[
                                  const SizedBox(height: 16),
                                  ElevatedButton.icon(
                                    onPressed: () async {
                                      final added = await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => const AddCattleScreen(),
                                        ),
                                      );
                                      if (added == true) _fetchCattle();
                                    },
                                    icon: const Icon(Icons.add),
                                    label: Text('add_first_cow'.tr),
                                  ),
                                ],
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _fetchCattle,
                            child: ListView.builder(
                              padding: const EdgeInsets.all(12),
                              itemCount: _cattleList.length,
                              itemBuilder: (context, index) {
                                final cow = _cattleList[index];
                                return _buildCattleCard(cow);
                              },
                            ),
                          ),
              ),
            ],
          ),
          floatingActionButton: _canAddCow
              ? FloatingActionButton.extended(
                  backgroundColor: CattleCareTheme.dairyGreen,
                  foregroundColor: Colors.white,
                  onPressed: () async {
                    final added = await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AddCattleScreen()),
                    );
                    if (added == true) _fetchCattle();
                  },
                  icon: const Icon(Icons.add),
                  label: Text('add_cow_vet'.tr),
                )
              : null,
        );
      },
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _selectedStatus == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: CattleCareTheme.dairyGreen,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black87,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      onSelected: (selected) {
        if (selected) {
          setState(() => _selectedStatus = value);
          _fetchCattle();
        }
      },
    );
  }

  Widget _buildCattleCard(CattleModel cow) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CattleDetailScreen(cattle: cow),
            ),
          );
          _fetchCattle();
        },
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Builder(
                  builder: (_) {
                    final fullImg = cow.getFullImageUrl(AppConstants.apiBaseUrl);
                    if (fullImg != null && fullImg.isNotEmpty) {
                      return Image.network(
                        fullImg,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const MotherCalfLogo(size: 56),
                      );
                    }
                    return const MotherCalfLogo(size: 56);
                  },
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            cow.name ?? '${'cow_prefix'.tr} (${cow.tagId})',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        _buildStatusBadge(cow.status),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${'tag_id_label'.tr}: ${cow.tagId}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: CattleCareTheme.dairyGreen,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${'breed'.tr}: ${AppTranslations.translateBreed(cow.breed)} • ${'gender'.tr}: ${AppTranslations.translateGender(cow.gender)}',
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                    ),
                    if (cow.valuationAmount != null || cow.lastSalePrice != null) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          if (cow.valuationAmount != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.teal.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${'dairy_value_label'.tr}: ₹${cow.valuationAmount!.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.teal,
                                ),
                              ),
                            ),
                          if (cow.lastSalePrice != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.blueGrey.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${'sold_label'.tr}: ₹${cow.lastSalePrice!.toStringAsFixed(0)} (${cow.buyerName ?? 'buyer_label'.tr})',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blueGrey,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'active':
        color = Colors.green;
        break;
      case 'quarantined':
        color = Colors.orange;
        break;
      case 'sold':
        color = Colors.blueGrey;
        break;
      default:
        color = Colors.red;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        AppTranslations.translateStatus(status),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}