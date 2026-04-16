import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Globales Logging für alle BLoCs in der App.
///
/// Wird einmal in `main.dart` als `Bloc.observer = AppBlocObserver()`
/// gesetzt. Liefert ein lesbares Debug-Log über jeden Event und jede
/// State-Änderung — sehr nützlich, wenn etwas "still" nicht passiert.
class AppBlocObserver extends BlocObserver {
  @override
  void onEvent(Bloc<dynamic, dynamic> bloc, Object? event) {
    super.onEvent(bloc, event);
    debugPrint('🔵 ${bloc.runtimeType}  ←  $event');
  }

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    debugPrint('🟢 ${bloc.runtimeType}  →  ${change.nextState.runtimeType}');
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    debugPrint('🔴 ${bloc.runtimeType}  !  $error');
    super.onError(bloc, error, stackTrace);
  }
}
