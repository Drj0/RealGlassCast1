# Glasscast - Liquid Glass Weather App

A minimal, AI-first weather application built with SwiftUI, featuring a stunning "Liquid Glass" design aesthetic. This app demonstrates modern iOS development practices, Supabase integration, and extensive use of AI coding assistance.

![Glasscast Design](design/dashboard.png)

## Features

### 🌟 UI/UX
-   **Liquid Glass Aesthetic**: Custom `GlassEffect` and `GlassEffectContainer` modifiers creating a premium, translucent look.
-   **Dynamic Backgrounds**: Context-aware gradients that shift based on time and weather.
-   **Smooth Animations**: Fluid transitions and micro-interactions.
-   **Haptic Feedback**: Integrated haptics for a tactile experience.

### 🌦 Weather
-   **Current Conditions**: Real-time temperature, humidity, wind, and feels-like data.
-   **5-Day Forecast**: Scrollable hourly forecast and 5-day daily summary.
-   **Location-Based**: Automatic weather for your current location.
-   **City Search**: Search for any city worldwide with instant results.

### 🔐 Backend (Supabase) with Supabase MCP integration
-   **Authentication**: Secure email/password login and signup.
-   **Database**: `favorite_cities` table to sync user favorites across devices.
-   **Security**: Row Level Security (RLS) policies ensure users only access their own data.

### ⚙️ Settings
-   **Unit Conversion**: Toggle between Celsius and Fahrenheit.
-   **Appearance**: System/Dark/Light mode support.
-   **Account Management**: Secure sign-out.

## Requirements

-   iOS 16.0+
-   Xcode 14.0+
-   Supabase Account (Free tier)
-   OpenWeatherMap API Key (Free tier)

## Setup Instructions

1.  **Clone the repository**:
    ```bash
    git clone https://github.com/yourusername/Glasscast.git
    cd Glasscast
    ```

2.  **Configure Secrets**:
    The `Secrets.swift` file is excluded from source control for security.
    -   Locate `RealGlassCast/Secrets/Secrets-Template.swift`.
    -   Duplicate it and rename the copy to `Secrets.swift`.
    -   Fill in your API keys:
        ```swift
        enum Secrets {
            static let supabaseURL = URL(string: "YOUR_SUPABASE_URL")!
            static let supabaseKey = "YOUR_SUPABASE_ANON_KEY"
            static let openweathermapApiKey = "YOUR_OPENWEATHERMAP_API_KEY"
        }
        ```

3.  **Supabase Setup**:
    -   Create a new Supabase project.
    -   Run the following SQL in your Supabase SQL Editor to set up the database:
    ```sql
    -- Create table
    create table public.favorite_cities (
      id uuid not null default gen_random_uuid (),
      user_id uuid not null default auth.uid (),
      city_name text not null,
      country text null,
      lat double precision not null,
      lon double precision not null,
      created_at timestamp with time zone not null default now(),
      constraint favorite_cities_pkey primary key (id)
    );

    -- Enable RLS
    alter table public.favorite_cities enable row level security;

    -- Create policies
    create policy "Users can insert their own favorites"
    on public.favorite_cities
    for insert
    to authenticated
    with check ( (select auth.uid()) = user_id );

    create policy "Users can view their own favorites"
    on public.favorite_cities
    for select
    to authenticated
    using ( (select auth.uid()) = user_id );
    
    create policy "Users can delete their own favorites"
    on public.favorite_cities
    for delete
    to authenticated
    using ( (select auth.uid()) = user_id );
    ```

4.  **Run the App**:
    -   Open `RealGlassCast.xcodeproj` in Xcode.
    -   Select your target simulator or device.
    -   Press `Cmd + R` to build and run.

### 📱 Simulator Notes
When running the app on the iOS Simulator, please ensure:
1.  **Grant Location Permissions**: Allow the app to access your location when prompted.
2.  **Set Simulator Location**: Ensure the simulator's location is **NOT** set to "None".
    - Go to the Simulator menu: `Features` > `Location`.
    - Select a predefined location (e.g., "Apple") or "Custom Location".
    - If set to "None", the weather loading may spin indefinitely as it awaits coordinates.

## Architecture

The app follows a clean MVVM (Model-View-ViewModel) architecture:
-   **Core**: Shared services (`WeatherService`, `AuthService`, `LocationService`) and design system components.
-   **Features**: Modularized feature views (`Weather`, `Auth`, `Settings`) with dedicated ViewModels.
-   **Models**: Codable data structures for API responses and App state.

## AI Workflow
Built using **Cursor** and **Claude Code**. The development process involved:
1.  Generative UI design with AI.
2.  Iterative implementation of complex glassmorphism effects.
3.  Automated error debugging and refactoring.

## License
MIT