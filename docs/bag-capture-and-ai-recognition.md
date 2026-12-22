# Bag Capture and AI Recognition

## Overview

DigiHoard's core value proposition is turning a quick photo of a storage bag into a searchable inventory. This document describes the capture flow and AI recognition architecture.

## Capture Best Practices

### Photo Guidelines for Users

1. **Lay the bag flat** on a contrasting surface
2. **Good lighting** - avoid harsh shadows
3. **Frame all edges** - include the full bag in the shot
4. **Clear focus** - items should be readable
5. **Single layer** - avoid stacking bags

### Capture UI Elements

The capture screen includes:

- **Framing guide**: Corner markers showing ideal bag placement
- **Tips overlay**: Quick reminders for good captures
- **Multiple input options**:
  - Device camera (primary)
  - Photo gallery picker
  - Sample bags (for demo/testing)

## AI Recognition Architecture

### Provider Interface

The recognition system uses a pluggable provider pattern:

```dart
abstract class AIRecognitionProvider {
  Future<List<DetectedItem>> recognizeItems(String imageData);
}
```

### Current Implementation: SimulatedAIProvider

For the prototype, `SimulatedAIProvider` generates realistic mock data:

- Returns 3-7 items per bag
- Uses realistic item categories:
  - Cables (USB-C, Lightning, HDMI, etc.)
  - Batteries (AA, AAA, 9V, coin cell)
  - Tools (screwdrivers, pliers, wrenches)
  - Hardware (zip ties, velcro, rubber bands)
  - Electronics (SD cards, USB drives, adapters)
  - Office supplies (tape, scissors, markers)

- Generates non-overlapping bounding boxes
- Assigns confidence scores (75-99%)
- Simulates ~1.5 second processing delay

### Future: Real AI Providers

The architecture supports drop-in real providers:

```dart
class ClaudeVisionProvider implements AIRecognitionProvider {
  final String apiKey;
  
  @override
  Future<List<DetectedItem>> recognizeItems(String imageData) async {
    // Send image to Claude's multimodal API
    // Parse response into DetectedItem list
    // Return with actual bounding boxes
  }
}

class GPT4oProvider implements AIRecognitionProvider {
  // Similar implementation for OpenAI's vision API
}
```

### Expected API Prompt Structure

For real AI integration, the prompt should:

1. **Request structured output**: JSON format for items and positions
2. **Include item categories**: Guide the AI on expected item types
3. **Request bounding boxes**: Normalized coordinates (0-1 range)
4. **Ask for confidence**: Let AI indicate uncertainty

Example prompt template:

```
Analyze this image of a storage bag. Identify all visible items.

For each item, provide:
- name: descriptive name (e.g., "USB-C to Lightning Cable")
- x, y: top-left corner position (0-1 normalized)
- width, height: bounding box size (0-1 normalized)
- confidence: your certainty (0-1)

Return JSON array of items. Focus on:
- Cables and adapters
- Batteries
- Tools
- Electronics
- Office supplies
- Hardware items

Ignore the bag itself. Only identify contents.
```

## DetectedItem Data Structure

```dart
class DetectedItem {
  final String id;        // Unique identifier
  String name;            // Human-readable name (editable)
  final double x;         // X position (0-1)
  final double y;         // Y position (0-1)
  final double width;     // Bounding box width (0-1)
  final double height;    // Bounding box height (0-1)
  final double confidence;// AI confidence (0-1)
  bool isRemoved;         // Soft delete flag
}
```

## Post-Recognition Editing

Users can:

1. **Edit item names**: Tap to rename incorrectly identified items
2. **Remove items**: Delete false positives
3. **Add items**: Manually add missed items
4. **Select position**: Tap item in list to highlight on photo

## Bounding Box Rendering

The `BoundingBoxOverlay` widget renders detected items:

- **Normal mode**: Amber boxes with item name labels
- **Selected mode**: Primary color highlight, thicker border
- **Detail/highlight mode**: Pulsing animation to draw attention

Coordinates are normalized (0-1) and scaled to actual image dimensions at render time.

## Item Removal (Compaction)

When items are taken from storage:

1. User searches for item
2. Taps result to see in original photo
3. Taps "Mark as Removed"
4. Item's `isRemoved` flag set to `true`
5. Item no longer appears in search results
6. Original data preserved for history

This non-destructive approach:
- Maintains accurate photo records
- Allows for "undo" capability
- Supports future analytics (item movement patterns)

## Performance Considerations

### Image Optimization

- Maximum dimension: 1920px
- JPEG quality: 85%
- Compression before upload

### Storage

- Images stored as base64 in localStorage
- Consider IndexedDB for larger catalogs
- Cloud sync for cross-device (future)

### Recognition Latency

- Simulated: 1.5s delay
- Real AI: 2-5s expected
- UI shows processing indicator
- Background processing possible (future)
