import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/tokens.dart';
import '../../../domain/entities/photo_entity.dart';
import '../../../domain/entities/photo_failure.dart';
import '../../../l10n/app_localizations.dart';
import '../../favorite/viewmodels/favorite_viewmodel.dart';
import '../viewmodels/photo_detail_viewmodel.dart';

/// Detail route opened via `/photos/:id`. Takes only [photoId] so deep links work identically to in-app navigation.
class PhotoDetailScreen extends StatelessWidget {
  const PhotoDetailScreen({super.key, required this.photoId});

  final String photoId;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(strings.photo_detail_screen_title)),
      body: PhotoDetailPane(photoId: photoId),
    );
  }
}

/// Reusable detail body shared by [PhotoDetailScreen] and the two-pane layout in `PhotoScreen`.
class PhotoDetailPane extends ConsumerWidget {
  const PhotoDetailPane({super.key, required this.photoId});

  final String photoId;

  static String failureText(AppLocalizations strings, Object error) {
    final kind = error is PhotoFailure ? error.kind : PhotoFailureKind.unknown;
    return switch (kind) {
      PhotoFailureKind.network => strings.photo_screen_failure_network,
      PhotoFailureKind.server => strings.photo_screen_failure_server,
      PhotoFailureKind.unknown => strings.photo_screen_failure_unknown,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final detail = ref.watch(photoDetailProvider(photoId));
    final favorites = ref.watch(favoriteViewModelProvider).asData?.value ?? const [];
    final isFavorite = favorites.any((item) => item.photo.id == photoId);
    final mutation = toggleFavoriteMutation(photoId);
    final saving = ref.watch(mutation).isPending;

    ref.listen(mutation, (_, next) {
      if (next.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(strings.favorite_action_failed)));
      }
    });

    return detail.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(failureText(strings, error)),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => ref.invalidate(photoDetailProvider(photoId)),
              child: Text(strings.photo_screen_retry),
            ),
          ],
        ),
      ),
      data: (PhotoEntity photo) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 360),
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: Image.network(
                  photo.url,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => ColoredBox(
                    color: colors.subtle,
                    child: Icon(Icons.photo_outlined, size: 48, color: colors.textSecondary),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  photo.description?.trim().isNotEmpty == true
                      ? photo.description!
                      : strings.photo_detail_screen_no_description,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: colors.textPrimary),
                ),
              ),
              IconButton(
                key: ValueKey('detail-favorite-toggle-${photo.id}'),
                tooltip: strings.favorite_action_toggle,
                onPressed: saving ? null : () => ref.read(favoriteViewModelProvider.notifier).toggle(photo),
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? colors.favoriteActive : colors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
