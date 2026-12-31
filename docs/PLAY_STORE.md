# Play Store release prep

## Build
```bash
flutter build appbundle --release   # -> build/app/outputs/bundle/release/app-release.aab
flutter build apk --release         # sideload testing only
```

## Signing
- `android/key.properties` + `android/upload-keystore.jks` are **local-only
  (gitignored)**. `build.gradle.kts` reads them when present and falls back
  to debug signing otherwise.
- ⚠️ Back up the keystore + passwords somewhere safe outside the repo.
  Losing the upload key means you cannot ship updates under the same app.
- Enroll in **Play App Signing** so Google holds the final signing key.

## Privacy policy (draft — host this text, update before enabling ads)
English Reels (the "App") is an English-learning app for Tamil speakers.

- **Data collected:** none. No accounts, no analytics currently.
- **On-device storage:** progress (XP, streak, scores), settings and the
  word pack are stored only on your device (SharedPreferences / app files).
- **Notifications:** optional word notifications are scheduled locally on
  your device; no server sends them.
- **Word-pack updates:** the app may download a newer word-pack JSON from
  the project's public GitHub repository. No personal data is sent.
- **Ads:** advertising is currently a placeholder and collects nothing.
  If AdMob is enabled later, this policy and the Play Data Safety form
  must be updated (advertising ID etc.) before release.
- **Children:** general-audience educational content.
- Contact: use the GitHub repository issues page.

## Play Console checklist
- [ ] Create app, upload `.aab`
- [ ] Privacy policy URL (host the draft above, e.g. GitHub Pages)
- [ ] Data Safety form (None collected — update if ads/analytics added)
- [ ] Content rating questionnaire (educational)
- [ ] Target API level compliant (uses flutter.targetSdkVersion)
- [ ] Screenshots (scroll feed, question types, ☰ menu, dictionary)
- [ ] Short/full description (mention Tamil-medium, 30-day course, word notifications)
- [ ] Feature graphic + app icon (custom icon shipped in mipmaps)
