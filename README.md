# DigiHoard

**DigiHoard** is a photo-first storage inventory app. Dump a drawer or bin onto a capture surface, snap one photo, and let AI identify and name each item. Search later in plain English — the app shows you exactly which container holds what you need.

Built for people who know they're packrats and have made peace with it. Not the purge crowd — the ones who want to keep everything but finally have a system.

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
git clone https://github.com/vgcrld/digihoard.git
cd digihoard

# Get dependencies
flutter pub get

# Build the web app
flutter build web

# Copy the example env file and add your Grok API key
cp .env.example .env.local

# Serve the app and the local Grok recognition proxy
python3 tools/serve.py
```

Open [http://127.0.0.1:8765/](http://127.0.0.1:8765/). Uploaded photos are sent to the local proxy, which calls Grok. The API key stays on this machine and is never bundled into the Flutter app.

Sample bags on the Snap screen still use placeholder detections. Upload a real photo to run Grok.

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

Uploaded photos use `GrokAIProvider`, which posts the image to `/api/recognize` on the local server in `tools/serve.py`. That server calls the Grok Responses API with `grok-4.7` and returns item names plus normalized boxes.

Sample bags still use `SimulatedAIProvider`.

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
flutter analyze --no-fatal-infos
```

### Building for Production

```bash
flutter build web --release
```

The built app will be in `build/web/`.

## Documentation

- [Product Spec v0.2](docs/product-spec-v0.2.md) — Vision, core loop, container model, compaction workflow, and roadmap
- [Screen Wireframes](docs/screen-wireframes.md) — Layout sketches for the three main screens
- [App Flow Diagram](docs/app-flow-diagram.md) — Mermaid flowchart of the core user flow
- [Bag Capture & AI Recognition](docs/bag-capture-and-ai-recognition.md) — MVP data capture, video capture, calibration grids, and bag identification
- [Next Steps (UI & Image Recognition)](docs/next-steps.md) — Roadmap for improving image recognition and the application interface

## Design Principles

1. **One primary action per screen** - never confused about what to do
2. **One-tap search from Home** - immediate access to find anything
3. **Maximum two taps deep** - any item reachable quickly
4. **Photo-first** - visual recognition and browsing

## Future Enhancements

- [x] Real multimodal AI integration (Grok vision via local proxy)
- [ ] Cloud sync across devices
- [ ] iOS/Android native builds
- [ ] Barcode/QR code scanning
- [ ] Sharing and collaboration
- [ ] Usage analytics and item tracking

## License

MIT
