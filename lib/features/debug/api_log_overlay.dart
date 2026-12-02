import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/api_log_provider.dart';
import '../../services/api_log_service.dart';

class ApiLogOverlay extends ConsumerWidget {
  const ApiLogOverlay({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logger = ref.watch(apiLogProvider);
    final entries = logger.entries;
    final running =
        entries.where((entry) => entry.status == ApiLogStatus.running).length;

    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        Positioned(
          right: 12,
          bottom: 16,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _showLogSheet(context, logger),
              borderRadius: BorderRadius.circular(24),
              child: Container(
                key: const Key('api-log-button'),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.82),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.api_rounded,
                        size: 18, color: Colors.white),
                    const SizedBox(width: 6),
                    Text(
                      running > 0 ? 'API $running running' : 'API Log',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showLogSheet(BuildContext context, ApiLogService logger) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Consumer(
          builder: (context, ref, _) {
            final entries = ref.watch(apiLogProvider).entries;
            return SafeArea(
              child: SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.65,
                child: Column(
                  children: [
                    ListTile(
                      title: const Text(
                        'API activity',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      trailing: TextButton(
                        onPressed: logger.clear,
                        child: const Text('Clear'),
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: entries.isEmpty
                          ? const Center(child: Text('No API calls yet'))
                          : ListView.separated(
                              itemCount: entries.length,
                              separatorBuilder: (_, __) =>
                                  const Divider(height: 1),
                              itemBuilder: (_, index) {
                                final entry = entries[index];
                                final color = switch (entry.status) {
                                  ApiLogStatus.running => Colors.blue,
                                  ApiLogStatus.success => Colors.green,
                                  ApiLogStatus.error => Colors.red,
                                };
                                final statusText =
                                    entry.status.name.toUpperCase();
                                return ListTile(
                                  leading: Icon(
                                    entry.status == ApiLogStatus.success
                                        ? Icons.check_circle_outline
                                        : entry.status == ApiLogStatus.error
                                            ? Icons.error_outline
                                            : Icons.sync,
                                    color: color,
                                  ),
                                  title: Text(entry.name),
                                  subtitle: Text(
                                    entry.error ??
                                        '$statusText at ${entry.startedAt.toLocal()}',
                                    style: TextStyle(
                                      color: entry.error == null
                                          ? null
                                          : Colors.red,
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
