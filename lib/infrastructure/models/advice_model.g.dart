// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'advice_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdviceModel _$AdviceModelFromJson(Map<String, dynamic> json) => AdviceModel(
  id: json['id'] as String,
  text: json['text'] as String,
  source: json['source'] as String,
  category: json['category'] as String,
);

Map<String, dynamic> _$AdviceModelToJson(AdviceModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'text': instance.text,
      'source': instance.source,
      'category': instance.category,
    };
