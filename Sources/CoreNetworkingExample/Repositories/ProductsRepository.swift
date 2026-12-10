import CoreNetworking

/// Contrato del repositorio de productos.
public protocol ProductsRepositoryProtocol: Sendable {
  func products(limit: Int?, skip: Int?) async throws(APIError) -> ProductsPage
}

/// Repositorio de productos sobre `ProductsServiceProtocol`.
public struct ProductsRepository: ProductsRepositoryProtocol {
  private let service: any ProductsServiceProtocol

  public init(service: any ProductsServiceProtocol) {
    self.service = service
  }

  public func products(limit: Int? = nil, skip: Int? = nil) async throws(APIError) -> ProductsPage {
    try await service.fetchProducts(limit: limit, skip: skip)
  }
}
