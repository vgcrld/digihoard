# DigiHoard — Bag Capture & AI Recognition Notes

Summary of design discussion (Dec 22, 2026) covering MVP data capture, video capture, calibration grids, and bag identification.

## MVP Recognition Prototype (No App Required)

- Prototype the AI recognition loop without building the Flutter app first.
- Take a photo of a cluttered surface, send it to a multimodal API (Claude or GPT-4o) with a prompt asking it to list every distinct object, give each a short name, and return bounding box coordinates as JSON.
- Draw the returned boxes over the original image to validate segmentation quality.
- A short Python script or the API playground in a browser gets this working in an afternoon.
- The neutral capture bag background is critical — uniform color is what makes segmentation reliable. Without it, the model guesses at item boundaries.
- Open question to test early: does a single wide shot give enough resolution per item, or is a second tighter pass needed? This decides whether the MVP is one snap or two.

## Video Capture Idea

- Video could fit the workflow better than stills. As each item is dropped into the bin, the motion gives the model a clean signal — that object just moved, it's now stationary, grab a frame at the settle event.
- Sample keyframes at each settle event rather than processing every frame, keeping API cost sane.
- Tradeoff: building a frame-extraction pipeline and handling larger video file sizes on mobile.
- Benefit: the physical act of loading the bin becomes the capture step with zero extra taps.
- **Limitation with tiny components**: dense drawers of small identical items (screws, resistors) break video — the model can't distinguish them by motion, and a single wide still won't resolve each one unless the frame is close enough to cover one small patch at a time.
- Honest MVP approach for dense drawers: one bag photo per drawer section rather than one shot of the whole drawer.

## Calibration Grid on the Bag

- Print faint equidistant lines on the bag at a known spacing (half inch or one centimeter) so the model can convert pixel distances to real-world measurements for every detected item.
- Keep lines faint enough not to be confused with item edges during segmentation.
- Ensure the grid extends near bag edges so items there still have reference lines nearby.
- A checkerboard or ArUco marker pattern in the corners would be more robust (designed specifically for machine calibration), but a simple grid is probably enough for v1.

## QR Code + Human-Readable Bag ID

- Pre-printed bags with a QR code serving as a unique identifier. Scanning the QR tells the app the bag's identity and pulls its stored location in the hierarchy automatically — no menu tapping to assign a container. Photo, size data, and container assignment land in one step.
- Design decision: QR sits in a dedicated corner border (not inside the grid area) so it doesn't occlude items or throw off segmentation near that edge. Users are instructed to keep items out of that zone.
- Instead of a long hex UUID, use a **wordlist UUID**: map UUID chunks to words from a curated list, producing human-readable pairs like "frog lips" or "patient love."
  - Diceware-style: five random words from a ~7,700-word list yields ~40 bits of entropy — plenty for tagging bags.
  - Alternative: random adjective-noun pair generated on the fly, reads more naturally.
  - A server-side registry is needed to guarantee no two bags share a pair (pure randomness can collide), but at a few thousand bags the odds are tiny.
- **Pre-printed batch workflow**: bags are pre-printed, never generated at runtime. Generate the entire batch upfront in a script, dedupe it, then send to the printer. No runtime collision checks needed — just a unique index on the code column in the database as a safety net.
- Open: whether to retry on collision during batch generation or simply regenerate the conflicting entry.

## Next Steps (from spec build sequence)

1. Merge PR #1 (planning docs) into main on vgcrld/digihoard.
2. Resolve open spec questions: offline capture queueing, AI auto-naming vs. confirmation, hierarchy depth limits, family sharing, insurance PDF export, capture bag color/sizing.
3. Scaffold the Flutter app and Container > Item > Photo/Crop data model.
4. Build the single-photo Capture + AI recognition MVP.
5. Then Search, Compaction, v2 Marketplace plumbing, and the physical starter kit.
