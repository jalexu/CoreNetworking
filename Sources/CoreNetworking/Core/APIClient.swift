import Foundation

/// Transporte HTTP. Permite inyectar `URLSession` o un doble de test.
public protocol HTTPTransport: Sendable {
  func send(_ request: URLRequest) async throws -> (Data, URLResponse)
}

extension URLSession: HTTPTransport {
  public func send(_ request: URLRequest) async throws -> (Data, URLResponse) {
    try await data(for: request)
  }
}

/// Contrato del cliente de red.
public protocol APIClientProtocol: Sendable {
  func send<Request: APIRequest>(_ request: Request) async throws(APIError) -> Request.Response
}

/// Cliente de red sobre `HTTPTransport` (por defecto `URLSession`).
public struct APIClient: APIClientProtocol {
  private let configuration: APIConfiguration
  private let transport: any HTTPTransport

  public init(configuration: APIConfiguration, transport: any HTTPTransport = URLSession.shared) {
    self.configuration = configuration
    self.transport = transport
  }

  public func send<Request: APIRequest>(_ request: Request) async throws(APIError)
    -> Request.Response
  {
    let urlRequest = try makeURLRequest(for: request)

    let data: Data
    let response: URLResponse
    do {
      (data, response) = try await transport.send(urlRequest)
    } catch let error as URLError where error.code == .cancelled {
      throw .cancelled
    } catch let error as URLError {
      throw .transport(error)
    } catch is CancellationError {
      throw .cancelled
    } catch {
      throw .unknown(description: String(describing: error))
    }

    guard let httpResponse = response as? HTTPURLResponse else {
      throw .invalidResponse
    }
    guard (200..<300).contains(httpResponse.statusCode) else {
      throw .httpStatus(code: httpResponse.statusCode, data: data)
    }

    do {
      return try Self.makeDecoder().decode(Request.Response.self, from: data)
    } catch {
      throw .decoding(description: String(describing: error))
    }
  }

  func makeURLRequest<Request: APIRequest>(for request: Request) throws(APIError) -> URLRequest {
    guard !request.path.isEmpty else { throw .invalidURL }

    var url = configuration.baseURL.appending(path: request.path)
    if !request.queryItems.isEmpty {
      url.append(queryItems: request.queryItems)
    }

    var urlRequest = URLRequest(url: url, timeoutInterval: configuration.timeoutInterval)
    urlRequest.httpMethod = request.method.rawValue
    urlRequest.httpBody = request.body
    for (field, value) in configuration.defaultHeaders.merging(
      request.headers, uniquingKeysWith: { _, new in new })
    {
      urlRequest.setValue(value, forHTTPHeaderField: field)
    }
    return urlRequest
  }

  private static func makeDecoder() -> JSONDecoder {
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .custom { decoder in
      let container = try decoder.singleValueContainer()
      let string = try container.decode(String.self)
      return try Date.ISO8601FormatStyle(includingFractionalSeconds: true).parse(string)
    }
    return decoder
  }
}
