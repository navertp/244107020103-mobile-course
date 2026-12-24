import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/format.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../providers/announcement_feed_providers.dart';
import '../providers/push_providers.dart';
import '../widgets/announcement_card.dart';

/// Versi TEROPTIMASI (sesudah optimasi Minggu 11):
/// 1. ListView.builder + pagination infinite scroll (20 item per halaman)
/// 2. const constructor + widget terpisah (AnnouncementCard, _HeaderTitle, _TokenHeader)
/// 3. RepaintBoundary pada setiap kartu untuk isolasi rasterisasi GPU
/// 4. Riverpod select() untuk menghindari rebuild seluruh list saat bookmark berubah
/// 5. Stale-While-Revalidate cache di AnnouncementRepositoryImpl
/// 6. ScrollController di-dispose bersih untuk mencegah memory leak
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(ref.read(pushTokenProvider.notifier).setup());
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 250) {
      unawaited(ref.read(announcementFeedProvider.notifier).loadNextPage());
    }
  }

  Future<void> _refresh() => ref
      .read(announcementFeedProvider.notifier)
      .loadInitial(forceRefresh: true);

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(announcementFeedProvider.select((s) => s.items));
    final isLoading = ref.watch(
      announcementFeedProvider.select((s) => s.isLoading),
    );
    final hasMore = ref.watch(
      announcementFeedProvider.select((s) => s.hasMore),
    );

    return Scaffold(
      appBar: AppBar(
        title: const _HeaderTitle(),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
            onPressed: _refresh,
          ),
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authStateProvider.notifier).logout(),
          ),
        ],
      ),
      body: isLoading && items.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _refresh,
              child: ListView.builder(
                controller: _scrollController,
                itemCount: items.length + 1 + (hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == 0) return const _TokenHeader();
                  final itemIndex = index - 1;
                  if (itemIndex >= items.length) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  final item = items[itemIndex];
                  return AnnouncementCard(
                    key: ValueKey<int>(item.id),
                    announcement: item,
                  );
                },
              ),
            ),
    );
  }
}

class _HeaderTitle extends ConsumerWidget {
  const _HeaderTitle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedCount = ref.watch(
      announcementFeedProvider.select((s) => s.bookmarkedIds.length),
    );
    return Text('Campus Notify ($savedCount disimpan)');
  }
}

class _TokenHeader extends ConsumerWidget {
  const _TokenHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final token = ref.watch(pushTokenProvider.select((s) => s.value));
    return RepaintBoundary(
      child: ListTile(
        leading: const Icon(Icons.vpn_key_outlined),
        title: const Text('FCM token (terpotong)'),
        subtitle: Text(shortToken(token)),
      ),
    );
  }
}
