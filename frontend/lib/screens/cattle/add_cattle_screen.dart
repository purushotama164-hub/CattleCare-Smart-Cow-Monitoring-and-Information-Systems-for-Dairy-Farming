import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:frontend/core/constants.dart';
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
  final _imageController = TextEditingController();
  final _cattleService = CattleService();

  String _selectedBreed = 'Gir';
  String _selectedGender = 'female';
  String _selectedStatus = 'active';
  String? _imageUrl;
  bool _isLoading = false;
  bool _isUploadingImage = false;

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

  static const List<Map<String, String>> _sampleBreedPhotos = [
    {
      'breed': 'Gir Cow',
      'url': 'https://images.unsplash.com/photo-1546445317-29f4545e9d53?w=800',
    },
    {
      'breed': 'Sahiwal',
      'url': 'https://images.unsplash.com/photo-1570042225831-d98fa7577f1e?w=800',
    },
    {
      'breed': 'Jersey Cow',
      'url': 'https://images.unsplash.com/photo-1500595046743-cd271d694d30?w=800',
    },
    {
      'breed': 'Holstein (HF)',
      'url': 'https://images.unsplash.com/photo-1527153857715-3908f2ae5e81?w=800',
    },
  ];

  @override
  void dispose() {
    _tagController.dispose();
    _nameController.dispose();
    _ownerUidController.dispose();
    _dobController.dispose();
    _shedController.dispose();
    _notesController.dispose();
    _imageController.dispose();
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

  Future<void> _pickAndUploadImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1200,
      );
      if (picked == null) return;

      setState(() => _isUploadingImage = true);
      final bytes = await picked.readAsBytes();
      final result = await _cattleService.uploadRawImage(
        imageBytes: bytes,
        filename: picked.name,
      );
      setState(() => _isUploadingImage = false);

      if (result['success'] == true && result['imageUrl'] != null) {
        final relUrl = result['imageUrl'] as String;
        setState(() {
          _imageUrl = relUrl;
          _imageController.text = relUrl;
        });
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
                  Text(result['message']?.toString() ?? 'Image upload failed'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    } catch (e) {
      setState(() => _isUploadingImage = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error accessing camera/gallery: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final chosenImage = _imageUrl?.isNotEmpty == true
        ? _imageUrl
        : (_imageController.text.trim().isNotEmpty
            ? _imageController.text.trim()
            : null);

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
      imageUrl: chosenImage,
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

                // Cow Identification Photo Card
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.add_a_photo,
                              color: CattleCareTheme.dairyGreen, size: 20),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Cow Identification Photo (Optional)',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 13.5),
                            ),
                          ),
                          if (_imageUrl != null && _imageUrl!.isNotEmpty)
                            TextButton(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(40, 24),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              onPressed: () {
                                setState(() {
                                  _imageUrl = null;
                                  _imageController.clear();
                                });
                              },
                              child: const Text('Clear',
                                  style: TextStyle(
                                      color: Colors.redAccent, fontSize: 12)),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Capture via camera, pick from gallery, or attach a reference image for visual markings.',
                        style: TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _isUploadingImage
                                  ? null
                                  : () => _pickAndUploadImage(ImageSource.camera),
                              icon: _isUploadingImage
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
                              style: ElevatedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _isUploadingImage
                                  ? null
                                  : () =>
                                      _pickAndUploadImage(ImageSource.gallery),
                              icon: const Icon(Icons.photo_library_outlined,
                                  size: 18),
                              label: const Text('Gallery',
                                  style: TextStyle(fontSize: 12.5)),
                              style: OutlinedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                foregroundColor: CattleCareTheme.dairyGreen,
                                side: const BorderSide(
                                    color: CattleCareTheme.dairyGreen),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (_imageUrl != null && _imageUrl!.isNotEmpty) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            _imageUrl!.startsWith('http')
                                ? _imageUrl!
                                : '${AppConstants.apiBaseUrl.replaceFirst('/api/v1', '')}$_imageUrl',
                            height: 130,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                              height: 100,
                              color: Colors.grey.shade200,
                              alignment: Alignment.center,
                              child: const Text('Unable to load photo preview',
                                  style: TextStyle(fontSize: 12)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      TextFormField(
                        controller: _imageController,
                        decoration: InputDecoration(
                          isDense: true,
                          labelText: 'Photo URL / Image Link',
                          hintText: 'https://... or choose breed preset below',
                          prefixIcon: const Icon(Icons.link, size: 18),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.check,
                                color: CattleCareTheme.dairyGreen),
                            onPressed: () {
                              if (_imageController.text.trim().isNotEmpty) {
                                setState(() {
                                  _imageUrl = _imageController.text.trim();
                                });
                              }
                            },
                          ),
                        ),
                        onChanged: (val) {
                          if (val.trim().startsWith('http')) {
                            setState(() => _imageUrl = val.trim());
                          }
                        },
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: _sampleBreedPhotos.map((preset) {
                          final isSelected = _imageUrl == preset['url'];
                          return ActionChip(
                            avatar: Icon(
                              isSelected
                                  ? Icons.check_circle
                                  : Icons.camera_alt_outlined,
                              size: 14,
                              color: isSelected
                                  ? Colors.white
                                  : CattleCareTheme.dairyGreen,
                            ),
                            label: Text(
                              preset['breed']!,
                              style: TextStyle(
                                fontSize: 11,
                                color:
                                    isSelected ? Colors.white : Colors.black87,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                            backgroundColor: isSelected
                                ? CattleCareTheme.dairyGreen
                                : Colors.white,
                            onPressed: () {
                              setState(() {
                                _imageUrl = preset['url'];
                                _imageController.text = preset['url']!;
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ],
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