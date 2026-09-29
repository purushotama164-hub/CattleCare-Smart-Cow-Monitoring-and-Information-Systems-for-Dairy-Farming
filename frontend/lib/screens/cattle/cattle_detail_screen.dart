import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:frontend/core/theme.dart';
import 'package:frontend/models/cattle_model.dart';
import 'package:frontend/models/records_model.dart';
import 'package:frontend/services/records_service.dart';
import 'package:frontend/services/ml_service.dart';
import 'package:qr_flutter/qr_flutter.dart';

class CattleDetailScreen extends StatefulWidget {
  final CattleModel cattle;
  const CattleDetailScreen({super.key, required this.cattle});

  @override
  State<CattleDetailScreen> createState() => _CattleDetailScreenState();
}

class _CattleDetailScreenState extends State<CattleDetailScreen> {
  final _recordsService = RecordsService();
  final _mlService = MLService();

  List<HealthRecordModel> _healthRecords = [];
  List<VaccinationModel> _vaccinations = [];
  List<BreedingRecordModel> _breedingRecords = [];
  bool _isLoading = true;

  Map<String, dynamic>? _mlPrediction;
  bool _isLoadingMl = true;

  @override
  void initState() {
    super.initState();
    _loadAllRecords();
  }

  Future<void> _loadAllRecords() async {
    setState(() {
      _isLoading = true;
      _isLoadingMl = true;
    });

    final h = await _recordsService.getHealthRecords(widget.cattle.id);
    final v = await _recordsService.getVaccinations(widget.cattle.id);
    final b = await _recordsService.getBreedingRecords(widget.cattle.id);
    final ml = await _mlService.predictHealthRisk(widget.cattle.id);

    if (mounted) {
      setState(() {
        _healthRecords = h;
        _vaccinations = v;
        _breedingRecords = b;
        _mlPrediction = ml;
        _isLoading = false;
        _isLoadingMl = false;
      });
    }
  }

  // Safe QR Code Dialog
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
              style: const TextStyle(color: CattleCareTheme.dairyGreen, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            const Text(
              'Print and laminate this QR code to attach to the cow\'s ear-tag for quick veterinary inspection.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey),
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

  @override
  Widget build(BuildContext context) {
    final cow = widget.cattle;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(cow.name != null ? '${cow.name} (${cow.tagId})' : cow.tagId),
          actions: [
            IconButton(
              icon: const Icon(Icons.qr_code_2),
              tooltip: 'Generate Ear-Tag QR Code',
              onPressed: () => _showQrCodeDialog(cow),
            ),
          ],
          bottom: const TabBar(
            isScrollable: true,
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(icon: Icon(Icons.info_outline), text: 'Overview'),
              Tab(icon: Icon(Icons.medical_services_outlined), text: 'Health'),
              Tab(icon: Icon(Icons.vaccines_outlined), text: 'Vaccines'),
              Tab(icon: Icon(Icons.favorite_outline), text: 'Breeding'),
            ],
          ),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator(color: CattleCareTheme.dairyGreen))
            : TabBarView(
                children: [
                  _buildOverviewTab(cow),
                  _buildHealthTab(),
                  _buildVaccinesTab(),
                  _buildBreedingTab(),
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
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: CattleCareTheme.dairyGreen.withValues(alpha: 0.15),
                    child: const Icon(Icons.pets, size: 40, color: CattleCareTheme.dairyGreen),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    cow.name ?? 'Cow ${cow.tagId}',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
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
                    const Center(child: LinearProgressIndicator(color: CattleCareTheme.dairyGreen))
                  else if (_mlPrediction != null) ...[
                    Row(
                      children: [
                        Text(
                          'Model Confidence: ${_mlPrediction!['confidence_percentage']}%',
                          style: TextStyle(color: Colors.grey.shade700, fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text('Recommendations:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    ...?(_mlPrediction!['veterinary_recommendations'] as List<dynamic>?)?.map(
                      (rec) => Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                            Expanded(child: Text(rec.toString(), style: const TextStyle(fontSize: 12))),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.amber.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        _mlPrediction!['disclaimer'] ?? 'Decision Support Only',
                        style: TextStyle(fontSize: 11, color: Colors.brown.shade800, fontStyle: FontStyle.italic),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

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
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildRiskBadge(String level) {
    Color color;
    switch (level.toLowerCase()) {
      case 'high risk':
        color = Colors.red;
        break;
      case 'moderate risk':
        color = Colors.orange;
        break;
      default:
        color = Colors.green;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        level.toUpperCase(),
        style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }

  // ---------------- TAB 2: HEALTH ----------------
  Widget _buildHealthTab() {
    return Scaffold(
      body: _healthRecords.isEmpty
          ? _buildEmptyState('No health/disease records logged yet.')
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _healthRecords.length,
              itemBuilder: (context, i) {
                final rec = _healthRecords[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFFFEBEE),
                      child: Icon(Icons.healing, color: Colors.red),
                    ),
                    title: Text(rec.diagnosis, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (rec.symptoms != null) Text('Symptoms: ${rec.symptoms}'),
                        if (rec.treatment != null) Text('Treatment: ${rec.treatment}'),
                        Text('Date: ${rec.recordDate} • Vet: ${rec.vetName ?? "N/A"}'),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: CattleCareTheme.dairyGreen,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Log Health Record'),
        onPressed: _showAddHealthDialog,
      ),
    );
  }

  // ---------------- TAB 3: VACCINES ----------------
  Widget _buildVaccinesTab() {
    return Scaffold(
      body: _vaccinations.isEmpty
          ? _buildEmptyState('No vaccination records logged yet.')
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _vaccinations.length,
              itemBuilder: (context, i) {
                final vac = _vaccinations[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFE8F5E9),
                      child: Icon(Icons.vaccines, color: Colors.green),
                    ),
                    title: Text(vac.vaccineName, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Given: ${vac.administeredDate} • By: ${vac.administeredBy ?? "Vet"}'),
                        if (vac.batchNumber != null) Text('Batch: ${vac.batchNumber}'),
                        if (vac.nextDueDate != null)
                          Container(
                            margin: const EdgeInsets.only(top: 4),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.orange.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '🔔 Next Due: ${vac.nextDueDate}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.deepOrange,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: CattleCareTheme.dairyGreen,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Vaccine'),
        onPressed: _showAddVaccineDialog,
      ),
    );
  }

  // ---------------- TAB 4: BREEDING ----------------
  Widget _buildBreedingTab() {
    return Scaffold(
      body: _breedingRecords.isEmpty
          ? _buildEmptyState('No insemination or breeding records yet.')
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _breedingRecords.length,
              itemBuilder: (context, i) {
                final br = _breedingRecords[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFF3E5F5),
                      child: Icon(Icons.favorite, color: Colors.purple),
                    ),
                    title: Text(
                      'AI Date: ${br.inseminationDate}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Sire/Straw: ${br.sireDetails ?? "Standard"}'),
                        if (br.expectedCalvingDate != null)
                          Container(
                            margin: const EdgeInsets.only(top: 4),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.purple.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Expected Calving: ${br.expectedCalvingDate}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.purple,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: CattleCareTheme.dairyGreen,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Record Insemination'),
        onPressed: _showAddBreedingDialog,
      ),
    );
  }

  Widget _buildEmptyState(String msg) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 56, color: Colors.grey.shade400),
          const SizedBox(height: 8),
          Text(msg, style: TextStyle(color: Colors.grey.shade600)),
        ],
      ),
    );
  }

  // ---------------- MODAL FORMS ----------------
  void _showAddHealthDialog() {
    final diagCtrl = TextEditingController();
    final sympCtrl = TextEditingController();
    final treatCtrl = TextEditingController();
    final vetCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log Health Record'),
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
                decoration: const InputDecoration(labelText: 'Symptoms'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: treatCtrl,
                decoration: const InputDecoration(labelText: 'Treatment / Medicines'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: vetCtrl,
                decoration: const InputDecoration(labelText: 'Doctor / Vet Name'),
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
              final ok = await _recordsService.addHealthRecord(
                cattleId: widget.cattle.id,
                diagnosis: diagCtrl.text,
                symptoms: sympCtrl.text,
                treatment: treatCtrl.text,
                vetName: vetCtrl.text,
              );
              if (ok) _loadAllRecords();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showAddVaccineDialog() {
    final nameCtrl = TextEditingController(text: 'FMD (Foot & Mouth Disease)');
    final dueCtrl = TextEditingController();
    final batchCtrl = TextEditingController();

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
                decoration: const InputDecoration(labelText: 'Vaccine Name *'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: dueCtrl,
                decoration: const InputDecoration(
                  labelText: 'Next Due Date (YYYY-MM-DD)',
                  hintText: 'e.g. 2026-12-15',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: batchCtrl,
                decoration: const InputDecoration(labelText: 'Batch Number'),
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
              final today = DateTime.now().toIso8601String().split('T')[0];
              final ok = await _recordsService.addVaccination(
                cattleId: widget.cattle.id,
                vaccineName: nameCtrl.text,
                administeredDate: today,
                nextDueDate: dueCtrl.text.trim().isNotEmpty ? dueCtrl.text.trim() : null,
                batchNumber: batchCtrl.text,
              );
              if (ok) _loadAllRecords();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showAddBreedingDialog() {
    final strawCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Record Insemination (AI)'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: strawCtrl,
                decoration: const InputDecoration(labelText: 'Bull / Semen Straw Code'),
              ),
              const SizedBox(height: 8),
              const Text(
                'Note: Expected calving date (~283 days) will be calculated automatically.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final today = DateTime.now().toIso8601String().split('T')[0];
              final ok = await _recordsService.addBreedingRecord(
                cattleId: widget.cattle.id,
                inseminationDate: today,
                sireDetails: strawCtrl.text,
              );
              if (ok) _loadAllRecords();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}