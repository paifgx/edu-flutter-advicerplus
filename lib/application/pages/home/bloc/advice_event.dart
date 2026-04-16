import 'package:equatable/equatable.dart';

/// Events des Home-Screens.
///
/// Bewusst klein gehalten: der User kann genau eine Aktion auslösen —
/// einen neuen Advice anfordern. Eventuell weitere Events folgen,
/// wenn Filter / Cancel hinzukommen.
sealed class AdviceEvent extends Equatable {
  const AdviceEvent();

  @override
  List<Object?> get props => const [];
}

/// User hat den "Neuen Advice laden"-Button gedrückt.
class AdviceRequested extends AdviceEvent {
  const AdviceRequested();
}
