# CoreNetworking

Este proyecto es un framework en iOS que permite la conexion y consumos de API de cualquier serrvicio, enfocado en la seguridad y estabilidad de URLSession. Se podrá utilizar en cualquier proyecto mediante SPM.

# Estrucutura

Sources/
│
├── CoreNetworking/                  (librería pública, genérica)
│   ├── CoreNetworkingClient.swift   (Facade)
│   ├── Core/
│   │   ├── APIClient.swift
│   │   ├── APIRequest.swift
│   │   ├── HTTPMethod.swift
│   │   └── APIError.swift
│   └── Configuration/
│       └── APIConfiguration.swift
│
└── CoreNetworkingExample/           (ejemplo de dominio sobre la Facade, no se publica)
    ├── Services/
    │   └── ProductsService.swift
    └── Repositories/
        └── ProductsRepository.swift

## Lenguaje y frameworks

- Swift 6.2
- Concurrencia estricta completa, modo nonisolated
- Approachable Concurrency YES
- SWIFT_STRICT_MEMORY_SAFETY YES

## Comandos

- Lint: `Tools/bin/swift-format lint --strict --recursive --parallel <CarpetaDeFuentes>`

**Una tarea no está terminada hasta que compila sin warnings usando el MCP de Xcode, pasan todos los tests y el lint sale limpio**

## MCP de Xcode

Antes de usar la herramienta del MCP oficial de Xcode, lee el SKILL `.claude/core-networking/SKILL.md`. Esta herramienta es OBLIGATORIA para los procesos de compilación, test, acceso a consola, logs, errores y toda la integración del proceso de ingeniería de software.

## Reglas no negociables

- Cero librerías de terceros. Solo frameworks del SDK y paquetes mantenidos por Apple (por ejemplo `swift-crypto`)
- Cero APIs deprecadas, incluidas las de deprecación blanca que el compilador no avise
- Usa siempre la API más reciente disponible para las versiones 26 en adelante
- El modelo de asincronía y concurrencia siempre será Async/Await


Si el lint salta, corrige el código. No se añaden comentarios `swift-format-ignore` sin consultar

## Forma de trabajar

- Responde en español de España, de tú a tú, directo y técnico
- No tomes NINGUNA decisión sobre cosas que no se te han pedido
- Consulta siempre la documentación a partir del MCP de Xcode y no uses tu aprendizaje por defecto
- Sin disculpas y sin frases de cierre
- Al buscar documentación en la web https://developer.apple.com añade .md a la URL canónica para obtener el Markdown equivalente