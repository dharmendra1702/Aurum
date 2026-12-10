/// Studio and app constants. Edit here, not in the screens.
const kAppName = 'Aurum';
const kTagline = 'Know where it goes.';

const kWebsiteUrl = 'https://www.dharmawebservice.in/';
const kAppsUrl = 'https://www.dharmawebservice.in/applications';
const kPrivacyUrl = 'https://www.dharmawebservice.in/privacy';
const kSupportEmail = 'dharmawebservice@gmail.com';

/// Your deployed Aurum Admin site (Vercel), e.g. 'https://aurum-admin.vercel.app'.
/// Leave empty to hide update checks. Only used when the person taps
/// "Check for updates" and only downloads a public file. Nothing is uploaded.
const kAdminUrl = '';

/// SMS tracking can be left out of a build. Phones in some regions (India
/// included) make Google Play Protect block side-loaded apps that ask for SMS
/// access, so the APK you install by hand is built without it:
///   AURUM_SMS=0 python tools/setup_android.py
///   flutter build apk --release --dart-define=AURUM_SMS=false
const kSmsEnabled = bool.fromEnvironment('AURUM_SMS', defaultValue: true);
