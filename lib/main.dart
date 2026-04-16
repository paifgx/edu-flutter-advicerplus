import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'application/advicer_plus_app.dart';
import 'core/observer/app_bloc_observer.dart';
import 'injection.dart' as di;

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Globaler Observer für alle BLoCs (Stretch Goal Tag 3).
  Bloc.observer = AppBlocObserver();

  // Composition Root befüllen, BEVOR die App startet.
  di.init();

  runApp(const AdvicerPlusApp());
}
