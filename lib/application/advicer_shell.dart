import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'pages/home/home_screen.dart';
import 'pages/library/library_screen.dart';
import 'theme/theme_bloc.dart';
import 'theme/theme_event.dart';

/// Shell mit [NavigationBar] zwischen Home und Bibliothek.
///
/// Der Theme-Toggle hängt nicht mehr an einem durchgereichten Callback,
/// sondern feuert Events am [ThemeBloc] aus dem Widget-Baum.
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
        ],
      ),
    );
  }
}

/// Eigenes Widget für den Toggle, damit nur dieser Button rebuildet,
/// wenn sich das Theme ändert (kein Rebuild der ganzen Shell).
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
