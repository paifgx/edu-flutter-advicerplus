import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'theme_event.dart';

/// Hält den aktuellen [ThemeMode] der gesamten App.
///
/// Als BLoC modelliert, damit Theme-Wechsel als Events im
/// [BlocObserver] sichtbar sind und das Muster konsistent zur
/// übrigen Presentation-Schicht bleibt.
///
/// Lebt im Singleton-Scope (Composition Root), damit der Modus
/// auch nach Re-Builds und Page-Wechseln erhalten bleibt.
class ThemeBloc extends Bloc<ThemeEvent, ThemeMode> {
  ThemeBloc() : super(ThemeMode.system) {
    on<ThemeCycled>(_onCycled);
    on<ThemeModeChanged>(_onModeChanged);
  }

  void _onCycled(ThemeCycled event, Emitter<ThemeMode> emit) {
    emit(switch (state) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    });
  }

  void _onModeChanged(ThemeModeChanged event, Emitter<ThemeMode> emit) {
    emit(event.mode);
  }
}
