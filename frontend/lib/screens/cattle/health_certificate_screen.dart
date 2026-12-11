import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:frontend/core/app_translations.dart';
import 'package:frontend/core/theme.dart';
import 'package:frontend/models/cattle_model.dart';
import 'package:frontend/services/cattle_service.dart';
import 'package:frontend/widgets/language_switch_button.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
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
  bool _isGeneratingPdf = false;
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
        _error = 'network_error'.tr;
      }
    });
  }

  Future<pw.ThemeData?> _tryLoadKannadaPdfTheme() async {
    if (!kIsWeb && Platform.isAndroid) {
      for (final path in [
        '/system/fonts/NotoSansKannada-Regular.ttf',
        '/system/fonts/NotoSansKannadaUI-Regular.ttf',
      ]) {
        try {
          final file = File(path);
          if (await file.exists()) {
            final bytes = await file.readAsBytes();
            final regular = pw.Font.ttf(bytes.buffer.asByteData());
            pw.Font bold = regular;
            final boldPath = path.replaceAll('Regular', 'Bold');
            final boldFile = File(boldPath);
            if (await boldFile.exists()) {
              final boldBytes = await boldFile.readAsBytes();
              bold = pw.Font.ttf(boldBytes.buffer.asByteData());
            }
            return pw.ThemeData.withFont(base: regular, bold: bold);
          }
        } catch (_) {}
      }
    }
    try {
      final reg = await PdfGoogleFonts.notoSansKannadaRegular()
          .timeout(const Duration(seconds: 4));
      final bold = await PdfGoogleFonts.notoSansKannadaBold()
          .timeout(const Duration(seconds: 4));
      return pw.ThemeData.withFont(base: reg, bold: bold);
    } catch (_) {
      return null;
    }
  }

  Future<Uint8List> _buildPdfBytes(Map<String, dynamic> cert) async {
    final cow = widget.cattle;
    final wantKannada = AppTranslations.isKannada;
    pw.ThemeData? knTheme;
    if (wantKannada) {
      knTheme = await _tryLoadKannadaPdfTheme();
    }
    // Use Kannada labels only when a Kannada TTF font is loaded so glyphs never show as boxes.
    final useKnText = wantKannada && knTheme != null;

    String l(String enText, String knKey) =>
        useKnText ? AppTranslations.tr(knKey) : enText;

    final doc = pw.Document(theme: knTheme);

    final qrPayload = jsonEncode({
      'app': 'CattleCare',
      'certificate_id': cert['certificate_id'] ?? 'CERT',
      'tag_id': cow.tagId,
      'breed': cow.breed,
      'status': cow.status,
    });

    final vacList = (cert['vaccinations'] as List<dynamic>?) ?? [];
    final green = PdfColor.fromHex('#1B5E20');
    final lightGreen = PdfColor.fromHex('#E8F5E9');
    final lightGrey = PdfColor.fromHex('#F5F5F5');
    final borderGrey = PdfColor.fromHex('#CCCCCC');

    pw.Widget pdfRow(String label, String value) {
      return pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 3),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.SizedBox(
              width: 155,
              child: pw.Text(
                '$label:',
                style: pw.TextStyle(
                  fontSize: 10.5,
                  color: PdfColor.fromHex('#555555'),
                ),
              ),
            ),
            pw.Expanded(
              child: pw.Text(
                value,
                style: pw.TextStyle(
                  fontSize: 10.5,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final breedDisp =
        useKnText ? AppTranslations.translateBreed(cow.breed) : cow.breed;
    final genderDisp = useKnText
        ? AppTranslations.translateGender(cow.gender)
        : cow.gender.toUpperCase();
    final statusDisp = useKnText
        ? AppTranslations.translateStatus(cow.status)
        : cow.status.toUpperCase();
    final riskDisp = useKnText
        ? AppTranslations.translateRisk(
            cert['ai_risk_level']?.toString() ?? 'Low Risk',
          )
        : (cert['ai_risk_level']?.toString() ?? 'Low Risk');
    final farmDisp = useKnText
        ? AppTranslations.translateDynamicInfo(
            cert['farm_name']?.toString() ?? '',
          )
        : (cert['farm_name']?.toString() ?? '');
    final statementDisp = useKnText
        ? '${'cert_statement_prefix'.tr} ${cow.tagId} ($breedDisp). ${'cert_statement_suffix'.tr}'
        : (cert['certification_statement']?.toString() ?? '');

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (ctx) => [
          // Header Banner
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: green,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Text(
                  l('CATTLECARE DIGITAL HEALTH CERTIFICATE',
                      'cert_header_banner'),
                  style: pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 5),
                pw.Text(
                  '${l('Certificate No', 'cert_no')}: ${cert['certificate_id']}   |   '
                  '${l('Issued', 'issued_label')}: ${cert['issued_date']}',
                  style: const pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),

          // Cow Identity & QR Code
          pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: green, width: 1.2),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        cow.name ?? '${l('Cow', 'cow_prefix')} ${cow.tagId}',
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 3),
                      pw.Text(
                        '${l('Ear-Tag ID', 'ear_tag')}: ${cow.tagId}',
                        style: pw.TextStyle(
                          fontSize: 12,
                          fontWeight: pw.FontWeight.bold,
                          color: green,
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pdfRow(l('Breed', 'breed'), breedDisp),
                      pdfRow(l('Gender', 'gender'), genderDisp),
                      pdfRow(l('Status', 'status'), statusDisp),
                      pdfRow(
                        l('Date of Birth', 'date_of_birth'),
                        cow.dateOfBirth ?? l('Not recorded', 'not_recorded'),
                      ),
                      pdfRow(
                        l('Shed / Stall', 'shed_stall'),
                        cow.locationOrShed ??
                            l('General Herd', 'general_herd'),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(width: 14),
                pw.Container(
                  padding: const pw.EdgeInsets.all(6),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: borderGrey),
                    borderRadius: pw.BorderRadius.circular(6),
                  ),
                  child: pw.BarcodeWidget(
                    barcode: pw.Barcode.qrCode(),
                    data: qrPayload,
                    width: 90,
                    height: 90,
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 14),

          // Farm & Ownership
          pw.Text(
            l('FARM & OWNERSHIP DETAILS', 'farm_ownership_details'),
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              color: green,
            ),
          ),
          pw.Divider(color: borderGrey),
          pdfRow(l('Registered Farm', 'registered_farm'), farmDisp),
          pdfRow(
            l('Owner / Custodian', 'owner_custodian'),
            '${cert['owner_name']}',
          ),
          if (cert['active_insurance_policy'] != null)
            pdfRow(
              l('Insurance Policy', 'insurance_policy'),
              '${cert['active_insurance_policy']} (${cert['insurance_provider'] ?? l('Active', 'active')})',
            ),
          pw.SizedBox(height: 12),

          // Clinical & Reproductive Status
          pw.Text(
            l('CLINICAL & REPRODUCTIVE STATUS', 'clinical_repro_status'),
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              color: green,
            ),
          ),
          pw.Divider(color: borderGrey),
          pdfRow(
            l('AI Triage Assessment', 'ai_triage_assessment'),
            '$riskDisp (${cert['ai_confidence_percentage']}% ${l('confidence', 'confidence_word')})',
          ),
          pdfRow(
            l('Active Treatments', 'active_treatments'),
            '${cert['active_treatments_count']} ${l('ongoing', 'ongoing_logs')} (${cert['total_health_records']} ${l('total logs', 'total_logs')})',
          ),
          pdfRow(
            l('Pregnancy Status', 'pregnancy_status'),
            cert['is_pregnant'] == true
                ? '${l('Pregnant (Expected Calving:', 'pregnant_expected')} ${cert['expected_calving_date'] ?? l('Pending', 'pending_word')})'
                : l('Not Pregnant', 'not_pregnant'),
          ),
          pw.SizedBox(height: 12),

          // Vaccination Log
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                l('IMMUNIZATION & VACCINATION LOG', 'immunization_log'),
                style: pw.TextStyle(
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                  color: green,
                ),
              ),
              pw.Text(
                '${l('Total', 'total')}: ${cert['total_vaccinations']}',
                style: pw.TextStyle(
                  fontSize: 10.5,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
          ),
          pw.Divider(color: borderGrey),
          if (vacList.isEmpty)
            pw.Text(
              l('No vaccinations recorded yet.', 'no_vaccines_yet'),
              style: const pw.TextStyle(fontSize: 10.5, color: PdfColors.grey700),
            )
          else
            ...vacList.map(
              (v) => pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 5),
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: pw.BoxDecoration(
                  color: lightGreen,
                  borderRadius: pw.BorderRadius.circular(5),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Expanded(
                      child: pw.Text(
                        '${v['vaccine_name']}'
                        '${v['batch_number'] != null ? ' (${l('Batch', 'batch_label')}: ${v['batch_number']})' : ''}',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 10.5,
                        ),
                      ),
                    ),
                    pw.Text(
                      '${l('Given', 'given_label')}: ${v['administered_date']}',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ],
                ),
              ),
            ),
          pw.SizedBox(height: 16),

          // Statement Box
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: lightGrey,
              border: pw.Border.all(color: borderGrey),
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Text(
              statementDisp,
              style: pw.TextStyle(
                fontSize: 10,
                fontStyle: pw.FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );

    return doc.save();
  }

  Future<String?> _savePdfToDevice(Uint8List bytes, String filename) async {
    if (kIsWeb) return null;
    try {
      if (Platform.isAndroid) {
        for (final path in ['/storage/emulated/0/Download', '/sdcard/Download']) {
          final downloadDir = Directory(path);
          if (await downloadDir.exists()) {
            try {
              final file = File('${downloadDir.path}/$filename');
              await file.writeAsBytes(bytes);
              return file.path;
            } catch (_) {}
          }
        }
      } else if (Platform.isWindows) {
        final userProfile = Platform.environment['USERPROFILE'];
        if (userProfile != null && userProfile.isNotEmpty) {
          final winDownloads = Directory('$userProfile\\Downloads');
          if (await winDownloads.exists()) {
            final file = File('${winDownloads.path}\\$filename');
            await file.writeAsBytes(bytes);
            return file.path;
          }
        }
      }
      final tempFile = File('${Directory.systemTemp.path}/$filename');
      await tempFile.writeAsBytes(bytes);
      return tempFile.path;
    } catch (_) {
      return null;
    }
  }

  Future<void> _downloadPdfCertificate() async {
    if (_cert == null || _isGeneratingPdf) return;
    setState(() => _isGeneratingPdf = true);
    try {
      final bytes = await _buildPdfBytes(_cert!);
      final safeTag = widget.cattle.tagId.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
      final filename = 'CattleCare_Certificate_$safeTag.pdf';

      final savedPath = await _savePdfToDevice(bytes, filename);

      // Trigger native OS Save/Share PDF dialog so user can immediately save or open it
      await Printing.sharePdf(bytes: bytes, filename: filename);

      if (!mounted) return;
      if (savedPath != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${'pdf_saved_ok'.tr} $savedPath'),
            backgroundColor: CattleCareTheme.dairyGreen,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('PDF error: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isGeneratingPdf = false);
    }
  }

  Future<void> _previewAndPrintPdf() async {
    if (_cert == null || _isGeneratingPdf) return;
    setState(() => _isGeneratingPdf = true);
    try {
      final bytes = await _buildPdfBytes(_cert!);
      final safeTag = widget.cattle.tagId.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
      await Printing.layoutPdf(
        name: 'CattleCare_Certificate_$safeTag.pdf',
        onLayout: (_) async => bytes,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('PDF preview error: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isGeneratingPdf = false);
    }
  }

  String _buildPlainTextCertificate(Map<String, dynamic> cert) {
    final cow = widget.cattle;
    final buffer = StringBuffer();
    buffer.writeln('================================================');
    buffer.writeln('   ${'cert_header_banner'.tr}');
    buffer.writeln('================================================');
    buffer.writeln('${'cert_no'.tr} : ${cert['certificate_id']}');
    buffer.writeln('${'issued_label'.tr} : ${cert['issued_date']}');
    buffer.writeln('${'registered_farm'.tr} : ${AppTranslations.translateDynamicInfo('${cert['farm_name']}')}');
    buffer.writeln('${'owner_custodian'.tr} : ${cert['owner_name']}');
    buffer.writeln('------------------------------------------------');
    buffer.writeln('${'ear_tag'.tr} : ${cow.tagId}');
    buffer.writeln('${'cow_name_label'.tr} : ${cow.name ?? 'na'.tr}');
    buffer.writeln('${'breed'.tr} : ${AppTranslations.translateBreed(cow.breed)}');
    buffer.writeln('${'gender'.tr} : ${AppTranslations.translateGender(cow.gender)}');
    buffer.writeln('${'status'.tr} : ${AppTranslations.translateStatus(cow.status)}');
    buffer.writeln('${'date_of_birth'.tr} : ${cow.dateOfBirth ?? 'not_recorded'.tr}');
    buffer.writeln('${'shed_stall'.tr} : ${cow.locationOrShed ?? 'general_herd'.tr}');
    buffer.writeln('------------------------------------------------');
    buffer.writeln('${'total'.tr} ${'tab_vaccines'.tr} : ${cert['total_vaccinations']}');
    buffer.writeln('${'ai_triage_assessment'.tr} : ${AppTranslations.translateRisk(cert['ai_risk_level']?.toString() ?? '')} (${cert['ai_confidence_percentage']}%)');
    buffer.writeln('================================================');
    return buffer.toString();
  }

  Future<void> _copyCertificateReport() async {
    if (_cert == null) return;
    final reportText = _buildPlainTextCertificate(_cert!);
    await Clipboard.setData(ClipboardData(text: reportText));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('cert_copied_ok'.tr),
        backgroundColor: CattleCareTheme.dairyGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppTranslations.currentLocale,
      builder: (context, _, _) {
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
            title: Text('digital_health_cert'.tr),
            actions: [
              const LanguageAppBarAction(),
              if (_cert != null) ...[
                IconButton(
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  tooltip: 'download_pdf_btn'.tr,
                  onPressed: _isGeneratingPdf ? null : _downloadPdfCertificate,
                ),
                IconButton(
                  icon: const Icon(Icons.print_outlined),
                  tooltip: 'print_preview_pdf'.tr,
                  onPressed: _isGeneratingPdf ? null : _previewAndPrintPdf,
                ),
                IconButton(
                  icon: const Icon(Icons.copy_all_outlined),
                  tooltip: 'copy_cert_text'.tr,
                  onPressed: _copyCertificateReport,
                ),
              ],
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'refresh'.tr,
                onPressed: _loadCertificate,
              ),
            ],
          ),
          body: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: CattleCareTheme.dairyGreen,
                  ),
                )
              : _error != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              size: 48,
                              color: Colors.redAccent,
                            ),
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
                              label: Text('retry'.tr),
                            ),
                          ],
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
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
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const Icon(
                                            Icons.verified,
                                            color: Colors.white,
                                            size: 26,
                                          ),
                                          const SizedBox(width: 8),
                                          Flexible(
                                            child: Text(
                                              'cert_header_banner'.tr,
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: 0.4,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        '${'cert_no'.tr}: ${_cert!['certificate_id']}  •  ${'issued_label'.tr}: ${_cert!['issued_date']}',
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  cow.name ??
                                                      '${'cow_prefix'.tr} ${cow.tagId}',
                                                  style: const TextStyle(
                                                    fontSize: 20,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  '${'ear_tag'.tr}: ${cow.tagId}',
                                                  style: const TextStyle(
                                                    color: CattleCareTheme
                                                        .dairyGreen,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                                const SizedBox(height: 6),
                                                _buildMetaLine(
                                                  'breed'.tr,
                                                  AppTranslations.translateBreed(
                                                    cow.breed,
                                                  ),
                                                ),
                                                _buildMetaLine(
                                                  'gender'.tr,
                                                  AppTranslations
                                                      .translateGender(
                                                    cow.gender,
                                                  ),
                                                ),
                                                _buildMetaLine(
                                                  'status'.tr,
                                                  AppTranslations
                                                      .translateStatus(
                                                    cow.status,
                                                  ),
                                                ),
                                                _buildMetaLine(
                                                  'date_of_birth'.tr,
                                                  cow.dateOfBirth ??
                                                      'not_recorded'.tr,
                                                ),
                                                _buildMetaLine(
                                                  'shed_stall'.tr,
                                                  cow.locationOrShed ??
                                                      'general_herd'.tr,
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Container(
                                            padding: const EdgeInsets.all(6),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              border: Border.all(
                                                color: Colors.grey.shade300,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(8),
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
                                      Text(
                                        'farm_ownership_details'.tr,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: CattleCareTheme.dairyGreen,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      _buildMetaLine(
                                        'registered_farm'.tr,
                                        AppTranslations.translateDynamicInfo(
                                          '${_cert!['farm_name']}',
                                        ),
                                      ),
                                      _buildMetaLine(
                                        'owner_custodian'.tr,
                                        '${_cert!['owner_name']}',
                                      ),
                                      if (_cert!['active_insurance_policy'] !=
                                          null)
                                        _buildMetaLine(
                                          'insurance_policy'.tr,
                                          '${_cert!['active_insurance_policy']} (${_cert!['insurance_provider'] ?? 'active'.tr})',
                                        ),
                                      const Divider(height: 24),
                                      Text(
                                        'clinical_repro_status'.tr,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: CattleCareTheme.dairyGreen,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      _buildMetaLine(
                                        'ai_triage_assessment'.tr,
                                        '${AppTranslations.translateRisk('${_cert!['ai_risk_level']}')} (${_cert!['ai_confidence_percentage']}% ${'confidence_word'.tr})',
                                      ),
                                      _buildMetaLine(
                                        'active_treatments'.tr,
                                        '${_cert!['active_treatments_count']} ${'ongoing_logs'.tr} (${_cert!['total_health_records']} ${'total_logs'.tr})',
                                      ),
                                      _buildMetaLine(
                                        'pregnancy_status'.tr,
                                        _cert!['is_pregnant'] == true
                                            ? '${'pregnant_expected'.tr} ${_cert!['expected_calving_date'] ?? 'pending_word'.tr})'
                                            : 'not_pregnant'.tr,
                                      ),
                                      const Divider(height: 24),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'immunization_log'.tr,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: CattleCareTheme.dairyGreen,
                                            ),
                                          ),
                                          Text(
                                            '${'total'.tr}: ${_cert!['total_vaccinations']}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      if ((_cert!['vaccinations'] as List)
                                          .isEmpty)
                                        Text(
                                          'no_vaccines_yet'.tr,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: Colors.grey,
                                          ),
                                        )
                                      else
                                        ...(_cert!['vaccinations'] as List).map((
                                          v,
                                        ) {
                                          return Container(
                                            margin: const EdgeInsets.only(
                                              bottom: 6,
                                            ),
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: Colors.green.withValues(
                                                alpha: 0.06,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    '${v['vaccine_name']}'
                                                    '${v['batch_number'] != null ? ' (${'batch_label'.tr}: ${v['batch_number']})' : ''}',
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ),
                                                Text(
                                                  '${'given_label'.tr}: ${v['administered_date']}',
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }),
                                      const Divider(height: 24),
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade100,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          border: Border.all(
                                            color: Colors.grey.shade300,
                                          ),
                                        ),
                                        child: Text(
                                          AppTranslations.isKannada
                                              ? '${'cert_statement_prefix'.tr} ${cow.tagId} (${AppTranslations.translateBreed(cow.breed)}). ${'cert_statement_suffix'.tr}'
                                              : '${_cert!['certification_statement']}',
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
                              onPressed: _isGeneratingPdf
                                  ? null
                                  : _downloadPdfCertificate,
                              icon: _isGeneratingPdf
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.picture_as_pdf),
                              label: Text(
                                _isGeneratingPdf
                                    ? 'generating_pdf'.tr
                                    : 'download_pdf_btn'.tr,
                              ),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: _isGeneratingPdf
                                  ? null
                                  : _previewAndPrintPdf,
                              icon: const Icon(Icons.print_outlined),
                              label: Text('print_preview_pdf'.tr),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: CattleCareTheme.dairyGreen,
                                side: const BorderSide(
                                  color: CattleCareTheme.dairyGreen,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
        );
      },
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
