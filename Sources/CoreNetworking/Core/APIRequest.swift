import Foundation

/// Contrato de una petición tipada contra la API.
public protocol APIRequest: Sendable {
  /// Tipo en el que se decodifica el cuerpo de la respuesta.
  associatedtype Response: Decodable & Sendable

  /// Ruta relativa a `APIConfiguration.baseURL`.
  var path: String { get }
  var method: HTTPMethod { get }
  var queryItems: [URLQueryItem] { get }
  var headers: [String: String] { get }
  var body: Data? { get }
}

extension APIRequest {
  public var method: HTTPMethod { .get }
  public var queryItems: [URLQueryItem] { [] }
  public var headers: [String: String] { [:] }
  public var body: Data? { nil }
}
