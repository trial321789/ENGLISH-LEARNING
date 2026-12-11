# English Reels - Product Outline

## 1. Vision

Make English learning feel like scrolling reels, not studying a textbook.
Target audience: Tamil speakers learning English. The course teaches in
English with Tamil hints and translations.

## 2. The reel system (core of the app)

One vertical `PageView` with snap scrolling. Every page is a full-screen reel.

| Reel type | Purpose | Interactive |
|---|---|---|
| `hook` | Day intro, sets the promise | No |
| `concept` | Grammar explanation + formula chip | No |
| `example` | English example + Tamil translation | No |
| `mcq` | Choose the correct option | Yes |
| `fillBlank` | Type the missing word | Yes |
| `write` | Write the full sentence | Yes |
| `paywall` | Subscription offer inserted in the feed | CTA |
| `result` | Day summary: accuracy, XP, streak | CTA |

**Feed mechanics**

- Swipe up for the next reel, swipe down to go back.
- Answer feedback is inline: green for correct, red for wrong, explanation card.
- A rewarded-ad reel can be inserted for hints / extra attempts (later milestone).
- The paywall reel appears once per day for free users, right before the result.

## 3. Content model

`assets/content/weekN.json`

```json
{
  "week": 1,
  "title": "Week 1 · Foundations",
  "days": [
    {
      "day": 1,
      "title": "HAVE TO & CAN",
      "subtitle": "Obligation and ability",
      "reels": [
        { "id": "w1d1-r01", "type": "concept", "title": "HAVE TO",
          "formula": "S + HAVE TO + V1", "body": "...",
          "tamilHint": "..." },
        { "id": "w1d1-r06", "type": "mcq", "xp": 10,
          "question": {
            "prompt": "I ___ finish my homework today.",
            "options": ["have to", "has to", "can to", "having to"],
            "correctIndex": 0,
            "answer": "have to",
            "hintEn": "I / We / You / They use HAVE TO.",
            "hintTa": "...",
            "explanation": "I have to finish my homework today."
          } }
      ]
    }
  ]
}
```

The source material lives in the `ENGLISH CLASS` folder (PowerPoint decks per
week). A Node content pipeline will clean slides into this schema and validate
every question (no junk entries, plausible options, hint required).

## 4. Monetization

Freemium: subscription + rewarded ads.

- **Free**: Week 1 entirely free; first day of every later week; 3 hints/day.
- **Premium (subscription)**: all weeks, unlimited hints, offline, no ads.
  - Monthly ₹99 / Yearly ₹599 / 7-day trial.
- **Rewarded ads**: extra hint, extra attempt, unlock bonus example packs.
- **Interstitial**: only after the result reel, frequency capped, never mid-quiz.

Implementation: Google Play Billing (`in_app_purchase`) + AdMob
(`google_mobile_ads`).

## 5. Screens

1. **Feed** (home) - the reel feed with top stats and action rail.
2. **Roadmap** - 30 day nodes grouped by week, lock/completed states.
3. **Profile** - XP, streak, days completed, Tamil hints toggle, reminders.
4. **Paywall** - reel + modal variants.
5. **Onboarding** (next milestone) - goal, level, daily target.

## 6. Design language

- Dark, reel-style background: deep indigo → violet gradient.
- Accent: amber; secondary: violet; success green / danger red for answers.
- Rounded cards, soft glows, large bold headlines.
- Micro-animations: swipe hints, XP count-up, answer feedback, confetti on day complete.

## 7. Milestones

| # | Deliverable |
|---|---|
| M1 | Content pipeline + clean Week 1 JSON |
| M2 | Flutter MVP skeleton (this repo) |
| M3 | Gamification polish: animations, sounds, TTS |
| M4 | Monetization: Play Billing + AdMob |
| M5 | Weeks 2-5 content + Play Store release |
