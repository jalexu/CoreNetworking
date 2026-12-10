# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

Las reglas del proyecto (stack, reglas no negociables, forma de trabajar, definición de terminado) viven en `AGENTS.md` y se cargan aquí:

@AGENTS.md

## Estado actual del repositorio

- No es un repositorio git.
- `Tools/bin/swift-format` es un wrapper de `xcrun swift-format` (el del Xcode seleccionado). Configuración en `.swift-format`: la por defecto de swift-format (2 espacios) con `lineLength` 104. Para reformatear: `Tools/bin/swift-format format --in-place --recursive --parallel Sources Tests Package.swift`.

## Distribución

- Paquete SPM consumible por cualquier app. Targets mínimos iOS 26 y macOS 27 (`swift-tools-version: 6.4`, necesario para `.macOS(.v27)`).

## Arquitectura

Definida en el skill `core-networking` (`.claude/core-networking/SKILL.md`):

- Programación orientada a protocolos para los contratos de cada capa.
- Inyección de dependencias: `APIConfiguration` y `HTTPTransport` (por defecto `URLSession`) se inyectan en `APIClient`.
- `CoreNetworkingClient` es la Facade pública y es genérica: conforma `APIClientProtocol` y solo expone `send(_:)` para cualquier `APIRequest`. No contiene dominios concretos; errores unificados en `APIError`.
- Cada app consumidora define sus `APIRequest`, servicios y repositorios sobre la Facade. El target `CoreNetworkingExample` (Products de DummyJSON, sin producto SPM) muestra el patrón `Repositories` → `Services` → Facade.
- Un único target de tests, `CoreNetworkingTests`, cubre ambos targets con `MockTransport`, sin red real.

## Seguridad

- Cifrado de datos solo con `CryptoKit`, usando KEM post-cuántico.

## Skills del proyecto

- `.claude/core-networking/SKILL.md`
