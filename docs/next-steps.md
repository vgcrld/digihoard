# DigiHoard — Next Steps (UI & Image Recognition)

*Dec 28, 2026*

**Current baseline:** Working Flutter web prototype with `tools/serve.py` routing uploaded photos to `grok-4.7`, full-photo review with aligned bounding boxes, plain-English search with item highlighting, X-marking for removed items, and browser `localStorage` persistence.

---

## 1. Image Recognition

- **Better naming for search**: Tune the Grok prompt to return concrete, searchable descriptions (brand, color, size, type — e.g. "yellow DeWalt tape measure" instead of "tool") plus tags/synonyms so plain-English search hits more reliably.

- **Box accuracy & missed items**: Enforce strict structured JSON output and add a "tap photo to identify this spot" fallback so missed or overlapping small items can be crop-queried directly instead of typed manually.

- **Speed & image prep**: Resize/compress large phone photos before sending to `/api/recognize` for faster, more consistent recognition.

- **Repeatable test set**: Maintain 5–10 real messy-bag photos (cables, hardware, small parts) to evaluate prompt/model changes objectively.

---

## 2. Application Interface

- **Faster photo review**: Add a side-by-side desktop/tablet layout (photo on the left, detected items on the right) with hover/tap linking between bounding boxes and list rows, plus inline rename/delete and tap-on-photo to add a missed box.

- **Smoother capture**: Support drag-and-drop upload on desktop, direct camera capture on mobile browsers, and a clearer analyzing progress state while Grok runs.

- **Search & thumbnails**: Auto-crop per-item thumbnails from bounding boxes for search results and container views, and improve search matching to cover descriptions and synonyms rather than exact substrings only.

- **Persistence beyond `localStorage`**: Move photos and inventory data off browser `localStorage` (e.g., to IndexedDB or a lightweight local backend) before high-res photos hit storage limits.
