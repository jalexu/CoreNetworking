import Foundation
import Testing

@testable import CoreNetworking

private struct EchoRequest: APIRequest {
  typealias Response = [String: Int]
  var path: String
  var method: HTTPMethod = .post
  var queryItems: [URLQueryItem] = [URLQueryItem(name: "q", value: "a b")]
  var headers: [String: String] = ["Accept": "application/vnd.test+json", "X-Trace": "1"]
  var body: Data? = Data("{}".utf8)
}

@Suite("APIClient")
struct APIClientTests {
  @Test func buildsURLRequestFromConfigurationAndRequest() async throws {
    let transport = MockTransport(.response(statusCode: 200, data: Data(#"{"value":1}"#.utf8)))
    let client = APIClient(configuration: Fixtures.configuration, transport: transport)

    let response = try await client.send(EchoRequest(path: "echo"))

    #expect(response == ["value": 1])
    let request = try #require(transport.requests.first)
    #expect(request.url?.absoluteString == "https://dummyjson.com/echo?q=a%20b")
    #expect(request.httpMethod == "POST")
    #expect(request.httpBody == Data("{}".utf8))
    #expect(request.timeoutInterval == 30)
    #expect(request.value(forHTTPHeaderField: "Accept") == "application/vnd.test+json")
    #expect(request.value(forHTTPHeaderField: "X-Trace") == "1")
  }

  @Test func facadeSendsThroughAPIClient() async throws {
    let transport = MockTransport(.response(statusCode: 200, data: Data(#"{"value":2}"#.utf8)))
    let networking = CoreNetworkingClient(
      configuration: Fixtures.configuration, transport: transport)

    let response = try await networking.send(EchoRequest(path: "echo"))

    #expect(response == ["value": 2])
    #expect(transport.requests.first?.url?.absoluteString == "https://dummyjson.com/echo?q=a%20b")
  }

  @Test func emptyPathThrowsInvalidURL() async {
    let transport = MockTransport(.response(statusCode: 200, data: Data()))
    let client = APIClient(configuration: Fixtures.configuration, transport: transport)

    await #expect(throws: APIError.invalidURL) {
      try await client.send(EchoRequest(path: ""))
    }
    #expect(transport.requests.isEmpty)
  }

  @Test(arguments: [301, 404, 500])
  func nonSuccessStatusThrowsHTTPStatus(statusCode: Int) async {
    let body = Data("error".utf8)
    let client = APIClient(
      configuration: Fixtures.configuration,
      transport: MockTransport(.response(statusCode: statusCode, data: body))
    )

    await #expect(throws: APIError.httpStatus(code: statusCode, data: body)) {
      try await client.send(EchoRequest(path: "echo"))
    }
  }

  @Test func nonHTTPResponseThrowsInvalidResponse() async {
    let client = APIClient(
      configuration: Fixtures.configuration,
      transport: MockTransport(.nonHTTPResponse(data: Data()))
    )

    await #expect(throws: APIError.invalidResponse) {
      try await client.send(EchoRequest(path: "echo"))
    }
  }

  @Test func invalidBodyThrowsDecoding() async {
    let client = APIClient(
      configuration: Fixtures.configuration,
      transport: MockTransport(.response(statusCode: 200, data: Data("not json".utf8)))
    )

    do {
      _ = try await client.send(EchoRequest(path: "echo"))
      Issue.record("Se esperaba un error de decodificación")
    } catch {
      guard case .decoding = error else {
        Issue.record("Error inesperado: \(error)")
        return
      }
    }
  }

  @Test func urlErrorThrowsTransport() async {
    let client = APIClient(
      configuration: Fixtures.configuration,
      transport: MockTransport(.failure(URLError(.notConnectedToInternet)))
    )

    await #expect(throws: APIError.transport(URLError(.notConnectedToInternet))) {
      try await client.send(EchoRequest(path: "echo"))
    }
  }

  @Test(arguments: [MockTransport.Outcome.failure(URLError(.cancelled)), .cancellation])
  func cancellationThrowsCancelled(outcome: MockTransport.Outcome) async {
    let client = APIClient(configuration: Fixtures.configuration, transport: MockTransport(outcome))

    await #expect(throws: APIError.cancelled) {
      try await client.send(EchoRequest(path: "echo"))
    }
  }
}
