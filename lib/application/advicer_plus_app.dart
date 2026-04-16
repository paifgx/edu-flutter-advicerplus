import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/theme/app_theme.dart';
import '../injection.dart';
import 'advicer_shell.dart';
import 'theme/theme_bloc.dart';

/// Root-Widget der App.
///
/// Stellt den globalen [ThemeBloc] über den gesamten Widget-Tree
/// bereit und bindet [MaterialApp.themeMode] reaktiv daran.
class AdvicerPlusApp extends StatelessWidget {
  const AdvicerPlusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ThemeBloc>(
      create: (_) => sl<ThemeBloc>(),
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
