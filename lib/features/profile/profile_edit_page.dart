import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/user_profile.dart';
import '../../data/repositories/profile_repository.dart';
import '../../providers/auth_provider.dart';

class ProfileEditPage extends ConsumerStatefulWidget {
  const ProfileEditPage({super.key});

  @override
  ConsumerState<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends ConsumerState<ProfileEditPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _educationCtrl;
  late final TextEditingController _employmentCtrl;
  late final TextEditingController _churchCtrl;
  late final TextEditingController _fatherCtrl;
  late final TextEditingController _motherCtrl;
  late final TextEditingController _bioCtrl;

  final ImagePicker _picker = ImagePicker();
  List<String> _photoUrls = [];
  bool _uploadingPhoto = false;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final p = ref.read(authProvider).profile;
    _nameCtrl = TextEditingController(text: p?.fullName ?? '');
    _phoneCtrl = TextEditingController(text: p?.phone ?? '');
    _locationCtrl = TextEditingController(text: p?.location ?? '');
    _educationCtrl = TextEditingController(text: p?.education ?? '');
    _employmentCtrl = TextEditingController(text: p?.employmentStatus ?? '');
    _churchCtrl = TextEditingController(text: p?.churchName ?? '');
    _fatherCtrl = TextEditingController(text: p?.fatherName ?? '');
    _motherCtrl = TextEditingController(text: p?.motherName ?? '');
    _bioCtrl = TextEditingController(text: p?.bio ?? '');
    _photoUrls = List.from(p?.photoUrls ?? []);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _locationCtrl.dispose();
    _educationCtrl.dispose();
    _employmentCtrl.dispose();
    _churchCtrl.dispose();
    _fatherCtrl.dispose();
    _motherCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickAndUpload(ImageSource source) async {
    final user = ref.read(authProvider).user;
    if (user == null) return;

    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );
      if (file == null) return;

      setState(() => _uploadingPhoto = true);
      final bytes = await file.readAsBytes();
      final url = await ref.read(profileRepositoryProvider).uploadPhoto(
            userId: user.id,
            bytes: bytes,
            contentType: file.mimeType ?? 'image/jpeg',
          );

      setState(() {
        _photoUrls = [..._photoUrls, url];
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to upload photo: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _uploadingPhoto = false);
    }
  }

  void _showPhotoOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_rounded),
              title: const Text('Take a photo'),
              onTap: () {
                Navigator.pop(ctx);
                _pickAndUpload(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: const Text('Choose from gallery'),
              onTap: () {
                Navigator.pop(ctx);
                _pickAndUpload(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = ref.read(authProvider);
    final user = auth.user;
    if (user == null) {
      setState(() => _error = 'Not signed in');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final existing = auth.profile;
      final now = DateTime.now();
      final updated = UserProfile(
        id: user.id,
        fullName: _nameCtrl.text.trim(),
        phone: _emptyToNull(_phoneCtrl.text),
        dateOfBirth: existing?.dateOfBirth,
        gender: existing?.gender,
        bio: _emptyToNull(_bioCtrl.text),
        location: _emptyToNull(_locationCtrl.text),
        education: _emptyToNull(_educationCtrl.text),
        employmentStatus: _emptyToNull(_employmentCtrl.text),
        churchId: existing?.churchId,
        churchName: _emptyToNull(_churchCtrl.text),
        fatherName: _emptyToNull(_fatherCtrl.text),
        motherName: _emptyToNull(_motherCtrl.text),
        photoUrls: _photoUrls,
        isVerifiedByChurch: existing?.isVerifiedByChurch ?? false,
        prayerCount: existing?.prayerCount ?? 0,
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
      );

      await ref.read(profileRepositoryProvider).upsertProfile(updated);
      await ref.read(authProvider.notifier).refreshProfile();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile saved')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String? _emptyToNull(String value) {
    final t = value.trim();
    return t.isEmpty ? null : t;
  }

  @override
  Widget build(BuildContext context) {
    final primaryPhoto = _photoUrls.isNotEmpty ? _photoUrls.first : '';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Edit Profile',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        actions: [
          TextButton(
            onPressed: _loading ? null : _save,
            child: _loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 52,
                    backgroundColor: AppTheme.primary.withValues(alpha: 0.15),
                    backgroundImage: primaryPhoto.isNotEmpty
                        ? NetworkImage(primaryPhoto)
                        : null,
                    child: primaryPhoto.isEmpty
                        ? const Icon(Icons.person,
                            size: 52, color: AppTheme.primary)
                        : null,
                  ),
                  if (_uploadingPhoto)
                    Positioned.fill(
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Colors.black45,
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 3,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: AppTheme.primary,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.camera_alt,
                            size: 18, color: Colors.white),
                        onPressed: _showPhotoOptions,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Gap(16),

            // Horizontal gallery preview
            if (_photoUrls.isNotEmpty) ...[
              SizedBox(
                height: 80,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _photoUrls.length,
                  separatorBuilder: (_, __) => const Gap(10),
                  itemBuilder: (context, index) {
                    final url = _photoUrls[index];
                    final isMain = index == 0;
                    return Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            url,
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                          ),
                        ),
                        if (isMain)
                          Positioned(
                            left: 4,
                            top: 4,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppTheme.primary,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Main',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        Positioned(
                          right: 2,
                          top: 2,
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _photoUrls.removeAt(index);
                              });
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.64),
                                shape: BoxShape.circle,
                              ),
                              padding: const EdgeInsets.all(4),
                              child: const Icon(
                                Icons.close,
                                size: 14,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const Gap(24),
            ] else ...[
              const Gap(16),
            ],

            _field(_nameCtrl, 'Full name', required: true),
            _field(_phoneCtrl, 'Phone number', keyboard: TextInputType.phone),
            _field(_locationCtrl, 'Location (city, country)'),
            _field(_educationCtrl, 'Education'),
            _field(_employmentCtrl, 'Employment status'),
            _field(_churchCtrl, 'Church name'),
            _field(_fatherCtrl, "Father's name"),
            _field(_motherCtrl, "Mother's name"),
            TextFormField(
              controller: _bioCtrl,
              maxLines: 4,
              maxLength: 400,
              decoration: const InputDecoration(
                labelText: 'About me / testimony',
                alignLabelWithHint: true,
              ),
            ),
            if (_error != null) ...[
              const Gap(8),
              Text(_error!, style: const TextStyle(color: AppTheme.error)),
            ],
            const Gap(24),
            ElevatedButton(
              onPressed: _loading ? null : _save,
              child: const Text('Save changes'),
            ),
            const Gap(40),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController ctrl,
    String label, {
    bool required = false,
    TextInputType keyboard = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: ctrl,
        keyboardType: keyboard,
        decoration: InputDecoration(labelText: label),
        validator: required
            ? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null
            : null,
      ),
    );
  }
}
