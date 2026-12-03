import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/adaptive.dart';
import '../../../core/design/tokens.dart';
import '../../../domain/entities/photo_failure.dart';
import '../../../domain/entities/theme_preference.dart';
import '../../../l10n/app_localizations.dart';
import '../../common/photo_card.dart';
import '../../common/theme_mode_mapper.dart';
import '../../favorite/viewmodels/favorite_viewmodel.dart';
import '../../router/app_router.dart';
import '../../settings/viewmodels/theme_viewmodel.dart';
import '../state/photo_state.dart';
import '../viewmodels/photo_viewmodel.dart';
import 'photo_detail_screen.dart';

class PhotoScreen extends ConsumerStatefulWidget {
  const PhotoScreen({super.key});

  @override
  ConsumerState<PhotoScreen> createState() => _PhotoScreenState();
}

class _PhotoScreenState extends ConsumerState<PhotoScreen> {
  String? _selectedPhotoId;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(photoViewModelProvider.notifier).fetchPhotos());
  }

  static String failureText(AppLocalizations strings, PhotoFailureKind kind) => switch (kind) {
    PhotoFailureKind.network => strings.photo_screen_failure_network,
    PhotoFailureKind.server => strings.photo_screen_failure_server,
    PhotoFailureKind.unknown => strings.photo_screen_failure_unknown,
  };

  static String themeTooltip(AppLocalizations strings, ThemePreference preference) => switch (preference) {
    ThemePreference.system => strings.theme_toggle_tooltip_system,
    ThemePreference.light => strings.theme_toggle_tooltip_light,
    ThemePreference.dark => strings.theme_toggle_tooltip_dark,
  };

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final state = ref.watch(photoViewModelProvider);
    final viewModel = ref.read(photoViewModelProvider.notifier);
    final themePreference = ref.watch(themeViewModelProvider);
    final favoriteIds = {
      for (final item in ref.watch(favoriteViewModelProvider).asData?.value ?? const []) item.photo.id,
    };

    final media = MediaQuery.of(context);
    final twoPane = AppAdaptive.isTwoPane(media.size);

    // A failed next page keeps the grid and tells the user once, through a snack bar.
    ref.listen(photoViewModelProvider.select((state) => state.failure), (_, failure) {
      if (failure != null && ref.read(photoViewModelProvider).photos.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureText(strings, failure))));
      }
    });

    final Widget content = switch (state) {
      PhotoState(status: PhotoStatus.initial || PhotoStatus.loading) => const Center(
        child: CircularProgressIndicator(),
      ),
      PhotoState(status: PhotoStatus.failure, :final failure) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(failureText(strings, failure ?? PhotoFailureKind.unknown)),
            const SizedBox(height: 12),
            FilledButton(onPressed: viewModel.fetchPhotos, child: Text(strings.photo_screen_retry)),
          ],
        ),
      ),
      PhotoState(photos: final photos) when photos.isEmpty => Center(child: Text(strings.photo_screen_empty)),
      PhotoState(:final photos, :final status) => RefreshIndicator(
        onRefresh: viewModel.fetchPhotos,
        child: NotificationListener<ScrollEndNotification>(
          onNotification: (notification) {
            if (notification.metrics.extentAfter < 400) viewModel.fetchMorePhotos();
            return false;
          },
          child: GridView.builder(
            padding: const EdgeInsets.all(8),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: twoPane ? 2 : 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemCount: photos.length + (status == PhotoStatus.fetchingMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == photos.length) return const Center(child: CircularProgressIndicator());
              final photo = photos[index];
              return PhotoCard(
                photo: photo,
                isFavorite: favoriteIds.contains(photo.id),
                selected: twoPane && _selectedPhotoId == photo.id,
                onTap: () {
                  if (twoPane) {
                    setState(() => _selectedPhotoId = photo.id);
                  } else {
                    context.go(Routes.photo(photo.id));
                  }
                },
              );
            },
          ),
        ),
      ),
    };

    final Widget body;
    if (twoPane) {
      final split = AppAdaptive.splitX(
        media.size,
        media.displayFeatures,
        leftInset: media.padding.left,
        rightInset: media.padding.right,
      );
      body = Row(
        children: [
          SizedBox(width: split, child: content),
          VerticalDivider(width: 1, color: colors.border),
          Expanded(
            child: _selectedPhotoId == null
                ? Center(
                    child: Text(
                      strings.photo_screen_select_hint,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
                    ),
                  )
                : PhotoDetailPane(photoId: _selectedPhotoId!),
          ),
        ],
      );
    } else {
      body = content;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.home_screen_tab_photo),
        actions: [
          IconButton(
            key: const ValueKey('theme-toggle-button'),
            tooltip: themeTooltip(strings, themePreference),
            onPressed: () => ref.read(themeViewModelProvider.notifier).cycle(),
            icon: Icon(themePreference.icon),
          ),
        ],
      ),
      body: body,
    );
  }
}
