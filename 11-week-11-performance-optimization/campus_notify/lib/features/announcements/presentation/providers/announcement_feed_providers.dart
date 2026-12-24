import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/announcement_repository_impl.dart';
import '../../domain/entities/announcement.dart';
import '../../domain/repositories/announcement_repository.dart';

const kAnnouncementPageSize = 20;

final announcementRepositoryProvider = Provider<AnnouncementRepository>(
  (ref) => AnnouncementRepositoryImpl(),
);

class AnnouncementFeedState {
  const AnnouncementFeedState({
    this.items = const [],
    this.bookmarkedIds = const {},
    this.page = 0,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.fromCache = false,
  });

  final List<Announcement> items;
  final Set<int> bookmarkedIds;
  final int page;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final bool fromCache;

  AnnouncementFeedState copyWith({
    List<Announcement>? items,
    Set<int>? bookmarkedIds,
    int? page,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    bool? fromCache,
  }) {
    return AnnouncementFeedState(
      items: items ?? this.items,
      bookmarkedIds: bookmarkedIds ?? this.bookmarkedIds,
      page: page ?? this.page,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      fromCache: fromCache ?? this.fromCache,
    );
  }
}

/// Notifier teroptimasi dengan pagination (20 item/halaman) dan Stale-While-Revalidate.
class AnnouncementFeedNotifier extends Notifier<AnnouncementFeedState> {
  @override
  AnnouncementFeedState build() {
    Future<void>.microtask(loadInitial);
    return const AnnouncementFeedState(isLoading: true);
  }

  Future<void> loadInitial({bool forceRefresh = false}) async {
    final repo = ref.read(announcementRepositoryProvider);

    // Stale-While-Revalidate: tampilkan cache segera jika tersedia saat refresh.
    if (repo is AnnouncementRepositoryImpl) {
      final cached = repo.readCachedPage(1);
      if (cached != null && cached.isNotEmpty) {
        state = state.copyWith(
          items: cached,
          page: 1,
          isLoading: false,
          fromCache: true,
          hasMore: cached.length == kAnnouncementPageSize,
        );
      }
    }

    if (state.items.isEmpty) {
      state = state.copyWith(isLoading: true);
    }

    final page1 = await repo.fetchPage(
      page: 1,
      pageSize: kAnnouncementPageSize,
      forceRefresh: forceRefresh,
    );

    state = state.copyWith(
      items: page1,
      page: 1,
      isLoading: false,
      isLoadingMore: false,
      hasMore: page1.length == kAnnouncementPageSize,
      fromCache: !forceRefresh && state.fromCache,
    );
  }

  Future<void> loadNextPage() async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) return;
    state = state.copyWith(isLoadingMore: true);
    final nextPage = state.page + 1;
    final nextItems = await ref
        .read(announcementRepositoryProvider)
        .fetchPage(page: nextPage, pageSize: kAnnouncementPageSize);

    if (nextItems.isEmpty) {
      state = state.copyWith(isLoadingMore: false, hasMore: false);
      return;
    }

    state = state.copyWith(
      items: [...state.items, ...nextItems],
      page: nextPage,
      isLoadingMore: false,
      hasMore: nextItems.length == kAnnouncementPageSize,
    );
  }

  void toggleBookmark(int id) {
    final next = Set<int>.from(state.bookmarkedIds);
    if (!next.remove(id)) next.add(id);
    state = state.copyWith(bookmarkedIds: next);
  }
}

final announcementFeedProvider =
    NotifierProvider<AnnouncementFeedNotifier, AnnouncementFeedState>(
      AnnouncementFeedNotifier.new,
    );
