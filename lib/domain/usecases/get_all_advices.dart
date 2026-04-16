import 'package:fpdart/fpdart.dart';

import '../entities/advice_entity.dart';
import '../failures/failures.dart';
import '../repositories/advice_repository.dart';

/// Liefert die komplette Bibliothek aller Advices.
///
/// Wird vom [LibraryBloc] beim Eintritt in den Library-Tab aufgerufen.
class GetAllAdvices {
  const GetAllAdvices({required this.repository});

  final AdviceRepository repository;

  Future<Either<Failure, List<AdviceEntity>>> call() {
    return repository.getAllAdvices();
  }
}
