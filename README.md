# Õpi eesti – learn Estonian offline

A Duolingo-style Estonian course for Android, for learners who speak
English, French or Spanish. The whole course ships inside the app, progress
is saved on the phone, and nothing needs a connection, so it works on a plane.

## What is in it

- Skill tree of units and lessons, unlocked in order.
- Exercise types: pick the translation, build a sentence from a word bank,
  type what you hear, match pairs. Mistakes come back at the end of the
  lesson until you get them right.
- XP, daily streak and a spaced-repetition review of words that are due.
- Estonian audio through the phone's own text-to-speech engine. Install the
  Estonian voice once while online (Settings › System › Languages ›
  Text-to-speech › Google Speech Services) and it then works offline.
- Grammar tips per unit.
- 15 units and 45 lessons covering the CEFR A1 syllabus: greetings, numbers,
  people, food, family, time, home, colours and clothes, in town, shopping,
  daily life, free time, weather, health, past and future. About 400 words
  and 260 sentences.
- A1 exam: 40 questions from every unit, 20 minutes, pass mark 80 %. It
  unlocks when all lessons are done; a practice exam is available any time.
  Passing earns a certificate screen and is recorded in progress.
- Update check: when online, the app compares its build with the latest
  release and offers the download. Nothing else uses the network.
- Learner language chosen on first launch (English, French, Spanish) and
  changeable in Settings. Translations, prompts and the interface follow it.

## Course content

Everything the learner sees is in `assets/course/course.json`. Authors only
write words and sentences; the app generates the exercises and picks
distractors from the rest of the course.

Each word and sentence has the Estonian text in `et` and one translation per
learner language (`en`, `fr`, `es`), with optional accepted alternatives in
`alt_en`, `alt_fr`, `alt_es`. Unit subtitles and tips are maps with the same
language keys.

To add a lesson: add an entry under a unit's `lessons`, give it a unique `id`,
at least four `words` and a few `sentences`, each translated into all three
languages. The tests check that every language is present and that every
word in a sentence has been taught in that unit or an earlier one.

To add a learner language: add its code to `learner_languages`, translate
the content, and add a table to `lib/l10n/strings.dart`.

## Getting the APK

Every push runs the GitHub Actions workflow, which lints, tests and builds a
release APK. On `main` it also refreshes the rolling **Latest build**
release, so the newest APK is always at:

https://github.com/eddydauphin/opi-eesti/releases/download/latest/opi-eesti.apk

Open that link on the phone, download, tap the file and allow the install
when Android asks. The APK is also attached to each workflow run under
**Artifacts**, and tagging a commit `v1.2.3` attaches it to a versioned
release.

## Signing

CI signs the APK with the project's release key when the repository secrets
`SIGNING_KEY` (the private key, one base64 line) and `KEYSTORE_PASSWORD`
exist. The public certificate is committed as `android/signing-cert.pem`;
CI rebuilds the keystore from the two at build time. The alias is `opieesti`. Keep the keystore safe: Android only installs an update
over an existing app when both are signed with the same key. Without the
secrets the build falls back to the debug key, which differs per CI runner,
and updates then fail with "App not installed".

## Developing

```
flutter pub get
flutter test
flutter run            # with a phone or emulator attached
flutter build apk      # build/app/outputs/flutter-apk/app-release.apk
```

Requires Flutter stable and the Android SDK.
