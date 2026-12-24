import 'package:campus_notify/features/announcements/data/repositories/announcement_repository_impl.dart';
import 'package:campus_notify/features/announcements/presentation/providers/announcement_feed_providers.dart';
import 'package:campus_notify/features/announcements/presentation/widgets/announcement_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AnnouncementRepositoryImpl Stale-While-Revalidate cache', () {
    test('permintaan halaman sama kedua kali dilayani dari cache', () async {
      final repo = AnnouncementRepositoryImpl(
        totalItems: 45,
        networkDelay: Duration.zero,
      );

      final first = await repo.fetchPage(page: 1, pageSize: 20);
      expect(first, hasLength(20));
      expect(repo.networkCalls, 1);
      expect(repo.cacheHits, 0);

      final second = await repo.fetchPage(page: 1, pageSize: 20);
      expect(second, hasLength(20));
      expect(repo.networkCalls, 1);
      expect(repo.cacheHits, 1);
    });

    test('forceRefresh saat offline jatuh kembali ke cache', () async {
      final repo = AnnouncementRepositoryImpl(
        totalItems: 30,
        networkDelay: Duration.zero,
      );

      final initial = await repo.fetchPage(page: 1, pageSize: 20);
      expect(initial, hasLength(20));

      repo.simulateOffline = true;
      final fallback = await repo.fetchPage(
        page: 1,
        pageSize: 20,
        forceRefresh: true,
      );
      expect(fallback, hasLength(20));
      expect(repo.cacheHits, 1);
    });
  });

  group('AnnouncementFeedNotifier pagination', () {
    test('memuat 20 item per halaman hingga habis', () async {
      final repo = AnnouncementRepositoryImpl(
        totalItems: 35,
        networkDelay: Duration.zero,
      );
      final container = ProviderContainer(
        overrides: [announcementRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);

      await container.read(announcementFeedProvider.notifier).loadInitial();
      var state = container.read(announcementFeedProvider);
      expect(state.items, hasLength(20));
      expect(state.hasMore, isTrue);

      await container.read(announcementFeedProvider.notifier).loadNextPage();
      state = container.read(announcementFeedProvider);
      expect(state.items, hasLength(35));
      expect(state.hasMore, isFalse);

      // Panggilan ekstra setelah habis tidak memicu fetch ulang.
      final callsBefore = repo.networkCalls;
      await container.read(announcementFeedProvider.notifier).loadNextPage();
      expect(repo.networkCalls, callsBefore);
    });
  });

  group('Isolasi rebuild dengan Riverpod select()', () {
    testWidgets('toggle bookmark pada kartu #1 tidak memicu rebuild kartu #2', (
      tester,
    ) async {
      final repo = AnnouncementRepositoryImpl(
        totalItems: 5,
        networkDelay: Duration.zero,
      );
      final items = await repo.fetchPage(page: 1, pageSize: 5);

      var card1Builds = 0;
      var card2Builds = 0;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [announcementRepositoryProvider.overrideWithValue(repo)],
          child: MaterialApp(
            home: Scaffold(
              body: ListView(
                children: [
                  AnnouncementCard(
                    announcement: items[0],
                    onBuildCount: () => card1Builds++,
                  ),
                  AnnouncementCard(
                    announcement: items[1],
                    onBuildCount: () => card2Builds++,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(card1Builds, 1);
      expect(card2Builds, 1);

      // Toggle bookmark pada kartu #1.
      await tester.tap(find.byIcon(Icons.bookmark_border).first);
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.bookmark), findsOneWidget);
      // Baik kartu #1 maupun kartu #2 tidak ikut rebuild; hanya _BookmarkButton #1!
      expect(card1Builds, 1);
      expect(card2Builds, 1);
    });
  });
}
