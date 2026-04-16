import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/advice_entity.dart';

part 'advice_model.g.dart';

/// Datenobjekt für die Data-Schicht.
///
/// Erbt von [AdviceEntity] und ergänzt die Serialisierung via
/// `json_serializable`. Die generierten Methoden `fromJson` / `toJson`
/// ersetzen das bisherige manuelle `fromMap` / `toMap` — das Konzept
/// ist dasselbe, nur per Code-Generation statt Handarbeit.
///
/// Nach einer Änderung: `dart run build_runner build`
@JsonSerializable()
class AdviceModel extends AdviceEntity {
  const AdviceModel({
    required super.id,
    required super.text,
    required super.source,
    required super.category,
  });

  /// Erzeugt ein Model aus einer `Map` — generiert durch `json_serializable`.
  factory AdviceModel.fromJson(Map<String, dynamic> json) =>
      _$AdviceModelFromJson(json);

  /// Serialisiert das Model in eine `Map` — generiert durch `json_serializable`.
  Map<String, dynamic> toJson() => _$AdviceModelToJson(this);
}
