# CoreNetworking

This project is an iOS framework for connecting to and consuming the API of any service, focused on the security and stability of URLSession. It can be used in any project through SPM.

# Structure

Sources/
│
├── CoreNetworking/                  (public, generic library)
│   ├── CoreNetworkingClient.swift   (Facade)
│   ├── Core/
│   │   ├── APIClient.swift
│   │   ├── APIRequest.swift
│   │   ├── HTTPMethod.swift
│   │   └── APIError.swift
│   ├── Configuration/
│   │   └── APIConfiguration.swift
│   └── Resources/
│       └── Localizable.xcstrings    (APIError messages in Spanish and English)
│
└── CoreNetworkingExample/           (domain example built on the Facade, not published)
    ├── Services/
    │   └── ProductsService.swift
    └── Repositories/
        └── ProductsRepository.swift

## Language and frameworks

- Swift 6.2
- Complete strict concurrency, nonisolated mode
- Approachable Concurrency YES
- SWIFT_STRICT_MEMORY_SAFETY YES

## Commands

- Lint: `Tools/bin/swift-format lint --strict --recursive --parallel <SourcesFolder>`

**A task is not done until it builds without warnings using the Xcode MCP, all tests pass and the lint is clean**

## Xcode MCP

Before using the official Xcode MCP tool, read the SKILL `.claude/core-networking/SKILL.md`. This tool is MANDATORY for building, testing, console access, logs, errors and the whole integration of the software engineering process.

## Non-negotiable rules

- Zero third-party libraries. Only SDK frameworks and packages maintained by Apple (for example `swift-crypto`)
- Zero deprecated APIs, including soft deprecations the compiler does not warn about
- Always use the most recent API available for versions 26 and later
- The asynchrony and concurrency model will always be Async/Await


If the lint fails, fix the code. Do not add `swift-format-ignore` comments without asking first

## Way of working

- Reply in Spanish from Spain, informally (tú), direct and technical
- Do NOT make ANY decision about things you have not been asked for
- Always check the documentation through the Xcode MCP and do not rely on your default training knowledge
- No apologies and no closing phrases
- When looking up documentation on https://developer.apple.com, append .md to the canonical URL to get the Markdown equivalent
