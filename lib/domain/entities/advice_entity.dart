import 'package:equatable/equatable.dart';

/// Reines Domain-Objekt für einen Advice.
///
/// Trägt nur fachliche Daten — kein JSON, keine Flutter-Abhängigkeit,
/// keine UI-Konzepte. Wird von der Domain konsumiert und von der
/// Data-Schicht durch ein Model erzeugt.
class AdviceEntity extends Equatable {
  const AdviceEntity({
    required this.id,
    required this.text,
    required this.source,
    required this.category,
  });

  final String id;
  final String text;
  final String source;
  final String category;

  /// Kürzt den Text auf [maxLength] Zeichen.
  ///
  /// Bewusst hier in der Entity, weil es eine fachliche Eigenschaft
  /// eines Advice ist, kein UI-Detail.
  String excerpt({int maxLength = 72}) {
    final trimmed = text.trim();
    if (trimmed.length <= maxLength) return trimmed;
    return '${trimmed.substring(0, maxLength).trim()}…';
  }

  @override
  List<Object?> get props => [id, text, source, category];
}
