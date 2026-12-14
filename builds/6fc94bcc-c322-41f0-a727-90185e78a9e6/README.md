# Nocturne — Sleep Tracker & Soundscapes (Flutter / Dart)

A nocturnal sleep tracking and multi-layer ambient soundscape mixer built in Flutter and Dart.

## Features
- **Interactive 24h Sleep Arc Dial**: Drag bedtime and wake-up anchors to schedule nightly sleep goals and smart wind-down reminders.
- **Live Sleep Session Tracker**: Start and end overnight tracking sessions with ambient playback fade-out timers (15m–90m).
- **Multi-Track Soundscape Mixer**: Layer Rain, Ocean Surf, Forest Night, Cabin Hearth, Brown Noise, and Tibetan Bowl channels independently using `just_audio`.
- **Sleep Stage Hypnogram & Insights**: Log nights, review Deep / REM / Light / Awake stage breakdowns, and monitor weekly sleep consistency.
- **Offline-First Local Persistence**: Persists sleep logs, bedtime targets, and custom soundscape mixes via `shared_preferences`.

## Getting Started
1. Install Flutter 3.24+ and Dart 3.4+.
2. Place looping `.mp3` / `.ogg` ambient audio tracks inside `assets/audio/`.
3. Run:
   ```bash
   flutter pub get
   flutter run
   ```
