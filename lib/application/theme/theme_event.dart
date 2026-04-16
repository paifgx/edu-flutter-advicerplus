import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Events für den app-weiten Theme-Modus.
sealed class ThemeEvent extends Equatable {
  const ThemeEvent();

  @override
  List<Object?> get props => const [];
}

/// User möchte zum nächsten [ThemeMode] wechseln (System → Hell → Dunkel).
class ThemeCycled extends ThemeEvent {
  const ThemeCycled();
}

/// Explizite Auswahl eines Modus (z. B. für spätere Settings-Screens).
class ThemeModeChanged extends ThemeEvent {
  const ThemeModeChanged(this.mode);

  final ThemeMode mode;

  @override
  List<Object?> get props => [mode];
}
