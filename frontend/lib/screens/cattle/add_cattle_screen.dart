import 'package:flutter/material.dart';
import 'package:frontend/core/theme.dart';
import 'package:frontend/services/cattle_service.dart';
import 'package:frontend/widgets/mother_calf_logo.dart';

class AddCattleScreen extends StatefulWidget {
  const AddCattleScreen({super.key});

  @override
  State<AddCattleScreen> createState() => _AddCattleScreenState();
}

class _AddCattleScreenState extends State<AddCattleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tagController = TextEditingController();
  final _nameController = TextEditingController();
  final _ownerUidController = TextEditingController(text: 'FRM-001');
  final _dobController = TextEditingController();
  final _shedController = TextEditingController();
  final _notesController = TextEditingController();
  final _cattleService = CattleService();

  String _selectedBreed = 'Gir';
  String _selectedGender = 'female';
  String _selectedStatus = 'active';
  bool _isLoading = false;

  final List<String> _commonBreeds = [
    'Gir',
    'Sahiwal',
    'Red Sindhi',
    'Holstein Friesian (HF)',
    'Jersey',
    'Kankrej',
    'Tharparkar',
    'Murrah (Buffalo)',
    'Other Breed',
  ];

  @override
  void dispose() {
    _tagController.dispose();
    _nameController.dispose();
    _ownerUidController.dispose();
    _dobController.dispose();
    _shedController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 2)),
      firstDate: DateTime(2010),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _dobController.text =
            "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      });
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final result = await _cattleService.addCattle(
      tagId: _tagController.text,
      name: _nameController.text.isNotEmpty ? _nameController.text : null,
      breed: _selectedBreed,
      gender: _selectedGender,
      dateOfBirth: _dobController.text.isNotEmpty ? _dobController.text : null,
      farmId: 1,
      ownerUniqueId: _ownerUidController.text.isNotEmpty
          ? _ownerUidController.text
          : null,
      status: _selectedStatus,
      locationOrShed:
          _shedController.text.isNotEmpty ? _shedController.text : null,
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
    );

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cattle registered by Field Veterinary Personnel!'),
          backgroundColor: CattleCareTheme.dairyGreen,
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Failed to add cattle'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Register New Cattle (Field Vet)'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: MotherCalfLogo(size: 64)),
                const SizedBox(height: 12),

                // Unique Ear-Tag ID (Required)
                TextFormField(
                  controller: _tagController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Ear-Tag ID *',
                    hintText: 'e.g., CC-102 or IND-2026-001',
                    prefixIcon: Icon(Icons.qr_code_2),
                  ),
                  validator: (val) => val == null || val.trim().isEmpty
                      ? 'Ear-Tag ID is required'
                      : null,
                ),
                const SizedBox(height: 14),

                // Assigned Farmer Unique ID
                TextFormField(
                  controller: _ownerUidController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Assigned Farmer Unique ID',
                    hintText: 'e.g., FRM-001',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                ),
                const SizedBox(height: 14),

                // Cow Nickname (Optional)
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Name / Nickname (Optional)',
                    hintText: 'e.g., Lakshmi, Ganga',
                    prefixIcon: Icon(Icons.pets),
                  ),
                ),
                const SizedBox(height: 14),

                // Breed Selector
                DropdownButtonFormField<String>(
                  initialValue: _selectedBreed,
                  decoration: const InputDecoration(
                    labelText: 'Breed *',
                    prefixIcon: Icon(Icons.category),
                  ),
                  items: _commonBreeds
                      .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedBreed = val);
                  },
                ),
                const SizedBox(height: 14),

                // Gender & Status in a Row
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedGender,
                        decoration: const InputDecoration(
                          labelText: 'Gender',
                          prefixIcon: Icon(Icons.male),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'female',
                            child: Text('Female (Cow)'),
                          ),
                          DropdownMenuItem(
                            value: 'male',
                            child: Text('Male (Bull)'),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedGender = val);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedStatus,
                        decoration: const InputDecoration(
                          labelText: 'Status',
                          prefixIcon: Icon(Icons.info_outline),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'active', child: Text('Active')),
                          DropdownMenuItem(
                            value: 'quarantined',
                            child: Text('Quarantine'),
                          ),
                          DropdownMenuItem(value: 'sold', child: Text('Sold')),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedStatus = val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Date of Birth (DatePicker)
                TextFormField(
                  controller: _dobController,
                  readOnly: true,
                  onTap: _pickDate,
                  decoration: const InputDecoration(
                    labelText: 'Date of Birth (Optional)',
                    hintText: 'YYYY-MM-DD',
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                ),
                const SizedBox(height: 14),

                // Location / Shed
                TextFormField(
                  controller: _shedController,
                  decoration: const InputDecoration(
                    labelText: 'Shed / Location (Optional)',
                    hintText: 'e.g., Shed 1 - Stall 6',
                    prefixIcon: Icon(Icons.home_work_outlined),
                  ),
                ),
                const SizedBox(height: 14),

                // Notes
                TextFormField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Health / General Notes (Optional)',
                    prefixIcon: Icon(Icons.notes),
                  ),
                ),
                const SizedBox(height: 24),

                ElevatedButton(
                  onPressed: _isLoading ? null : _handleSubmit,
                  child: _isLoading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Save Cattle Record'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}