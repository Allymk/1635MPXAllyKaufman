import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'services/movie_repository.dart';
import 'viewmodels/discover_viewmodel.dart';
import 'viewmodels/swipes_viewmodel.dart';
import 'views/home_shell.dart';

/// Deep cinema indigo with an amber accent. Colors come from a Material 3
/// ColorScheme so foreground/background pairs meet WCAG AA contrast.
const Color _seed = Color(0xFF3D2C8D);
const Color _amber = Color(0xFFFFC107);

ThemeData _buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: _seed,
    brightness: Brightness.light,
  );
  final base = ThemeData(colorScheme: scheme, useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: scheme.surface,
    textTheme: base.textTheme.copyWith(
      headlineSmall: base.textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.3,
      ),
      titleLarge: base.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    chipTheme: base.chipTheme.copyWith(
      shape: const StadiumBorder(),
      side: BorderSide(color: scheme.outlineVariant),
    ),
    navigationBarTheme: NavigationBarThemeData(
      indicatorColor: _amber.withValues(alpha: 0.35),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

class MovieMatchApp extends StatelessWidget {
  const MovieMatchApp({
    super.key,
    required this.repository,
    required this.swipes,
  });

  final MovieRepository repository;
  final SwipesViewModel swipes;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<MovieRepository>.value(value: repository),
        ChangeNotifierProvider<SwipesViewModel>.value(value: swipes),
        ChangeNotifierProvider<DiscoverViewModel>(
          create: (_) =>
              DiscoverViewModel(repository, isSeen: swipes.hasSeen)..load(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'ReelMatch',
        theme: _buildTheme(),
        // Respect system text size, but keep layouts usable at the extremes.
        builder: (context, child) {
          final mq = MediaQuery.of(context);
          return MediaQuery(
            data: mq.copyWith(
              textScaler: mq.textScaler.clamp(
                minScaleFactor: 0.85,
                maxScaleFactor: 2.0,
              ),
            ),
            child: child!,
          );
        },
        home: const HomeShell(),
      ),
    );
  }
}
