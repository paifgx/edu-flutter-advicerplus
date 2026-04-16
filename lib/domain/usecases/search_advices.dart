import 'package:fpdart/fpdart.dart';

import '../entities/advice_entity.dart';
import '../failures/failures.dart';
import '../repositories/advice_repository.dart';

/// Filtert die Advice-Liste nach einem Suchbegriff.
///
/// Hat hier echten Mehrwert gegenüber einer reinen Repository-Methode:
/// Die Filter-Logik (Case-Insensitive, suchen in mehreren Feldern) ist
/// Business-Logik der Library-Funktion und gehört in die Domain — nicht
/// in den Bloc (Presentation) und nicht in das Repository (Data).
class SearchAdvices {
  const SearchAdvices({required this.repository});

  final AdviceRepository repository;

  Future<Either<Failure, List<AdviceEntity>>> call(String query) async {
    final result = await repository.getAllAdvices();
    return result.map((advices) {
      final q = query.trim().toLowerCase();
      if (q.isEmpty) return advices;
      return advices.where((a) {
        return a.text.toLowerCase().contains(q) ||
            a.source.toLowerCase().contains(q) ||
            a.category.toLowerCase().contains(q);
      }).toList();
    });
  }
}
