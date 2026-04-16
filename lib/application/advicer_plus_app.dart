import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/theme/app_theme.dart';
import '../injection.dart';
import 'advicer_shell.dart';
import 'favorites/favorites_bloc.dart';
import 'favorites/favorites_event.dart';
import 'theme/theme_bloc.dart';

/// Root-Widget der App.
///
/// Stellt den globalen [ThemeBloc] und den [FavoritesBloc] über den
/// gesamten Widget-Tree bereit. Der FavoritesBloc lädt die Favoriten
/// sofort beim Start, damit sie auf allen Screens verfügbar sind.
class AdvicerPlusApp extends StatelessWidget {
  const AdvicerPlusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>(create: (_) => sl<ThemeBloc>()),
        BlocProvider<FavoritesBloc>(
          create: (_) =>
              sl<FavoritesBloc>()..add(const FavoritesLoadRequested()),
        ),
      ],
      child: BlocBuilder<ThemeBloc, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Advicer+',
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: themeMode,
            home: const AdvicerShell(),
          );
        },
      ),
    );
  }
}
