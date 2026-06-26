# Student Hub

A modern, dark-mode Flutter application with neon accents — built as a multi-screen Mobile App Development course project covering authentication, REST API integration, and offline-first architecture with a repository pattern.

---

## 📋 Submission details

| | |
|---|---|
| Name: Ahmer Iqbal
| Student ID: SE221116
| **Course** | Mobile App Development |
| **Repository** | https://github.com/Ahmeriq260/student_hub |
| **Current branch** | `feature/offline-cache-and-state-manangement` (Assignment 3) |
| **Other branches** | `main` (Assignment 1) · `feature/course-api-integration` (Assignment 2) |

---

## 🚀 What's new in Assignment 3

This iteration adds **offline-first behaviour**, **persistent local storage**, **richer state management**, and a clean **repository-pattern architecture** on top of the REST API integration delivered in Assignment 2.

| Feature | Status |
|---|---|
| Local persistence of fetched courses (SharedPreferences) | ✅ |
| Loads cached data when the API is unreachable | ✅ |
| Automatically syncs / merges when network returns | ✅ |
| Provider-based state management (5 distinct UI states) | ✅ |
| Repository pattern (UI → Controller → Repository → API + Local) | ✅ |
| Optimistic UI updates with rollback on failure | ✅ |
| Pull-to-refresh | ✅ |
| Search / filter for courses | ✅ |
| Improved empty-state handling | ✅ |
| Offline banner with "Last synced X ago" | ✅ |

---

## 🛠 Tools and packages used

| Tool / Package | Version | Purpose |
|---|---|---|
| Flutter SDK | ≥ 3.3.0 | Cross-platform UI framework |
| Dart | ≥ 3.3.0 | Language |
| `provider` | ^6.1.2 | State management (ChangeNotifier + Consumer) |
| `http` | ^1.2.1 | HTTP client for REST API calls |
| `shared_preferences` | ^2.2.2 | Local key-value storage for auth + offline cache |
| `flutter_lints` | ^3.0.0 | Static analysis & linting rules |
| Git + GitHub | — | Version control |
| VS Code | — | IDE |
| JSONPlaceholder | — | Free fake REST API (`/posts` mapped to courses) |

---

## 🏗 Architecture

### Folder structure

```
lib/
├── main.dart                    # Composition root - wires up all layers via Provider
├── controllers/                 # State management layer (ChangeNotifier)
│   ├── auth_controller.dart
│   └── course_controller.dart   # ← optimistic CRUD, search, status enum
├── repositories/                # NEW in v3 - data orchestration
│   └── course_repository.dart   # ← decides between API and cache, merge logic
├── services/                    # Pure I/O layers
│   ├── auth_service.dart        # SharedPreferences for users
│   ├── course_api_service.dart  # ← HTTP only (renamed from course_service.dart)
│   └── course_local_data_source.dart  # NEW - SharedPreferences for course cache
├── models/                      # Data classes
│   ├── user.dart
│   └── course.dart
├── enums/
│   └── app_enums.dart           # CourseListStatus, DataSource, Gender, AuthState
├── validators/
│   └── validators.dart          # Reusable form-validation rules
├── widgets/                     # Reusable UI components
│   ├── neon_button.dart
│   ├── app_text_field.dart
│   ├── neon_background.dart
│   └── password_rule_row.dart
├── screens/
│   ├── login_screen.dart
│   ├── registration_screen.dart
│   ├── dashboard_screen.dart
│   ├── detail_screen.dart
│   ├── courses_screen.dart      # ← search bar, offline banner, optimistic feedback
│   └── course_form_screen.dart
└── utils/
    └── app_theme.dart           # Centralized colors, gradients, ThemeData
```

### Layered architecture

```
┌──────────────────────────────────────────────────────────────────┐
│  UI LAYER                                                        │
│  Screens & widgets — pure presentation. No business logic.       │
│  • CoursesScreen, CourseFormScreen, DashboardScreen, …           │
└─────────────────────────────┬────────────────────────────────────┘
                              ▼  (context.watch / context.read)
┌──────────────────────────────────────────────────────────────────┐
│  STATE MANAGEMENT LAYER                                          │
│  Controllers (ChangeNotifier) — own UI state, handle commands.   │
│  • CourseController: status, courses, search, optimistic CRUD    │
└─────────────────────────────┬────────────────────────────────────┘
                              ▼
┌──────────────────────────────────────────────────────────────────┐
│  REPOSITORY LAYER                          ← NEW IN ASSIGNMENT 3 │
│  Decides between API and cache. Merge logic. Single entry point. │
│  • CourseRepository                                              │
└──────────────┬───────────────────────────────────┬───────────────┘
               ▼                                   ▼
┌──────────────────────────────┐  ┌──────────────────────────────┐
│  API SERVICE                 │  │  LOCAL DATA SOURCE           │
│  HTTP only. No caching.      │  │  SharedPreferences-backed.   │
│  • CourseApiService          │  │  • CourseLocalDataSource     │
└──────────────────────────────┘  └──────────────────────────────┘
```

### Layer responsibilities

| Layer | Responsibility | Forbidden |
|---|---|---|
| **UI** | Render state, dispatch user intents | Direct API/storage calls, business logic |
| **Controller** | Hold UI state, optimistic updates, search, error handling | HTTP, storage I/O, merge logic |
| **Repository** | Orchestrate API + cache, merge strategies, tombstones | UI concerns, widget building |
| **API Service** | HTTP requests, JSON parsing, throw `ApiException` | Caching, retries, business logic |
| **Local Data Source** | SharedPreferences read/write of cache JSON | HTTP calls, business logic |

---

## 📦 Offline approach (short explanation)

**Strategy: cache-first reads, write-through with optimistic UI.**

1. **First launch (online):** `CourseRepository.getCourses()` calls the API, persists results to `SharedPreferences` under the `cache:courses` key, stamps `cache:last_sync`, and returns the list with `source: DataSource.remote`.
2. **Subsequent opens:** if the cache has data, the repository returns it immediately with `source: DataSource.cache` — the courses screen renders instantly without waiting for the network.
3. **Pull-to-refresh / explicit refresh:** the repository hits the API again, then **merges** with the cache:
   - drops any items whose ids appear in the **tombstones** set (so user-deleted remote courses don't reappear),
   - prefers the cached version when an id exists locally (so **local edits survive a sync**),
   - keeps all **local-only** courses (`id ≥ 1000`) that the user created.
4. **API failure with cache available:** the repository returns the cached list with `source: DataSource.cache` and a `warning` string. The UI shows a yellow `cloud_off` banner: _"Showing cached data · Last synced 12m ago"_.
5. **API failure with no cache:** the repository rethrows `ApiException`, the controller transitions to `CourseListStatus.error`, and the UI shows a centered error state with a **Try again** button.

The cache uses **JSON serialization via `Course.toJson()` / `fromJson()`** stored in `SharedPreferences` because (a) it works on all platforms including web, (b) it's the simplest store that satisfies the assignment, and (c) the data volume is tiny (~15 courses). The architecture isolates this behind `CourseLocalDataSource` so the storage backend could be swapped to Hive or Sqflite later **without touching the repository or controller**.

---

## 🧠 State management approach (short explanation)

**Framework: Provider + ChangeNotifier.**

I used `provider` because it integrates naturally with Flutter's `InheritedWidget`, has minimal boilerplate, and is the framework recommended by the Flutter team for simple-to-medium apps. The "upgrade" over Assignment 2 is **richer state representation**, not a framework swap:

- A new `CourseListStatus` enum models the screen as a finite state machine: `idle → loading → (success | empty | error)`. The UI uses an exhaustive `switch` on this enum, so a new state cannot be added without the compiler flagging missing branches.
- A `DataSource` enum (`none | remote | cache`) lets the UI show the offline banner whenever displayed data came from the cache.
- The controller separates **list state** (`status`, `courses`, `searchQuery`, `lastSync`, `dataSource`) from **mutation state** (`isMutating`). This means a pull-to-refresh during a delete won't clash, and the FAB stays available while a write is in flight.
- All `setState` calls for course data were removed — screens read from the controller via `context.watch<CourseController>()` and dispatch intents via `context.read<CourseController>().<method>()`.

### Optimistic updates — flow

Every mutation follows the same three-step shape:

```
1. Apply change to in-memory list  →  notifyListeners() (UI updates instantly)
2. await repository.<mutate>()
3a. On success → keep change, replace temp with confirmed if needed
3b. On failure → restore previous state, notifyListeners(), surface error
```

For example, `deleteCourse(id)`:
- captures the to-be-deleted course and its index,
- removes it from the in-memory list and notifies (UI flicks out instantly),
- awaits `repository.deleteCourse(id)`,
- on `ApiException`: re-inserts the captured course at the original index and surfaces the error via a `SnackBar`.

A faint `LinearProgressIndicator` strip appears at the top of the list while `isMutating == true`, so the user knows a background write is in flight without blocking interaction.

---

## 📸 Screenshots

> Add screenshots into `screenshots/` and update the paths below.

### Authentication

| Login | Registration |
|---|---|
| ![Login](screenshots/login.png) | ![Registration](screenshots/registration.png) |

### Dashboard & subject detail

| Dashboard | Subject Detail |
|---|---|
| ![Dashboard](screenshots/dashboard.png) | ![Detail](screenshots/detail.png) |

### Online courses (Assignment 3)

| Courses list | Search filter | Offline banner |
|---|---|---|
| ![Courses](screenshots/courses_list.png) | ![Search](screenshots/courses_search.png) | ![Offline](screenshots/courses_offline.png) |

| Add form | Edit form | Delete confirmation |
|---|---|---|
| ![Add](screenshots/course_add.png) | ![Edit](screenshots/course_edit.png) | ![Delete](screenshots/course_delete.png) |

---

## 🎨 Design

A dark-mode, neon-accented aesthetic — cyan / purple / magenta gradients on a near-black surface — with the brand glow used sparingly to mark interactive primaries (CTAs, the FAB, focus rings) and a green accent for confirmations. A single theme lives in `lib/utils/app_theme.dart`, so changing the palette only requires editing one file.

---

## ▶ Running locally

```bash
flutter pub get
flutter run            # for the default device
flutter run -d chrome  # for web
```

Build artifacts:
```bash
flutter build apk             # Android
flutter build web             # Web
flutter build windows         # Windows desktop
```

---

## 🔌 REST API reference

JSONPlaceholder — `https://jsonplaceholder.typicode.com/posts`

| Method | Endpoint | Used for |
|---|---|---|
| GET | `/posts` | Fetch course list |
| GET | `/posts/{id}` | Fetch a single course |
| POST | `/posts` | Create a course |
| PUT | `/posts/{id}` | Update a course |
| DELETE | `/posts/{id}` | Delete a course |

The `userId` field is treated as the instructor, the `title` becomes the course name, and the `body` becomes the description. JSONPlaceholder is a fake API — it acknowledges writes with 200/201 but does not persist them. The repository handles this transparently: locally-created courses use ids `≥ 1000` (above JSONPlaceholder's `1..100` range) and survive across refreshes via the cache merge logic.

---

## 📂 Branch history

| Branch | Assignment | What's in it |
|---|---|---|
| `main` | Assignment 1 | Auth (register/login), dashboard, subject detail, navigation |
| `feature/course-api-integration` | Assignment 2 | REST API CRUD with `http`, course controller |
| `feature/offline-cache-and-state-manangement` | **Assignment 3** | Repository pattern, offline cache, optimistic UI, search |

---
