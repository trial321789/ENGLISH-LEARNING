import 'package:flutter/material.dart';

class TourStep {
  const TourStep({
    required this.icon,
    required this.title,
    required this.body,
    required this.tamilHint,
  });
  final IconData icon;
  final String title;
  final String body;
  final String tamilHint;
}

const List<TourStep> tourSteps = [
  TourStep(
    icon: Icons.swap_vert_rounded,
    title: 'Scroll, don\'t study 📜',
    body: 'This app replaces doom-scroll: you scroll DOWN through learning cards like reels. Each day flows: hook → concept → examples → test. Finger-a scroll pannu, brain working aagum!',
    tamilHint: 'மேல இருந்து கீழ scroll பண்ணா போதும் — அதுதான் class!',
  ),
  TourStep(
    icon: Icons.people_rounded,
    title: 'Two concepts, every day 👥',
    body: 'First card teaches I / We / You / They subjects. Next card teaches He / She / It — same topic, spoken-Tamil explanation. Then examples for both groups.',
    tamilHint: 'முதல் card: I, We, You, They. அடுத்தது: He, She, It.',
  ),
  TourStep(
    icon: Icons.quiz_rounded,
    title: '5 question types 🎮',
    body: 'Choosing (MCQ), Fill-in-the-blank, Drag & Drop (drag words into order), Matching (sentence ↔ Tamil meaning) and Write-the-sentence. 2 questions of each = 10 per set.',
    tamilHint: '5 வகை: தேர்வு, நிரப்பு, drag, match, எழுது.',
  ),
  TourStep(
    icon: Icons.lock_rounded,
    title: 'Pass >70% to unlock 🔓',
    body: 'Set 1 is free and decides your score. Score above 70% (8/10) to unlock the next day. Sets 2 and 3 are fresh rotation practice behind a short ad. Bonus examples and per-question clues are ad-unlocked too.',
    tamilHint: 'Set 1-ல 70% மேல எடுத்தா அடுத்த நாள் open!',
  ),
  TourStep(
    icon: Icons.menu_book_rounded,
    title: '☰ Menu: Weeks, Dictionary, Help, Settings',
    body: 'Top-left hamburger opens the drill-down: Week 1–5, each expanding to its days (locked/completed states). Below weeks: Dictionary (words + Guess game), Help (with this tour) and Settings (word notifications).',
    tamilHint: '☰ menu-ல Week → Day drill down இருக்கு.',
  ),
  TourStep(
    icon: Icons.book_rounded,
    title: 'Dictionary + Guess the word 📖🎲',
    body: 'Dictionary lists words with Tamil meaning, synonyms, antonyms, a one-line brief and an example — search any word. The Guess card shows a clue; tapping the right word teaches it for good. A hidden 4,380-word pack powers everything: 12 words/day rotate randomly into notifications, Guess and Today\'s 12. New bunches arrive quarterly — Settings shows What\'s New and lets you update inside the app.',
    tamilHint: 'Guess game: clue பார்த்து சொல்லை கண்டுபிடி! Pack update Settings-ல இருக்கு.',
  ),
  TourStep(
    icon: Icons.notifications_active_rounded,
    title: 'Word notifications 🔔',
    body: 'In Settings, choose how often words arrive (minimum gap 1 hour). Default window 7 AM–7 PM hourly = up to 12 words/day: word + Tamil + synonyms/antonyms + brief, right on your lock screen.',
    tamilHint: 'Settings-ல hourly-ஆ வார்த்தை notification வரும்!',
  ),
  TourStep(
    icon: Icons.campaign_outlined,
    title: 'About ads (placeholders) 📣',
    body: 'Ads are held as placeholders for now: a banner spot sits at the bottom, and "Watch ad" buttons show a short sample ad to unlock Sets 2/3, bonus examples and clues. Real AdMob/purchase wiring comes later — everything else works fully.',
    tamilHint: 'Ads இப்போ placeholder — மத்ததெல்லாம் full-ஆ வேலை செய்யும்!',
  ),
];
