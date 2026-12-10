import Foundation

/// Facade pública de CoreNetworking: punto de entrada genérico para enviar peticiones tipadas
/// (`APIRequest`) contra cualquier API. Cada app define sus peticiones, servicios y repositorios
/// sobre esta fachada.
public struct CoreNetworkingClient: APIClientProtocol {
  private let client: any APIClientProtocol

  /// Composición por defecto: `APIClient` sobre el transporte indicado.
  public init(configuration: APIConfiguration, transport: any HTTPTransport = URLSession.shared) {
    self.init(client: APIClient(configuration: configuration, transport: transport))
  }

  /// Composición con un cliente ya construido.
  public init(client: any APIClientProtocol) {
    self.client = client
  }

  public func send<Request: APIRequest>(_ request: Request) async throws(APIError) -> Request.Response {
    try await client.send(request)
  }
}
