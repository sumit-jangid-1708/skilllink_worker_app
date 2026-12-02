import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/technician_profile_model.dart';
import '../../res/app_url/app_url.dart';
import '../../res/colors/app_colors.dart';
import '../../view_models/controller/technician_profile_form_controller.dart';

class TechnicianProfileFormScreen extends StatefulWidget {
  final bool editing;
  final TechnicianProfileFormController controller;

  const TechnicianProfileFormScreen({
    super.key,
    required this.editing,
    required this.controller,
  });

  @override
  State<TechnicianProfileFormScreen> createState() =>
      _TechnicianProfileFormScreenState();
}

class _TechnicianProfileFormScreenState
    extends State<TechnicianProfileFormScreen> {
  late final TechnicianProfileFormController controller = widget.controller;
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _pincode = TextEditingController();
  final _rate = TextEditingController();
  final _experience = TextEditingController();
  final _radius = TextEditingController();
  bool _filled = false;

  @override
  void initState() {
    super.initState();
    controller.load().then((_) {
      if (mounted && !_filled && controller.profile.isNotEmpty) {
        _fillFields();
      }
    });
  }

  void _fillFields() {
    final profile = controller.profile;
    _name.text = '${profile['full_name'] ?? ''}';
    _email.text = '${profile['email'] ?? ''}';
    _address.text = '${profile['address'] ?? ''}';
    _city.text = '${profile['city'] ?? ''}';
    _state.text = '${profile['state'] ?? ''}';
    _pincode.text = '${profile['pincode'] ?? ''}';
    _rate.text = '${profile['hourly_rate'] ?? ''}';
    _experience.text = '${profile['experience_years'] ?? 0}';
    _radius.text = '${profile['service_radius_km'] ?? 10}';
    _filled = true;
  }

  @override
  void dispose() {
    for (final field in [
      _name,
      _email,
      _address,
      _city,
      _state,
      _pincode,
      _rate,
      _experience,
      _radius,
    ]) {
      field.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.background,
      appBar: AppBar(
        title: Text(widget.editing ? 'Edit Profile' : 'Complete Profile'),
        backgroundColor: AppColor.primary,
        foregroundColor: Colors.white,
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.categories.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!_filled && controller.profile.isNotEmpty) _fillFields();
        final profile = TechnicianProfileModel(controller.profile);
        return Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (widget.editing) _profileStatus(profile),
              _photoPicker(
                label: 'Profile photo',
                currentUrl: AppUrl.mediaUrl(
                  controller.profile['profile_photo']?.toString(),
                ),
                path: controller.profilePhotoPath.value,
                onPick: () => _pickImage(controller.profilePhotoPath),
              ),
              const SizedBox(height: 10),
              _photoPicker(
                label: 'Identity proof image',
                currentUrl: AppUrl.mediaUrl(
                  controller.profile['id_proof']?.toString(),
                ),
                path: controller.idProofPath.value,
                onPick: () => _pickImage(controller.idProofPath),
              ),
              const SizedBox(height: 16),
              _field(_name, 'Full name', validator: _required),
              _field(
                _email,
                'Email',
                keyboard: TextInputType.emailAddress,
                validator: _emailValidator,
              ),
              _field(
                _address,
                'Full address',
                maxLines: 2,
                validator: _required,
              ),
              Row(
                children: [
                  Expanded(child: _field(_city, 'City', validator: _required)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _field(_state, 'State', validator: _required),
                  ),
                ],
              ),
              _field(
                _pincode,
                '6-digit PIN code',
                keyboard: TextInputType.number,
                maxLength: 6,
                validator: (value) =>
                    value == null || !RegExp(r'^\d{6}$').hasMatch(value.trim())
                    ? 'Enter a 6-digit PIN code'
                    : null,
              ),
              Row(
                children: [
                  Expanded(
                    child: _field(
                      _rate,
                      'Hourly rate',
                      keyboard: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (value) =>
                          double.tryParse(value ?? '') == null ||
                              double.parse(value!) < 0
                          ? 'Enter a valid rate'
                          : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _field(
                      _experience,
                      'Years experience',
                      keyboard: TextInputType.number,
                      validator: (value) =>
                          int.tryParse(value ?? '') == null ||
                              int.parse(value!) > 60
                          ? 'Enter 0–60 years'
                          : null,
                    ),
                  ),
                ],
              ),
              _field(
                _radius,
                'Service radius (km)',
                keyboard: TextInputType.number,
                validator: (value) => int.tryParse(value ?? '') == null
                    ? 'Enter service radius'
                    : null,
              ),
              const SizedBox(height: 8),
              Obx(
                () => DropdownButtonFormField<String>(
                  initialValue: controller.idProofType.value.isEmpty
                      ? null
                      : controller.idProofType.value,
                  decoration: const InputDecoration(labelText: 'ID proof type'),
                  items: const [
                    DropdownMenuItem(
                      value: 'aadhaar',
                      child: Text('Aadhaar Card'),
                    ),
                    DropdownMenuItem(value: 'pan', child: Text('PAN Card')),
                    DropdownMenuItem(
                      value: 'driving_license',
                      child: Text('Driving License'),
                    ),
                    DropdownMenuItem(
                      value: 'voter_id',
                      child: Text('Voter ID'),
                    ),
                  ],
                  onChanged: (value) =>
                      controller.idProofType.value = value ?? '',
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Skills',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: controller.categories.map((category) {
                  final id = int.tryParse('${category['id']}') ?? 0;
                  final selected = controller.selectedCategoryIds.contains(id);
                  return FilterChip(
                    label: Text('${category['name'] ?? ''}'),
                    selected: selected,
                    onSelected: (_) => controller.toggleSkill(id),
                    selectedColor: AppColor.primary.withValues(alpha: 0.16),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              const Text(
                'SkillLink Admin assigns your worker type and completes verification. You cannot change those settings in the app.',
                style: TextStyle(color: AppColor.textSecondary),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: controller.isSaving.value ? null : _save,
                  child: controller.isSaving.value
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(widget.editing ? 'Save Changes' : 'Save Profile'),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _profileStatus(TechnicianProfileModel profile) => Container(
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Text(
      'Worker type: ${profile.workerType.isEmpty ? 'Pending admin classification' : profile.workerType}\n'
      'Verification: ${profile.verificationStatus} · Profile complete: ${profile.isProfileComplete ? 'Yes' : 'No'}',
    ),
  );

  Widget _photoPicker({
    required String label,
    required String currentUrl,
    required String path,
    required VoidCallback onPick,
  }) => Card(
    color: Colors.white,
    child: ListTile(
      leading: _imagePreview(path, currentUrl),
      title: Text(label),
      subtitle: Text(
        path.isNotEmpty
            ? 'New image selected'
            : currentUrl.isNotEmpty
            ? 'Current image saved'
            : 'Required to complete verification',
      ),
      trailing: IconButton(
        onPressed: onPick,
        icon: const Icon(Icons.upload_file_outlined),
      ),
      onTap: onPick,
    ),
  );

  Widget _imagePreview(String path, String url) {
    if (path.isNotEmpty) {
      return CircleAvatar(backgroundImage: FileImage(File(path)));
    }
    if (url.isNotEmpty) return CircleAvatar(backgroundImage: NetworkImage(url));
    return const CircleAvatar(child: Icon(Icons.image_outlined));
  }

  Future<void> _pickImage(RxString path) async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1600,
    );
    if (picked != null) path.value = picked.path;
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType? keyboard,
    int maxLines = 1,
    int? maxLength,
    String? Function(String?)? validator,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      keyboardType: keyboard,
      maxLines: maxLines,
      maxLength: maxLength,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
  );

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required' : null;

  String? _emailValidator(String? value) =>
      value == null ||
          !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim())
      ? 'Enter a valid email address'
      : null;

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    controller.saveProfile(
      data: {
        'full_name': _name.text.trim(),
        'email': _email.text.trim(),
        'address': _address.text.trim(),
        'city': _city.text.trim(),
        'state': _state.text.trim(),
        'pincode': _pincode.text.trim(),
        'hourly_rate': _rate.text.trim(),
        'experience_years': int.parse(_experience.text),
        'service_radius_km': int.parse(_radius.text),
      },
      photoPath: controller.profilePhotoPath.value,
      proofPath: controller.idProofPath.value,
    );
  }
}
