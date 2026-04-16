import 'package:fpdart/fpdart.dart';

import '../entities/advice_entity.dart';
import '../failures/failures.dart';
import '../repositories/advice_repository.dart';

/// Liefert verwandte Advices zu einem gegebenen Eintrag.
///
/// "Verwandt" heißt aktuell: gleiche Kategorie, ohne den Original-Eintrag.
/// Die Definition lebt im Repository, weil sie data-nah ist — der UseCase
/// gibt nur den fachlichen Namen und limitiert das Ergebnis.
class GetRelatedAdvices {
  const GetRelatedAdvices({required this.repository});

  final AdviceRepository repository;

  Future<Either<Failure, List<AdviceEntity>>> call(
    AdviceEntity center, {
    int limit = 4,
  }) {
    return repository.getRelatedAdvices(center, limit: limit);
  }
}
