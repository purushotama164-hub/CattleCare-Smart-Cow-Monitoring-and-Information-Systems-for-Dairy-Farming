import 'package:flutter/material.dart';
import 'package:frontend/core/theme.dart';
import 'package:frontend/models/cattle_model.dart';
import 'package:frontend/screens/cattle/add_cattle_screen.dart';
import 'package:frontend/services/cattle_service.dart';
import 'package:frontend/screens/cattle/cattle_detail_screen.dart';

class CattleListScreen extends StatefulWidget {
  const CattleListScreen({super.key});

  @override
  State<CattleListScreen> createState() => _CattleListScreenState();
}

class _CattleListScreenState extends State<CattleListScreen> {
  final _cattleService = CattleService();
  final _searchController = TextEditingController();

  List<CattleModel> _cattleList = [];
  bool _isLoading = true;
  String _selectedStatus = 'all';

  @override
  void initState() {
    super.initState();
    _fetchCattle();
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
      setState(() {
        _cattleList = list;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading cattle: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cattle'),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by Tag ID, Name, or Breed...',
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
                _buildFilterChip('All', 'all'),
                const SizedBox(width: 8),
                _buildFilterChip('Active', 'active'),
                const SizedBox(width: 8),
                _buildFilterChip('Quarantined', 'quarantined'),
                const SizedBox(width: 8),
                _buildFilterChip('Sold', 'sold'),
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
                            Icon(Icons.pets, size: 64, color: Colors.grey.shade400),
                            const SizedBox(height: 12),
                            Text(
                              'No cattle records found',
                              style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: () async {
                                final added = await Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const AddCattleScreen()),
                                );
                                if (added == true) _fetchCattle();
                              },
                              icon: const Icon(Icons.add),
                              label: const Text('Add Your First Cow'),
                            ),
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
      floatingActionButton: FloatingActionButton.extended(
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
        label: const Text('Add Cow'),
      ),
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
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CattleDetailScreen(cattle: cow),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: CattleCareTheme.dairyGreen.withValues(alpha: 0.12),
                child: const Icon(Icons.pets, color: CattleCareTheme.dairyGreen, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          cow.name ?? 'Cow (${cow.tagId})',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        _buildStatusBadge(cow.status),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tag ID: ${cow.tagId}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: CattleCareTheme.dairyGreen,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Breed: ${cow.breed} • Gender: ${cow.gender.toUpperCase()}',
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                    ),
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
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}