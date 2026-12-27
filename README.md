# Trading Journal

An offline-first **Flutter** Android trading journal app for logging trades, analyzing performance, tracking psychology & discipline, managing risk, and reviewing setups.

## Tech Stack & Design
- **Framework:** Flutter (Dart), Material 3
- **State / Routing:** Riverpod 3, `go_router`
- **Local DB:** Drift (SQLite) — see [docs/SCHEMA.md](./docs/SCHEMA.md) (designed for Phase 8 Supabase sync)
- **Charts:** `fl_chart`
- **UI System (`1+2 Combo`):** Dark Fintech Terminal (default) + Minimalist Light Journal (toggle) with selective frosted **Blur Pills**

## Getting Started (Local Machine with Internet)
```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter test
flutter run
```

## Roadmap

See [ROADMAP.md](./ROADMAP.md) for the complete phase-by-phase feature plan and progress tracker.
