import Foundation
import Synchronization

@testable import CoreNetworking

/// Transporte simulado: devuelve una respuesta fija y registra las peticiones enviadas.
final class MockTransport: HTTPTransport {
  enum Outcome: Sendable {
    case response(statusCode: Int, data: Data)
    case nonHTTPResponse(data: Data)
    case failure(URLError)
    case cancellation
  }

  private let outcome: Outcome
  private let recorded = Mutex<[URLRequest]>([])

  init(_ outcome: Outcome) {
    self.outcome = outcome
  }

  var requests: [URLRequest] {
    recorded.withLock { $0 }
  }

  func send(_ request: URLRequest) async throws -> (Data, URLResponse) {
    recorded.withLock { $0.append(request) }
    let url = request.url ?? URL(filePath: "/")
    switch outcome {
    case .response(let statusCode, let data):
      guard
        let response = HTTPURLResponse(
          url: url, statusCode: statusCode, httpVersion: "HTTP/1.1", headerFields: nil)
      else {
        throw URLError(.badServerResponse)
      }
      return (data, response)
    case .nonHTTPResponse(let data):
      return (
        data,
        URLResponse(
          url: url, mimeType: nil, expectedContentLength: data.count, textEncodingName: nil)
      )
    case .failure(let error):
      throw error
    case .cancellation:
      throw CancellationError()
    }
  }
}

enum Fixtures {
  static let baseURL = URL(string: "https://dummyjson.com")!

  static let configuration = APIConfiguration(baseURL: baseURL)

  /// Extracto real de `GET https://dummyjson.com/products?limit=2`, el segundo producto sin `brand`.
  static let productsPage = Data(
    """
    {
      "products": [
        {
          "id": 1,
          "title": "Essence Mascara Lash Princess",
          "description": "Volumizing and lengthening mascara.",
          "category": "beauty",
          "price": 9.99,
          "discountPercentage": 10.48,
          "rating": 2.56,
          "stock": 99,
          "tags": ["beauty", "mascara"],
          "brand": "Essence",
          "sku": "BEA-ESS-ESS-001",
          "weight": 4,
          "dimensions": { "width": 15.14, "height": 13.08, "depth": 22.99 },
          "warrantyInformation": "1 week warranty",
          "shippingInformation": "Ships in 3-5 business days",
          "availabilityStatus": "In Stock",
          "reviews": [
            {
              "rating": 3,
              "comment": "Would not recommend!",
              "date": "2025-04-30T09:41:02.053Z",
              "reviewerName": "Eleanor Collins",
              "reviewerEmail": "eleanor.collins@x.dummyjson.com"
            }
          ],
          "returnPolicy": "No return policy",
          "minimumOrderQuantity": 48,
          "meta": {
            "createdAt": "2025-10-09T14:47:01.588Z",
            "updatedAt": "2026-05-23T11:27:41.868Z",
            "barcode": "5784719087687",
            "qrCode": "https://cdn.dummyjson.com/public/qr-code.png"
          },
          "images": ["https://cdn.dummyjson.com/product-images/beauty/essence-mascara-lash-princess/1.webp"],
          "thumbnail": "https://cdn.dummyjson.com/product-images/beauty/essence-mascara-lash-princess/thumbnail.webp"
        },
        {
          "id": 16,
          "title": "Apple",
          "description": "Fresh and crisp apples.",
          "category": "groceries",
          "price": 1.99,
          "discountPercentage": 12,
          "rating": 4.19,
          "stock": 8,
          "tags": ["fruits"],
          "sku": "GRO-BRD-APP-016",
          "weight": 9,
          "dimensions": { "width": 13.66, "height": 11.01, "depth": 9.73 },
          "warrantyInformation": "3 year warranty",
          "shippingInformation": "Ships overnight",
          "availabilityStatus": "In Stock",
          "reviews": [],
          "returnPolicy": "60 days return policy",
          "minimumOrderQuantity": 7,
          "meta": {
            "createdAt": "2025-10-09T14:47:01.588Z",
            "updatedAt": "2026-05-23T11:27:41.868Z",
            "barcode": "1234567890123",
            "qrCode": "https://cdn.dummyjson.com/public/qr-code.png"
          },
          "images": ["https://cdn.dummyjson.com/product-images/groceries/apple/1.webp"],
          "thumbnail": "https://cdn.dummyjson.com/product-images/groceries/apple/thumbnail.webp"
        }
      ],
      "total": 194,
      "skip": 0,
      "limit": 2
    }
    """.utf8
  )
}
