import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/conversation.dart';
import '../../providers/chat_provider.dart';

class ChatListPage extends ConsumerStatefulWidget {
  const ChatListPage({super.key});

  @override
  ConsumerState<ChatListPage> createState() => _ChatListPageState();
}

class _ChatListPageState extends ConsumerState<ChatListPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(conversationsProvider.notifier).load());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(conversationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Messages',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.read(conversationsProvider.notifier).load(),
            tooltip: 'Refresh chats',
          ),
        ],
      ),
      body: state.isLoading && state.conversations.isEmpty
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.primary),
            )
          : state.error != null && state.conversations.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Could not load conversations'),
                        const Gap(8),
                        Text(
                          state.error!,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey[600], fontSize: 13),
                        ),
                        const Gap(16),
                        ElevatedButton(
                          onPressed: () =>
                              ref.read(conversationsProvider.notifier).load(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : state.conversations.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 64,
                              color: AppTheme.primary.withValues(alpha: 0.35),
                            ),
                            const Gap(16),
                            Text(
                              'No conversations yet',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const Gap(8),
                            Text(
                              'When you match with someone on Discover, your chat will appear here.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: () =>
                          ref.read(conversationsProvider.notifier).load(),
                      color: AppTheme.primary,
                      child: ListView.separated(
                        itemCount: state.conversations.length,
                        separatorBuilder: (_, __) => Divider(
                          height: 1,
                          indent: 76,
                          color: Colors.grey.withValues(alpha: 0.15),
                        ),
                        itemBuilder: (context, index) {
                          final chat = state.conversations[index];
                          return _ChatTile(
                            chat: chat,
                            onTap: () async {
                              await Navigator.of(context).pushNamed(
                                AppRouter.chatDetail,
                                arguments: chat,
                              );
                              ref.read(conversationsProvider.notifier).load();
                            },
                          ).animate().fadeIn(delay: (40 * index).ms);
                        },
                      ),
                    ),
    );
  }
}

class _ChatTile extends StatelessWidget {
  const _ChatTile({
    required this.chat,
    required this.onTap,
  });

  final Conversation chat;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final timeStr = chat.lastMessageAt != null
        ? _formatTime(chat.lastMessageAt!)
        : '';

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: Stack(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppTheme.primary.withValues(alpha: 0.15),
            backgroundImage: chat.partnerPhotoUrl != null &&
                    chat.partnerPhotoUrl!.isNotEmpty
                ? NetworkImage(chat.partnerPhotoUrl!)
                : null,
            child: chat.partnerPhotoUrl == null ||
                    chat.partnerPhotoUrl!.isEmpty
                ? Text(
                    chat.partnerName.isNotEmpty
                        ? chat.partnerName[0].toUpperCase()
                        : 'U',
                    style: const TextStyle(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 20,
                    ),
                  )
                : null,
          ),
          if (chat.isOnline)
            Positioned(
              right: 2,
              bottom: 2,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    width: 2,
                  ),
                ),
              ),
            ),
        ],
      ),
      title: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    chat.partnerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                if (chat.isVerifiedByChurch) ...[
                  const Gap(4),
                  const Icon(
                    Icons.verified_rounded,
                    size: 16,
                    color: AppTheme.secondary,
                  ),
                ],
              ],
            ),
          ),
          Text(
            timeStr,
            style: TextStyle(
              fontSize: 12,
              color: chat.unreadCount > 0
                  ? AppTheme.primary
                  : Colors.grey[500],
              fontWeight:
                  chat.unreadCount > 0 ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
      subtitle: Row(
        children: [
          Expanded(
            child: Text(
              chat.lastMessage ?? 'Matched! Say hello 👋',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: chat.unreadCount > 0
                    ? Theme.of(context).colorScheme.onSurface
                    : Colors.grey[600],
                fontWeight:
                    chat.unreadCount > 0 ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
          ),
          if (chat.unreadCount > 0) ...[
            const Gap(8),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: AppTheme.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${chat.unreadCount}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
      onTap: onTap,
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inDays == 0) {
      return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } else if (diff.inDays == 1) {
      return 'Yesterday';
    } else {
      return '${dt.month}/${dt.day}';
    }
  }
}
