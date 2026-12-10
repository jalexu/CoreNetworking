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
