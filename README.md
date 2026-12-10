# CoreNetworking

Librería Swift para consumir APIs HTTP de cualquier servicio sobre `URLSession`, con peticiones tipadas, `async/await` y un único tipo de error. Se distribuye como paquete de Swift Package Manager y no depende de librerías de terceros.

## Requisitos

| | Versión mínima |
| --- | --- |
| iOS | 26 |
| macOS | 27 |
| Swift tools | 6.4 (modo de lenguaje Swift 6) |

## Instalación

### Xcode

*File ▸ Add Package Dependencies…* y pega la URL del repositorio:

```
https://github.com/jalexu/CoreNetworking.git
```

### Package.swift

```swift
dependencies: [
  .package(url: "https://github.com/jalexu/CoreNetworking.git", branch: "main")
],
targets: [
  .target(
    name: "MiApp",
    dependencies: ["CoreNetworking"]
  )
]
```

## Cómo funciona

El flujo es siempre el mismo: describes una petición, se la das al cliente y recibes la respuesta ya decodificada.

```
APIRequest  ──▶  CoreNetworkingClient  ──▶  APIClient  ──▶  HTTPTransport (URLSession)
(qué pedir)      (Facade pública)           (construye,      (envía la petición)
                                             valida y decodifica)
```

| Tipo | Para qué sirve |
| --- | --- |
| `CoreNetworkingClient` | Punto de entrada público (Facade). Expone un único método: `send(_:)`. |
| `APIConfiguration` | URL base, cabeceras por defecto (`Accept: application/json`) y timeout (30 s por defecto). |
| `APIRequest` | Protocolo que describe una petición: ruta, método, query, cabeceras, cuerpo y tipo de respuesta. |
| `HTTPMethod` | `GET`, `POST`, `PUT`, `PATCH`, `DELETE`. |
| `HTTPTransport` | Protocolo del transporte. `URLSession` lo implementa; en tests se sustituye por un doble. |
| `APIClient` | Implementación interna: arma la `URLRequest`, comprueba el código HTTP y decodifica el JSON. |
| `APIError` | Error unificado de todas las capas. |

## Uso rápido

### 1. Crea el cliente

```swift
import CoreNetworking

let client = CoreNetworkingClient(
  configuration: APIConfiguration(baseURL: URL(string: "https://dummyjson.com")!)
)
```

Puedes personalizar cabeceras y timeout:

```swift
let configuration = APIConfiguration(
  baseURL: URL(string: "https://api.ejemplo.com")!,
  defaultHeaders: ["Accept": "application/json", "Authorization": "Bearer <token>"],
  timeoutInterval: 15
)
```

### 2. Define una petición

Solo `path` y `Response` son obligatorios; el resto tiene valores por defecto (`GET`, sin query, sin cabeceras extra, sin cuerpo).

```swift
struct Todo: Decodable, Sendable {
  let id: Int
  let todo: String
  let completed: Bool
}

struct TodoRequest: APIRequest {
  typealias Response = Todo

  let id: Int

  var path: String { "todos/\(id)" }
}
```

Una petición con método, query, cabeceras y cuerpo:

```swift
struct CreateTodoRequest: APIRequest {
  typealias Response = Todo

  let body: Data?

  var path: String { "todos/add" }
  var method: HTTPMethod { .post }
  var headers: [String: String] { ["Content-Type": "application/json"] }
}
```

Las cabeceras de la petición se combinan con las de `APIConfiguration`; si coinciden, gana la de la petición.

### 3. Envíala

```swift
do {
  let todo = try await client.send(TodoRequest(id: 1))
  print(todo.todo)
} catch {
  // `error` es de tipo `APIError` (typed throws)
  print(error)
}
```

## Errores

`send(_:)` usa *typed throws*, así que el error siempre es `APIError`:

| Caso | Español | Inglés |
| --- | --- | --- |
| `.invalidURL` | La URL de la petición no es válida. | The request URL is not valid. |
| `.invalidResponse` | El servidor devolvió una respuesta no válida. | The server returned an invalid response. |
| `.httpStatus` | El servidor respondió con el código de estado 404. | The server responded with status code 404. |
| `.decoding` | No se pudo leer la respuesta del servidor. | The server response could not be read. |
| `.transport` | Se produjo un error de red. Comprueba tu conexión e inténtalo de nuevo. | A network error occurred. Check your connection and try again. |
| `.cancelled` | La petición se canceló. | The request was cancelled. |
| `.unknown` | Se produjo un error inesperado. | An unexpected error occurred. |

```swift
do {
  let todo = try await client.send(TodoRequest(id: 1))
} catch .httpStatus(let code, _) where code == 404 {
  // no existe
} catch .transport(let urlError) {
  // problema de red
} catch {
  // resto de casos
}
```

Las fechas se decodifican en formato ISO 8601 con fracciones de segundo.

### Mensajes localizados

`APIError` conforma `LocalizedError`, así que `localizedDescription` (y `errorDescription`) devuelve un mensaje listo para mostrar al usuario en **español** o **inglés**, según el idioma del sistema. Si el idioma no es ninguno de los dos, se usa inglés.

```swift
do {
  let todo = try await client.send(TodoRequest(id: 1))
} catch {
  mostrarAlerta(error.localizedDescription)
  // es: "El servidor respondió con el código de estado 404."
  // en: "The server responded with status code 404."
}
```

Los mensajes no incluyen el detalle técnico de `.decoding`, `.transport` ni `.unknown`; sigue disponible en los valores asociados de cada caso para logs o depuración.

Los textos viven en [`Localizable.xcstrings`](Sources/CoreNetworking/Resources/Localizable.xcstrings). Para añadir otro idioma, abre el catálogo en Xcode y añade la traducción de cada clave `error.*`.

## Organizar el código en tu app

CoreNetworking no contiene dominios concretos. Se recomienda montar encima tres capas:

```
Repository  ──▶  Service  ──▶  CoreNetworkingClient
```

- **Service**: conoce las `APIRequest` de un dominio y las envía con el cliente.
- **Repository**: es lo que consume la app (vistas, view models); depende del protocolo del servicio, no de la red.

Cada capa se define con un protocolo, así se pueden sustituir por dobles en los tests.

El target `CoreNetworkingExample` (no se publica como producto) muestra este patrón con los productos de [DummyJSON](https://dummyjson.com):

```swift
import CoreNetworking
import CoreNetworkingExample

let client = CoreNetworkingClient(
  configuration: APIConfiguration(baseURL: URL(string: "https://dummyjson.com")!)
)
let repository = ProductsRepository(service: ProductsService(client: client))

let page = try await repository.products(limit: 10, skip: 0)
print(page.products.map(\.title))
```

- [`ProductsService.swift`](Sources/CoreNetworkingExample/Services/ProductsService.swift): modelos (`ProductsPage`, `Product`), la petición `ProductsRequest` y el servicio.
- [`ProductsRepository.swift`](Sources/CoreNetworkingExample/Repositories/ProductsRepository.swift): repositorio sobre el servicio.

## Tests

Hay un único target, `CoreNetworkingTests`, que cubre la librería y el ejemplo sin tocar la red: usa `MockTransport`, una implementación de `HTTPTransport` que devuelve respuestas fijas y registra las peticiones enviadas.

Para probar tu propio código, inyecta tu transporte simulado:

```swift
let client = CoreNetworkingClient(
  configuration: APIConfiguration(baseURL: URL(string: "https://dummyjson.com")!),
  transport: MiTransporteFalso()
)
```

O sustituye directamente el cliente con cualquier tipo que conforme `APIClientProtocol`:

```swift
let client = CoreNetworkingClient(client: MiClienteFalso())
```

## Estructura del proyecto

```
Sources/
├── CoreNetworking/                  Librería pública
│   ├── CoreNetworkingClient.swift   Facade
│   ├── Core/
│   │   ├── APIClient.swift          Cliente, HTTPTransport y APIClientProtocol
│   │   ├── APIRequest.swift
│   │   ├── HTTPMethod.swift
│   │   └── APIError.swift
│   ├── Configuration/
│   │   └── APIConfiguration.swift
│   └── Resources/
│       └── Localizable.xcstrings    Mensajes de error en español e inglés
└── CoreNetworkingExample/           Ejemplo de dominio (no se publica)
    ├── Services/ProductsService.swift
    └── Repositories/ProductsRepository.swift
Tests/
└── CoreNetworkingTests/
```

## Desarrollo

- Concurrencia estricta de Swift 6 y `strictMemorySafety` activados.
- Formato con `swift-format` (2 espacios, líneas de 104 caracteres):

```bash
Tools/bin/swift-format lint --strict --recursive --parallel Sources Tests
```

```bash
Tools/bin/swift-format format --in-place --recursive --parallel Sources Tests Package.swift
```
