# DigiHoard Screen Wireframes

## Design Principles

- **One primary action per screen**: Users should never be confused about what to do next
- **One-tap search**: Search is always immediately accessible from Home
- **Max two taps deep**: Any item can be found within two navigation actions
- **Mobile-first**: Touch-friendly targets, thumb-reachable actions

---

## 1. Home Screen

```
┌──────────────────────────────────────┐
│  [Logo] DigiHoard                     │
│  Find anything in your storage        │
│                                       │
│  ┌────────────────────────────────┐  │
│  │ 🔍 Search for anything...       │  │
│  │    "USB cables", "batteries"    │  │
│  └────────────────────────────────┘  │
│                                       │
│  ┌────────────────────────────────┐  │
│  │  📷  SNAP A BAG                 │  │
│  │      [Primary Action Button]    │  │
│  └────────────────────────────────┘  │
│                                       │
│  Your Containers                      │
│  3 locations · 5 bags                 │
│                                       │
│  ┌─────────────────────────────────┐ │
│  │ 🏠 Garage > Top Shelf       [>] │ │
│  │    1 bag                        │ │
│  └─────────────────────────────────┘ │
│  ┌─────────────────────────────────┐ │
│  │ 🚪 Hall Closet > Electronics[>] │ │
│  │    2 bags                       │ │
│  └─────────────────────────────────┘ │
│  ┌─────────────────────────────────┐ │
│  │ 🍳 Kitchen > Junk Drawer    [>] │ │
│  │    1 bag                        │ │
│  └─────────────────────────────────┘ │
└──────────────────────────────────────┘
```

**Key Elements:**
- Logo and tagline at top
- Prominent search bar (one-tap access)
- Primary "Snap a Bag" action button
- Container list with counts and navigation

---

## 2. Capture Screen

```
┌──────────────────────────────────────┐
│ [<] Snap a Bag                        │
│                                       │
│  ┌────────────────────────────────┐  │
│  │ ┌──┐                      ┌──┐ │  │
│  │                                │  │
│  │        [Framing Guide]         │  │
│  │     📷 Frame the bag edges     │  │
│  │                                │  │
│  │   Lay flat • Good lighting     │  │
│  │        • Clear focus           │  │
│  │                                │  │
│  │ └──┘                      └──┘ │  │
│  └────────────────────────────────┘  │
│                                       │
│  ┌────────────────────────────────┐  │
│  │ 📷 Take Photo              [>] │  │
│  │    Use device camera            │  │
│  └────────────────────────────────┘  │
│                                       │
│  ┌────────────────────────────────┐  │
│  │ 🖼️ Choose from Gallery     [>] │  │
│  │    Select existing photo        │  │
│  └────────────────────────────────┘  │
│                                       │
│  — Or try with sample bags —          │
│                                       │
│  ┌──────────┐  ┌──────────┐          │
│  │ 🔧 Tools │  │ 🔌 Cables│          │
│  └──────────┘  └──────────┘          │
└──────────────────────────────────────┘
```

**Key Elements:**
- Framing guide with corner markers
- Primary camera action
- Gallery fallback
- Sample bags for testing without camera

---

## 3. Recognition Results Screen

```
┌──────────────────────────────────────┐
│ [<] Review Items             [Save]   │
│                                       │
│  ┌────────────────────────────────┐  │
│  │                                │  │
│  │   [Photo with Bounding Boxes]  │  │
│  │   ┌───────────┐                │  │
│  │   │USB Cable  │  ┌─────────┐   │  │
│  │   └───────────┘  │Tape     │   │  │
│  │                  └─────────┘   │  │
│  └────────────────────────────────┘  │
│                                       │
│  ╭────────────────────────────────╮  │
│  │ 5 items detected        [+ Add]│  │
│  │                                │  │
│  │ Save to container:             │  │
│  │ [Garage > Shelf] [Closet] [+]  │  │
│  │                                │  │
│  │ ┌─────────────────────────┐    │  │
│  │ │▌USB-C Cable       95% ✕│    │  │
│  │ └─────────────────────────┘    │  │
│  │ ┌─────────────────────────┐    │  │
│  │ │▌Electrical Tape   89% ✕│    │  │
│  │ └─────────────────────────┘    │  │
│  │ ┌─────────────────────────┐    │  │
│  │ │▌Screwdriver Set   92% ✕│    │  │
│  │ └─────────────────────────┘    │  │
│  │                                │  │
│  │ ┌────────────────────────────┐│  │
│  │ │   Save to Garage > Shelf   ││  │
│  │ └────────────────────────────┘│  │
│  ╰────────────────────────────────╯  │
└──────────────────────────────────────┘
```

**Key Elements:**
- Photo preview with bounding box overlays
- Item list with editable names and confidence %
- Container chip selector with "+" for new
- Remove (✕) button for each item
- Clear save action button

---

## 4. Search Results Screen

```
┌──────────────────────────────────────┐
│ [<] Search                            │
│                                       │
│  ┌────────────────────────────────┐  │
│  │ 🔍 usb cable              [🔍] │  │
│  └────────────────────────────────┘  │
│                                       │
│  ┌─────────────────────────────────┐ │
│  │ [📦]  USB-C Cable           [✕]│ │
│  │       📍 Hall Closet > Elec... │ │
│  └─────────────────────────────────┘ │
│  ┌─────────────────────────────────┐ │
│  │ [📦]  Lightning Cable       [✕]│ │
│  │       📍 Hall Closet > Elec... │ │
│  └─────────────────────────────────┘ │
│  ┌─────────────────────────────────┐ │
│  │ [📦]  USB Hub               [✕]│ │
│  │       📍 Hall Closet > Elec... │ │
│  └─────────────────────────────────┘ │
│                                       │
└──────────────────────────────────────┘
```

**Key Elements:**
- Search bar with current query
- Results with item name and container path
- Quick "mark removed" action (✕)
- Tap result to see item detail

---

## 5. Item Detail Screen

```
┌──────────────────────────────────────┐
│ [<] USB-C Cable                       │
│                                       │
│  ┌────────────────────────────────┐  │
│  │                                │  │
│  │   [Photo with Item Highlighted]│  │
│  │        ┌─────────────┐        │  │
│  │        │ ✨ITEM✨    │        │  │
│  │        └─────────────┘        │  │
│  │                                │  │
│  └────────────────────────────────┘  │
│                                       │
│  ╭────────────────────────────────╮  │
│  │  USB-C Cable                   │  │
│  │                                │  │
│  │  📍 Location                   │  │
│  │     Hall Closet > Electronics  │  │
│  │                                │  │
│  │  📅 Captured                   │  │
│  │     Dec 22, 2026               │  │
│  │                                │  │
│  │  🤖 AI Confidence              │  │
│  │     95%                        │  │
│  │                                │  │
│  │  ┌────────────────────────────┐│  │
│  │  │  ✕ Mark as Removed         ││  │
│  │  └────────────────────────────┘│  │
│  ╰────────────────────────────────╯  │
└──────────────────────────────────────┘
```

**Key Elements:**
- Original photo with item highlighted/pulsing
- Item details (name, location, capture date)
- AI confidence score
- "Mark as Removed" action

---

## Navigation Flow

```
Home
 ├── Search → Results → Item Detail
 ├── Snap → Capture → Recognition → (back to Home)
 └── Container → Bag List → Item Detail
```

Maximum depth: 2 taps from Home to any content
