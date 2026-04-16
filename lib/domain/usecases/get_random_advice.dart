import 'package:fpdart/fpdart.dart';

import '../entities/advice_entity.dart';
import '../failures/failures.dart';
import '../repositories/advice_repository.dart';

/// Holt einen zufälligen Advice — die Hauptaktion auf dem Home-Screen.
///
/// Single Responsibility: keine zusätzliche Logik, nur Delegation.
/// Sobald wir an Tag 4 echte API-Calls bekommen oder z. B. eine
/// "kein Advice darf zweimal hintereinander auftauchen"-Regel
/// einbauen wollen, lebt diese Logik genau hier.
class GetRandomAdvice {
  const GetRandomAdvice({required this.repository});

  final AdviceRepository repository;

  Future<Either<Failure, AdviceEntity>> call() {
    return repository.getRandomAdvice();
  }
}
