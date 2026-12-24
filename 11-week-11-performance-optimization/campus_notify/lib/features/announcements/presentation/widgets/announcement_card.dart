import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../routes.dart';
import '../../domain/entities/announcement.dart';
import '../providers/announcement_feed_providers.dart';

/// Kartu pengumuman teroptimasi:
/// - const constructor & widget ringan (Card.outlined tanpa Opacity/double shadow)
/// - dibungkus RepaintBoundary untuk isolasi rasterisasi GPU
/// - tombol bookmark memakai Riverpod select() agar hanya 1 ikon yang rebuild
class AnnouncementCard extends StatelessWidget {
  const AnnouncementCard({
    required this.announcement,
    this.onBuildCount,
    super.key,
  });

  final Announcement announcement;
  final VoidCallback? onBuildCount;

  @override
  Widget build(BuildContext context) {
    onBuildCount?.call();
    return RepaintBoundary(
      child: Card.outlined(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        child: ListTile(
          onTap: () => context.push(announcementRoute('${announcement.id}')),
          leading: CircleAvatar(child: Text('${announcement.id}')),
          title: Text(
            announcement.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                announcement.summary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              _CategoryBadge(label: announcement.category),
            ],
          ),
          trailing: _BookmarkButton(announcementId: announcement.id),
        ),
      ),
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  const _CategoryBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(label, style: Theme.of(context).textTheme.labelSmall),
      ),
    );
  }
}

class _BookmarkButton extends ConsumerWidget {
  const _BookmarkButton({required this.announcementId});

  final int announcementId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(
      announcementFeedProvider.select(
        (s) => s.bookmarkedIds.contains(announcementId),
      ),
    );
    return IconButton(
      tooltip: saved ? 'Hapus simpanan' : 'Simpan pengumuman',
      icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
      onPressed: () => ref
          .read(announcementFeedProvider.notifier)
          .toggleBookmark(announcementId),
    );
  }
}
