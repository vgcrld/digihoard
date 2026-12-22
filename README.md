# DigiHoard

**AI-powered storage organization for physical items**

DigiHoard helps you find anything in your storage by photographing bags and containers. The app uses AI to identify items and maintains a searchable catalog of everything you've stored.

## Features

- **One-tap search**: Find any item with plain-English queries
- **Snap & catalog**: Take a photo of a bag and AI detects all items
- **Visual browsing**: See items highlighted in original photos
- **Container organization**: Hierarchical location paths (e.g., "Garage > Top Shelf")
- **Item removal tracking**: Mark items as removed when you take them out

## Quick Start

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.5.4 or later)

### Running Locally

```bash
# Clone the repository
git clone https://github.com/your-org/digihoard.git
cd digihoard

# Get dependencies
flutter pub get

# Run on web (Chrome)
flutter run -d chrome

# Or build for web
flutter build web
# Then serve build/web with any static file server
```

### Demo Mode

The prototype includes sample data to test immediately:

1. **Pre-seeded containers**: Garage, Hall Closet, Kitchen
2. **Pre-seeded bags**: Each container has sample bags with items
3. **Sample bag capture**: On the Snap screen, choose "Tools Bag", "Cables Bag", or "Junk Drawer" to test the full capture flow without a camera

Try searching for:
- "USB" - finds cables in the Electronics Box
- "tape" - finds Electrical Tape in the Garage
- "batteries" - finds AA batteries in the Kitchen

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   └── models.dart           # Data models
├── screens/
│   ├── home_screen.dart      # Main screen with search and containers
│   ├── capture_screen.dart   # Photo capture/selection
│   ├── recognition_screen.dart # AI results and editing
│   ├── search_results_screen.dart
│   ├── item_detail_screen.dart
│   └── container_detail_screen.dart
├── services/
│   ├── app_state.dart        # Provider-based state management
│   ├── storage_service.dart  # Local persistence
│   └── ai_recognition_service.dart # Pluggable AI recognition
└── widgets/
    ├── bounding_box_overlay.dart
    └── container_picker.dart
```

## Architecture

### State Management

Uses Provider for reactive state management:
- `AppState` - central state store
- `StorageService` - handles persistence to browser localStorage
- `AIRecognitionService` - pluggable AI provider interface

### AI Recognition

The recognition system uses an abstract provider interface:

```dart
abstract class AIRecognitionProvider {
  Future<List<DetectedItem>> recognizeItems(String imageData);
}
```

Currently using `SimulatedAIProvider` for the prototype. To add real AI:

1. Implement `AIRecognitionProvider`
2. Call `aiService.setProvider(yourProvider)`

See [docs/bag-capture-and-ai-recognition.md](docs/bag-capture-and-ai-recognition.md) for details.

### Data Persistence

Data is stored in browser localStorage via `SharedPreferences`:
- Containers and bags are JSON-serialized
- Images stored as base64 (sample bags use placeholder strings)
- Data survives browser reloads

## Development

### Running Tests

```bash
flutter test
```

### Code Analysis

```bash
flutter analyze
```

### Building for Production

```bash
flutter build web --release
```

The built app will be in `build/web/`.

## Documentation

- [Product Specification](docs/product-spec-v0.2.md)
- [Screen Wireframes](docs/screen-wireframes.md)
- [App Flow Diagram](docs/app-flow-diagram.md)
- [Bag Capture & AI Recognition](docs/bag-capture-and-ai-recognition.md)

## Design Principles

1. **One primary action per screen** - never confused about what to do
2. **One-tap search from Home** - immediate access to find anything
3. **Maximum two taps deep** - any item reachable quickly
4. **Photo-first** - visual recognition and browsing

## Future Enhancements

- [ ] Real multimodal AI integration (Claude/GPT-4o Vision)
- [ ] Cloud sync across devices
- [ ] iOS/Android native builds
- [ ] Barcode/QR code scanning
- [ ] Sharing and collaboration
- [ ] Usage analytics and item tracking

## License

MIT
