import Foundation
import Testing

@testable import CoreNetworking

@Suite("APIError localization")
struct APIErrorLocalizationTests {
  private static let cases: [(error: APIError, english: String, spanish: String)] = [
    (.invalidURL, "The request URL is not valid.", "La URL de la petición no es válida."),
    (
      .invalidResponse, "The server returned an invalid response.",
      "El servidor devolvió una respuesta no válida."
    ),
    (
      .httpStatus(code: 404, data: Data()), "The server responded with status code 404.",
      "El servidor respondió con el código de estado 404."
    ),
    (
      .decoding(description: "x"), "The server response could not be read.",
      "No se pudo leer la respuesta del servidor."
    ),
    (
      .transport(URLError(.notConnectedToInternet)),
      "A network error occurred. Check your connection and try again.",
      "Se produjo un error de red. Comprueba tu conexión e inténtalo de nuevo."
    ),
    (.cancelled, "The request was cancelled.", "La petición se canceló."),
    (.unknown(description: "x"), "An unexpected error occurred.", "Se produjo un error inesperado."),
  ]

  @Test(arguments: cases.indices)
  func messageIsLocalizedInEnglish(index: Int) {
    let testCase = Self.cases[index]
    #expect(message(for: testCase.error, locale: Locale(identifier: "en")) == testCase.english)
  }

  @Test(arguments: cases.indices)
  func messageIsLocalizedInSpanish(index: Int) {
    let testCase = Self.cases[index]
    #expect(message(for: testCase.error, locale: Locale(identifier: "es")) == testCase.spanish)
  }

  @Test func errorDescriptionIsNotEmpty() {
    #expect(APIError.cancelled.errorDescription?.isEmpty == false)
  }

  private func message(for error: APIError, locale: Locale) -> String {
    var resource = error.localizedResource
    resource.locale = locale
    return String(localized: resource)
  }
}
