# Pong — Decision Log

## 2026-02-26: SpriteKit over SwiftUI Canvas or Metal
**What:** Use SpriteKit as the rendering framework.
**Why:** Built-in 60fps game loop, sprite rendering, and straightforward input handling. SwiftUI Canvas would require building a game loop from scratch. Metal is massive overkill for 5 rectangles.
**Alternatives:** SwiftUI Canvas (no game loop), Metal (too complex), SDL2 (non-native).

## 2026-02-26: Explicit main.swift over @main attribute
**What:** Use `main.swift` with manual `NSApplication.shared` setup instead of `@main` on AppDelegate.
**Why:** The `@main` attribute didn't reliably create/show the window when there's no storyboard or nib. Explicit `main.swift` ensures the run loop starts correctly.
**Alternatives:** `@main` attribute (didn't work), MainMenu.xib (heavier).

## 2026-02-26: AVAudioEngine for sound over bundled WAV files
**What:** Synthesize tones programmatically via AVAudioEngine.
**Why:** Zero external dependencies, authentic retro feel from simple waveforms, trivial to tune frequency/duration.
**Alternatives:** Bundled WAV/AIFF files, NSSound, SKAction.playSoundFileNamed.

## 2026-02-26: Pure-logic types for testability
**What:** BallPhysics, AIController, GameStateManager are plain structs with no SpriteKit dependency.
**Why:** Enables unit testing without scene setup. Take positions/velocities as input, return new values.
**Alternatives:** Embed logic directly in GameScene (untestable).
