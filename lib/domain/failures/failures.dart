import 'package:equatable/equatable.dart';

/// Basisklasse für alle fachlichen Fehler in der Domain.
///
/// Konkrete Subtypen werden im Repository aus Exceptions erzeugt
/// und mit einem [Either.left] zurückgegeben. Die Presentation-Schicht
/// kann per Pattern-Matching unterschiedlich reagieren.
sealed class Failure extends Equatable {
  const Failure({this.message = ''});

  final String message;

  @override
  List<Object?> get props => [message];
}

/// Ein simulierter "Server"-Fehler (heute lokal, ab Tag 4 echt).
class ServerFailure extends Failure {
  const ServerFailure({super.message = 'Datenquelle nicht erreichbar.'});
}

/// Probleme mit dem lokalen Cache (Verlauf, Favoriten, ...).
class CacheFailure extends Failure {
  const CacheFailure({super.message = 'Lokale Daten konnten nicht gelesen werden.'});
}

/// Ein konkreter Eintrag wurde nicht gefunden.
class NotFoundFailure extends Failure {
  const NotFoundFailure({super.message = 'Eintrag nicht gefunden.'});
}

/// Catch-All für unerwartete Fehler.
class UnexpectedFailure extends Failure {
  const UnexpectedFailure({super.message = 'Ein unerwarteter Fehler ist aufgetreten.'});
}
