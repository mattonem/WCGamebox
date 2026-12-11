# WCGamebox

[![Coverage Status](https://coveralls.io/repos/github/mattonem/WCGamebox/badge.svg?branch=master)](https://coveralls.io/github/mattonem/WCGamebox?branch=master)

**WCGamebox** is a lightweight, multithreaded 2D game and interactive graphics engine written in **Smalltalk (Pharo)** and transpiled to JavaScript via **PharoJS**. It leverages modern browser concurrency APIs—including `Web Workers`, `OffscreenCanvas`, `SharedArrayBuffer`, and `Atomics`—to decouple the simulation loop and rendering pipeline from the main UI thread.

---

## Architecture & Packages

The codebase is organized in Tonel format under `src/` into modular Metacello packages defined by `BaselineOfGamebox`:

| Package | Description |
| :--- | :--- |
| **`Gamebox-Core`** | Scene graph (`GBNode`, `GBElement`), deterministic clock & task scheduling (`GBClock`, `GBTaskSequenceManager`), class-indexed priority event dispatcher (`GBOrderedAnnouncer`), coordinate transformations, and basic animations. |
| **`Gamebox-Rendering`** | HTML5 Canvas 2D primitives (`GBRectangle`, `GBCircle`, `GBPolygon`, `GBImage`, `GBText`), full and partial redraw sequencers (`GBDrawSequencer`, `GBPartialDrawing`), geometric traits (`GBTGeometry`, `GBTPolygon`, etc.), and an integrated SVG-to-Canvas renderer (`Canvg`). |
| **`Gamebox-Input`** | Lock-free keyboard and pointer state management (`GBInputManager`) backed by `SharedArrayBuffer` / `Atomics`, alongside shape-based hit-testing (`GBMouseClickDetection`, `GBMouseOverDetection`) for circles, rectangles, and polygons. |
| **`Gamebox-Collision`** | Spatial collision detection, collision scopes (`GBCollisionScope`), and reference-based collision handling (`GBCollision`, `GBCollisionReference`). |
| **`Gamebox-Web`** | Web Component wrapper (`WCGameBoxCanvas`), Web Worker runtime (`GameboxAppWebWorker`, `GameboxApp`), worker messaging protocol (`GBWW*`), and a Cross-Origin Isolation Service Worker (`GBCOIServiceWorker`) to enable `SharedArrayBuffer` in restricted hosting environments (such as GitHub Pages). |
| **`Gamebox-Tests`** | SUnit test suite covering the scene graph, ordered announcers, input manager, geometry traits, and SVG rendering. |

---

## Key Features

- **Off-Main-Thread Execution:** Runs the game loop, physics/collision checks, and `OffscreenCanvas` 2D rendering inside a dedicated Web Worker (`GameboxAppWebWorker`).
- **Lock-Free Input Ring Buffer:** Captures keyboard and mouse events on the main thread and communicates state changes to the worker without serialization overhead via `SharedArrayBuffer` and `Atomics` (`GBInputManager`).
- **Automatic Cross-Origin Isolation:** Includes `GBCOIServiceWorker` to inject `Cross-Origin-Opener-Policy` (COOP) and `Cross-Origin-Embedder-Policy` (COEP) headers at runtime, allowing `SharedArrayBuffer` support even on static hosts.
- **Deterministic Ordered Event System:** Features `GBOrderedAnnouncer` and `GBOrderedSubscriptionRegistryClassIndexed` for predictable, priority-ordered announcement dispatch across scene nodes.
- **Native SVG Support:** Embeds a PharoJS-compatible `Canvg` implementation to parse and draw SVG documents directly onto the 2D canvas context.
- **Flexible Redraw Strategies:** Supports full-frame clearing, no-clear accumulation, and dirty-rectangle partial redraws (`GBPartialDrawing`).

---

## Getting Started

### Prerequisites

- **Pharo** (compatible with the `.smalltalk.ston` configuration in the repository)
- **PharoJS** installed in your Pharo image
- **Node.js** (for running automated tests / CI workflows)

### Loading in Pharo

Clone the repository and load the baseline via Metacello in a Pharo Playground:

```smalltalk
Metacello new
    baseline: 'Gamebox';
    repository: 'tonel:///path/to/wcgamebox/src';
    load.
```
