import Foundation
import Testing

@testable import CoreNetworking
@testable import CoreNetworkingExample

@Suite("Productos")
struct ProductsTests {
  @Test func decodesDummyJSONProductsPage() async throws {
    let client = APIClient(
      configuration: Fixtures.configuration,
      transport: MockTransport(.response(statusCode: 200, data: Fixtures.productsPage))
    )

    let page = try await ProductsService(client: client).fetchProducts(limit: 2, skip: 0)

    #expect(page.total == 194)
    #expect(page.skip == 0)
    #expect(page.limit == 2)
    #expect(page.products.map(\.id) == [1, 16])

    let first = try #require(page.products.first)
    #expect(first.brand == "Essence")
    #expect(first.price == 9.99)
    #expect(first.weight == 4)
    #expect(first.dimensions == Product.Dimensions(width: 15.14, height: 13.08, depth: 22.99))
    #expect(first.tags == ["beauty", "mascara"])
    #expect(first.thumbnail.absoluteString.hasSuffix("thumbnail.webp"))
    let review = try #require(first.reviews.first)
    #expect(review.date == Date(timeIntervalSince1970: 1_746_006_062.053))

    #expect(page.products[1].brand == nil)
    #expect(page.products[1].reviews.isEmpty)
  }

  @Test func serviceSendsPaginationQuery() async throws {
    let transport = MockTransport(.response(statusCode: 200, data: Fixtures.productsPage))
    let service = ProductsService(
      client: APIClient(configuration: Fixtures.configuration, transport: transport))

    _ = try await service.fetchProducts(limit: 10, skip: 20)
    _ = try await service.fetchProducts(limit: nil, skip: nil)

    let urls = transport.requests.map { $0.url?.absoluteString }
    #expect(
      urls == [
        "https://dummyjson.com/products?limit=10&skip=20",
        "https://dummyjson.com/products",
      ])
    #expect(transport.requests.allSatisfy { $0.httpMethod == "GET" })
  }

  @Test func repositoryDelegatesToService() async throws {
    let service = StubProductsService(result: .failure(.httpStatus(code: 503, data: Data())))
    let repository = ProductsRepository(service: service)

    await #expect(throws: APIError.httpStatus(code: 503, data: Data())) {
      try await repository.products(limit: 5, skip: 15)
    }
    #expect(service.calls == [StubProductsService.Call(limit: 5, skip: 15)])
  }

  @Test func facadeComposesFullStack() async throws {
    let transport = MockTransport(.response(statusCode: 200, data: Fixtures.productsPage))
    let networking = CoreNetworkingClient(
      configuration: Fixtures.configuration, transport: transport)
    let repository = ProductsRepository(service: ProductsService(client: networking))

    let page = try await repository.products(limit: 2, skip: 0)

    #expect(page.products.count == 2)
    #expect(
      transport.requests.first?.url?.absoluteString
        == "https://dummyjson.com/products?limit=2&skip=0")
  }
}
