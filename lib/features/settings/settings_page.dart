import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/profile_repository.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/biometric_service.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  Future<void> _changePhoto(BuildContext context, WidgetRef ref) async {
    final user = ref.read(authProvider).user;
    final profile = ref.read(authProvider).profile;
    if (user == null || profile == null) return;

    final picker = ImagePicker();
    final source = await showModalBottomSheet<ImageSource>(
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
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source == null) return;

    try {
      final XFile? file = await picker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );
      if (file == null) return;

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Uploading photo…')),
        );
      }

      final bytes = await file.readAsBytes();
      final url = await ref.read(profileRepositoryProvider).uploadPhoto(
            userId: user.id,
            bytes: bytes,
            contentType: file.mimeType ?? 'image/jpeg',
          );

      final updatedPhotos = [url, ...profile.photoUrls.where((p) => p != url)];
      final updatedProfile = profile.copyWith(photoUrls: updatedPhotos);
      await ref.read(profileRepositoryProvider).upsertProfile(updatedProfile);
      await ref.read(authProvider.notifier).refreshProfile();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile photo updated')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update photo: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final biometricEnabled = ref.watch(biometricEnabledProvider);
    final auth = ref.watch(authProvider);
    final profile = auth.profile;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Settings',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          // ── Profile header ──────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: AppTheme.primary.withValues(alpha: 0.15),
                  backgroundImage: profile?.primaryPhoto.isNotEmpty == true
                      ? NetworkImage(profile!.primaryPhoto)
                      : null,
                  child: profile?.primaryPhoto.isNotEmpty != true
                      ? Text(
                          (profile?.fullName.isNotEmpty == true
                                  ? profile!.fullName[0]
                                  : 'U')
                              .toUpperCase(),
                          style: const TextStyle(
                            fontSize: 28,
                            color: AppTheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      : null,
                ),
                const Gap(16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile?.fullName ?? 'Complete your profile',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (profile?.churchName != null)
                        Text(
                          profile!.churchName!,
                          style: TextStyle(color: Colors.grey[600], fontSize: 13),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () {
                    Navigator.of(context).pushNamed(AppRouter.profileEdit);
                  },
                ),
              ],
            ),
          ),
          const Divider(height: 32),

          // ── Appearance ──────────────────────────────────────────────────
          const _SectionHeader('Appearance'),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Dark mode'),
            subtitle: Text(
              themeMode == ThemeMode.system
                  ? 'System'
                  : themeMode == ThemeMode.dark
                      ? 'On'
                      : 'Off',
            ),
            value: themeMode == ThemeMode.dark,
            activeThumbColor: AppTheme.primary,
            onChanged: (v) {
              ref.read(themeModeProvider.notifier).setThemeMode(
                    v ? ThemeMode.dark : ThemeMode.light,
                  );
            },
          ),

          // ── Security ────────────────────────────────────────────────────
          const _SectionHeader('Security'),
          SwitchListTile(
            secondary: const Icon(Icons.fingerprint_rounded),
            title: const Text('Biometric unlock'),
            subtitle: Text(
              BiometricService.instance.isAvailable
                  ? 'Use Face ID / Fingerprint'
                  : 'Not available on this device',
            ),
            value: biometricEnabled,
            activeThumbColor: AppTheme.primary,
            onChanged: BiometricService.instance.isAvailable
                ? (v) => ref.read(biometricEnabledProvider.notifier).setEnabled(v)
                : null,
          ),

          // ── Account ─────────────────────────────────────────────────────
          const _SectionHeader('Account'),
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: const Text('Change profile photo'),
            onTap: () => _changePhoto(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.download_outlined),
            title: const Text('Request my data'),
            subtitle: const Text('Export a copy of your profile'),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Data export request sent to your email'),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline_rounded, color: AppTheme.error),
            title: const Text(
              'Delete profile',
              style: TextStyle(color: AppTheme.error),
            ),
            subtitle: const Text('This action cannot be undone'),
            onTap: () => _confirmDelete(context, ref),
          ),

          const Divider(height: 32),
          ListTile(
            leading: const Icon(Icons.logout_rounded),
            title: const Text('Sign out'),
            onTap: () async {
              await ref.read(authProvider.notifier).signOut();
              if (context.mounted) {
                Navigator.of(context)
                    .pushNamedAndRemoveUntil(AppRouter.auth, (_) => false);
              }
            },
          ),
          const Gap(24),
          Center(
            child: Text(
              'Seven Years v1.0.0',
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
          ),
          const Gap(32),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete your profile?'),
        content: const Text(
          'All your data, matches and messages will be permanently removed. '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        await ref.read(profileRepositoryProvider).deleteOwnAppData();
        await ref.read(authProvider.notifier).signOut();
        if (context.mounted) {
          Navigator.of(context)
              .pushNamedAndRemoveUntil(AppRouter.auth, (_) => false);
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to delete account: $e')),
          );
        }
      }
    }
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
          color: Colors.grey[500],
        ),
      ),
    );
  }
}
