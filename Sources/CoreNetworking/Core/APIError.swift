import Foundation

/// Error unificado de todas las capas de CoreNetworking.
public enum APIError: Error, Sendable, Equatable {
  /// No se pudo construir una URL válida a partir de la configuración y la petición.
  case invalidURL
  /// La respuesta no es una respuesta HTTP.
  case invalidResponse
  /// El servidor respondió con un código fuera del rango 2xx.
  case httpStatus(code: Int, data: Data)
  /// El cuerpo de la respuesta no se pudo decodificar al tipo esperado.
  case decoding(description: String)
  /// Error de transporte de `URLSession`.
  case transport(URLError)
  /// La tarea se canceló.
  case cancelled
  /// Error no clasificado.
  case unknown(description: String)
}

extension APIError: LocalizedError {
  /// Mensaje legible en el idioma del sistema (español o inglés; inglés por defecto).
  public var errorDescription: String? {
    String(localized: localizedResource)
  }

  /// Recurso localizado del mensaje, resuelto contra `Localizable.xcstrings` del paquete.
  var localizedResource: LocalizedStringResource {
    switch self {
    case .invalidURL:
      LocalizedStringResource(
        "error.invalidURL", defaultValue: "The request URL is not valid.", bundle: #bundle)
    case .invalidResponse:
      LocalizedStringResource(
        "error.invalidResponse", defaultValue: "The server returned an invalid response.",
        bundle: #bundle)
    case .httpStatus(let code, _):
      LocalizedStringResource(
        "error.httpStatus", defaultValue: "The server responded with status code \(code).",
        bundle: #bundle)
    case .decoding:
      LocalizedStringResource(
        "error.decoding", defaultValue: "The server response could not be read.", bundle: #bundle)
    case .transport:
      LocalizedStringResource(
        "error.transport",
        defaultValue: "A network error occurred. Check your connection and try again.",
        bundle: #bundle)
    case .cancelled:
      LocalizedStringResource(
        "error.cancelled", defaultValue: "The request was cancelled.", bundle: #bundle)
    case .unknown:
      LocalizedStringResource(
        "error.unknown", defaultValue: "An unexpected error occurred.", bundle: #bundle)
    }
  }
}
