import '../../domain/entities/announcement.dart';
import '../../domain/repositories/announcement_repository.dart';

const _kCategories = ['Akademik', 'Beasiswa', 'Kemahasiswaan', 'Jadwal', 'UKM'];

/// Repository teroptimasi dengan caching Stale-While-Revalidate per halaman.
class AnnouncementRepositoryImpl implements AnnouncementRepository {
  AnnouncementRepositoryImpl({
    this.totalItems = 200,
    this.networkDelay = const Duration(milliseconds: 120),
    this.simulateOffline = false,
  });

  final int totalItems;
  final Duration networkDelay;
  bool simulateOffline;

  int networkCalls = 0;
  int cacheHits = 0;

  late final List<Announcement> _source = _buildDataset();
  final Map<int, List<Announcement>> _pageCache = {};

  List<Announcement> _buildDataset() {
    final base = DateTime(2026, 10, 26, 8);
    return List<Announcement>.unmodifiable(
      List<Announcement>.generate(totalItems, (index) {
        final id = index + 1;
        final category = _kCategories[index % _kCategories.length];
        return Announcement(
          id: id,
          title: 'Pengumuman Kampus #$id - Info $category',
          category: category,
          summary:
              'Informasi resmi bagian $category untuk mahasiswa semester aktif '
              'terkait jadwal kegiatan, administrasi, dan tenggat berkas #$id.',
          publishedAt: base.subtract(Duration(hours: index * 3)),
        );
      }),
    );
  }

  List<Announcement>? readCachedPage(int page) => _pageCache[page];

  void clearCache() => _pageCache.clear();

  @override
  Future<List<Announcement>> fetchAll() async {
    networkCalls++;
    await Future<void>.delayed(networkDelay);
    if (simulateOffline) throw Exception('Offline');
    return _source;
  }

  @override
  Future<List<Announcement>> fetchPage({
    required int page,
    int pageSize = 20,
    bool forceRefresh = false,
  }) async {
    final cached = _pageCache[page];
    if (cached != null && !forceRefresh) {
      cacheHits++;
      return cached;
    }

    try {
      networkCalls++;
      if (networkDelay > Duration.zero) {
        await Future<void>.delayed(networkDelay);
      }
      if (simulateOffline) throw Exception('Offline');
      final start = (page - 1) * pageSize;
      if (start >= _source.length) return const [];
      final end = (start + pageSize).clamp(0, _source.length);
      final fresh = List<Announcement>.unmodifiable(
        _source.sublist(start, end),
      );
      _pageCache[page] = fresh;
      return fresh;
    } on Exception {
      if (cached != null) {
        cacheHits++;
        return cached;
      }
      rethrow;
    }
  }
}
