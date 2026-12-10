import Foundation
import Synchronization

@testable import CoreNetworking
@testable import CoreNetworkingExample

final class StubProductsService: ProductsServiceProtocol {
  struct Call: Equatable {
    let limit: Int?
    let skip: Int?
  }

  private let result: Result<ProductsPage, APIError>
  private let recorded = Mutex<[Call]>([])

  init(result: Result<ProductsPage, APIError>) {
    self.result = result
  }

  var calls: [Call] {
    recorded.withLock { $0 }
  }

  func fetchProducts(limit: Int?, skip: Int?) async throws(APIError) -> ProductsPage {
    recorded.withLock { $0.append(Call(limit: limit, skip: skip)) }
    return try result.get()
  }
}
