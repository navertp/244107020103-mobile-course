import '../entities/announcement.dart';

abstract class AnnouncementRepository {
  Future<List<Announcement>> fetchAll();

  Future<List<Announcement>> fetchPage({
    required int page,
    int pageSize = 20,
    bool forceRefresh = false,
  });
}
