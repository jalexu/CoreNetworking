// swift-tools-version: 6.4

import PackageDescription

let swiftSettings: [SwiftSetting] = [
  .defaultIsolation(nil),
  .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
  .enableUpcomingFeature("InferIsolatedConformances"),
  .strictMemorySafety(),
]

let package = Package(
  name: "CoreNetworking",
  defaultLocalization: "en",
  platforms: [
    .iOS(.v26),
    .macOS(.v27),
  ],
  products: [
    .library(
      name: "CoreNetworking",
      targets: ["CoreNetworking"]
    )
  ],
  targets: [
    .target(
      name: "CoreNetworking",
      resources: [.process("Resources")],
      swiftSettings: swiftSettings
    ),
    // Ejemplo de dominio (Products de DummyJSON) montado sobre la fachada. No se publica.
    .target(
      name: "CoreNetworkingExample",
      dependencies: ["CoreNetworking"],
      swiftSettings: swiftSettings
    ),
    .testTarget(
      name: "CoreNetworkingTests",
      dependencies: ["CoreNetworking", "CoreNetworkingExample"],
      swiftSettings: swiftSettings
    ),
  ],
  swiftLanguageModes: [.v6]
)
