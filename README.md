# Mizan (ميزان) — Offline-First Flutter Mobile App

A clean, modular, offline-first Flutter mobile application rebuilt from the Mizan Google AI Studio prototype with an Arabic RTL default interface and a dark slate, vibrant emerald green, and gold theme.

## Privacy & Zero-Internet Guarantees
- **No external internet API calls** (zero cloud backends, zero Google Fonts network downloads, zero telemetry).
- **No sensitive device permissions** (no camera, microphone, contacts, or location).
- **Local LAN-only sync** (`lib/data/services/lan_sync_service.dart`): strictly validates that sync endpoints use private LAN hosts (`192.168.x.x`, `10.x.x.x`, `172.16-31.x.x`, `127.0.0.1`, `localhost`, `*.local`) and rejects all external internet URLs. Includes an embedded `dart:io` local HTTP host server + persistent offline local queue that auto-flushes when reconnected to the LAN.

## Core Features
1. **Mifflin-St Jeor Calorie Calculator:** BMR, TDEE, activity levels, 5 weight-loss paces (`0`, `-250`, `-500`, `-750`, `-1000` kcal/day), safety floor warnings (`< 1500` men / `< 1200` women / `< BMR`), and exercise burned calories added back to remaining daily calories.
2. **Daily Meal Tracker & 46 Offline Egyptian Recipes:** Quick manual meal entry (name optional, calories required), personalized 3–5 staple daily meal checklist with one-tap auto-deduct/refund checkboxes (auto-reset at midnight), and 46 bilingual Egyptian healthy recipes across 8 categories.
3. **Violations & Annual Free Days:** 30 annual free days per member, circular progress gauge, configurable violation threshold (default `3` violations automatically deducts 1 Free Day and resets the cycle counter), and a transparent Points System Info `(i)` modal.
4. **4-Tier Gamification & Single Group Admin:** Bronze, Silver, Gold, and Champions badge icons shown next to members on the Leaderboard; strictly single-holder **Monthly Champion** crown (auto-revoked from previous holder on transfer) + `monthlyWinsCount`; exclusive **Record Holder** badge for highest `monthlyWinsCount`; exclusive **Annual Legend** title; and one designated **Group Admin** (`isAdmin`) who can edit any member's data, violations, free days, or titles.

## Running Locally
```bash
# Generate platform folders (android / ios / windows) if not yet present:
flutter create . --platforms=android,ios

flutter pub get
flutter analyze
flutter test
flutter run
```

> **Demo Accounts (Local Seed):**
> - Admin: `tariq` / PIN `1234`
> - Members: `lina` (`2345`), `omar` (`3456`), `sara` (`4567`), `karim` (`5678`)
