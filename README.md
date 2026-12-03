# RainDrops

An offline interactive sensory iOS application built in SwiftUI that recreates the experience of wiping rain dew off a fogged window to uncover nature landscapes through real-time canvas masking, layered audio, and haptic feedback.

## Problem

In fast-paced daily routines, taking a short break to unwind often gets replaced by passive scrolling rather than something genuinely calming. The goal of this challenge was to design a memorable, calming experience using native Apple technologies under strict constraints: **no internet connection**, **3 screens maximum**, **no paragraph content**, and a **2-week solo timeline**.

Rather than building a content-heavy mindfulness app with forms or mood trackers, RainDrops strips the experience down to a single physical metaphor—wiping condensation off a rainy window—and pairs direct touch manipulation with ambient sound and light haptic feedback.

## Experience & Assets

All visual and audio assets are bundled locally in the app so it runs completely offline without third-party dependencies.

| Screen | File | Role |
|---|---|---|
| Welcome | `WelcomeView.swift` | Animated entry screen with rain icon, translucent backdrop, and Liquid Glass start button |
| Wipe Interaction | `RainTapView.swift` | Layered fogged-glass canvas where finger strokes reveal the landscape underneath |
| Reveal | `RevealView.swift` | Full-screen landscape reveal, short restorative quote, ambient forest audio, and restart control |

**Bundled scenes (`NaturePackage.swift`):** Each session randomly selects one of three landscape-and-quote pairs:

| Scene | Quote |
|---|---|
| Jiuzhai Valley National Park | *Clean minds, fresh starts.* |
| Keukenhof | *Bloom where you are.* |
| Canadian Rockies | *Let the light in.* |

**Bundled audio (`AudioManager.swift`):** Looping light rain during wiping, a window-wipe sound effect on drag, and a forest atmosphere track on reveal.

## Approach

### App Flow

```
┌───────────────┐   Tap to Start    ┌────────────────────────────────────┐
│  WelcomeView  │ ────────────────► │  RainTapView                       │
│               │                   │  DragGesture → 12pt filter →       │
│  (randomize   │                   │  Canvas (.destinationOut mask) →   │
│  scene)       │                   │  50x50 grid coverage + audio/haptic│
└───────▲───────┘                   └─────────────────┬──────────────────┘
        │                                             │ coverage >= 95%
        │ Try Again                                   │ (1.5s rain fade-out)
        │                           ┌─────────────────▼──────────────────┐
        └────────────────────────── │  RevealView                        │
                                    │  Sharp landscape + quote + forest  │
                                    └────────────────────────────────────┘
```

`ContentView` acts as a lightweight state router (`AppPage`: `.welcome`, `.rainTap`, `.reveal`) and randomizes `NaturePackage` whenever a new session starts.

### Wiping & Coverage Mechanics

1. **Two-layer image stack.** The sharp landscape sits on the bottom layer; an identical image with `.blur(radius: 20)` and a cool blue tint sits on top.
2. **Real-time canvas erasing.** A SwiftUI `Canvas` masks the blurred layer, starting filled with solid white and punching circular holes (`radius: 40 pt`) using `context.blendMode = .destinationOut` at every sampled touch point.
3. **Gesture throttling and inset correction.** `DragGesture(minimumDistance: 0)` ignores consecutive samples closer than `12 pt` to avoid flooding the render array and adds the window's `safeAreaInsets.top` offset so wiped circles align with the finger on edge-to-edge screens.
4. **Spatial grid-coverage calculation.** Screen bounds are divided into `50 × 50 pt` cells. Each stroke marks any grid cell whose center falls within `40 pt` of the touch coordinate in `wipedZones: Set<String>`.
5. **Guarded transition.** Once unique wiped cells reach `>= 95%` of total grid cells, an `isRevealing` flag locks further input, rain audio fades out over `1.5 s`, and the app transitions to `RevealView`.

### Audio & Haptics

`AudioManager` (`ObservableObject`) preloads three `AVAudioPlayer` instances on initialization:

- **Ambient rain:** Loops indefinitely (`numberOfLoops = -1`) when `RainTapView` appears and fades smoothly to zero over `1.5 s` upon completion.
- **Wipe SFX:** Debounced so it only retriggers when playback finishes or passes `0.4 s`, falling back to `AudioServicesPlaySystemSound(1104)` via `AudioToolbox` if the asset is unavailable.
- **Reveal atmosphere:** Plays on `RevealView` appearance and fades out after `4.0 s` using a scheduled timer.
- **Haptics:** Triggers `UIImpactFeedbackGenerator(style: .light)` on each registered wipe point.

## Preview

<p align="center">
  <img src="IMG_0684.PNG" width="22%" alt="RainDrops Screen 1" />
  <img src="IMG_0685.PNG" width="22%" alt="RainDrops Screen 2" />
  <img src="IMG_0762.PNG" width="22%" alt="RainDrops Screen 3" />
  <img src="IMG_0763.PNG" width="22%" alt="RainDrops Screen 4" />
</p>

## Repository Structure

```
├── RainsDrops.xcodeproj/                                              # Xcode project configuration
├── RainsDrops/
│   ├── RainDropsApp.swift                                             # App entry point
│   ├── ContentView.swift                                              # 3-page state router and scene randomizer
│   ├── WelcomeView.swift                                              # Animated landing screen
│   ├── RainTapView.swift                                              # Canvas masking, drag throttling, grid coverage, haptics
│   ├── RevealView.swift                                               # Full landscape reveal, quote animation, restart control
│   ├── NaturePackage.swift                                            # Bundled landscape images and quotes
│   ├── AudioManager.swift                                             # Multi-track AVFoundation / AudioToolbox controller
│   ├── Assets.xcassets/                                               # App icon and nature images
│   ├── do_what_you_want-light-rain-sound-of-rain-328524.mp3           # Looping ambient rain audio
│   ├── freesound_community-window-wipe-106600.mp3                     # Window-wipe sound effect
│   ├── audiopapkin-forest-atmosphere-007localization-poland-330007.mp3 # Reveal atmosphere audio
│   └── freesound_community-tada-fanfare-a-6313.mp3                    # Early-iteration audio asset (unused)
├── docs/
│   └── preview.png                                                    # App screenshots
├── .gitignore
└── README.md
```

## Running Locally

Requires macOS and Xcode. A physical iPhone is recommended to experience haptic feedback and audio together, though the core interaction also runs in the iOS Simulator.

```bash
git clone https://github.com/SeafoodEnthusiast/RainDrops.git
cd RainDrops
open RainsDrops.xcodeproj
```

Select an iOS Simulator or connected iPhone in Xcode and press `⌘R` to build and run. No external packages or API keys are required.

## Notes on Some Decisions

The first prototype estimated wipe coverage by summing circle areas (`tapPoints.count * π * r²`) and dividing by screen area. That broke immediately in practice—wiping back and forth over the same small patch still pushed coverage past the threshold and triggered the reveal while most of the screen was still fogged. Switching to a `50 × 50 pt` spatial grid stored in a `Set<String>` fixed this by counting only unique zones cleared, and raising the threshold from 75% to 95% made the reveal feel earned.

Adding the `12 pt` minimum distance filter on `DragGesture` and the `0.4 s` cooldown on the wipe sound solved two issues at once: slower finger drags no longer spammed overlapping audio clips or grew the `tapPoints` array unnecessarily.

Looking back at this project, these are the things I would change first:

- **Share a single `AudioManager` instance.** Both `RainTapView` and `RevealView` currently create their own `@StateObject private var audioManager = AudioManager()`, which preloads all audio files twice. Injecting one shared instance from `ContentView` would avoid duplicate loading and keep audio transitions coordinated.
- **Reuse and prepare `UIImpactFeedbackGenerator`.** `triggerHaptic()` allocates a new generator on every wipe sample. Holding one instance and calling `.prepare()` would reduce haptic latency during continuous dragging.
- **Render the wipe mask into an offscreen buffer.** Right now `Canvas` loops over the entire `tapPoints` array on every frame. Drawing strokes into a persistent offscreen mask (or bitmap `CGContext`) would keep rendering time constant even on long sessions.
- **Configure `AVAudioSession`.** Explicitly setting `.ambient` ensures the app respects the iPhone's silent switch and does not abruptly interrupt background audio.
- **Avoid consecutive repeat scenes and force-unwrapping.** `allPackages.randomElement()!` can pick the same landscape twice in a row. Filtering out the last shown scene with a safe fallback would make replays feel fresher.
- **Clean up unused assets.** `freesound_community-tada-fanfare-a-6313.mp3` was left in the bundle after switching the reveal audio to the forest track.

## Tech Stack

Swift · SwiftUI · AVFoundation · AudioToolbox · UIKit · Xcode

## Context

Built solo as Challenge 1 (Rapport Challenge) at the Apple Developer Academy @ BINUS, Tangerang. March 2026.

Alessandro Moreno Lawadinata
[LinkedIn](https://www.linkedin.com/in/alessandro-moreno-lawadinata/) · [GitHub](https://github.com/SeafoodEnthusiast)
