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

    // Dio dekodiert JSON automatisch bei ResponseType.json →
    // response.data ist bereits Map<String, dynamic>.
    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw const ParsingException(
        message: 'Erwartetes JSON-Objekt, aber anderer Typ erhalten.',
      );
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
