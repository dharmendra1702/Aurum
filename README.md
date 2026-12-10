# Aurum

[![Build Aurum](https://github.com/dharmendra1702/Aurum/actions/workflows/build.yml/badge.svg)](https://github.com/dharmendra1702/Aurum/actions/workflows/build.yml)

A premium, private, offline-first money tracker for Android, built with Flutter.
Everything is stored on the device (SQLite). No account, no ads, no tracking.

## What it does

- Accounts (cash, bank, card, wallet, savings) with live balances and net worth
- Expenses, income and transfers between accounts, with custom categories
- Fast quick-add sheet with a built-in numpad, date picker, notes and repeat
- Recurring transactions (daily, weekly, monthly) that post themselves
- Monthly budgets (overall and per category) with colour-coded progress
- Savings goals with progress rings
- Insights: category donut, 6-month income vs spending, cumulative pace line
  with an end-of-month forecast, daily average, top category, month-on-month change
- **Tracking mode (your choice, in Settings > Tracking):** Manual only, or SMS + manual
- SMS tracking: bank, card and UPI alerts become transactions on-device, with a review inbox,
  optional auto-add, learned merchant categories and automatic account matching
- Search and filter, swipe to delete with undo
- Export CSV and JSON, AES-256 encrypted backup and restore
- Dark and light themes, hide-balances privacy mode, gold and ivory premium design

## Run it (step by step)

This source has no `android/` folder yet, so generate one first.

1. Install Flutter (stable) and run `flutter doctor`.
2. Create a fresh shell project:

   ```
   flutter create --org com.dws --project-name aurum aurum_shell
   ```

3. Copy this project's files over the shell. From inside this `aurum` folder:

   ```
   cp -r lib test assets android_patch tools pubspec.yaml analysis_options.yaml ../aurum_shell/
   rm -f ../aurum_shell/test/widget_test.dart
   ```

   On Windows, copy the same folders and files with File Explorer and delete
   `aurum_shell/test/widget_test.dart`.

4. Patch the Android project for SMS (adds the permission and the SMS bridge):

   ```
   cd ../aurum_shell
   python tools/setup_android.py
   ```

   It is safe to run twice. If you cannot run Python, do it by hand:

   - In `android/app/src/main/AndroidManifest.xml`, find `<application` and put this line
     directly above it:
     `<uses-permission android:name="android.permission.READ_SMS"/>`
   - Open `android/app/src/main/kotlin/.../MainActivity.kt`, replace its whole content with
     `android_patch/MainActivity.kt`, and change the first line `package __PKG__` to the
     package that was in the old file (for the command above: `package com.dws.aurum`).

5. Install dependencies, test the parser and run:

   ```
   flutter pub get
   flutter test
   flutter run
   ```

If `flutter pub get` complains about a version, run
`flutter pub upgrade --major-versions` and then `flutter analyze`.

## SMS tracking

Open **Settings > Tracking** (also under More, and offered once on the home screen).

| Mode | What happens |
| --- | --- |
| Manual only | You add every transaction. No permissions. |
| SMS + manual | Aurum reads bank/card/UPI alerts on the phone and queues them for review. You can still add anything by hand. |

In SMS mode you also get:

- **Add automatically**: skips the review only when the account is recognised and the
  merchant was found in the message. Anything uncertain still waits for you.
- **Review detected**: tap Add, Edit or Ignore per item, or Add all.
- **Scan now**: Aurum also scans every time you open the app.
- **Account matching**: set the last 4 digits on an account (Accounts > edit). Aurum also
  learns them the first time you confirm a detection.
- **Learned merchants**: when you pick a category for a merchant, it is remembered.

How it stays private: the SMS inbox is read through a small native bridge
(`android_patch/MainActivity.kt`), parsed in Dart (`lib/services/sms_parser.dart`) and the
message text is discarded. Only amount, merchant, date, bank and last-4 are saved.
Plain phone-number senders (personal chats), OTPs, reminders, failed payments, promotions
and card-bill acknowledgements are ignored. Nothing is uploaded.

What the parser understands: typical Indian bank, credit card, UPI and wallet alerts
(HDFC, SBI, ICICI, Axis and similar formats). Formats vary a lot, so unusual messages may
land in review with a generic name or be missed. Everything is editable, and you can
extend the patterns at the top of `sms_parser.dart`.

Limits: Android only, and scanning happens when the app opens or resumes (no background
listener yet). iOS does not allow reading SMS.

### Publishing on Google Play

`READ_SMS` is a restricted permission. Google's SMS and Call Log policy lists
"SMS-based money management (e.g., budget tracking)" among the uses it may approve, but
only case by case. To publish with SMS tracking you must:

1. Fill in the Permissions Declaration Form in Play Console and get it approved.
2. Provide a privacy policy and keep the prominent disclosure dialog (already in the app).
3. Not upload or share non-financial SMS content.

Policy: https://support.google.com/googleplay/android-developer/answer/10208820

If the declaration is rejected, ship a build without SMS (remove the `READ_SMS` line from
the manifest; the app still works in Manual mode) or distribute the APK directly.

## Releasing

### 1. Create a signing key (once)

```
keytool -genkeypair -v -storetype PKCS12 -keystore upload-keystore.jks \
  -alias aurum -keyalg RSA -keysize 2048 -validity 10000
```

Keep the `.jks` file and its passwords somewhere safe and **never commit them**
(`.gitignore` already blocks `*.jks` and `key.properties`). If you lose the key you cannot
update the app for existing installs.

### 2. Build on your laptop

Create `android/key.properties`:

```
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=aurum
storeFile=C:/full/path/to/upload-keystore.jks
```

Then:

```
flutter build apk --release          # installable APK (like Lipi)
flutter build appbundle --release    # for Google Play
```

Outputs: `build/app/outputs/flutter-apk/app-release.apk` and
`build/app/outputs/bundle/release/app-release.aab`. Without `key.properties` the release
build still works but is signed with the debug key (fine for testing only).

### 3. Or let GitHub build it

`.github/workflows/build.yml` analyses, tests and builds the signed APK and AAB on every
push, and publishes a GitHub Release when you push a tag.

Add these repository secrets once (Settings > Secrets and variables > Actions):

| Secret | Value |
| --- | --- |
| `KEYSTORE_BASE64` | `base64 -w0 upload-keystore.jks` (on Windows PowerShell: `[Convert]::ToBase64String([IO.File]::ReadAllBytes("upload-keystore.jks"))`) |
| `KEYSTORE_PASSWORD` | the store password |
| `KEY_PASSWORD` | the key password |
| `KEY_ALIAS` | `aurum` |

Release a version:

```
# bump `version:` in pubspec.yaml (for example 1.0.1+1), commit, then
git tag v1.0.1
git push origin v1.0.1
```

The tag must match the version in `pubspec.yaml`. The release page gets
`aurum-<version>.apk`, `aurum-<version>.aab` and `SHA256SUMS.txt`. With no secrets set,
CI still builds, but with the debug key, so do not distribute those files.

The workflow generates the `android/` folder itself when the repo has none, then runs
`tools/setup_android.py`. If you commit your own `android/`, it is used as is.

## Fonts and icon

Playfair Display and Inter are bundled in `assets/fonts/` (SIL Open Font License, licence
files included), so the app works fully offline. `INTERNET` is requested only for the optional
**Check for updates** button, which downloads a public file and sends nothing. The launcher icon is drawn by `tools/make_icons.py` (needs
`pip install pillow`); the generated files are committed, so you only re-run it to change
the design.

## Project layout

```
lib/
  main.dart                  app entry, splash, theme switching
  theme/app_theme.dart       palette, tokens, fonts, ThemeData
  models/models.dart         Account, Category, TxItem, Budget, Goal, Recurring
  data/db.dart               SQLite layer
  state/app_state.dart       all logic: balances, analytics, CRUD, backup glue
  services/backup.dart       CSV/JSON export, encrypted backup and restore
  services/sms_parser.dart   SMS to transaction parser (pure Dart, unit tested)
  services/sms_reader.dart   Android inbox bridge + permission handling
android_patch/               Kotlin SMS bridge used by tools/setup_android.py
tools/setup_android.py       one-command Android patch
test/sms_parser_test.dart    parser tests (flutter test)
  widgets/                   shared UI (cards, chips, buttons, transaction tile)
  screens/                   home, activity, insights, accounts, plan, settings
```

## Backup format

`.aurum` files are `AURUM1 | salt(16) | iv(16) | HMAC-SHA256(32) | AES-256-CBC`.
Keys come from PBKDF2-HMAC-SHA256 with 100,000 rounds. A wrong passphrase or a
damaged file is rejected before any data is touched. Keep your passphrase safe:
there is no way to recover a backup without it.

## Not included yet

- Editing or deleting categories (you can add new ones from the quick-add sheet)
- Multi-currency conversion (one display currency, changeable in Settings)
- Background SMS listening (scans on open and resume today)
- Merging a card-bill payment with the matching bank debit
- iOS support for SMS and the iOS share sheet positioning

## App lock, updates and the admin console

- **App lock** (Settings, Security): fingerprint, face or phone PIN via `local_auth`.
  Locks at launch and after 20 seconds in the background.
- **Check for updates** (Settings, About): downloads `/api/content` from your admin
  site and shows the latest version, a notice and announcements. Set `kAdminUrl` in
  `lib/config.dart` to enable it. It uploads nothing.
- **Admin console** (`admin/`): Next.js + Supabase Auth, hosted on Vercel. Manage
  announcements, minimum/latest version, Play Console numbers and feedback. Setup
  steps are in `admin/README.md`.

## Updating the app keeps your data

Your data lives in the app's private database and preferences, which Android keeps
when an app is updated. Two things make that safe:
- **Sign every release with the same key.** An update only installs over the old app
  if both are signed with the same key. Debug-signed CI builds change key per build,
  so install a real release only after setting the four signing secrets, and keep the
  keystore backed up. Never lose or change it.
- **Version numbers only go up.** CI sets the build number from the run number, and
  database changes are migrations (`onUpgrade` in `lib/data/db.dart`), so new versions
  add columns and tables without clearing anything. Preferences (lock, tracking mode,
  theme, currency) are kept too.

Auto-backup is off on purpose (your data never goes to Google). Moving to a new phone
or reinstalling after uninstalling wipes the data, so use **Encrypted backup** first.

## Features

Accounts (own currency, include-in-balance) and exchange rates, income / expense /
transfer, categories you can edit, budgets, goals, planned payments (one time or
repeating, automatic or Pay / Skip), loans with repayments, reports and search with
filters, insights with category drill-down, pay-cycle months, hide balance / income,
CSV import and export, encrypted backup, four colour themes (dark and light), app
lock, optional on-device SMS tracking, first-launch onboarding.

Aurum is an independent Flutter app written from scratch. Its feature set is inspired by
[Ivy Wallet](https://github.com/Ivy-Apps/ivy-wallet) (GPL-3.0); no Ivy code is used.

Also: a home-screen widget (amounts hidden unless you opt in), English / Hindi / Telugu
for the main screens (add more in `lib/l10n/strings.dart`, anything missing shows in
English), and press-and-hold to reorder accounts and categories.

## Installing on your phone: "App blocked by Play Protect"

Google Play Protect blocks side-loaded apps that ask for SMS access (this is rolled out
in India and a few other countries). So every build makes **two APKs**:

| File | SMS reading | Installs by hand? |
|---|---|---|
| `aurum-<version>.apk` | No (Manual tracking only) | Yes, no warning |
| `aurum-<version>-sms.apk` | Yes | Play Protect may block it |

To build the no-SMS APK yourself:

```
flutter create . --org com.dws --project-name aurum --platforms=android
rm -f test/widget_test.dart
AURUM_SMS=0 python3 tools/setup_android.py      # Windows: set AURUM_SMS=0 first
flutter pub get
flutter build apk --release --dart-define=AURUM_SMS=false
```

Run `flutter run --release --dart-define=AURUM_SMS=false` to install straight over USB.
The SMS version is meant for Google Play, where the SMS declaration is approved.

## Create your signing key (needed for updates)

Android installs an update over an existing app only if both are signed with the same
key. Create yours once, on your own computer:

1. Install Android Studio (it includes Java) and Flutter.
2. In the project folder run `python3 tools/make_keystore.py`
   (Windows: `python tools\make_keystore.py`).
3. It writes three files into `android/`: `aurum-release.jks` (the key),
   `key.properties` (so local builds sign with it) and `aurum-release.secrets.txt`
   (the four values for GitHub).
4. Back up `aurum-release.jks` and `aurum-release.secrets.txt` somewhere private right
   now (password manager or private drive). If you lose them you can never update the app.
5. Build as usual: `flutter build apk --release --dart-define=AURUM_SMS=false`.
   The APK is now signed with your key, and every later build installs over it
   and keeps your data. Always build future versions on a machine that has the key,
   and raise the version/build number each time.
6. For GitHub releases, add the four values from the secrets file under Settings,
   Secrets and variables, Actions. Then `git tag v1.0.1 && git push --tags` publishes
   signed APKs.

The key files are ignored by git and must never be committed or shared.

