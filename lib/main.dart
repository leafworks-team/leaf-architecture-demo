import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:leaf_architecture/leaf_architecture.dart';

import 'core/design/theme.dart';
import 'l10n/app_localizations.dart';
import 'presentation/common/theme_mode_mapper.dart';
import 'presentation/router/app_router.dart';
import 'presentation/settings/viewmodels/theme_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Storage opens asynchronously, so open it before runApp and hand it to Riverpod.
  final storage = await StorageService.open();
  runApp(
    ProviderScope(overrides: [storageServiceProvider.overrideWithValue(storage)], child: const ArchitectureSampleApp()),
  );
}

class ArchitectureSampleApp extends ConsumerWidget {
  const ArchitectureSampleApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeViewModelProvider).toThemeMode();
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context)?.app_title ?? 'Flutter Architecture Sample',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('ja'), Locale('ko')],
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
