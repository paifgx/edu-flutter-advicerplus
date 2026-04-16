import 'package:fpdart/fpdart.dart';

import '../entities/advice_entity.dart';
import '../failures/failures.dart';

/// Vertrag für jede Quelle, die Advices liefern kann.
///
/// Lebt in der Domain — kennt weder HTTP, JSON, noch eine
/// konkrete Datenbank. Die Implementierung sitzt in der
/// Infrastructure-Schicht und implementiert genau dieses Interface.
abstract class AdviceRepository {
  /// Liefert einen zufällig gewählten Advice.
  Future<Either<Failure, AdviceEntity>> getRandomAdvice();

  /// Liefert die vollständige Liste verfügbarer Advices.
  Future<Either<Failure, List<AdviceEntity>>> getAllAdvices();

  /// Liefert Einträge derselben Kategorie wie [center], ohne [center] selbst.
  ///
  /// Maximal [limit] Treffer.
  Future<Either<Failure, List<AdviceEntity>>> getRelatedAdvices(
    AdviceEntity center, {
    int limit = 4,
  });
}
