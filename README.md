# 🌃 Student Hub — Flutter Multi-Screen App

A modern **dark-mode** Flutter application with **neon accents**, featuring user authentication, real-time form validation, and clean architecture. Built as part of a Mobile App Development assignment.

> **Student Name:** _Your Name Here_
> **Student ID:** _Your ID Here_
> **Course:** Mobile App Development

---

## ✨ Features

- 🔐 **Registration** with First Name, Last Name, Email, Gender (dropdown) and a secure password
- 🔍 **Real-time validation** — live password rule checklist, live error messages, submit button disabled until the form is valid
- 👁️ **Show / hide password** toggle on Login and Registration screens
- ✅ **Remember Me** — session email persists across app restarts via `SharedPreferences`
- 🏠 **Dashboard** with user name, avatar placeholder (initials), and a tappable list of subjects
- 📚 **Detail Screen** with a banner image, course description, schedule, and location
- 🚪 **Logout** confirmation dialog returns the user to the Login screen
- 🌌 **Dark mode + neon UI** — cyan / magenta / green glows on a near-black background

---

## 🎨 Design

The visual identity is:

- **Background:** deep near-black (`#0A0A0F`) with soft elevated surfaces
- **Primary:** electric cyan (`#00F0FF`)
- **Accent:** neon magenta (`#FF2D95`)
- **Highlights:** neon green for success, neon purple for the brand gradient
- **Hero gradient:** cyan → purple → magenta sweep
- **Glow shadows:** every primary action is wrapped in a soft neon halo

Decorative orbs blur in the background of the auth screens to give the dark UI depth without being distracting.

---

## 🏗️ Architecture

Clean separation of concerns:

```
lib/
├── main.dart                 # App entry, provider setup
├── models/
│   └── user.dart             # User model with toJson / fromJson
├── enums/
│   └── app_enums.dart        # Gender, AuthState, SubjectType
├── validators/
│   └── validators.dart       # Reusable Validators class (UI-independent)
├── services/
│   └── auth_service.dart     # Persistence layer (SharedPreferences)
├── controllers/
│   └── auth_controller.dart  # Business logic (ChangeNotifier)
├── widgets/
│   ├── app_text_field.dart   # Reusable styled text field
│   ├── neon_button.dart      # Neon-gradient CTA button
│   ├── neon_background.dart  # Glowing orb backdrop
│   └── password_rule_row.dart
└── screens/
    ├── registration_screen.dart
    ├── login_screen.dart
    ├── dashboard_screen.dart
    └── detail_screen.dart
```

### Layer responsibilities

| Layer | Responsibility |
|---|---|
| **Screens** | UI only — no business logic, no direct service calls |
| **Widgets** | Reusable, presentational building blocks |
| **Controllers** | Hold state, expose actions, notify listeners — UI talks here |
| **Services** | I/O and persistence — controllers talk here |
| **Validators** | Pure functions; trivially unit-testable |
| **Enums / Models** | Plain data types |

State management is handled with `provider` + `ChangeNotifier`.

---

## ✅ Validation Rules

| Field | Rules |
|---|---|
| First / Last Name | Required · ≥ 2 characters · letters only |
| Email | Required · valid email format |
| Gender | Required (dropdown) |
| Password | ≥ 6 characters · at least 1 uppercase · at least 1 special character |
| Confirm Password | Must match the password |

The Registration screen renders a **live checklist** that ticks each rule in neon green as the user types, and the **submit button stays disabled** until the entire form is valid.

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK `>=3.3.0`
- Dart `>=3.3.0`
- Android Studio / VS Code with the Flutter extension

### Run the project

```bash
# Clone
git clone https://github.com/<your-username>/student_hub.git
cd student_hub

# Install dependencies
flutter pub get

# Run on a connected device or emulator
flutter run
```

### Build

```bash
flutter build apk            # Android
flutter build ios            # iOS (on macOS)
flutter build web            # Web
```

---

## 📦 Dependencies

| Package | Purpose |
|---|---|
| [`provider`](https://pub.dev/packages/provider) | Lightweight state management |
| [`shared_preferences`](https://pub.dev/packages/shared_preferences) | Persists registered users & remembered email |
| [`flutter_lints`](https://pub.dev/packages/flutter_lints) | Recommended Dart lints |

---

## 📸 Screenshots

> Replace these placeholders with real screenshots after running the app.

| Login | Registration | Dashboard | Detail |
|---|---|---|---|
| _screenshot_ | _screenshot_ | _screenshot_ | _screenshot_ |

To add screenshots:
1. Run the app, capture screenshots from your emulator / device.
2. Save them in a `screenshots/` folder at the project root.
3. Reference them here, e.g. `![Login](screenshots/login.png)`.

---

## 🧪 Walkthrough

1. Launch the app — you land on the **Login screen**.
2. Tap **Sign Up** to go to the **Registration screen**.
3. Fill in the form — watch the password rules turn neon green as you satisfy them.
4. The **Create Account** button is disabled (faded out) until everything is valid.
5. On successful registration, you're sent back to Login with a green success toast.
6. Log in with the same credentials. Tick **Remember me** to prefill the email on next launch.
7. The **Dashboard** shows your name, avatar initials, and 3 subjects with neon-tinted icons.
8. Tap a subject to open the **Detail screen** with a glowing banner, description and schedule.
9. Tap the **logout icon** to return to Login.

---

## 📝 Notes

- This is an **offline-only** demo — registered users are stored locally with `SharedPreferences`. In a production app you'd swap `AuthService` for a real backend.
- The codebase is intentionally small and readable to demonstrate clean architecture rather than over-engineering.

---

## 📄 License

Educational use. Free to fork and adapt for coursework.
