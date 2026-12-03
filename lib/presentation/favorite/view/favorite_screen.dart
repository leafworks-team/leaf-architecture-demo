import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/tokens.dart';
import '../../../domain/entities/favorite_photo.dart';
import '../../../l10n/app_localizations.dart';
import '../../router/app_router.dart';
import '../viewmodels/favorite_viewmodel.dart';

class FavoriteScreen extends ConsumerWidget {
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final favorites = ref.watch(favoriteViewModelProvider);

    return Scaffold(
      appBar: AppBar(title: Text(strings.home_screen_tab_favorite)),
      body: favorites.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(strings.favorite_action_failed)),
        data: (items) {
          if (items.isEmpty) return Center(child: Text(strings.favorite_screen_empty));
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) => _FavoriteRow(item: items[index]),
          );
        },
      ),
    );
  }
}

class _FavoriteRow extends ConsumerWidget {
  const _FavoriteRow({required this.item});

  final FavoritePhoto item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final mutation = removeFavoriteMutation(item.photo.id);
    final removing = ref.watch(mutation).isPending;

    ref.listen(mutation, (_, next) {
      if (next.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(strings.favorite_action_failed)));
      }
    });

    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: () => context.go(Routes.photo(item.photo.id)),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: SizedBox(
            width: 56,
            height: 56,
            child: Image.network(
              item.photo.thumbUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => ColoredBox(
                color: colors.subtle,
                child: Icon(Icons.photo_outlined, color: colors.textSecondary),
              ),
            ),
          ),
        ),
        title: Text(
          item.photo.description?.trim().isNotEmpty == true
              ? item.photo.description!
              : strings.photo_detail_screen_no_description,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          item.photo.id,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.textSecondary),
        ),
        trailing: IconButton(
          key: ValueKey('favorite-remove-${item.photo.id}'),
          tooltip: strings.favorite_action_remove,
          onPressed: removing ? null : () => ref.read(favoriteViewModelProvider.notifier).remove(item.photo.id),
          icon: Icon(Icons.delete_outline, color: colors.textSecondary),
        ),
      ),
    );
  }
}
