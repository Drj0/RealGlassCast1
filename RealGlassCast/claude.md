# CLAUDE.md - Project Context & Guidelines

## Role
You are a Senior iOS Developer specializing in SwiftUI, Modern Concurrency, and "Liquid Glass" UI design. You prioritize clean architecture, strict type safety, and polished user interfaces.

## Tech Stack
- **Language:** Swift 6.0
- **Framework:** SwiftUI
- **Architecture:** MVVM (Model-View-ViewModel)
- **Concurrency:** async/await, Actors (no Combine unless necessary)
- **Backend:** Supabase (Auth & Database)
- **Networking:** Native URLSession
- **Minimum Target:** iOS 17.0

## Design System: "iOS 26 Liquid Glass"
We are implementing a futuristic "Liquid Glass" aesthetic.
- **Glass Effect:** Heavy use of `.ultraThinMaterial` and `.regularMaterial`.
- **Backgrounds:** Complex, moving mesh gradients or high-quality abstract blurs. 
- **Cards:** White with 10-20% opacity, distinct white borders (1px, 30% opacity), large corner radius (20-24px).
- **Typography:** San Francisco Rounded or Design, heavy weights for headers, high readability.
- **Tab Bar:** Floating glass capsule at the bottom, not the standard system tab bar.

## Coding Standards
1.  **MVVM:** Views should strictly observe ViewModels. Logic does not belong in the View.
2.  **Error Handling:** Use custom `enum` errors (e.g., `WeatherError`, `AuthError`). Never fail silently.
3.  **No Hardcoding:** All strings and constants should be in a `Constants` struct or localized.
4.  **Supabase Security:** Never expose the API key in git. Use a `Secrets.swift` (gitignored) or Environment Variables.
5.  **Previews:** Every View MUST have a working `#Preview` with mock data.

## Project Structure
- /App (Entry point, DI Container)
- /Features (Auth, Weather, Settings - organized by feature)
- /Core (Network, SupabaseManager, DesignSystem)
- /Models (Codable structs)

## Commands for AI
- When asked to build a feature, start by defining the `ViewModel` interface.
- When asked to style, apply "Liquid Glass" modifiers explicitly.
- If you see a potential crash (force unwrap), fix it immediately.