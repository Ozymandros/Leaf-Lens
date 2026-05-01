# LeafLens

A Flutter-based plant identification mobile app. Take a photo of a leaf or
flower and LeafLens identifies it using the **PlantNet API v2**, with a
**TensorFlow Lite** fallback for offline use. Results can be saved to your
personal collection.

## Features

- Real-time camera capture for plant photos
- Online identification via the PlantNet API
- Offline identification with a TFLite model fallback
- Local collection of saved scans (Hive)
- Light and dark theme support (Material 3)
- Clean Architecture with Riverpod state management

## Getting Started

### Prerequisites

- Flutter SDK >= 3.19.0
- Dart SDK >= 3.3.0
- Android Studio / Xcode (for emulators and platform builds)

### Installation

```bash
# Clone the repository
git clone https://github.com/your-org/leaf_lens.git
cd leaf_lens

# Install dependencies
flutter pub get

# Run the app
flutter run
```

### Platform setup

- **Android**: Emulator or device with API 21+
- **iOS**: Requires iOS 12+ and a physical device for camera testing
- Camera permissions are requested at runtime

### API key configuration

Create a `.env` file at the project root:

```
PLANTNET_API_KEY=your_api_key_here
```

Obtain a free API key from [PlantNet](https://my.plantnet.org/).

## Project structure

```
lib/
├── main.dart
├── core/
│   ├── errors/         # Exceptions and UI-friendly failures
│   ├── theme/          # Material 3 light/dark theme
│   └── utils/          # Connectivity helpers
└── features/
    ├── plant_id/       # Camera capture and identification
    │   ├── domain/     # Entities, repository interface
    │   ├── data/       # API datasource, TFLite fallback, repo impl
    │   └── presentation/  # Screens, widgets, Riverpod providers
    └── collection/     # Saved scans collection
        ├── domain/     # ScanResult entity, repository interface
        ├── data/       # Hive repository implementation
        └── presentation/  # Collection screen, providers
```

## Testing

```bash
# Run all unit and widget tests
flutter test

# Run with coverage
flutter test --coverage
```

## License

MIT
