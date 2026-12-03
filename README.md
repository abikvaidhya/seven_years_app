# Seven Years

Christian matrimony app focused on faith-centered matching, a global prayer wall, and church-verified membership.

## Stack

| Layer | Choice |
|-------|--------|
| State | Riverpod |
| Backend | Supabase (Auth, Postgres, Storage, Realtime) |
| Local | Hive |
| Biometrics | local_auth + flutter_secure_storage |
| Animations | flutter_animate |
| Swipe cards | flutter_card_swiper |
| Fonts | Google Fonts – Plus Jakarta Sans |

## Project structure

```
lib/
├── main.dart                 # bootstrap (Hive, Supabase, biometrics)
├── app.dart                  # MaterialApp + theme + router
├── core/
│   ├── constants/
│   ├── theme/
│   ├── router/
│   └── widgets/
├── data/
│   ├── models/               # UserProfile, PrayerRequest
│   ├── repositories/         # Profile + Prayer repos
│   └── local/                # Hive adapters
├── features/
│   ├── auth/                 # Sign in / Sign up
│   ├── landing/              # Splash + API preload + biometric gate
│   ├── matching/             # Faith-centered discovery + bottom nav shell
│   ├── prayers/              # Global prayer wall + add prayer
│   ├── chat/                 # Messenger-style list (detail later)
│   ├── profile/              # Edit profile
│   └── settings/             # Theme, biometric, data export, delete
├── providers/                # Riverpod notifiers
└── services/                 # BiometricService
```

## Getting started

1. **Create a real Flutter project** (recommended):

```bash
flutter create --org com.sevenyears --platforms android,ios seven_years_app
cd seven_years_app
# Copy the contents of this `lib/` folder + `pubspec.yaml` into it
# (or replace lib/ and merge dependencies)
```

2. **Install packages**

```bash
flutter pub get
```

3. **Supabase credentials**

Open `lib/core/constants/app_constants.dart` and set:

```dart
static const String supabaseUrl = 'https://xxxxx.supabase.co';
static const String supabaseAnonKey = 'eyJ...';
```

4. **Supabase schema**

SQL lives in [`supabase/migrations/`](supabase/migrations/). See [`supabase/README.md`](supabase/README.md).

- Fresh project: run the migrations in timestamp order through `20260302120800_explicit_opposite_gender.sql`
- Existing project: apply `20260302120800_explicit_opposite_gender.sql` after the existing backend migrations

5. **Run**

```bash
flutter run
```

## Play Store / App Store readiness

- Already using Material 3 + adaptive navigation.
- Biometric lock is wired.
- Portrait lock set in `main.dart`.
- Add `android/app/src/main/AndroidManifest.xml` permissions for internet, biometrics, camera/gallery when you flesh out photo upload.
- For release:
  - `flutter build appbundle` (Play Store)
  - `flutter build ipa` (App Store)
  - Configure signing, privacy policy URL, and data-safety form.

## Implemented now

- Landing screen with biometric gate + auth bootstrap
- Email/password auth gate
- Faith-centered profile discovery UI (demo data, ready for Supabase feed)
- Global Prayer Wall (list, pray, add request, optimistic updates)
- Chat list UI (Messenger + Twitter hybrid)
- Settings: theme toggle, biometric switch, edit profile entry, request data, delete profile, sign out
- Profile edit form covering required fields
- Hive + Riverpod foundation

## Next (when you ask)

1. Real matching feed from Supabase + pray/connect actions + mutual connection logic
2. Chat detail screen + Realtime messages (optional encryption)
3. Photo upload with image_picker + Storage
4. Church verification flow
5. Full onboarding + filters
6. Push notifications
7. App icons & splash screen
8. Play Store / App Store listing assets

Just say which feature you want next.
