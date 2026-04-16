// Technische Exceptions im Data-Layer.
//
// Diese Exceptions werden ausschließlich in DataSources geworfen und
// im Repository in domänenfreundliche Failure-Objekte übersetzt.
// Sie verlassen den Data-Layer nie nach oben.

/// Geworfen, wenn der HTTP-Statuscode nicht im 2xx-Bereich liegt.
class ServerException implements Exception {
  const ServerException({this.statusCode, this.message});

  final int? statusCode;
  final String? message;

  @override
  String toString() =>
      'ServerException(status: $statusCode, message: ${message ?? "unknown"})';
}

/// Geworfen, wenn der Response-Body kein gültiges JSON ist oder das
/// erwartete Schema nicht erfüllt (fehlende Felder, falscher Typ).
class ParsingException implements Exception {
  const ParsingException({this.message});

  final String? message;

  @override
  String toString() =>
      'ParsingException(${message ?? "unbekanntes Parse-Problem"})';
}
