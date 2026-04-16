import '../../domain/entities/advice_entity.dart';

/// Datenobjekt für die Data-Schicht.
///
/// Erbt von [AdviceEntity] und ergänzt die Serialisierung. Wenn die
/// Datenquelle morgen JSON liefert (Tag 4), bleibt nur diese Klasse
/// betroffen — Domain und Presentation merken nichts.
class AdviceModel extends AdviceEntity {
  const AdviceModel({
    required super.id,
    required super.text,
    required super.source,
    required super.category,
  });

  factory AdviceModel.fromMap(Map<String, dynamic> map) {
    return AdviceModel(
      id: map['id'] as String,
      text: map['text'] as String,
      source: map['source'] as String,
      category: map['category'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'text': text,
      'source': source,
      'category': category,
    };
  }
}
