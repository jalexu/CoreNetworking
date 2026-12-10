import Foundation

/// Configuración inyectable del cliente de red.
public struct APIConfiguration: Sendable, Equatable {
  public let baseURL: URL
  public let defaultHeaders: [String: String]
  public let timeoutInterval: TimeInterval

  public init(
    baseURL: URL,
    defaultHeaders: [String: String] = ["Accept": "application/json"],
    timeoutInterval: TimeInterval = 30
  ) {
    self.baseURL = baseURL
    self.defaultHeaders = defaultHeaders
    self.timeoutInterval = timeoutInterval
  }
}
