import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:frontend/core/theme.dart';
import 'package:frontend/models/cattle_model.dart';
import 'package:frontend/services/cattle_service.dart';
import 'package:qr_flutter/qr_flutter.dart';

class HealthCertificateScreen extends StatefulWidget {
  final CattleModel cattle;
  const HealthCertificateScreen({super.key, required this.cattle});

  @override
  State<HealthCertificateScreen> createState() =>
      _HealthCertificateScreenState();
}

class _HealthCertificateScreenState extends State<HealthCertificateScreen> {
  final _cattleService = CattleService();
  Map<String, dynamic>? _cert;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCertificate();
  }

  Future<void> _loadCertificate() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final data = await _cattleService.getHealthCertificate(widget.cattle.id);
    if (!mounted) return;
    setState(() {
      _cert = data;
      _isLoading = false;
      if (data == null) {
        _error = 'Unable to generate health certificate. Please check server connection.';
      }
    });
  }

  String _buildPlainTextCertificate(Map<String, dynamic> cert) {
    final cow = widget.cattle;
    final buffer = StringBuffer();
    buffer.writeln('================================================');
    buffer.writeln('   CATTLECARE DIGITAL HEALTH CERTIFICATE');
    buffer.writeln('================================================');
    buffer.writeln('Certificate ID : ${cert['certificate_id']}');
    buffer.writeln('Issue Date     : ${cert['issued_date']}');
    buffer.writeln('Farm Name      : ${cert['farm_name']}');
    buffer.writeln('Owner Name     : ${cert['owner_name']}');
    buffer.writeln('------------------------------------------------');
    buffer.writeln('CATTLE IDENTIFICATION');
    buffer.writeln('Ear-Tag ID     : ${cow.tagId}');
    buffer.writeln('Name           : ${cow.name ?? 'N/A'}');
    buffer.writeln('Breed          : ${cow.breed}');
    buffer.writeln('Gender         : ${cow.gender.toUpperCase()}');
    buffer.writeln('Current Status : ${cow.status.toUpperCase()}');
    buffer.writeln('Date of Birth  : ${cow.dateOfBirth ?? 'Not recorded'}');
    buffer.writeln('Shed / Stall   : ${cow.locationOrShed ?? 'General Herd'}');
    buffer.writeln('------------------------------------------------');
    buffer.writeln('IMMUNIZATION & CLINICAL SUMMARY');
    buffer.writeln('Total Vaccines : ${cert['total_vaccinations']}');
    buffer.writeln('Latest Vaccine : ${cert['latest_vaccine_name'] ?? 'None'} (${cert['latest_vaccine_date'] ?? '-'})');
    buffer.writeln('Next Due Date  : ${cert['next_vaccine_due_date'] ?? 'N/A'}');
    buffer.writeln('Health Records : ${cert['total_health_records']} (Active Treatments: ${cert['active_treatments_count']})');
    buffer.writeln('Pregnant       : ${cert['is_pregnant'] == true ? 'YES' : 'NO'}');
    if (cert['expected_calving_date'] != null) {
      buffer.writeln('Expected Calving: ${cert['expected_calving_date']}');
    }
    if (cert['active_insurance_policy'] != null) {
      buffer.writeln('Insurance Policy: ${cert['active_insurance_policy']} (${cert['insurance_provider'] ?? ''})');
    }
    buffer.writeln('AI Risk Triage : ${cert['ai_risk_level']} (${cert['ai_confidence_percentage']}% confidence)');
    buffer.writeln('------------------------------------------------');
    buffer.writeln(cert['certification_statement'] ?? '');
    buffer.writeln('================================================');
    return buffer.toString();
  }

  Future<void> _copyCertificateReport() async {
    if (_cert == null) return;
    final reportText = _buildPlainTextCertificate(_cert!);
    await Clipboard.setData(ClipboardData(text: reportText));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Health Certificate copied to clipboard for sharing/printing!'),
        backgroundColor: CattleCareTheme.dairyGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cow = widget.cattle;
    final qrPayload = jsonEncode({
      'app': 'CattleCare',
      'certificate_id': _cert?['certificate_id'] ?? 'CERT',
      'tag_id': cow.tagId,
      'breed': cow.breed,
      'status': cow.status,
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Digital Health Certificate'),
        actions: [
          if (_cert != null)
            IconButton(
              icon: const Icon(Icons.copy_all_outlined),
              tooltip: 'Copy / Export Certificate Text',
              onPressed: _copyCertificateReport,
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh Certificate',
            onPressed: _loadCertificate,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: CattleCareTheme.dairyGreen),
            )
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
                        const SizedBox(height: 12),
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 15),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _loadCertificate,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      // Certificate Card Container
                      Card(
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: const BorderSide(
                            color: CattleCareTheme.dairyGreen,
                            width: 1.8,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Certificate Header Banner
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: const BoxDecoration(
                                color: CattleCareTheme.dairyGreen,
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(12),
                                ),
                              ),
                              child: Column(
                                children: [
                                  const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.verified, color: Colors.white, size: 26),
                                      SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          'CATTLECARE HEALTH CERTIFICATE',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 0.6,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Certificate No: ${_cert!['certificate_id']}  •  Issued: ${_cert!['issued_date']}',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Cow Identity + QR Row
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              cow.name ?? 'Cow ${cow.tagId}',
                                              style: const TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Ear-Tag ID: ${cow.tagId}',
                                              style: const TextStyle(
                                                color: CattleCareTheme.dairyGreen,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            _buildMetaLine('Breed', cow.breed),
                                            _buildMetaLine('Gender', cow.gender.toUpperCase()),
                                            _buildMetaLine('Status', cow.status.toUpperCase()),
                                            _buildMetaLine('DOB', cow.dateOfBirth ?? 'Not recorded'),
                                            _buildMetaLine('Shed', cow.locationOrShed ?? 'General Herd'),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          border: Border.all(color: Colors.grey.shade300),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: QrImageView(
                                          data: qrPayload,
                                          version: QrVersions.auto,
                                          size: 96.0,
                                          backgroundColor: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Divider(height: 24),

                                  // Farm & Owner Info
                                  const Text(
                                    'FARM & OWNERSHIP DETAILS',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: CattleCareTheme.dairyGreen,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  _buildMetaLine('Registered Farm', '${_cert!['farm_name']}'),
                                  _buildMetaLine('Owner / Custodian', '${_cert!['owner_name']}'),
                                  if (_cert!['active_insurance_policy'] != null)
                                    _buildMetaLine(
                                      'Insurance Policy',
                                      '${_cert!['active_insurance_policy']} (${_cert!['insurance_provider'] ?? 'Active'})',
                                    ),
                                  const Divider(height: 24),

                                  // AI Risk & Reproductive Status
                                  const Text(
                                    'CLINICAL & REPRODUCTIVE STATUS',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: CattleCareTheme.dairyGreen,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  _buildMetaLine(
                                    'AI Triage Assessment',
                                    '${_cert!['ai_risk_level']} (${_cert!['ai_confidence_percentage']}% confidence)',
                                  ),
                                  _buildMetaLine(
                                    'Active Treatments',
                                    '${_cert!['active_treatments_count']} ongoing (${_cert!['total_health_records']} total logs)',
                                  ),
                                  _buildMetaLine(
                                    'Pregnancy Status',
                                    _cert!['is_pregnant'] == true
                                        ? 'Pregnant (Expected Calving: ${_cert!['expected_calving_date'] ?? 'TBD'})'
                                        : 'Not Pregnant',
                                  ),
                                  const Divider(height: 24),

                                  // Vaccination Record Table
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'IMMUNIZATION & VACCINATION LOG',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: CattleCareTheme.dairyGreen,
                                        ),
                                      ),
                                      Text(
                                        'Total: ${_cert!['total_vaccinations']}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  if ((_cert!['vaccinations'] as List).isEmpty)
                                    const Text(
                                      'No vaccinations recorded yet.',
                                      style: TextStyle(fontSize: 13, color: Colors.grey),
                                    )
                                  else
                                    ...(_cert!['vaccinations'] as List).map((v) {
                                      return Container(
                                        margin: const EdgeInsets.only(bottom: 6),
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.green.withValues(alpha: 0.06),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                '${v['vaccine_name']}'
                                                '${v['batch_number'] != null ? ' (Batch: ${v['batch_number']})' : ''}',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ),
                                            Text(
                                              'Given: ${v['administered_date']}',
                                              style: const TextStyle(fontSize: 12),
                                            ),
                                          ],
                                        ),
                                      );
                                    }),

                                  const Divider(height: 24),

                                  // Certification Statement
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade100,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: Colors.grey.shade300),
                                    ),
                                    child: Text(
                                      '${_cert!['certification_statement']}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _copyCertificateReport,
                          icon: const Icon(Icons.share_outlined),
                          label: const Text('Export / Copy Certificate Report'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildMetaLine(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 125,
            child: Text(
              '$label:',
              style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
