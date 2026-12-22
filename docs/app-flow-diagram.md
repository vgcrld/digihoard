# DigiHord App Flow Diagram

Core user flow for DigiHord, designed so **search is always one tap from Home** and **nothing is more than two taps deep**.

## Mermaid Flowchart

```mermaid
graph TD
    H["Home Screen<br/>• Big 'Snap' button<br/>• Search bar<br/>• Recent containers (horizontal scroll)"]

    %% Primary Capture Flow (<= 2 taps)
    subgraph Capture["Core Capture Flow"]
        CAM["Full-Screen Camera<br/>Bag-edge overlay hint"]
        AI["Real-Time AI Detection<br/>Names & circles items"]
        RES["Results Screen<br/>• Item thumbnails + AI names<br/>• 'Where does this go?'<br/>• Existing bin/bag chips + '+'"]
        CHIP["Assign to Existing Container<br/>(Tap a bin/bag chip)"]
        NEW["Create New Container<br/>(Tap '+', name it or accept AI suggestion)"]
        SAVED["Items Saved & Indexed"]
    end

    H -- "Tap 1: Snap" --> CAM
    CAM -- "Tap 2: Shoot photo" --> AI
    AI --> RES
    RES -- "Tap existing chip" --> CHIP
    RES -- "Tap '+' chip" --> NEW
    CHIP --> SAVED
    NEW --> SAVED
    SAVED --> H

    %% Quick Search & Browse (1 tap from Home)
    subgraph QuickAccess["One-Tap Access from Home"]
        SEARCH["Search<br/>Find items or containers"]
        RECENT["Container View<br/>Contents of selected bin/bag"]
    end

    H -- "Tap 1: Search bar" --> SEARCH
    H -- "Tap 1: Recent container" --> RECENT

    %% Secondary Branch: Compaction Workflow
    subgraph Compaction["Compaction Workflow (Secondary Branch)"]
        MERGE["Merge Trays / Containers<br/>Combine items into one container"]
        RESHOOT["Re-Shoot One Photo<br/>AI refreshes item list for merged container"]
        SOFTDEL["Old Container Soft-Deleted<br/>Retained for grace period before permanent removal"]
    end

    RECENT -- "Compact / Merge" --> MERGE
    MERGE --> RESHOOT
    RESHOOT --> SOFTDEL
    SOFTDEL --> H
```

## Navigation Principles

- **One-tap search:** The search bar lives at the top of the Home screen for instant lookup.
- **Two-tap max depth:** Core capture and container access stay within two taps from Home.
- **Safe compaction:** Merging containers requires only a single re-shot photo, and the retired container is soft-deleted for a grace period so nothing is lost accidentally.
