# DigiHord Screen Wireframes

Simple layout sketches for the three main DigiHord screens.

> **Design rule:** Every screen has **exactly one primary action**, and nothing is more than two taps deep.

---

## Screen 1 — Home

**Primary action:** Tap **Snap** (to start capturing items).

```
+-----------------------------------+
|  [ Search items or containers... ]|  <- Top: 1-tap Search bar
|                                   |
|                                   |
|         +---------------+         |
|         |               |         |
|         |     SNAP      |         |  <- Center: 1 large "Snap" button
|         |               |         |     (Primary action)
|         +---------------+         |
|                                   |
|                                   |
|  Recent Containers                |
|  +---------+ +---------+ +-----+  |  <- Bottom: Horizontal scroll of
|  | Cables  | | Winter  | |Camping|     recent bins/bags with names
|  | Bin     | | Bag     | | Tote  |
|  +---------+ +---------+ +-----+  |
+-----------------------------------+
```

---

## Screen 2 — Camera

**Primary action:** Tap **Shoot** (to capture the photo).

```
+-----------------------------------+
|  (Full-screen live camera view)   |
|                                   |
|    + - - - - - - - - - - - - +    |
|    |                         |    |
|    |   Subtle rectangular    |    |  <- Bag-edge overlay hint
|    |   overlay hinting at    |    |     for framing the capture bag
|    |   capture bag edges     |    |
|    |                         |    |
|    |                         |    |
|    + - - - - - - - - - - - - +    |
|                                   |
|              ( Shoot )            |  <- Bottom: Small "Shoot" button
|                                   |     (Primary action)
+-----------------------------------+
```

---

## Screen 3 — Results

**Primary action:** Assign a container (tap an existing chip or **+**).

```
+-----------------------------------+
|  Detected Items                   |
|                                   |
|  +-----------+   +-----------+    |  <- Grid of thumbnails, each with
|  |  [thumb]  |   |  [thumb]  |    |     an AI-generated item name
|  | USB-C Hub |   | HDMI Cord |    |
|  +-----------+   +-----------+    |
|                                   |
|  +-----------+   +-----------+    |
|  |  [thumb]  |   |  [thumb]  |    |
|  | AA Pack   |   | Tape Roll |    |
|  +-----------+   +-----------+    |
|                                   |
|  Where does this go?              |  <- Label + tappable container chips
|  [ Cables Bin ]  [ Garage Tote ]  |     (Primary action: pick or create)
|  [ Desk Bag ]    [ + New ]        |  <- "+" chip creates a new container
+-----------------------------------+
```

---

## Summary of Primary Actions

| Screen | Primary Action |
| :---- | :---- |
| **Screen 1 — Home** | Tap **Snap** |
| **Screen 2 — Camera** | Tap **Shoot** |
| **Screen 3 — Results** | Assign container (tap an existing chip or **+**) |
