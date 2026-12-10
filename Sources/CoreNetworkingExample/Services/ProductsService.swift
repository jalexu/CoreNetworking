import CoreNetworking
import Foundation

/// Página de productos de DummyJSON (`GET /products`).
public struct ProductsPage: Decodable, Sendable, Equatable {
  public let products: [Product]
  public let total: Int
  public let skip: Int
  public let limit: Int
}

/// Producto de DummyJSON.
public struct Product: Decodable, Sendable, Equatable, Identifiable {
  public let id: Int
  public let title: String
  public let description: String
  public let category: String
  public let price: Double
  public let discountPercentage: Double
  public let rating: Double
  public let stock: Int
  public let tags: [String]
  /// No todos los productos de DummyJSON tienen marca.
  public let brand: String?
  public let sku: String
  public let weight: Double
  public let dimensions: Dimensions
  public let warrantyInformation: String
  public let shippingInformation: String
  public let availabilityStatus: String
  public let reviews: [Review]
  public let returnPolicy: String
  public let minimumOrderQuantity: Int
  public let meta: Meta
  public let images: [URL]
  public let thumbnail: URL

  public struct Dimensions: Decodable, Sendable, Equatable {
    public let width: Double
    public let height: Double
    public let depth: Double
  }

  public struct Review: Decodable, Sendable, Equatable {
    public let rating: Int
    public let comment: String
    public let date: Date
    public let reviewerName: String
    public let reviewerEmail: String
  }

  public struct Meta: Decodable, Sendable, Equatable {
    public let createdAt: Date
    public let updatedAt: Date
    public let barcode: String
    public let qrCode: URL
  }
}

/// Petición paginada de productos.
struct ProductsRequest: APIRequest {
  typealias Response = ProductsPage

  let limit: Int?
  let skip: Int?

  var path: String { "products" }

  var queryItems: [URLQueryItem] {
    var items: [URLQueryItem] = []
    if let limit { items.append(URLQueryItem(name: "limit", value: String(limit))) }
    if let skip { items.append(URLQueryItem(name: "skip", value: String(skip))) }
    return items
  }
}

/// Contrato del servicio de productos.
public protocol ProductsServiceProtocol: Sendable {
  /// - Parameters:
  ///   - limit: Número máximo de productos. `nil` usa el valor por defecto del servidor.
  ///   - skip: Productos a saltar. `nil` equivale a 0.
  func fetchProducts(limit: Int?, skip: Int?) async throws(APIError) -> ProductsPage
}

/// Servicio de productos sobre `APIClientProtocol`.
public struct ProductsService: ProductsServiceProtocol {
  private let client: any APIClientProtocol

  public init(client: any APIClientProtocol) {
    self.client = client
  }

  public func fetchProducts(limit: Int?, skip: Int?) async throws(APIError) -> ProductsPage {
    try await client.send(ProductsRequest(limit: limit, skip: skip))
  }
}
