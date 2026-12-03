import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design/tokens.dart';
import '../../domain/entities/photo_entity.dart';
import '../../l10n/app_localizations.dart';
import '../favorite/viewmodels/favorite_viewmodel.dart';

/// Shared photo tile with a per-item favorite action backed by [toggleFavoriteMutation].
class PhotoCard extends ConsumerWidget {
  const PhotoCard({
    super.key,
    required this.photo,
    required this.isFavorite,
    required this.onTap,
    this.selected = false,
  });

  final PhotoEntity photo;
  final bool isFavorite;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final mutation = toggleFavoriteMutation(photo.id);
    final saving = ref.watch(mutation).isPending;

    ref.listen(mutation, (_, next) {
      if (next.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(strings.favorite_action_failed)));
      }
    });

    return Material(
      color: colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: selected ? colors.textPrimary : colors.border, width: selected ? 2 : 1),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          InkWell(
            onTap: onTap,
            child: Semantics(
              image: true,
              label: photo.description ?? photo.id,
              child: Image.network(
                photo.thumbUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => ColoredBox(
                  color: colors.subtle,
                  child: Icon(Icons.photo_outlined, color: colors.textSecondary),
                ),
              ),
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: DecoratedBox(
              decoration: BoxDecoration(color: colors.favoriteBackdrop, shape: BoxShape.circle),
              child: IconButton(
                key: ValueKey('favorite-toggle-${photo.id}'),
                tooltip: strings.favorite_action_toggle,
                visualDensity: VisualDensity.compact,
                iconSize: 18,
                onPressed: saving ? null : () => ref.read(favoriteViewModelProvider.notifier).toggle(photo),
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? colors.favoriteActive : Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
