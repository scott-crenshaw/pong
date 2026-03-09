# Pong

A classic Pong game for macOS, built with Swift and SpriteKit. Single-player against an AI opponent with synthesized sound effects and smooth physics.

Built entirely using Claude Code — no manual coding.

## Gameplay

- **Controls:** Arrow keys or mouse to move your paddle (right side)
- **Scoring:** First to 11 wins
- **Physics:** Zone-based paddle angle reflection with 6% speed ramp per hit
- **AI:** Tracks ball at 80% speed with a 3-frame reaction delay and center drift when idle
- **Sound:** Synthesized tones via AVAudioEngine — paddle hit (480 Hz), wall bounce (320 Hz), score (160 Hz)

## Architecture

```
Pong/
├── App/
│   ├── main.swift           — App entry point (programmatic, no storyboard)
│   └── AppDelegate.swift    — Window setup, activation policy, main menu
├── Audio/
│   └── SoundManager.swift   — Synthesized sound effects via AVAudioEngine
├── Game/
│   ├── Constants.swift      — Game dimensions, speeds, thresholds
│   ├── GameScene.swift      — Main SpriteKit scene, rendering and input
│   ├── GameState.swift      — State machine (waiting → serving → playing → scored → gameOver)
│   ├── BallPhysics.swift    — Ball movement, wall bounces, paddle reflection
│   └── PaddleController.swift — Player input and AI opponent logic
└── Resources/
    └── Assets.xcassets
```

## Tests

34 unit tests across 5 test files covering ball physics, collisions, AI behavior, game state transitions, and scoring.

```bash
xcodebuild test \
  -project Pong.xcodeproj \
  -scheme Pong \
  -destination 'platform=macOS'
```

## Requirements

- macOS 14+
- Xcode 15+

## Build & Run

```bash
xcodebuild -project Pong.xcodeproj \
  -scheme Pong \
  -configuration Release build
```

Or open `Pong.xcodeproj` in Xcode and hit Run.

## Built With

Swift, SpriteKit, AVAudioEngine, and Claude Code.
