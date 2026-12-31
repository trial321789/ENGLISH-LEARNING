# English Reels 🎬

A **reel-first English tutor for Tamil speakers**. Every lesson is a full-screen card you swipe through - like a feed - instead of a page of text.

Built with Flutter. Content is taught in English with Tamil hints.

## The idea

The whole learning experience is one vertical, snap-scrolling feed:

- Swipe up = next reel (concept, example, quiz, paywall, result).
- Interactive reels: choose an answer, fill a blank, or write a sentence.
- Hints, Tamil translation toggle and actions live on the right rail, like a social feed.
- A day is a deck of reels. A week is a collection of decks.

## Current status (v0.2.0 - scroll feed)

- Continuous vertical **scroll** feed (no slides/PageView) with animated fun background
- Card flow per day: hook → concept I/We/You/They → concept He/She/It → examples (both groups) → bonus examples (ad-locked) → **3 test sets × 10 questions**
- 5 question types × 2 each per set: choosing, fill, drag & drop, matching, write — taught with spoken-Tamil (Tanglish) explanations
- Set 1 free; Sets 2/3 + bonus examples + question clues unlock via rewarded-ad placeholder (`lib/shared/widgets/ad_widgets.dart`, fake 5s ad — swap for AdMob)
- Bottom banner ad placeholder fixed on the feed
- **>70% in Set 1 unlocks the next day** (persisted score + roadmap lock)
- XP, streak, scores, ad unlocks persisted locally (`ProgressService`)
- Paywall reel UI retained (billing not wired yet)

## Project structure

```
lib/
  core/theme/          # colors + theme
  data/
    models/            # Reel, Question, LessonDay, Week
    repositories/      # ContentRepository (loads JSON assets)
    services/          # ProgressService (XP, streak, completed days)
  features/
    feed/              # the reel feed (controller + screen + reels)
    roadmap/           # week/day roadmap
    profile/           # stats + settings
  shared/widgets/      # reusable UI
assets/content/        # week1.json (content ships as assets)
docs/APP_OUTLINE.md    # full product outline
```

## Run

```bash
flutter pub get
flutter run
```

## Roadmap

- **M1** Content pipeline + clean Week 1 JSON
- **M2** Flutter MVP (this skeleton)
- **M3** Gamification: XP animations, streak, sounds, TTS
- **M4** Monetization: Play Billing + AdMob rewarded ads
- **M5** Weeks 2-5 content + Play Store release
