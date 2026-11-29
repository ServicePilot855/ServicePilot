# ServicePilot

ServicePilot is a Flutter app for booking home repairs, maintenance and cleaning in Phnom Penh. Homeowners book fixed-price services or request quotes. Independent providers and service companies manage bookings and dispatch technicians. Platform admins verify providers and maintain service categories.

- Live web app: [servicepilot-855.web.app](https://servicepilot-855.web.app)
- Jira board: [SCRUM board](https://student-team-d80lyqfh.atlassian.net/jira/software/projects/SCRUM/boards/1)
- Design guide: [DESIGN.md](DESIGN.md). Read it before changing a screen.

## Screenshots

These are screens from the running app, not mockups.

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/home.jpg" width="180" alt="Homeowner home with service categories"><br><sub>Home and categories</sub></td>
    <td align="center"><img src="docs/screenshots/provider-profile.jpg" width="180" alt="Provider profile"><br><sub>Provider profile</sub></td>
    <td align="center"><img src="docs/screenshots/cart.jpg" width="180" alt="Cart review"><br><sub>Cart review</sub></td>
    <td align="center"><img src="docs/screenshots/booking-status.jpg" width="180" alt="Booking status timeline"><br><sub>Booking status</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/quote-pricing.jpg" width="180" alt="Provider pricing a quote"><br><sub>Provider prices a quote</sub></td>
    <td align="center"><img src="docs/screenshots/assign-technician.jpg" width="180" alt="Company assigns a technician"><br><sub>Company assigns a technician</sub></td>
    <td align="center"><img src="docs/screenshots/technician-jobs.jpg" width="180" alt="Technician assigned jobs"><br><sub>Technician's jobs</sub></td>
    <td align="center"><img src="docs/screenshots/admin-review.jpg" width="180" alt="Admin reviewing a provider application"><br><sub>Admin approves providers</sub></td>
  </tr>
</table>

## What it does

| Role | Main actions |
|---|---|
| Homeowner | Browse categories and verified providers, book fixed-price services from one provider's cart, request a quote with photos, approve it, and track each booking. |
| Independent provider | Publish fixed-price or quote-required listings, confirm or decline bookings, price quotes, and start and complete jobs. |
| Service company | Do what a provider does, invite technicians to its roster, and assign confirmed jobs to them. |
| Company technician | Join through an invitation link, see only the jobs assigned to them, and start and complete those jobs. |
| Platform admin | Approve providers and companies before they appear in search, edit service categories, and look up bookings for support. |

The app is available in English and Khmer.

## Tech stack

- **App:** Flutter (Android, iOS and web), Riverpod for state, GoRouter for navigation and role-based redirects.
- **Backend:** Firebase Authentication and Cloud Firestore, protected by `firestore.rules`.
- **Photos:** Cloudinary unsigned uploads for problem photos on quote requests.
- **Maps:** OpenStreetMap through `flutter_map` for picking a service address.
- **Tests:** Flutter unit and widget tests, plus Firestore rules tests in `test/firestore` that run on the Firebase emulators.

Code lives under `lib/features/<feature>` (auth, services, providers, cart, quotes, bookings, admin), with shared widgets and theme in `lib/shared` and `lib/core`.

## Team

| Name | Role |
|---|---|
| Taing Sothyvan | Product Owner, Developer |
| Thang Saoly | Scrum Master, Lead Developer |
| Tiek Chhunhour | Developer |
| Kheng Sokthearith | Developer, UI/UX Designer |
| Yeat David | Developer |
| Hem Eamsocheat | Developer |

## Run the app locally

### 1. Install the tools

- [Flutter SDK](https://docs.flutter.dev/get-started/install), stable channel. The project was last tested with Flutter 3.47.8. Run `flutter doctor` and fix any issues it reports for the platform you want to use.
- Google Chrome for the web build, or Android Studio with an Android emulator or a USB-connected phone.
- Git.
- Optional: Node.js 20 or later, for the Firebase emulators and the Firestore rules tests.

### 2. Get the code

```bash
git clone https://github.com/ServicePilot855/ServicePilot.git
cd ServicePilot
flutter pub get
```

### 3. Start the app

Web (Chrome):

```bash
flutter run -d chrome
```

Android: start an emulator or connect a phone, then find its ID and run on it.

```bash
flutter devices
flutter run -d <device-id>
```

The app connects to the Firebase project `servicepilot-855`. The Firebase configuration is already in the repository (`lib/firebase_options.dart` and `android/app/google-services.json`), so no extra setup is needed.

### 4. Sign in

Choose a role on the sign-up screen to create a Homeowner, Independent Provider or Service Company account. A new provider or company appears in search only after a platform admin approves it. Company technicians join through an invitation link from their company.

## Run against local Firebase emulators (optional)

Use this to try the app without touching shared data.

```bash
npx firebase-tools emulators:start --only auth,firestore
```

In a second terminal:

```bash
flutter run -d chrome --dart-define=USE_AUTH_EMULATOR=true --dart-define=USE_FIRESTORE_EMULATOR=true
```

The emulator flags only take effect in debug builds. The emulators start empty, so create accounts through the app.

## Run the checks

```bash
flutter analyze
flutter test
```

Firestore security rules tests (needs Node.js):

```bash
npx firebase-tools emulators:exec --only auth,firestore --project demo-servicepilot "for f in test/firestore/*.mjs; do node \$f || exit 1; done"
```

## Deploy the web build

```bash
flutter build web --release
npx firebase-tools deploy --only hosting --project servicepilot-855
```

A release build always connects to the live Firebase project.

## Technician enrollment

To check enrollment locally, run `firebase emulators:exec --only auth,firestore --project demo-servicepilot "node test/firestore/incoming_booking_rules.mjs"` from the repository root. The test issues an invitation as a verified company and checks enrollment, the company roster, and booking assignment permissions.

To try the activation screen with a local Firebase app and the updated rules, create `technicianInvites/{token}` as the verified company account. Use a cryptographically random URL-safe token, the company UID in `companyId`, the lowercase invited `email`, and a future Firestore timestamp in `expiresAt`. Open `/activate?token=<token>&email=<URL-encoded invited email>`, choose a password, and sign in from a fresh app session. The technician's user record retains the company UID, and the verified company can read the technician's ID and name under `providers/{companyId}/technicians`.

Technicians with a device-only profile need a new invitation. For an existing active Firestore technician with verified company membership, a platform administrator can add the roster entry using its UID and recorded `fullName`.
