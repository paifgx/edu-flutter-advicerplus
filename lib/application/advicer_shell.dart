import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'favorites/favorites_screen.dart';
import 'pages/form_demo/form_demo_screen.dart';
import 'pages/home/home_screen.dart';
import 'pages/library/library_screen.dart';
import 'theme/theme_bloc.dart';
import 'theme/theme_event.dart';

/// Shell mit [NavigationBar] zwischen Home, Bibliothek und Favoriten.
///
/// Der Theme-Toggle feuert Events am [ThemeBloc] aus dem Widget-Baum.
class AdvicerShell extends StatefulWidget {
  const AdvicerShell({super.key});

  @override
  State<AdvicerShell> createState() => _AdvicerShellState();
}

class _AdvicerShellState extends State<AdvicerShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Advicer+'),
        actions: const [_ThemeToggleButton()],
      ),
      body: IndexedStack(
        index: _index,
        children: const [
          HomeScreen(),
          LibraryScreen(),
          FavoritesScreen(),
          FormDemoScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Start',
          ),
          NavigationDestination(
            icon: Icon(Icons.library_books_outlined),
            selectedIcon: Icon(Icons.library_books),
            label: 'Bibliothek',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favoriten',
          ),
          NavigationDestination(
            icon: Icon(Icons.edit_note_outlined),
            selectedIcon: Icon(Icons.edit_note),
            label: 'Formular',
          ),
        ],
      ),
    );
  }
}

/// Eigenes Widget für den Toggle, damit nur dieser Button rebuildet.
class _ThemeToggleButton extends StatelessWidget {
  const _ThemeToggleButton();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeMode>(
      builder: (context, mode) {
        return IconButton(
          tooltip: 'Darstellung: ${_label(mode)}',
          onPressed: () =>
              context.read<ThemeBloc>().add(const ThemeCycled()),
          icon: Icon(_icon(mode)),
        );
      },
    );
  }

  String _label(ThemeMode mode) => switch (mode) {
        ThemeMode.system => 'System',
        ThemeMode.light => 'Hell',
        ThemeMode.dark => 'Dunkel',
      };

  IconData _icon(ThemeMode mode) => switch (mode) {
        ThemeMode.system => Icons.brightness_auto,
        ThemeMode.light => Icons.light_mode,
        ThemeMode.dark => Icons.dark_mode,
      };
}
