import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:frontend/core/app_translations.dart';
import 'package:frontend/core/constants.dart';
import 'package:frontend/core/theme.dart';
import 'package:frontend/models/cattle_model.dart';
import 'package:frontend/models/records_model.dart';
import 'package:frontend/screens/cattle/health_certificate_screen.dart';
import 'package:frontend/services/auth_service.dart';
import 'package:frontend/services/cattle_service.dart';
import 'package:frontend/services/ml_service.dart';
import 'package:frontend/services/records_service.dart';
import 'package:frontend/widgets/language_switch_button.dart';
import 'package:frontend/widgets/mother_calf_logo.dart';
import 'package:qr_flutter/qr_flutter.dart';

class CattleDetailScreen extends StatefulWidget {
  final CattleModel cattle;
  const CattleDetailScreen({super.key, required this.cattle});

  @override
  State<CattleDetailScreen> createState() => _CattleDetailScreenState();
}

class _CattleDetailScreenState extends State<CattleDetailScreen> {
  final _authService = AuthService();
  final _cattleService = CattleService();
  final _recordsService = RecordsService();
  final _mlService = MLService();

  late CattleModel _cow;
  String _userRole = 'farmer';

  List<HealthRecordModel> _healthRecords = [];
  List<VaccinationModel> _vaccinations = [];
  List<BreedingRecordModel> _breedingRecords = [];
  List<InsurancePolicyModel> _insurancePolicies = [];
  List<CattleSaleModel> _salesHistory = [];
  List<TagReplacementModel> _tagHistory = [];
  bool _isLoading = true;

  Map<String, dynamic>? _mlPrediction;
  bool _isLoadingMl = true;

  bool get _isDairyPerson =>
      _userRole == 'dairy_person' || _userRole == 'admin';
  bool get _isInsurancePerson =>
      _userRole == 'insurance_agent' ||
      _userRole == 'dairy_person' ||
      _userRole == 'admin';
  bool get _canChangeEarTag =>
      _userRole == 'dairy_person' ||
      _userRole == 'field_worker' ||
      _userRole == 'admin';

  @override
  void initState() {
    super.initState();
    _cow = widget.cattle;
    _loadAllRecords();
  }

  Future<void> _loadAllRecords() async {
    setState(() {
      _isLoading = true;
      _isLoadingMl = true;
    });

    final role = await _authService.getUserRole();
    final refreshedCow = await _cattleService.getCattleById(_cow.id);
    final h = await _recordsService.getHealthRecords(_cow.id);
    final v = await _recordsService.getVaccinations(_cow.id);
    final b = await _recordsService.getBreedingRecords(_cow.id);
    final ins = await _recordsService.getInsurancePolicies(_cow.id);
    final sales = await _cattleService.getCattleSales(_cow.id);
    final tags = await _cattleService.getTagHistory(_cow.id);
    final ml = await _mlService.predictHealthRisk(_cow.id);

    if (mounted) {
      setState(() {
        _userRole = role;
        if (refreshedCow != null) _cow = refreshedCow;
        _healthRecords = h;
        _vaccinations = v;
        _breedingRecords = b;
        _insurancePolicies = ins;
        _salesHistory = sales;
        _tagHistory = tags;
        _mlPrediction = ml;
        _isLoading = false;
        _isLoadingMl = false;
      });
    }
  }

  // Edit Cattle Profile, Status & Dairy Valuation Dialog
  void _showEditCattleDialog(CattleModel cow) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: cow.name ?? '');
    final breedCtrl = TextEditingController(text: cow.breed);
    final dobCtrl = TextEditingController(text: cow.dateOfBirth ?? '');
    final shedCtrl = TextEditingController(text: cow.locationOrShed ?? '');
    final notesCtrl = TextEditingController(text: cow.notes ?? '');
    final valuationCtrl = TextEditingController(
      text: cow.valuationAmount != null ? cow.valuationAmount!.toStringAsFixed(0) : '',
    );

    String selectedGender = cow.gender.toLowerCase();
    if (selectedGender != 'female' && selectedGender != 'male') {
      selectedGender = 'female';
    }

    const validStatuses = [
      'active',
      'quarantined',
      'sold',
      'deceased',
    ];
    String selectedStatus = cow.status.toLowerCase();
    if (!validStatuses.contains(selectedStatus)) {
      selectedStatus = 'active';
    }

    bool isSaving = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.edit_note, color: CattleCareTheme.dairyGreen),
              const SizedBox(width: 8),
              Expanded(child: Text('Update Cow (${cow.tagId})')),
            ],
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_isDairyPerson) ...[
                    TextFormField(
                      controller: valuationCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Valuable Amount of Cow (₹) — Dairy People',
                        prefixIcon: Icon(Icons.currency_rupee),
                        hintText: 'e.g. 75000',
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Cow Name',
                      prefixIcon: Icon(Icons.pets_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: breedCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Breed *',
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().length < 2) ? 'Enter valid breed' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedStatus,
                    decoration: const InputDecoration(
                      labelText: 'Lifecycle Status *',
                      prefixIcon: Icon(Icons.flag_outlined),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'active', child: Text('Active')),
                      DropdownMenuItem(
                        value: 'quarantined',
                        child: Text('Quarantined / Isolation'),
                      ),
                      DropdownMenuItem(value: 'sold', child: Text('Sold')),
                      DropdownMenuItem(value: 'deceased', child: Text('Deceased')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() => selectedStatus = val);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedGender,
                    decoration: const InputDecoration(
                      labelText: 'Gender',
                      prefixIcon: Icon(Icons.wc_outlined),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'female', child: Text('Female')),
                      DropdownMenuItem(value: 'male', child: Text('Male')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() => selectedGender = val);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: dobCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Date of Birth (YYYY-MM-DD)',
                      prefixIcon: Icon(Icons.calendar_today_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: shedCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Shed / Stall Location',
                      prefixIcon: Icon(Icons.home_work_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: notesCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Notes',
                      prefixIcon: Icon(Icons.notes_outlined),
                    ),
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
                      final parsedValuation = _isDairyPerson &&
                              valuationCtrl.text.trim().isNotEmpty
                          ? double.tryParse(valuationCtrl.text.trim())
                          : null;

                      final res = await _cattleService.updateCattle(
                        cattleId: cow.id,
                        name: nameCtrl.text,
                        breed: breedCtrl.text,
                        gender: selectedGender,
                        dateOfBirth: dobCtrl.text,
                        status: selectedStatus,
                        locationOrShed: shedCtrl.text,
                        notes: notesCtrl.text,
                        valuationAmount: parsedValuation,
                      );
                      setDialogState(() => isSaving = false);

                      if (!mounted || !ctx.mounted) return;
                      if (res['success'] == true && res['data'] is CattleModel) {
                        Navigator.pop(ctx);
                        setState(() {
                          _cow = res['data'] as CattleModel;
                        });
                        _loadAllRecords();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Cow profile & valuation updated!'),
                            backgroundColor: CattleCareTheme.dairyGreen,
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(res['message']?.toString() ?? 'Update failed'),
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
                  : const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }

  // Sell Existing Cow & Store Sale Transaction Dialog
  void _showSellCattleDialog(CattleModel cow) {
    final formKey = GlobalKey<FormState>();
    final buyerNameCtrl = TextEditingController();
    final buyerContactCtrl = TextEditingController();
    final buyerUidCtrl = TextEditingController();
    final salePriceCtrl = TextEditingController(
      text: cow.valuationAmount != null ? cow.valuationAmount!.toStringAsFixed(0) : '',
    );
    final saleDateCtrl = TextEditingController(
      text: DateTime.now().toIso8601String().split('T')[0],
    );
    final notesCtrl = TextEditingController();
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.sell_outlined, color: CattleCareTheme.dairyGreen),
              const SizedBox(width: 8),
              Expanded(child: Text('Sell Cow (${cow.tagId})')),
            ],
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: buyerNameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Buyer Name *',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Enter buyer name' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: buyerContactCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Buyer Phone / Contact',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: buyerUidCtrl,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Buyer Farmer Unique ID (Optional, e.g. FRM-001)',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: salePriceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Sale Price (₹) *',
                      prefixIcon: Icon(Icons.currency_rupee),
                    ),
                    validator: (v) {
                      final p = double.tryParse(v ?? '');
                      if (p == null || p <= 0) return 'Enter valid sale price';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: saleDateCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Sale Date (YYYY-MM-DD) *',
                      prefixIcon: Icon(Icons.calendar_today_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: notesCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Sale Remarks / Notes',
                      prefixIcon: Icon(Icons.notes_outlined),
                    ),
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
            ElevatedButton.icon(
              onPressed: isSaving
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setDialogState(() => isSaving = true);
                      final res = await _cattleService.sellCattle(
                        cattleId: cow.id,
                        buyerName: buyerNameCtrl.text,
                        buyerContact: buyerContactCtrl.text,
                        buyerUniqueId: buyerUidCtrl.text,
                        salePrice: double.parse(salePriceCtrl.text.trim()),
                        saleDate: saleDateCtrl.text.trim(),
                        notes: notesCtrl.text,
                      );
                      setDialogState(() => isSaving = false);

                      if (!mounted || !ctx.mounted) return;
                      if (res['success'] == true) {
                        Navigator.pop(ctx);
                        await _loadAllRecords();
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Cow sold & sale record stored in database!'),
                            backgroundColor: CattleCareTheme.dairyGreen,
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(res['message']?.toString() ?? 'Sale failed'),
                            backgroundColor: Colors.redAccent,
                          ),
                        );
                      }
                    },
              icon: const Icon(Icons.sell, size: 18),
              label: const Text('Confirm Sale & Store Data'),
            ),
          ],
        ),
      ),
    );
  }

  void _showQrCodeDialog(CattleModel cow) {
    final qrPayload = jsonEncode({
      'app': 'CattleCare',
      'tag_id': cow.tagId,
      'name': cow.name,
      'breed': cow.breed,
    });

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.qr_code_2, color: CattleCareTheme.dairyGreen),
            const SizedBox(width: 8),
            Text('Ear-Tag QR: ${cow.tagId}'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: QrImageView(
                data: qrPayload,
                version: QrVersions.auto,
                size: 200.0,
                backgroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              cow.name != null ? '${cow.name} (${cow.breed})' : cow.breed,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 4),
            Text(
              'Ear-Tag ID: ${cow.tagId}',
              style: const TextStyle(
                color: CattleCareTheme.dairyGreen,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  // Replace Cow Ear Tag (Dairy People, Field Workers, Admin)
  void _showChangeEarTagDialog(CattleModel cow) {
    final formKey = GlobalKey<FormState>();
    final newTagCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    String selectedReason = 'Damaged / Broken';
    final reasons = [
      'Damaged / Broken',
      'Outdated / Illegible',
      'Lost / Fell Off',
      'Ear Infection / Defective',
      'Other',
    ];
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.swap_horiz, color: CattleCareTheme.dairyGreen),
              SizedBox(width: 8),
              Expanded(
                child: Text('Replace Ear Tag', style: TextStyle(fontSize: 18)),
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
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.tag, color: Colors.blueGrey, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Current Ear-Tag ID (Active)',
                                style: TextStyle(fontSize: 11, color: Colors.grey),
                              ),
                              Text(
                                cow.tagId,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: newTagCtrl,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'New Ear-Tag ID *',
                      hintText: 'e.g. CC-TAG-882',
                      prefixIcon: Icon(Icons.qr_code_scanner),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Please enter new Ear-Tag ID';
                      }
                      if (val.trim().toUpperCase() == cow.tagId.toUpperCase()) {
                        return 'Must be different from current tag';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: selectedReason,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Reason for Replacement *',
                      prefixIcon: Icon(Icons.report_problem_outlined),
                    ),
                    items: reasons
                        .map((r) => DropdownMenuItem(
                              value: r,
                              child: Text(r, overflow: TextOverflow.ellipsis),
                            ))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setDialogState(() => selectedReason = val);
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: notesCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Notes / Remarks (Optional)',
                      hintText: 'e.g. Tag snapped during cattle transport',
                      prefixIcon: Icon(Icons.note_alt_outlined),
                    ),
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
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(120, 40),
                backgroundColor: CattleCareTheme.dairyGreen,
              ),
              onPressed: isSaving
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setDialogState(() => isSaving = true);
                      final res = await _cattleService.changeEarTag(
                        cattleId: cow.id,
                        newTagId: newTagCtrl.text.trim().toUpperCase(),
                        reason: selectedReason,
                        notes: notesCtrl.text.trim(),
                      );
                      setDialogState(() => isSaving = false);
                      if (!mounted || !ctx.mounted) return;
                      if (res['success'] == true) {
                        Navigator.pop(ctx);
                        await _loadAllRecords();
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Ear tag replaced successfully with ${newTagCtrl.text.trim().toUpperCase()}!',
                            ),
                            backgroundColor: CattleCareTheme.dairyGreen,
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              res['message']?.toString() ?? 'Failed to replace ear tag',
                            ),
                            backgroundColor: Colors.redAccent,
                          ),
                        );
                      }
                    },
              child: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Save & Update Tag'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cow = _cow;

    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: Text(cow.name != null ? '${cow.name} (${cow.tagId})' : cow.tagId),
          actions: [
            const LanguageAppBarAction(),
            if (_canChangeEarTag)
              IconButton(
                icon: const Icon(Icons.swap_horiz),
                tooltip: 'Replace Ear Tag (Damaged / Outdated)',
                onPressed: () => _showChangeEarTagDialog(cow),
              ),
            IconButton(
              icon: const Icon(Icons.sell_outlined),
              tooltip: 'Sell Cow & Store Sale Data',
              onPressed: () => _showSellCattleDialog(cow),
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Update Cow & Valuation',
              onPressed: () => _showEditCattleDialog(cow),
            ),
            IconButton(
              icon: const Icon(Icons.verified_outlined),
              tooltip: 'Digital Health Certificate',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => HealthCertificateScreen(cattle: cow),
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.qr_code_2),
              tooltip: 'Generate Ear-Tag QR Code',
              onPressed: () => _showQrCodeDialog(cow),
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(icon: const Icon(Icons.info_outline), text: 'tab_overview'.tr),
              Tab(icon: const Icon(Icons.medical_services_outlined), text: 'tab_health'.tr),
              Tab(icon: const Icon(Icons.vaccines_outlined), text: 'tab_vaccines'.tr),
              Tab(icon: const Icon(Icons.favorite_outline), text: 'tab_breeding'.tr),
              Tab(icon: const Icon(Icons.shield_outlined), text: 'tab_insurance'.tr),
            ],
          ),
        ),
        body: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: CattleCareTheme.dairyGreen),
              )
            : TabBarView(
                children: [
                  _buildOverviewTab(cow),
                  _buildHealthTab(),
                  _buildVaccinesTab(),
                  _buildBreedingTab(),
                  _buildInsuranceTab(cow),
                ],
              ),
      ),
    );
  }

  void _showPhotoUploadDialog(CattleModel cow) {
    final urlController = TextEditingController(text: cow.imageUrl ?? '');
    String selectedUrl = cow.imageUrl ?? '';
    bool isSaving = false;
    bool isUploading = false;

    final sampleBreedPhotos = [
      {
        'breed': 'Gir Cow',
        'url':
            'https://images.unsplash.com/photo-1546445317-29f4545e9d53?w=800',
        'desc': 'Reddish brown, dome head, long pendulous ears'
      },
      {
        'breed': 'Sahiwal Cow',
        'url':
            'https://images.unsplash.com/photo-1570042225831-d98fa7577f1e?w=800',
        'desc': 'Reddish dun, dairy breed of Punjab / Rajasthan'
      },
      {
        'breed': 'Jersey Cow',
        'url':
            'https://images.unsplash.com/photo-1500595046743-cd271d694d30?w=800',
        'desc': 'Fawn-colored dairy cow, high butterfat yield'
      },
      {
        'breed': 'Holstein Friesian (HF)',
        'url':
            'https://images.unsplash.com/photo-1527153857715-3908f2ae5e81?w=800',
        'desc': 'Classic black & white markings, high milk yield'
      },
      {
        'breed': 'Kankrej / Zebu',
        'url':
            'https://images.unsplash.com/photo-1560493676-04071c5f467b?w=800',
        'desc': 'Silver grey, powerful horns, resilient dual-purpose'
      },
    ];

    Future<void> captureAndUpload(
        ImageSource source, StateSetter setDialogState, BuildContext ctx) async {
      try {
        final picker = ImagePicker();
        final picked = await picker.pickImage(
          source: source,
          imageQuality: 85,
          maxWidth: 1200,
        );
        if (picked == null) return;

        setDialogState(() => isUploading = true);
        final bytes = await picked.readAsBytes();
        final res = await _cattleService.uploadCattleImage(
          cattleId: cow.id,
          imageBytes: bytes,
          filename: picked.name,
        );
        setDialogState(() => isUploading = false);

        if (res['success'] == true) {
          if (ctx.mounted) Navigator.pop(ctx);
          _loadAllRecords();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Cow photo captured & uploaded successfully!'),
                backgroundColor: CattleCareTheme.dairyGreen,
              ),
            );
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content:
                    Text(res['message']?.toString() ?? 'Photo upload failed'),
                backgroundColor: Colors.redAccent,
              ),
            );
          }
        }
      } catch (e) {
        setDialogState(() => isUploading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Camera/Gallery error: $e'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.add_a_photo, color: CattleCareTheme.dairyGreen),
              const SizedBox(width: 8),
              Expanded(
                child: Text('Cow Identification Photo (${cow.tagId})',
                    style: const TextStyle(fontSize: 17)),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Take a photo using the camera, choose from gallery, or paste a reference URL.',
                  style: TextStyle(fontSize: 12.5),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: (isUploading || isSaving)
                            ? null
                            : () => captureAndUpload(
                                ImageSource.camera, setDialogState, ctx),
                        icon: isUploading
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.camera_alt, size: 18),
                        label: const Text('Open Camera',
                            style: TextStyle(fontSize: 12.5)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: (isUploading || isSaving)
                            ? null
                            : () => captureAndUpload(
                                ImageSource.gallery, setDialogState, ctx),
                        icon: const Icon(Icons.photo_library_outlined, size: 18),
                        label: const Text('Gallery',
                            style: TextStyle(fontSize: 12.5)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: CattleCareTheme.dairyGreen,
                          side: const BorderSide(
                              color: CattleCareTheme.dairyGreen),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (selectedUrl.isNotEmpty) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      selectedUrl.startsWith('http')
                          ? selectedUrl
                          : '${AppConstants.apiBaseUrl.replaceFirst('/api/v1', '')}$selectedUrl',
                      height: 140,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 140,
                        color: Colors.grey.shade200,
                        alignment: Alignment.center,
                        child: const Text('Unable to preview photo'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                TextField(
                  controller: urlController,
                  decoration: InputDecoration(
                    labelText: 'Photo URL / Image Link',
                    hintText: 'https://...',
                    prefixIcon: const Icon(Icons.link),
                    suffixIcon: urlController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              setDialogState(() {
                                urlController.clear();
                                selectedUrl = '';
                              });
                            },
                          )
                        : null,
                  ),
                  onChanged: (val) {
                    setDialogState(() => selectedUrl = val.trim());
                  },
                ),
                const SizedBox(height: 14),
                const Text(
                  'Or pick breed reference photo:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: sampleBreedPhotos.map((s) {
                    final isSel = selectedUrl == s['url'];
                    return ChoiceChip(
                      label: Text(s['breed']!),
                      selected: isSel,
                      selectedColor: CattleCareTheme.dairyGreen,
                      labelStyle: TextStyle(
                        color: isSel ? Colors.white : Colors.black87,
                        fontSize: 12,
                      ),
                      onSelected: (val) {
                        setDialogState(() {
                          selectedUrl = s['url']!;
                          urlController.text = s['url']!;
                        });
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: isSaving
                  ? null
                  : () async {
                      setDialogState(() => isSaving = true);
                      final result = await _cattleService.updateCattle(
                        cattleId: cow.id,
                        breed: cow.breed,
                        gender: cow.gender,
                        status: cow.status,
                        name: cow.name,
                        dateOfBirth: cow.dateOfBirth,
                        locationOrShed: cow.locationOrShed,
                        notes: cow.notes,
                        valuationAmount: cow.valuationAmount,
                        imageUrl: selectedUrl.trim(),
                      );
                      setDialogState(() => isSaving = false);
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (result['success'] == true) {
                        _loadAllRecords();
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                  'Cow photo updated for visual identification!'),
                              backgroundColor: CattleCareTheme.dairyGreen,
                            ),
                          );
                        }
                      } else {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(result['message'] ??
                                  'Failed to update photo'),
                              backgroundColor: Colors.red.shade700,
                            ),
                          );
                        }
                      }
                    },
              child: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2),
                    )
                  : const Text('Save Photo'),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- TAB 1: OVERVIEW ----------------
  Widget _buildOverviewTab(CattleModel cow) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Card(
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Cow Identification Photo Banner
                  Builder(
                    builder: (_) {
                      final fullImg =
                          cow.getFullImageUrl(AppConstants.apiBaseUrl);
                      if (fullImg != null && fullImg.isNotEmpty) {
                        return Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Image.network(
                                fullImg,
                                width: double.infinity,
                                height: 200,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const MotherCalfLogo(size: 74),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      Colors.black.withValues(alpha: 0.7),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  textStyle: const TextStyle(fontSize: 12),
                                ),
                                onPressed: () => _showPhotoUploadDialog(cow),
                                icon: const Icon(Icons.camera_alt, size: 14),
                                label: const Text('Change Photo'),
                              ),
                            ),
                          ],
                        );
                      }
                      return Column(
                        children: [
                          const MotherCalfLogo(size: 74),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: CattleCareTheme.dairyGreen,
                              side: const BorderSide(
                                  color: CattleCareTheme.dairyGreen),
                            ),
                            onPressed: () => _showPhotoUploadDialog(cow),
                            icon: const Icon(Icons.add_a_photo, size: 16),
                            label: const Text(
                                'Upload Cow Photo for Identification'),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  Text(
                    cow.name ?? 'Cow ${cow.tagId}',
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: CattleCareTheme.dairyGreen.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'EAR-TAG: ${cow.tagId}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: CattleCareTheme.dairyGreen,
                          ),
                        ),
                      ),
                      if (_canChangeEarTag) ...[
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () => _showChangeEarTagDialog(cow),
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.amber.shade100,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.amber.shade700, width: 0.8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.swap_horiz, size: 14, color: Colors.amber.shade900),
                                const SizedBox(width: 3),
                                Text(
                                  'Change Tag',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.amber.shade900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // AI Health Risk Decision Support Card
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.psychology, color: CattleCareTheme.dairyGreen),
                          SizedBox(width: 8),
                          Text(
                            'AI Health-Risk Triage',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      if (_mlPrediction != null)
                        _buildRiskBadge(_mlPrediction!['predicted_risk_level'] ?? 'Low Risk'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (_isLoadingMl)
                    const Center(
                      child: LinearProgressIndicator(color: CattleCareTheme.dairyGreen),
                    )
                  else if (_mlPrediction != null) ...[
                    Text(
                      'Model Confidence: ${_mlPrediction!['confidence_percentage']}%',
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Recommendations:',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    ...?(_mlPrediction!['veterinary_recommendations'] as List<dynamic>?)
                        ?.map(
                      (rec) => Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                            Expanded(
                              child: Text(rec.toString(), style: const TextStyle(fontSize: 12)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Core Cow Profile + Dairy Valuation Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _buildInfoRow('Breed', cow.breed),
                  const Divider(),
                  _buildInfoRow('Gender', cow.gender.toUpperCase()),
                  const Divider(),
                  _buildInfoRow('Status', cow.status.toUpperCase()),
                  const Divider(),
                  _buildInfoRow(
                    'Valuable Amount (Dairy)',
                    cow.valuationAmount != null
                        ? '₹${cow.valuationAmount!.toStringAsFixed(2)}'
                        : 'Not Valued Yet',
                  ),
                  const Divider(),
                  _buildInfoRow('Date of Birth', cow.dateOfBirth ?? 'Not recorded'),
                  const Divider(),
                  _buildInfoRow('Shed / Stall', cow.locationOrShed ?? 'General Herd'),
                  if (cow.notes != null) ...[
                    const Divider(),
                    _buildInfoRow('Notes', cow.notes!),
                  ],
                ],
              ),
            ),
          ),

          // Stored Sale Records Card (if sold or has sale history)
          if (_salesHistory.isNotEmpty || cow.lastSalePrice != null) ...[
            const SizedBox(height: 12),
            Card(
              color: Colors.blueGrey.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.receipt_long, color: Colors.blueGrey),
                        SizedBox(width: 8),
                        Text(
                          'Stored Cow Sale Record(s)',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.blueGrey,
                          ),
                        ),
                      ],
                    ),
                    const Divider(),
                    ..._salesHistory.map(
                      (s) => Padding(
                        padding: const EdgeInsets.only(bottom: 6.0),
                        child: Text(
                          '• Sold to ${s.buyerName}'
                          '${s.buyerUniqueId != null ? ' (${s.buyerUniqueId})' : ''}'
                          ' for ₹${s.salePrice.toStringAsFixed(2)} on ${s.saleDate}'
                          '${s.buyerContact != null ? ' • Ph: ${s.buyerContact}' : ''}',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          // Ear Tag Replacement History & Audit Trail Card
          const SizedBox(height: 12),
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(Icons.style_outlined, color: CattleCareTheme.dairyGreen),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                AppTranslations.currentLocale.value == 'kn'
                                    ? 'ಕಿವಿ ಟ್ಯಾಗ್ ಬದಲಾವಣೆ ಇತಿಹಾಸ'
                                    : 'Ear Tag Replacement History',
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_canChangeEarTag)
                        TextButton.icon(
                          onPressed: () => _showChangeEarTagDialog(cow),
                          icon: const Icon(Icons.add, size: 16),
                          label: Text(
                            AppTranslations.currentLocale.value == 'kn'
                                ? 'ಬದಲಾಯಿಸಿ'
                                : 'Replace',
                            style: const TextStyle(fontSize: 12),
                          ),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                    ],
                  ),
                  const Divider(),
                  if (_tagHistory.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6.0),
                      child: Row(
                        children: [
                          Icon(Icons.verified_outlined, size: 18, color: Colors.green.shade600),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Original Ear Tag (${cow.tagId}). No prior replacements recorded.',
                              style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._tagHistory.map((item) {
                      final dtStr = item.createdAt != null
                          ? '${item.createdAt!.year}-${item.createdAt!.month.toString().padLeft(2, '0')}-${item.createdAt!.day.toString().padLeft(2, '0')}'
                          : 'Recorded';
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.orange.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      item.oldTagId,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        decoration: TextDecoration.lineThrough,
                                        color: Colors.redAccent,
                                      ),
                                    ),
                                    const Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 6),
                                      child: Icon(Icons.arrow_forward, size: 14, color: Colors.black54),
                                    ),
                                    Text(
                                      item.newTagId,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: CattleCareTheme.dairyGreen,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.shade100,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    item.reason,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.orange.shade900,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Replaced on $dtStr${item.replacedByName != null ? ' by ${item.replacedByName} (${item.replacedByRole ?? 'Staff'})' : ''}',
                              style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                            ),
                            if (item.notes != null && item.notes!.trim().isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Remarks: ${item.notes}',
                                style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
                              ),
                            ],
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showEditCattleDialog(cow),
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(_isDairyPerson ? 'Edit / Valuation' : 'Edit Profile'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: CattleCareTheme.dairyGreen,
                    side: const BorderSide(color: CattleCareTheme.dairyGreen),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _showSellCattleDialog(cow),
                  icon: const Icon(Icons.sell_outlined),
                  label: const Text('Sell Cow'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal.shade700,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => HealthCertificateScreen(cattle: cow),
                  ),
                );
              },
              icon: const Icon(Icons.verified_outlined),
              label: const Text('View Digital Health Certificate'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRiskBadge(String level) {
    Color color;
    if (level.contains('High')) {
      color = Colors.red.shade700;
    } else if (level.contains('Moderate')) {
      color = Colors.orange.shade800;
    } else {
      color = Colors.green.shade700;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color),
      ),
      child: Text(
        level.toUpperCase(),
        style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11),
      ),
    );
  }

  // ---------------- TAB 2: HEALTH RECORDS ----------------
  Widget _buildHealthTab() {
    return Scaffold(
      body: _healthRecords.isEmpty
          ? const Center(child: Text('No clinical health records logged yet.'))
          : ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: _healthRecords.length,
              itemBuilder: (ctx, i) {
                final r = _healthRecords[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFFFEBEE),
                      child: Icon(Icons.healing, color: Colors.redAccent),
                    ),
                    title: Text(
                      r.diagnosis,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Date: ${r.recordDate}\n'
                      'Symptoms: ${r.symptoms ?? 'N/A'}\n'
                      'Treatment: ${r.treatment ?? 'N/A'} • Vet: ${r.vetName ?? 'N/A'}',
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: CattleCareTheme.dairyGreen,
        foregroundColor: Colors.white,
        onPressed: _showAddHealthDialog,
        icon: const Icon(Icons.add),
        label: const Text('Log Health Issue'),
      ),
    );
  }

  void _showAddHealthDialog() {
    final diagCtrl = TextEditingController();
    final sympCtrl = TextEditingController();
    final treatCtrl = TextEditingController();
    final vetCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log Clinical Health Record'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: diagCtrl,
                decoration: const InputDecoration(labelText: 'Diagnosis * (e.g. Mastitis)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: sympCtrl,
                decoration: const InputDecoration(labelText: 'Observed Symptoms'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: treatCtrl,
                decoration: const InputDecoration(labelText: 'Treatment / Medication'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: vetCtrl,
                decoration: const InputDecoration(labelText: 'Veterinarian Name'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (diagCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              await _recordsService.addHealthRecord(
                cattleId: _cow.id,
                diagnosis: diagCtrl.text,
                symptoms: sympCtrl.text,
                treatment: treatCtrl.text,
                vetName: vetCtrl.text,
              );
              _loadAllRecords();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // ---------------- TAB 3: VACCINATIONS ----------------
  Widget _buildVaccinesTab() {
    return Scaffold(
      body: _vaccinations.isEmpty
          ? const Center(child: Text('No vaccinations recorded for this cow.'))
          : ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: _vaccinations.length,
              itemBuilder: (ctx, i) {
                final v = _vaccinations[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFE8F5E9),
                      child: Icon(Icons.vaccines, color: CattleCareTheme.dairyGreen),
                    ),
                    title: Text(
                      v.vaccineName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Administered: ${v.administeredDate}\n'
                      'Next Due: ${v.nextDueDate ?? 'Not scheduled'} • Batch: ${v.batchNumber ?? 'N/A'}',
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: CattleCareTheme.dairyGreen,
        foregroundColor: Colors.white,
        onPressed: _showAddVaccineDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add Vaccine'),
      ),
    );
  }

  void _showAddVaccineDialog() {
    final nameCtrl = TextEditingController();
    final batchCtrl = TextEditingController();
    final dueCtrl = TextEditingController(
      text: DateTime.now()
          .add(const Duration(days: 180))
          .toIso8601String()
          .split('T')[0],
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Record Vaccination'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Vaccine Name * (e.g. FMD, Brucellosis)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: batchCtrl,
                decoration: const InputDecoration(labelText: 'Batch Number'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: dueCtrl,
                decoration: const InputDecoration(
                  labelText: 'Next Booster Due Date (YYYY-MM-DD)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              await _recordsService.addVaccination(
                cattleId: _cow.id,
                vaccineName: nameCtrl.text,
                administeredDate: DateTime.now().toIso8601String().split('T')[0],
                nextDueDate: dueCtrl.text.isNotEmpty ? dueCtrl.text : null,
                batchNumber: batchCtrl.text,
              );
              _loadAllRecords();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // ---------------- TAB 4: BREEDING & 70-85d PREGNANCY CHECK ----------------
  Widget _buildBreedingTab() {
    return Scaffold(
      body: _breedingRecords.isEmpty
          ? const Center(child: Text('No insemination or breeding records yet.'))
          : ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: _breedingRecords.length,
              itemBuilder: (ctx, i) {
                final b = _breedingRecords[i];
                final insemDate = DateTime.tryParse(b.inseminationDate);
                final confirmStart = insemDate != null
                    ? insemDate.add(const Duration(days: 70)).toIso8601String().split('T')[0]
                    : null;
                final confirmEnd = insemDate != null
                    ? insemDate.add(const Duration(days: 85)).toIso8601String().split('T')[0]
                    : null;
                final daysSince = insemDate != null
                    ? DateTime.now().difference(insemDate).inDays
                    : 0;
                final isDroppedExpectedDate =
                    b.expectedCalvingDate == null && b.calvingDate == null;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const CircleAvatar(
                              backgroundColor: Color(0xFFF3E5F5),
                              child: Icon(Icons.favorite, color: Colors.purple),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Insemination Date: ${b.inseminationDate}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            if (b.isPregnant == true)
                              Chip(
                                label: const Text(
                                  'PREGNANT',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                backgroundColor: Colors.purple.shade700,
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('Sire / Straw Details: ${b.sireDetails ?? 'Standard AI'}'),
                        if (isDroppedExpectedDate)
                          Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(
                              'Expected Calving Date: Dropped (Cow re-inseminated before calving — historical insemination date preserved)',
                              style: TextStyle(
                                fontSize: 12,
                                fontStyle: FontStyle.italic,
                                color: Colors.orange.shade900,
                              ),
                            ),
                          )
                        else ...[
                          Text(
                            'Expected Calving (~283d): ${b.expectedCalvingDate ?? 'Pending'}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Colors.purple,
                            ),
                          ),
                          if (confirmStart != null && confirmEnd != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 4.0),
                              child: Text(
                                '70–85 Day Pregnancy Check Window: $confirmStart to $confirmEnd '
                                '(Day $daysSince post-AI)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: (daysSince >= 70 && daysSince <= 85)
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: (daysSince >= 70 && daysSince <= 85)
                                      ? Colors.pink.shade800
                                      : Colors.grey.shade700,
                                ),
                              ),
                            ),
                          if (b.isPregnant != true && b.calvingDate == null) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                ElevatedButton.icon(
                                  onPressed: () async {
                                    await _recordsService.updateBreedingPregnancy(
                                      recordId: b.id,
                                      isPregnant: true,
                                    );
                                    _loadAllRecords();
                                  },
                                  icon: const Icon(Icons.check_circle_outline, size: 16),
                                  label: const Text('Confirm Pregnant (70–85d)'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.purple.shade700,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: CattleCareTheme.dairyGreen,
        foregroundColor: Colors.white,
        onPressed: _showAddBreedingDialog,
        icon: const Icon(Icons.add),
        label: const Text('Record Insemination'),
      ),
    );
  }

  void _showAddBreedingDialog() {
    final sireCtrl = TextEditingController();
    final dateCtrl = TextEditingController(
      text: DateTime.now().toIso8601String().split('T')[0],
    );
    final notesCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Record Insemination (AI)'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Note: Recording a new insemination before calving will automatically drop any older expected calving date while preserving the older insemination date.',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: dateCtrl,
                decoration: const InputDecoration(
                  labelText: 'Insemination Date (YYYY-MM-DD) *',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: sireCtrl,
                decoration: const InputDecoration(
                  labelText: 'Sire / Bull / Semen Straw Code',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: notesCtrl,
                decoration: const InputDecoration(labelText: 'Notes'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (dateCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              await _recordsService.addBreedingRecord(
                cattleId: _cow.id,
                inseminationDate: dateCtrl.text.trim(),
                sireDetails: sireCtrl.text,
                notes: notesCtrl.text,
              );
              _loadAllRecords();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // ---------------- TAB 5: INSURANCE (INSURANCE PEOPLE) ----------------
  Widget _buildInsuranceTab(CattleModel cow) {
    return Scaffold(
      body: _insurancePolicies.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: Text(
                  'No insurance policy recorded for this cow yet.\nInsurance People can add or update the cow\'s insurance amount.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: _insurancePolicies.length,
              itemBuilder: (ctx, i) {
                final pol = _insurancePolicies[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFE0F2F1),
                      child: Icon(Icons.shield, color: Colors.teal),
                    ),
                    title: Text(
                      'Insured Amount: ₹${pol.sumInsured.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: CattleCareTheme.dairyGreen,
                      ),
                    ),
                    subtitle: Text(
                      'Policy No: ${pol.policyNumber} (${pol.providerName})\n'
                      'Valid: ${pol.startDate} to ${pol.expiryDate}'
                      '${pol.premiumAmount != null ? ' • Premium: ₹${pol.premiumAmount!.toStringAsFixed(0)}' : ''}',
                    ),
                    isThreeLine: true,
                    trailing: _isInsurancePerson
                        ? IconButton(
                            icon: const Icon(Icons.edit_outlined),
                            tooltip: 'Update Insurance Amount',
                            onPressed: () => _showInsuranceDialog(existing: pol),
                          )
                        : null,
                  ),
                );
              },
            ),
      floatingActionButton: _isInsurancePerson
          ? FloatingActionButton.extended(
              backgroundColor: CattleCareTheme.dairyGreen,
              foregroundColor: Colors.white,
              onPressed: () => _showInsuranceDialog(),
              icon: const Icon(Icons.shield_outlined),
              label: const Text('Update Insurance Amount'),
            )
          : null,
    );
  }

  void _showInsuranceDialog({InsurancePolicyModel? existing}) {
    final providerCtrl = TextEditingController(
      text: existing?.providerName ?? 'National Livestock Insurance',
    );
    final policyCtrl = TextEditingController(
      text: existing?.policyNumber ?? 'POL-${_cow.tagId}',
    );
    final sumInsuredCtrl = TextEditingController(
      text: existing != null
          ? existing.sumInsured.toStringAsFixed(0)
          : (_cow.valuationAmount?.toStringAsFixed(0) ?? '65000'),
    );
    final premiumCtrl = TextEditingController(
      text: existing?.premiumAmount?.toStringAsFixed(0) ?? '2400',
    );
    final startCtrl = TextEditingController(
      text: existing?.startDate ?? DateTime.now().toIso8601String().split('T')[0],
    );
    final expiryCtrl = TextEditingController(
      text: existing?.expiryDate ??
          DateTime.now()
              .add(const Duration(days: 365))
              .toIso8601String()
              .split('T')[0],
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add / Update Cow Insurance Amount'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: providerCtrl,
                decoration: const InputDecoration(labelText: 'Insurance Company *'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: policyCtrl,
                decoration: const InputDecoration(labelText: 'Policy Number *'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: sumInsuredCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Insurance Coverage Amount (₹) *',
                  prefixIcon: Icon(Icons.currency_rupee),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: premiumCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Premium Amount (₹)',
                  prefixIcon: Icon(Icons.currency_rupee),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: startCtrl,
                decoration: const InputDecoration(labelText: 'Start Date (YYYY-MM-DD)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: expiryCtrl,
                decoration: const InputDecoration(labelText: 'Expiry Date (YYYY-MM-DD)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final sumVal = double.tryParse(sumInsuredCtrl.text.trim());
              if (sumVal == null || sumVal <= 0) return;
              Navigator.pop(ctx);
              final res = await _recordsService.addOrUpdateInsurance(
                cattleId: _cow.id,
                providerName: providerCtrl.text,
                policyNumber: policyCtrl.text,
                startDate: startCtrl.text.trim(),
                expiryDate: expiryCtrl.text.trim(),
                sumInsured: sumVal,
                premiumAmount: double.tryParse(premiumCtrl.text.trim()),
              );
              if (!mounted) return;
              if (res['success'] == true) {
                _loadAllRecords();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Cow insurance amount updated!'),
                    backgroundColor: CattleCareTheme.dairyGreen,
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(res['message']?.toString() ?? 'Failed'),
                    backgroundColor: Colors.redAccent,
                  ),
                );
              }
            },
            child: const Text('Save Insurance'),
          ),
        ],
      ),
    );
  }
}