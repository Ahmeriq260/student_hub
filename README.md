# 🌃 Student Hub — Flutter Multi-Screen App with REST API CRUD

A modern **dark-mode** Flutter application with **neon accents**, featuring user authentication, real-time form validation, clean architecture, and now full **REST API CRUD** integration with [JSONPlaceholder](https://jsonplaceholder.typicode.com/). Built across two assignments for a Mobile App Development course.

> **Student Name:** _Your Name Here_
> **Student ID:** _Your ID Here_
> **Course:** Mobile App Development
> **Branch:** `feature/course-api-integration`

---

## ✨ Features

### Assignment 1 (auth + navigation)
- 🔐 **Registration** with First Name, Last Name, Email, Gender (dropdown), and a secure password
- 🔍 **Real-time validation** — live password rule checklist, live error messages, submit button disabled until the form is valid
- 👁️ **Show / hide password** toggle on Login and Registration screens
- ✅ **Remember Me** — session email persists across app restarts via `SharedPreferences`
- 🏠 **Dashboard** with user name, avatar placeholder (initials), and a tappable list of enrolled subjects
- 📚 **Detail Screen** with a banner image, course description, schedule, and location
- 🚪 **Logout** confirmation dialog returns the user to the Login screen
- 🌌 **Dark mode + neon UI** — cyan / magenta / green glows on a near-black background

### Assignment 2 (REST API CRUD) — NEW in this branch
- 🌐 **Fetch** a list of courses from the JSONPlaceholder API on screen load
- ➕ **Add** a new course via `POST` and have it appear immediately in the list
- ✏️ **Edit** an existing course — the form pre-fills with current data, then sends `PUT`
- 🗑️ **Delete** a course with a confirmation dialog before the `DELETE` request fires
- ⏳ **Loading**, ✅ **success** and ⚠️ **error** states all handled with dedicated UI
- 🔄 **Pull-to-refresh** to refetch the list at any time
- 🧰 **Clean separation** — all HTTP work lives in `CourseService`; UI never imports `http`

---

## 🌐 API Used

This project uses **[JSONPlaceholder](https://jsonplaceholder.typicode.com/)** — a free fake REST API for testing and development.

- **Base URL:** `https://jsonplaceholder.typicode.com`
- **Resource:** `/posts` (treated as courses — `title` → course title, `body` → description)
- **Official documentation followed:** [https://jsonplaceholder.typicode.com/guide](https://jsonplaceholder.typicode.com/guide)

### Endpoints used

| Operation | Method | Endpoint | Implemented in |
|---|---|---|---|
| Read all | `GET` | `/posts` | `CourseService.fetchCourses()` |
| Read one | `GET` | `/posts/{id}` | `CourseService.fetchCourse()` |
| Create | `POST` | `/posts` | `CourseService.createCourse()` |
| Update | `PUT` | `/posts/{id}` | `CourseService.updateCourse()` |
| Delete | `DELETE` | `/posts/{id}` | `CourseService.deleteCourse()` |

### Important note about JSONPlaceholder

JSONPlaceholder **fakes** all mutating operations — `POST`, `PUT`, and `DELETE` return realistic responses but **do not actually persist on the server**. So after a `POST`, a follow-up `GET` won't include the new resource.

To give the user a coherent experience, `CourseController` maintains an authoritative **local list** of courses and applies confirmed mutations to it. This is the standard pattern when working with JSONPlaceholder for CRUD demos.

---

## 🏗️ Architecture

Clean separation of concerns, with API logic isolated from UI:

```
lib/
├── main.dart                       # App entry, MultiProvider setup
├── models/
│   ├── user.dart                   # Auth user model
│   └── course.dart                 # Course model (maps to /posts schema)
├── enums/
│   └── app_enums.dart              # Gender, AuthState, SubjectType, LoadState
├── validators/
│   └── validators.dart             # Reusable Validators class (UI-independent)
├── services/
│   ├── auth_service.dart           # SharedPreferences persistence
│   └── course_service.dart         # HTTP layer — JSONPlaceholder API calls
├── controllers/
│   ├── auth_controller.dart        # Auth business logic (ChangeNotifier)
│   └── course_controller.dart      # CRUD state management (ChangeNotifier)
├── widgets/
│   ├── app_text_field.dart         # Reusable styled text field
│   ├── neon_button.dart            # Neon-gradient CTA button
│   ├── neon_background.dart        # Glowing orb backdrop
│   └── password_rule_row.dart
└── screens/
    ├── registration_screen.dart
    ├── login_screen.dart
    ├── dashboard_screen.dart       # Updated with "Browse Online Courses" entry
    ├── detail_screen.dart
    ├── courses_screen.dart         # NEW — CRUD list with loading/error/success states
    └── course_form_screen.dart     # NEW — shared Add / Edit form
```

### Layer responsibilities

| Layer | Responsibility |
|---|---|
| **Screens** | UI only — no business logic, no direct service calls |
| **Widgets** | Reusable, presentational building blocks |
| **Controllers** | Hold state, expose actions, notify listeners — UI talks here |
| **Services** | I/O and persistence (HTTP, SharedPreferences) — controllers talk here |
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
| Course Title | Required · ≥ 3 characters |
| Course Description | Required · ≥ 10 characters |

---

## 🔄 State Handling for API Calls

The `CourseController` exposes a generic `LoadState` enum (`idle / loading / success / error`) for the list, plus a separate `isMutating` flag for in-flight create/update/delete calls. The UI maps these to:

- **Loading** → centered glowing spinner with "Fetching courses..." label
- **Error** → error icon + message + **Try again** button that retries the request
- **Success** → list with cards, FAB for add, edit/delete per card
- **Mutating** → thin neon progress bar at the top of the list (non-blocking)

Errors are surfaced via `SnackBar` for mutations, and via the inline error view for the initial fetch.

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK `>=3.3.0`
- Dart `>=3.3.0`
- VS Code (with Flutter extension) or Android Studio
- A device, emulator, or Chrome for testing

### Run the project

```bash
# Clone and switch to the API integration branch
git clone https://github.com/<your-username>/student_hub.git
cd student_hub
git checkout feature/course-api-integration

# Install dependencies
flutter pub get

# Run on Chrome (fastest)
flutter run -d chrome

# Or run on a connected device / emulator
flutter run
```

### Build

```bash
flutter build apk            # Android
flutter build web            # Web
```

---

## 📦 Dependencies

| Package | Purpose |
|---|---|
| [`provider`](https://pub.dev/packages/provider) | Lightweight state management |
| [`shared_preferences`](https://pub.dev/packages/shared_preferences) | Persists registered users & remembered email |
| [`http`](https://pub.dev/packages/http) | REST API calls to JSONPlaceholder |
| [`flutter_lints`](https://pub.dev/packages/flutter_lints) | Recommended Dart lints |

---

## 📸 Screenshots

> Replace these placeholders with real screenshots after running the app.

### Authentication & Dashboard
| Login | Registration | Dashboard |
|---|---|---|
| _screenshot_ | _screenshot_ | _screenshot_ |

### CRUD Flow
| Courses (loading) | Courses (loaded) | Add course | Edit course | Delete confirm |
|---|---|---|---|---|
| _screenshot_ | _screenshot_ | _screenshot_ | _screenshot_ | _screenshot_ |

To add screenshots:
1. Run the app, capture screenshots from your emulator / device.
2. Save them in a `screenshots/` folder at the project root.
3. Reference them here, e.g. `![Courses](screenshots/courses.png)`.

---

## 🧪 CRUD Walkthrough

1. **Log in** → from the Dashboard, tap the **Online Courses** card at the top.
2. **Read** → the screen shows a loading spinner, then renders 15 courses fetched live from `https://jsonplaceholder.typicode.com/posts`.
3. **Create** → tap the floating **+** button → fill out title and description → tap **Create Course**. A `POST` request is sent, and the new course appears at the top of the list with a success toast.
4. **Update** → tap the ✏️ icon on any card → the form opens **pre-filled** with that course's data → edit and tap **Save Changes**. A `PUT` request is sent.
5. **Delete** → tap the 🗑 icon → confirm in the dialog → a `DELETE` request is sent and the card animates out.
6. **Refresh** → pull down the list, or tap the refresh icon in the app bar to refetch.
7. **Errors** → temporarily disable your internet and tap retry to see the error state.

---

## 🌿 Branch Strategy

| Branch | Contents |
|---|---|
| `main` | Assignment 1: Auth, validation, navigation, dashboard, detail |
| `feature/course-api-integration` | Assignment 2: REST API CRUD layered on top |

The CRUD work is on `feature/course-api-integration` per the assignment brief. To submit, ensure this branch is pushed to GitHub.

---

## 📄 License

Educational use. Free to fork and adapt for coursework.
