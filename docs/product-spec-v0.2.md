# DigiHord — Product Spec v0.2

*Captured 2026-12-18 from planning conversation. No code yet — spec only. Updated with capture-bag concept.*

## Vision

DigiHord is a photo-first storage inventory app. You empty a drawer or bin onto a surface, snap one photo, and AI identifies and names the items, crops each one, and files them under the container they live in. Later you search in plain English — "right-angle USB" — and it shows you the cropped thumbnail circled in the original photo plus which bin, tray, or box holds it. No opening lids, no unstacking.

The name leans into the joke: it's for people who know they're packrats and have made peace with it. Not the purge crowd — the ones who want to keep everything but finally get a system.

## Core Loop

1. **Capture** — Dump contents onto the DigiHord capture bag, snap one wide photo. Pull the drawstring, drop the bag into its bin.
2. **Recognize** — Cloud multimodal model names items, auto-crops thumbnails per object, user reviews/edits.
3. **File** — Assign to a container (bin, tray, drawer, box — user-named hierarchy, nested locations).
4. **Find** — Search by plain English, brand, category, or function ("tool to make holes in wood"). Results show the item outlined in the source photo and the full container path.
5. **Sell** — User sets their own price or opens it to bids. App provides listing plumbing (photos, description, price field) — no valuation engine.
6. **Compact** — See compaction workflow below.

## Container Model (Atomic Unit = Container)

- Everything is a unit of storage: bin, tray, drawer, box. User names them.
- A container is the atomic unit for re-imaging. You don't track item-level provenance across containers — nobody cares where a screw came from, only where it lives now.
- **Soft delete**: when a container is reformatted/obsoleted, it sits in a grace period (suggested: ~1 week) before hard delete, in case of accidental reformat.
- Containers can be merged: shoot one new photo of the combined contents, old containers soft-deleted.

## Compaction Workflow

Same pattern as database compaction:

- **Incremental (decremental)**: removing or selling an item just flags it — an X over that item's crop in the image, or the crop is removed. The wide tray photo stays valid. No re-shoot.
- **Full snapshot (vacuum)**: when a tray/bin is half-empty and messy, merge it with others, take one new photo, old container records soft-deleted.
- Key rule: only re-image when the container itself is reshuffled, not when individual items change.

## AI / Tech

- **Cloud-based recognition** (not on-device) — sharper results, cheaper to start, privacy tradeoff accepted by design.
- Multimodal model does two jobs in v1: identify objects + crop per-item thumbnails. Resale valuation explicitly *out of scope* — user prices or takes bids.
- Cross-platform: **Flutter** (one codebase, iOS + Android, near-native camera performance). Store review treats it like any native app.
- App Store + Google Play both targeted from day one.

## Marketplace (v2 thinking, parked)

- User-set price or bid-style listing.
- Listing plumbing only: photos, description, price field, buy-it-now or auction.
- DigiHord does not estimate value or integrate pricing data (eBay/FB Marketplace) in v1.
- **Physical product sales**: DigiHord-branded capture bags and bins sold as a starter kit through the app/marketplace.

## Physical Layer (future, non-app)

### Capture Bag (new concept, 2026-12-18)

Instead of (or alongside) rigid trays, use a cloth capture bag — modeled on the flat drawstring bags used for Lego storage. Lay it flat, dump everything on it, snap the photo, pull the drawstring, and stow the bag inside its bin. Benefits:

- **Standardized frame**: every photo is the same rectangle, making AI segmentation and compaction comparisons consistent.
- **Uniform background color**: acts as a chroma-key-like surface. Pure chroma green is risky (too many green components in electronics); a neutral like light gray or warm off-white segments better across the whole catalog while still reading as "the stage" to humans.
- **Two-stage workflow**: bag = capture surface, bin = long-term home. The bag photo is the index; the bin holds the bagged contents.

### Material

Nonwoven polypropylene — the thick heavy cloth used in upscale reusable shopping totes (the ~$1 kind). Cheap, comes in solid colors, doesn't shed lint like canvas. Ideal for both the capture bag and the bin liner.

### Starter Kit Concept

Sell a branded DigiHord starter kit: one capture bag + one bin. The physical product does the marketing for the software — unbox, dump, snap, done.

### Stackable Trays / Bins with Slots (existing concept)

Purpose-built storage: stackable trays, bins with internal tray slots ("bin A, tray 1-3"). The data model should accommodate typed container kinds and slot numbering so physical products map cleanly.

## Competitive Landscape (as of Dec 2026)

Crowded space. Closest rivals:

- **BinSnaps** — snap bin, AI names ~10 items, search later. Closest conceptual match.
- **StowQR / Itemify** — auto-crops thumbnails per detected item (per-object layer).
- **PeekVio** — estimates resale value per item.
- **Where Is It** — X-ray mode for sealed boxes (two photos: outside label + inside).
- **SnapFind, Snap & Store, Hoardo, StorageBuddy, Itemshark, Store & Forget, StashDog, StuffID, iFoundIt, PutSpot, Go Stash It, Retinelle** — all some variant of photo-in, search-later.

**Gaps DigiHord fills:**

1. Tray-level compaction workflow (decremental deletes + merge-and-reimage vacuum). None do this.
2. In-app marketplace with user-set pricing/bids. Barely touched by anyone.
3. Physical storage product tie-in as a roadmap item — now including the capture bag as a branded hardware product.

## Open Questions

- On-device fallback for offline capture (queue photos, process when connected)?
- Multi-user / family sharing (estate/legacy use case)?
- Export formats for insurance documentation (PDF inventory)?
- How aggressive should AI auto-naming be vs. requiring user confirmation?
- Container hierarchy depth limits?
- Capture bag color: light gray vs. warm off-white — which segments best across mixed item colors?
- Bag size options (small parts vs. full drawer dump)?

## Suggested Build Sequence (when ready)

1. Product spec + wireframes (reject cheaply before code).
2. Data model: Container > Item > Photo/Crop, with soft-delete and merge semantics. Capture bag as a typed container kind.
3. Capture + AI recognition MVP (single photo, one container, bag surface).
4. Search layer.
5. Compaction workflow.
6. Marketplace plumbing.
7. Physical product: capture bag + bin starter kit.

---

*End of spec. Everything above came from the 2026-12-18 planning conversation, including the capture-bag and polypropylene material additions.*
