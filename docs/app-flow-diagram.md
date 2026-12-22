# DigiHoard App Flow Diagram

## Primary User Flows

### Flow 1: Capture New Bag

```
┌─────────────┐    ┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│    Home     │───>│   Capture   │───>│ Recognition │───>│    Home     │
│             │    │   Screen    │    │   Results   │    │  (updated)  │
└─────────────┘    └─────────────┘    └─────────────┘    └─────────────┘
     │                   │                   │                   │
     │               Take/Pick          AI Processing         Items
     │                 Photo            + Edit Items          Saved
     │                   │                   │                   │
     └───────────────────┴───────────────────┴───────────────────┘
              Tap "Snap"              Select Container         Auto-return
```

### Flow 2: Search for Item

```
┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│    Home     │───>│   Search    │───>│    Item     │
│             │    │   Results   │    │   Detail    │
└─────────────┘    └─────────────┘    └─────────────┘
     │                   │                   │
   Enter              Tap on              View item
   Query              Result              in photo
     │                   │                   │
     └───────────────────┴───────────────────┘
            One-tap                See location
            search                 Mark removed
```

### Flow 3: Browse Containers

```
┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│    Home     │───>│  Container  │───>│    Item     │
│             │    │   Detail    │    │   Detail    │
└─────────────┘    └─────────────┘    └─────────────┘
     │                   │                   │
   Tap on            Expand              Select
   Container           Bag                Item
     │                   │                   │
     └───────────────────┴───────────────────┘
          View bags          View all items
          + items            in original photo
```

## State Transitions

```
                    ┌──────────────────────────────────┐
                    │                                  │
                    ▼                                  │
┌─────────┐    ┌─────────┐    ┌─────────┐    ┌────────┴─┐
│ Loading │───>│  Home   │───>│ Capture │───>│Recognition│
└─────────┘    └────┬────┘    └─────────┘    └──────────┘
                    │                              │
                    │         ┌─────────┐          │
                    ├────────>│ Search  │<─────────┤
                    │         └────┬────┘          │
                    │              │               │
                    │         ┌────▼────┐          │
                    │         │  Item   │          │
                    │         │ Detail  │          │
                    │         └────┬────┘          │
                    │              │               │
                    │         ┌────▼────┐          │
                    └────────>│Container│<─────────┘
                              │ Detail  │
                              └─────────┘
```

## Data Flow

```
┌─────────────────────────────────────────────────────────────────┐
│                        AppState (Provider)                       │
├─────────────────────────────────────────────────────────────────┤
│  containers: List<StorageContainer>                              │
│  bags: List<StoredBag>                                          │
│  searchResults: List<SearchResult>                              │
│  isLoading: bool                                                │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                        StorageService                            │
├─────────────────────────────────────────────────────────────────┤
│  - Save/load from SharedPreferences                             │
│  - CRUD operations for containers and bags                      │
│  - Search functionality                                         │
│  - Sample data seeding                                          │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                     AIRecognitionService                         │
├─────────────────────────────────────────────────────────────────┤
│  Provider interface (pluggable)                                 │
│  - SimulatedAIProvider (current)                                │
│  - Future: ClaudeVisionProvider, GPT4oProvider                  │
└─────────────────────────────────────────────────────────────────┘
```

## Screen Components

```
HomeScreen
├── SearchBar (one-tap access)
├── SnapButton (primary action)
└── ContainerList
    └── ContainerCard (tap to detail)

CaptureScreen
├── FramingGuide (visual helper)
├── CaptureOptions (camera/gallery)
└── SampleBagCards (demo mode)

RecognitionScreen
├── ImagePreview
│   └── BoundingBoxOverlay
├── ContainerPicker
│   └── ContainerChip / AddContainerChip
└── ItemList
    └── ItemCard (editable, removable)

SearchResultsScreen
├── SearchBar
└── ResultsList
    └── SearchResultCard (tap for detail)

ItemDetailScreen
├── ImagePreview
│   └── BoundingBoxOverlay (highlight mode)
└── ItemInfo (location, date, confidence)

ContainerDetailScreen
└── BagList
    └── BagCard (expandable)
        ├── ImagePreview
        └── ItemChips
```
