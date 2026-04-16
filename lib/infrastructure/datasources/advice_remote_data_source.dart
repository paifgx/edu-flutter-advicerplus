import 'dart:convert';

import 'package:dio/dio.dart';

import '../exceptions/exceptions.dart';
import '../models/advice_model.dart';
import '../models/advice_slip_response.dart';

/// Vertrag der entfernten Datenquelle (Advice Slip API).
abstract class AdviceRemoteDataSource {
  /// Holt einen zufälligen Advice von der API.
  Future<AdviceModel> getRandomAdvice();
}

/// Implementierung gegen die Advice Slip JSON API.
///
/// Nutzt [Dio] als HTTP-Client (Constructor Injection für Testbarkeit).
/// Wandelt die API-Antwort (`{"slip":{"id":..,"advice":".."}}``) in ein
/// [AdviceModel] um, das automatisch auch eine [AdviceEntity] ist.
///
/// Bei Nicht-200-Status wirft sie [ServerException], bei unerwarteter
/// JSON-Struktur eine [ParsingException]. Beide werden im Repository
/// in [Failure]-Objekte übersetzt.
class AdviceRemoteDataSourceImpl implements AdviceRemoteDataSource {
  AdviceRemoteDataSourceImpl({required this.client});

  final Dio client;

  static const _baseUrl = 'https://api.adviceslip.com';

  @override
  Future<AdviceModel> getRandomAdvice() async {
    final Response<dynamic> response;

    try {
      response = await client.get<dynamic>(
        '$_baseUrl/advice',
        options: Options(
          headers: {'Accept': 'application/json'},
          responseType: ResponseType.json,
        ),
      );
    } on DioException catch (e) {
      // Dio wirft bei Timeout, DNS-Fehler, Connection-Refused etc.
      // automatisch eine DioException. Wir übersetzen sie in unsere
      // eigene Exception-Hierarchie.
      throw ServerException(
        statusCode: e.response?.statusCode,
        message: _dioExceptionMessage(e),
      );
    }

    if (response.statusCode == null || response.statusCode! < 200 || response.statusCode! > 299) {
      throw ServerException(
        statusCode: response.statusCode,
        message: 'Server antwortete mit Status ${response.statusCode}',
      );
    }

    // Die Advice-Slip-API meldet teils `Content-Type: text/html`, obwohl der
    // Body JSON ist. Dann bleibt `response.data` bei Dio ein [String] statt
    // einer Map — wir normalisieren daher explizit zum Wurzel-Objekt.
    final Map<String, dynamic> data;
    try {
      data = _decodeJsonObjectRoot(response.data);
    } on FormatException catch (e) {
      throw ParsingException(message: 'JSON-Parsing fehlgeschlagen: $e');
    }

    try {
      final slipResponse = AdviceSlipResponse.fromJson(data);
      return AdviceModel(
        id: slipResponse.slip.id.toString(),
        text: slipResponse.slip.advice,
        source: 'Advice Slip API',
        category: 'Allgemein',
      );
    } on Object catch (e) {
      throw ParsingException(
        message: 'JSON-Parsing fehlgeschlagen: $e',
      );
    }
  }

  /// Wandelt [responseData] (Map oder JSON-String) in ein Wurzel-JSON-Objekt.
  static Map<String, dynamic> _decodeJsonObjectRoot(dynamic responseData) {
    if (responseData is Map<String, dynamic>) {
      return responseData;
    }
    if (responseData is Map) {
      return Map<String, dynamic>.from(responseData);
    }
    if (responseData is String) {
      final decoded = jsonDecode(responseData);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    }
    throw const ParsingException(
      message: 'Erwartetes JSON-Objekt, aber anderer Typ erhalten.',
    );
  }

  /// Baut eine lesbare Fehlermeldung aus der [DioException].
  String _dioExceptionMessage(DioException e) {
    return switch (e.type) {
      DioExceptionType.connectionTimeout => 'Verbindungsaufbau zu langsam (Timeout).',
      DioExceptionType.sendTimeout => 'Daten konnten nicht gesendet werden (Timeout).',
      DioExceptionType.receiveTimeout => 'Server antwortet zu langsam (Timeout).',
      DioExceptionType.connectionError => 'Keine Internetverbindung.',
      DioExceptionType.badCertificate => 'SSL-Zertifikat ungültig.',
      DioExceptionType.badResponse => 'Server antwortete mit Status ${e.response?.statusCode}.',
      DioExceptionType.cancel => 'Anfrage abgebrochen.',
      DioExceptionType.unknown => e.message ?? 'Unbekannter Netzwerkfehler.',
    };
  }
}
