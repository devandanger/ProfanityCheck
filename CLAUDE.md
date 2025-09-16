# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is an iOS/macOS SwiftUI application built with Xcode 26 that demonstrates Apple Intelligence profanity detection capabilities.

## Build and Run Commands

```bash
# Build the project
xcodebuild -scheme ProfanityCheck build

# Run tests
xcodebuild -scheme ProfanityCheck test

# Clean build folder
xcodebuild -scheme ProfanityCheck clean
```

## Architecture

- **SwiftUI App**: Modern declarative UI framework
- **SwiftData**: For data persistence (Item model)
- **Foundation Models Framework**: iOS 26 on-device language model for profanity detection
  - Uses `LanguageModelSession` with safety instructions
  - Implements guardrails for content safety (`.default`)
  - Handles `guardrailViolation` errors when content is flagged as inappropriate
  - Requires iOS 26.0+ availability check

## Key Components

- `ProfanityCheckApp.swift`: Main app entry point
- `ContentView.swift`: Primary UI with TextField and profanity checking logic
- `Item.swift`: SwiftData model for timestamp tracking

## Development Notes

- The app uses iOS 26's Foundation Models framework for on-device profanity detection
- UI updates must be performed on the main actor (@MainActor)
- Profanity checking is performed asynchronously using Swift concurrency (async/await)
- Guardrail violations are caught and interpreted as profane content
- The model uses strict instructions to analyze text for inappropriate content