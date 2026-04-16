// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'advice_slip_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdviceSlipResponse _$AdviceSlipResponseFromJson(Map<String, dynamic> json) =>
    AdviceSlipResponse(
      slip: AdviceSlip.fromJson(json['slip'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$AdviceSlipResponseToJson(AdviceSlipResponse instance) =>
    <String, dynamic>{'slip': instance.slip};

AdviceSlip _$AdviceSlipFromJson(Map<String, dynamic> json) => AdviceSlip(
  id: (json['id'] as num).toInt(),
  advice: json['advice'] as String,
);

Map<String, dynamic> _$AdviceSlipToJson(AdviceSlip instance) =>
    <String, dynamic>{'id': instance.id, 'advice': instance.advice};
