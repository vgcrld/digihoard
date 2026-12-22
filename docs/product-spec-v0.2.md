# DigiHoard Product Specification v0.2

## Overview

DigiHoard is a mobile-first app for cataloging physical items stored in bags, boxes, and containers. It uses AI-powered visual recognition to identify items from photos and maintains a searchable inventory.

## Core User Problem

"Where did I put that thing?" — DigiHoard solves the universal problem of finding items stored in opaque bags and containers by creating a visual, searchable catalog of everything you've stored.

## Key Design Principles

1. **One Primary Action Per Screen**: Each screen has a single, clear primary action
2. **One-Tap Search**: Search is always immediately accessible from the home screen
3. **Maximum Two Taps Deep**: Any item can be found within two navigation taps
4. **Photo-First**: Visual recognition and photo-based browsing

## Core Features

### 1. Home Screen
- Prominent search bar for plain-English queries
- Primary "Snap" button to capture a new bag
- List of storage containers/locations
- Quick stats (containers, bags, items)

### 2. Snap/Capture Flow
- Camera interface with bag-edge framing guide
- Photo upload from gallery (for web)
- Sample bag option for demo/testing
- Tips for good photo capture (lighting, angle, focus)

### 3. AI Recognition
- Automatic item detection from bag photos
- Bounding boxes overlay showing detected items
- Editable item names
- Confidence scores for each detection
- Manual item addition capability

### 4. Container/Location Management
- Hierarchical location paths (e.g., "Garage > Top Shelf")
- Quick container creation with "+" chip
- Icon-based visual identification

### 5. Search & Browse
- Plain-English search queries
- Search results show item + full container path
- Tap result to see item highlighted in original photo
- Browse by container to see all bags/items

### 6. Item Removal (Compaction)
- Mark items as "removed" when taken from storage
- Removed items no longer appear in search
- Non-destructive: original photo and history preserved

## Data Model

- **Container**: Storage location with hierarchical name
- **StoredBag**: Photo of a bag with list of detected items
- **DetectedItem**: Individual item with position, name, confidence
- **SearchResult**: Item matched with its bag and container

## Technical Architecture

- Flutter Web primary target (iOS/Android ready)
- Local storage (browser localStorage / SharedPreferences)
- Pluggable AI recognition service (simulated for prototype)
- Provider-based state management

## Future Enhancements

- Real multimodal AI integration (Claude/GPT-4o Vision)
- Cloud sync across devices
- Sharing/collaboration features
- Barcode/QR code scanning
- Item history and usage tracking
