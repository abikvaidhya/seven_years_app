import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/user_profile.dart';
import '../../providers/matching_provider.dart';
import '../prayers/prayers_page.dart';
import '../chat/chat_list_page.dart';
import '../settings/settings_page.dart';

/// Main shell with bottom navigation and faith-centered discovery cards.
class MatchingPage extends ConsumerStatefulWidget {
  const MatchingPage({super.key});

  @override
  ConsumerState<MatchingPage> createState() => _MatchingPageState();
}

class _MatchingPageState extends ConsumerState<MatchingPage> {
  int _currentIndex = 0;
  final CardSwiperController _swiperController = CardSwiperController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(matchingProvider.notifier).load());
  }

  @override
  void dispose() {
    _swiperController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<MatchingState>(matchingProvider, (prev, next) {
      if (next.lastMatchId != null &&
          next.lastMatchId != prev?.lastMatchId &&
          mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("You're online!")),
        );
      }
    });

    final pages = [
      _buildSwipeStack(),
      const PrayersPage(),
      const ChatListPage(),
      const SettingsPage(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(Icons.favorite_rounded),
            label: 'Discover',
          ),
          NavigationDestination(
            icon: Icon(Icons.volunteer_activism_outlined),
            selectedIcon: Icon(Icons.volunteer_activism),
            label: 'Prayer',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline_rounded),
            selectedIcon: Icon(Icons.chat_bubble_rounded),
            label: 'Chats',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  Widget _buildSwipeStack() {
    final state = ref.watch(matchingProvider);

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Row(
              children: [
                Text(
                  'Seven Years',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primary,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => ref.read(matchingProvider.notifier).load(),
                  icon: const Icon(Icons.refresh_rounded),
                  tooltip: 'Refresh',
                ),
                // IconButton(
                //   onPressed: () {},
                //   icon: const Icon(Icons.tune_rounded),
                //   tooltip: 'Filters (coming soon)',
                // ),
              ],
            ),
          ),
          Expanded(child: _buildBody(state)),
          if (state.profiles.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _ActionButton(
                    icon: Icons.volunteer_activism_rounded,
                    color: AppTheme.primary,
                    bg: AppTheme.primary.withValues(alpha: 0.12),
                    label: 'Pray for them',
                    onTap: () =>
                        _swiperController.swipe(CardSwiperDirection.left),
                  ),
                  _ActionButton(
                    icon: Icons.connect_without_contact_rounded,
                    color: AppTheme.secondary,
                    bg: AppTheme.secondary.withValues(alpha: 0.12),
                    label: 'Connect with them',
                    onTap: () =>
                        _swiperController.swipe(CardSwiperDirection.right),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBody(MatchingState state) {
    if (state.isLoading && state.profiles.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.primary),
      );
    }

    if (state.error != null && state.profiles.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Could not load profiles',
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
              ),
              const Gap(8),
              Text(
                state.error!,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
              const Gap(16),
              ElevatedButton(
                onPressed: () => ref.read(matchingProvider.notifier).load(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (state.profiles.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('No more profiles nearby'),
            const Gap(12),
            TextButton(
              onPressed: () => ref.read(matchingProvider.notifier).load(),
              child: const Text('Check again'),
            ),
          ],
        ),
      );
    }

    return CardSwiper(
      key: ValueKey(state.profiles.map((p) => p.id).join(',')),
      controller: _swiperController,
      cardsCount: state.profiles.length,
      numberOfCardsDisplayed:
          state.profiles.length > 5 ? 5 : state.profiles.length,
      backCardOffset: const Offset(0, 28),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      onSwipe: (previous, current, direction) {
        final profile = state.profiles[previous];
        final notifier = ref.read(matchingProvider.notifier);
        if (direction == CardSwiperDirection.right) {
          notifier.connectWithThem(profile);
        } else if (direction == CardSwiperDirection.left) {
          notifier.prayForThem(profile);
        } else {
          return false;
        }
        return true;
      },
      cardBuilder: (context, index, percentX, percentY) {
        return _ProfileCard(profile: state.profiles[index]);
      },
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.profile});
  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (profile.primaryPhoto.isNotEmpty)
              CachedNetworkImage(
                imageUrl: profile.primaryPhoto,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(color: Colors.grey[300]),
                errorWidget: (_, __, ___) => Container(
                  color: AppTheme.primary.withValues(alpha: 0.15),
                  child: const Icon(Icons.person,
                      size: 80, color: AppTheme.primary),
                ),
              )
            else
              Container(
                color: AppTheme.primary.withValues(alpha: 0.15),
                child: const Icon(Icons.person,
                    size: 80, color: AppTheme.primary),
              ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.transparent,
                    Colors.black54,
                    Colors.black87,
                  ],
                  stops: [0.0, 0.45, 0.75, 1.0],
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 24,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          '${profile.fullName}${profile.age != null ? ', ${profile.age}' : ''}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      if (profile.isVerifiedByChurch) ...[
                        const Gap(8),
                        const Icon(Icons.verified_rounded,
                            color: AppTheme.secondary, size: 22),
                      ],
                    ],
                  ),
                  const Gap(6),
                  if (profile.location != null)
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 16, color: Colors.white70),
                        const Gap(4),
                        Text(
                          profile.location!,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 14),
                        ),
                      ],
                    ),
                  const Gap(4),
                  if (profile.churchName != null)
                    Text(
                      profile.churchName!,
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  if (profile.education != null) ...[
                    const Gap(4),
                    Text(
                      profile.education!,
                      style:
                          const TextStyle(color: Colors.white60, fontSize: 13),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 300.ms);
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.color,
    required this.bg,
    required this.label,
    required this.onTap,
  });

  static const double size = 64;
  final IconData icon;
  final Color color;
  final Color bg;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: bg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: size * 0.42),
          ),
        ),
      ),
    );
  }
}
