import 'package:equatable/equatable.dart';

/// Events der Bibliothek (Liste + Suche).
sealed class LibraryEvent extends Equatable {
  const LibraryEvent();

  @override
  List<Object?> get props => const [];
}

/// Initiales Laden aller Einträge.
class LibraryLoadAllRequested extends LibraryEvent {
  const LibraryLoadAllRequested();
}

/// Suchtext hat sich geändert — Liste neu filtern.
class LibraryQueryChanged extends LibraryEvent {
  const LibraryQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}
