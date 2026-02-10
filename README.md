# Smart Travel Planner

A Flutter mobile application for smart travel planning with destination discovery, weather information, and itinerary management.

## Features

- 🔍 **Destination Search** - Search for cities and discover tourist attractions
- 🏛️ **Place Discovery** - Browse interesting places with images and descriptions
- ☀️ **Weather Integration** - Real-time weather information for destinations
- 📅 **Itinerary Planning** - Create and manage trip itineraries
- 💾 **Offline Storage** - Save trips locally for offline access
- 🖼️ **Beautiful Images** - Destination images from Unsplash

## Setup

### Prerequisites

- Flutter SDK (3.10.4 or higher)
- Android Studio / VS Code
- Android device or emulator

### Installation

1. Clone the repository
2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Set up API keys:
   - Copy `.env.example` to `.env`
   - Add your API keys from:
     - [OpenTripMap](https://opentripmap.io/product)
     - [OpenWeatherMap](https://openweathermap.org/api)
     - [Unsplash](https://unsplash.com/developers)

4. Run the app:
   ```bash
   flutter run
   ```

## Project Structure

```
lib/
├── models/          # Data models
├── services/        # API and storage services
├── providers/       # State management
├── screens/         # UI screens
├── widgets/         # Reusable components
└── utils/           # Constants and configurations
```

## Technologies Used

- **Flutter** - UI framework
- **Provider** - State management
- **Hive** - Local database
- **HTTP** - API calls
- **Cached Network Image** - Image caching

## APIs

- **OpenTripMap** - Tourist places data
- **OpenWeatherMap** - Weather information
- **Unsplash** - Destination images

## License

This project is created for educational purposes.
