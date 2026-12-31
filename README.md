# English Reels 🎬

A **reel-first English tutor for Tamil speakers**. Every lesson is a full-screen card you swipe through - like a feed - instead of a page of text.

Built with Flutter. Content is taught in English with Tamil hints.

## The idea

The whole learning experience is one vertical, snap-scrolling feed:

- Swipe up = next reel (concept, example, quiz, paywall, result).
- Interactive reels: choose an answer, fill a blank, or write a sentence.
- Hints, Tamil translation toggle and actions live on the right rail, like a social feed.
- A day is a deck of reels. A week is a collection of decks.

## Current status (v1.1.0 - suggestions bundle)

- **Mistake notebook 📓** (☰ menu): wrong answers persist; one-tap spaced-repetition revision deck, correct answers clear themselves
- **Speak & check 🎤**: dictate answers on fill/write questions (speech recognition, en-GB), auto-checked on final result
- **Placement test-out 🚀**: locked day/week dialogs offer "Test out" — Set 1 only, >70% skips you ahead day-by-day
- **Home-screen widget 🏠**: Today's Words widget (long-press home screen → Widgets → English Reels); refresh button in Settings
- **Progress chart 📊** in Profile (per-day scores, green = passed) + **font-size setting** (Settings, applied app-wide instantly)
- **One-scroll-one-card snapping** in the feed (custom `OneCardSnapPhysics`): a fling moves exactly one card and lands perfectly aligned
- **All explanations in Tamil script slang** (Tanglish Latin converted to Tamil script across Weeks 1–5 hints/examples)

## Previous (v1.0.0 - review polish bundle)

- 🔴 Fixed: `INTERNET` permission added to release manifest (remote word-pack fetch now works in release/AAB builds, verified in merged manifest)
- Version bumped to **1.0.0+1**; `pubspec.lock` committed; TTS switched to en-GB
- Feed widget smoke test added — caught & fixed card overflows (Concept/Hook/Result scroll internally, flexible SwipeHint/labels, compact top bar)
- Roadmap now mirrors the full catalog (Weeks 1–5); progress **export/import** in Settings; week JSONs minified (~35% smaller); same-day word picks deduped by lemma

## Previous (v0.9.0 - remote packs + polish + release prep)

- **Remote word-pack updates:** app fetches the newest pack JSON from this repo at open / Settings check (cached on device, bundled fallback). Quarterly bunches = push `words_pack.json` only — users update in-app, no new APK. (App/feature updates themselves ship whenever you release.)
- **Bonus content:** every day now 40 cards — bonus examples grown 3 → **9** (two ad-unlocked cards sharing one reward).
- **Quick polish:** custom app icon; notification tap opens that word’s dictionary detail; tour auto-plays once on first launch; test notification uses pack words.
- **TTS 🔊:** speaker buttons on examples, question prompts and dictionary words/examples (`flutter_tts`).
- **Release prep:** upload-keystore signing via gitignored `android/key.properties` (debug fallback), signed AAB builds, `docs/PLAY_STORE.md` (privacy draft + checklist).

## Previous (v0.8.0 - 4,380-word pack + in-app updates)

- **Word pack v1.2** (`assets/content/words_pack.json`, bundled inside the app, not shown as a dump): **4,380 entries = 12 words/day × 365 days**, each with word + Tamil + 1 synonym + 1 antonym + brief + example. Built from 333 curated seeds × derived forms (verb/adjective/noun forms + usage phrases).
- Shown **by usage, randomly**: word notifications (per-slot), Dictionary “Today’s 12”, Guess-the-word, and pack search.
- **Quarterly/half-yearly/yearly bunches**: newer bundled pack → on app open a “What’s New” dialog appears; user taps **Update now** inside the app (applied version persists). Settings → Word pack shows versions + “Check for updates”. Pack history: v1.0 → v1.1 → v1.2.

## Previous (v0.7.0 - Week 5 + Dictionary + Notifications + Help tour)

- **Week 5 complete**: Days 25–30 (British English/prepositions · practice · advance slang · numbers/days/months · practice · finale) — **full 30-day course authored**
- **☰ Dictionary 📖**: 70 words (Tamil meaning, synonyms, antonyms, brief, example) + search + 🎲 Guess-the-word game
- **☰ Help ❓** (above Settings): topic help + ▶ **Play tour** guided 8-step app tour
- **☰ Settings ⚙️**: word notifications — choose frequency (min gap 1 hour: hourly/2h/4h/daily) and 7AM–7PM-style window (hourly = max 12/day); each notification = word + Tamil + syn/ant + brief; test-notification button
- Ads remain placeholders (bottom banner spot + fake rewarded unlocks)

## Previous (v0.6.0 - Weeks 1–4 complete 🏆)

- **Week 4 complete**: Days 19–24 at full depth (39 cards/day)
  - D19 Sentence pattern + Made · D20 Ask/Would/Had+Would-have · D21 Thank-you 1000 ways · D22 Perfect continuous · D23 Used to/Unless practice · D24 Week rewind finale
- **Full 4-week course authored** (Days 1–24): every day = I-group concept → He/She/It concept → examples → bonus 🔒 → 3×10Q sets (5 types ×2) → result; ads held as placeholders.

## Previous (v0.5.0 - Week 3 complete)

- **Week 3 complete**: Days 13–18 at full depth (39 cards/day)
  - D13 Tele calling + Should be/Shouldn't be · D14 WH continuous + Because of/Even · D15 Presentation/Weather/Ain't · D16 Perfect tense · D17 Tense practice + Should have · D18 Week rewind (tense ID)
- Week 4 remains a title space in the ham menu (locked).

## Previous (v0.4.0 - Week 2 complete)

- **Week 2 complete**: Days 7–12 at full depth (39 cards/day)
  - D7 When/Still/Till/Until · D8 WH questions + Can be/Can't be · D9 Have/Don't have/As · D10 Continuous tense · D11 Tense practice + Shouldn't · D12 Week rewind (Have/Had + V3)
- Weeks 3–4 remain title spaces in the ham menu (locked).

## Previous (v0.3.0 - Week 1 complete + ham menu)

- **Week 1 complete**: Days 1–5 at full depth (39 cards/day — concepts I-group/He-She-It, examples, bonus, 3×10Q sets, result)
  - D1 HAVE TO/HAS TO · D2 CAN'T/COULD/SHOULD · D3 Self-intro/Be verbs · D4 Simple present · D5 May/Might/Maybe
- **☰ ham-menu drill-down**: Week ▸ Days expansion per week, with lock/score/pass states
  - Weeks 2–4 start locked (`week2-4.json` title spaces from WEEK PLAN); unlock one-by-one by completing the previous week, rewarded-ad placeholder, or purchase placeholder
- Ads held as placeholders only (banner slot + fake rewarded ad) — no AdMob wiring yet

## Previous (v0.2.0 - scroll feed)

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
