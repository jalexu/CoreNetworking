# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

The project rules (stack, non-negotiable rules, way of working, definition of done) live in `AGENTS.md` and are loaded here:

@AGENTS.md

## Current state of the repository

- Git repository; `origin` is https://github.com/jalexu/CoreNetworking.git and the main branch is `main`.
- `Tools/bin/swift-format` is a wrapper around `xcrun swift-format` (the one from the selected Xcode). Configuration in `.swift-format`: swift-format's default (2 spaces) with `lineLength` 104. To reformat: `Tools/bin/swift-format format --in-place --recursive --parallel Sources Tests Package.swift`.

## Distribution

- SPM package that any app can consume. Minimum targets iOS 26 and macOS 27 (`swift-tools-version: 6.4`, required for `.macOS(.v27)`).

## Architecture

Defined in the `core-networking` skill (`.claude/core-networking/SKILL.md`):

- Protocol-oriented programming for each layer's contracts.
- Dependency injection: `APIConfiguration` and `HTTPTransport` (`URLSession` by default) are injected into `APIClient`.
- `CoreNetworkingClient` is the public Facade and it is generic: it conforms to `APIClientProtocol` and only exposes `send(_:)` for any `APIRequest`. It contains no concrete domains; errors are unified in `APIError`.
- Each consuming app defines its own `APIRequest`s, services and repositories on top of the Facade. The `CoreNetworkingExample` target (DummyJSON Products, no SPM product) shows the `Repositories` → `Services` → Facade pattern.
- A single test target, `CoreNetworkingTests`, covers both targets with `MockTransport`, without real network access.

## Security

- Data encryption only with `CryptoKit`, using post-quantum KEM.

## Project skills

- `.claude/core-networking/SKILL.md`
