import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/prayer_request.dart';
import '../../providers/prayer_provider.dart';

class PrayersPage extends ConsumerStatefulWidget {
  const PrayersPage({super.key});

  @override
  ConsumerState<PrayersPage> createState() => _PrayersPageState();
}

class _PrayersPageState extends ConsumerState<PrayersPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(prayerProvider.notifier).load());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(prayerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Prayer Wall',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded),
            tooltip: 'Add your prayer',
            onPressed: () => _showAddPrayerSheet(context),
          ),
        ],
      ),
      body: state.isLoading && state.prayers.isEmpty
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
          : state.error != null && state.prayers.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Could not load prayers'),
                        const Gap(8),
                        Text(
                          state.error!,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey[600], fontSize: 13),
                        ),
                        const Gap(16),
                        ElevatedButton(
                          onPressed: () =>
                              ref.read(prayerProvider.notifier).load(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
          : state.prayers.isEmpty
              ? _EmptyPrayerState(onAdd: () => _showAddPrayerSheet(context))
              : RefreshIndicator(
                  onRefresh: () => ref.read(prayerProvider.notifier).load(),
                  color: AppTheme.primary,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                    itemCount: state.prayers.length,
                    separatorBuilder: (_, __) => const Gap(12),
                    itemBuilder: (context, index) {
                      final prayer = state.prayers[index];
                      return _PrayerCard(
                        prayer: prayer,
                        onPray: () => ref
                            .read(prayerProvider.notifier)
                            .prayFor(prayer),
                      ).animate().fadeIn(delay: (40 * index).ms).slideY(
                            begin: 0.05,
                            end: 0,
                            curve: Curves.easeOutCubic,
                          );
                    },
                  ),
                ),
    );
  }

  void _showAddPrayerSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _AddPrayerSheet(),
    );
  }
}

class _PrayerCard extends StatelessWidget {
  const _PrayerCard({required this.prayer, required this.onPray});
  final PrayerRequest prayer;
  final VoidCallback onPray;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.grey.withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppTheme.primary.withValues(alpha: 0.15),
                child: Text(
                  prayer.isAnonymous
                      ? '?'
                      : prayer.userName.isNotEmpty
                          ? prayer.userName[0].toUpperCase()
                          : 'U',
                  style: const TextStyle(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      prayer.isAnonymous ? 'Anonymous' : prayer.userName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      _timeAgo(prayer.createdAt),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Gap(14),
          Text(
            prayer.content,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.45),
          ),
          const Gap(16),
          Row(
            children: [
              TextButton.icon(
                onPressed: prayer.alreadyPrayed ? null : onPray,
                icon: Icon(
                  prayer.alreadyPrayed
                      ? Icons.favorite_rounded
                      : Icons.volunteer_activism_rounded,
                  size: 18,
                ),
                label: Text(
                  prayer.alreadyPrayed
                      ? 'Prayed (${prayer.prayCount})'
                      : prayer.prayCount == 0
                          ? 'Pray'
                          : 'Pray (${prayer.prayCount})',
                ),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

class _EmptyPrayerState extends StatelessWidget {
  const _EmptyPrayerState({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.volunteer_activism_outlined,
              size: 64,
              color: AppTheme.primary.withValues(alpha: 0.4),
            ),
            const Gap(16),
            Text(
              'Be the first to share a prayer',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const Gap(8),
            Text(
              'The community is waiting to stand with you in prayer.',
              style: TextStyle(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const Gap(24),
            ElevatedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add a prayer request'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddPrayerSheet extends ConsumerStatefulWidget {
  const _AddPrayerSheet();

  @override
  ConsumerState<_AddPrayerSheet> createState() => _AddPrayerSheetState();
}

class _AddPrayerSheetState extends ConsumerState<_AddPrayerSheet> {
  final _ctrl = TextEditingController();
  bool _anonymous = false;
  bool _loading = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;

    setState(() => _loading = true);
    try {
      await ref.read(prayerProvider.notifier).addPrayer(
            content: text,
            isAnonymous: _anonymous,
          );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not post: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 20, 24, 24 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const Gap(20),
          Text(
            'Share a prayer request',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Gap(16),
          TextField(
            controller: _ctrl,
            maxLines: 5,
            maxLength: 500,
            decoration: const InputDecoration(
              hintText: 'What would you like the community to pray for?',
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Post anonymously'),
            value: _anonymous,
            activeThumbColor: AppTheme.primary,
            onChanged: (v) => setState(() => _anonymous = v),
          ),
          const Gap(12),
          ElevatedButton(
            onPressed: _loading ? null : _submit,
            child: _loading
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : const Text('Post Prayer'),
          ),
        ],
      ),
    );
  }
}
