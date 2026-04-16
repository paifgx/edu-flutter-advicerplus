import 'package:json_annotation/json_annotation.dart';

part 'advice_slip_response.g.dart';

/// JSON-Modell für die äußere Antwort der Advice Slip API.
///
/// ```json
/// {
///   "slip": {
///     "id": 24,
///     "advice": "Don't eat yellow snow."
///   }
/// }
/// ```
///
/// Die Klasse wird durch `json_serializable` generiert — nach einer
/// Änderung `dart run build_runner build` laufen lassen.
@JsonSerializable()
class AdviceSlipResponse {
  const AdviceSlipResponse({required this.slip});

  final AdviceSlip slip;

  factory AdviceSlipResponse.fromJson(Map<String, dynamic> json) =>
      _$AdviceSlipResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AdviceSlipResponseToJson(this);
}

/// Das innere `slip`-Objekt mit `id` (int) und `advice` (String).
@JsonSerializable()
class AdviceSlip {
  const AdviceSlip({required this.id, required this.advice});

  final int id;
  final String advice;

  factory AdviceSlip.fromJson(Map<String, dynamic> json) =>
      _$AdviceSlipFromJson(json);

  Map<String, dynamic> toJson() => _$AdviceSlipToJson(this);
}
