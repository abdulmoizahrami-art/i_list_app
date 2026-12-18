# Ilist — Tech Stack and Learning Path

Ilist is an offline-first shopping tracker. Data lives on the device (SQLite + local image files). There is no login, API, or cloud sync in v1.

## How the pieces fit together

```text
UI (Material 3 pages/widgets)
        ↓
Riverpod providers (reactive app state)
        ↓
Repositories (app rules: CRUD, search, image cleanup)
        ↓
DAOs (typed SQL)
        ↓
Drift → SQLite
```

Learn each layer in that order. Do not jump to advanced topics (code generation, migrations, sync) before you can explain the layer above them.

---

## 1. Dart

**What it is:** The language Flutter apps are written in.

**Why it is here:** Every screen, provider, and database class is Dart.

**Learn next:**

1. Null safety, records, and pattern matching (`switch` expressions).
2. `async` / `await` and `Stream`.
3. Isolates only when you need heavy work off the UI thread.

**Official path:** [Dart language tour](https://dart.dev/language) → [Asynchronous programming](https://dart.dev/libraries/async/async-await)

---

## 2. Flutter

**What it is:** UI toolkit. You describe widgets; Flutter paints them.

**Why it is here:** Cross-platform mobile UI with one codebase.

**In this app:** `MaterialApp.router`, forms, grids, lists, FABs, dialogs, RTL (`locale: fa`).

**Learn next:**

1. Widget tree, `StatelessWidget` vs `StatefulWidget`.
2. Layout (`Column`, `ListView`, `GridView`, constraints).
3. Navigation (then replace Navigator with go_router).
4. Theming and `ColorScheme` (Material 3).

**Official path:** [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab) → [Layouts](https://docs.flutter.dev/ui/layout) → [Material 3](https://docs.flutter.dev/ui/design/material)

---

## 3. Material 3

**What it is:** Google’s current design system (components, color roles, type).

**Why it is here:** Consistent buttons, fields, dialogs, and dark/light themes without custom design tokens for every widget.

**In this app:** `useMaterial3: true`, `ColorScheme`, `FilledButton`, rounded cards, orange primary (`#FF8800`).

**Learn next:** Color roles (`primary`, `surface`, `onSurface`) instead of hard-coded colors. Then component themes (`filledButtonTheme`, `inputDecorationTheme`).

**Official path:** [Material 3 in Flutter](https://docs.flutter.dev/ui/design/material)

---

## 4. Flutter localizations (l10n)

**What they are:** ARB files compiled into `AppLocalizations`. The UI is Persian (RTL) by default.

**Why they are here:** The product UI is Dari/Persian. RTL must be a first-class setting, not a later patch.

**In this app:** `lib/l10n/app_fa.arb`, `app_en.arb`, `l10n.yaml`, `locale: Locale('fa')`.

**Learn next:**

1. ARB placeholders and plurals.
2. `Directionality` and RTL layout.
3. Persian/Arabic vs Western digits (`DigitNormalizer`).

**Official path:** [Internationalizing Flutter apps](https://docs.flutter.dev/ui/internationalization)

---

## 5. Riverpod

**What it is:** State management and dependency injection.

**Why it is here:** Database streams should update the UI automatically. Widgets must not own the database.

**In this app:**

- `Provider` for `AppDatabase`, repositories, `ImageStorage`
- `StreamProvider` for live lists, items, and totals
- `Notifier` for search query, sort, and onboarding

**Learn next:**

1. `ProviderScope` and overrides in tests/`main()`.
2. `ref.watch` (rebuild) vs `ref.read` (one-shot, e.g. button tap).
3. `StreamProvider` bound to Drift `watch()` queries.
4. `Notifier` for small UI state.

**Official path:** [Riverpod docs](https://riverpod.dev/docs/introduction/getting_started)

**Practice in this repo:** Read `lib/core/providers/core_providers.dart`, then `shopping_list_providers.dart`.

---

## 6. Drift + SQLite

**What they are:** SQLite is the embedded database. Drift is a type-safe Dart layer over it (tables, DAOs, generated SQL).

**Why they are here:** Offline storage that survives app restarts, with reactive queries (`watch`) so the UI updates when rows change.

**In this app:**

- Tables: `shopping_lists`, `shopping_items`
- UUID string IDs (sync-friendly later)
- Foreign key + `ON DELETE CASCADE`
- Money stored as **integers** (pul), never `double`
- `schemaVersion = 1` with a real migration hook for future upgrades

**Learn next:**

1. SQL basics: `SELECT`, `JOIN`, `GROUP BY`, `SUM`.
2. Drift tables and DAOs.
3. `watch()` vs `get()`.
4. Migrations (`schemaVersion`, `onUpgrade`) — never wipe the user database.

**Official path:** [SQLite intro](https://www.sqlite.org/lang.html) → [Drift docs](https://drift.simonbinder.eu/)

**Practice in this repo:** `lib/core/database/` then `test/core/database/app_database_test.dart`.

---

## 7. Repositories

**What they are:** App-facing API over DAOs. They apply rules (trim names, delete image files, sort summaries).

**Why they are here:** Widgets must not call Drift. Repositories are the seam you would later swap for a remote API.

**Learn next:** Why a repository is not a “use case layer.” Keep them thin. Add use cases only when an operation is shared and non-trivial.

**Practice in this repo:** `ShoppingListRepository.deleteList` (transaction + image cleanup).

---

## 8. go_router

**What it is:** Declarative URL-style navigation.

**Why it is here:** Named routes, deep links later, and no `Navigator.push(MaterialPageRoute(...))` spaghetti.

**In this app:** `/`, `/lists/new`, `/lists/:id`, `/lists/:id/edit`, item create/edit paths.

**Learn next:**

1. `GoRoute` paths and `pathParameters`.
2. `context.go` (replace stack) vs `context.push` (stack).
3. Redirects for onboarding/auth (auth is future).

**Official path:** [go_router](https://pub.dev/packages/go_router)

---

## 9. path_provider + path + Image storage

**What they are:** `path_provider` finds the app documents directory. `path` joins file paths safely. Images are files, not SQLite BLOBs.

**Why they are here:** Photos are large. The database only stores `imagePath`. Deleting an item/list must delete the file.

**Learn next:** App sandbox directories, relative vs absolute paths, missing-file handling.

**Official path:** [path_provider](https://pub.dev/packages/path_provider) → then read `lib/core/storage/image_storage.dart`

---

## 10. image_picker

**What it is:** Gallery and camera capture.

**Why it is here:** Optional item photos. Compression happens at pick time (`maxWidth` / `imageQuality`) so camera originals do not fill the disk.

**Learn next:** Platform permissions (iOS usage strings, Android `CAMERA`), `ImageSource.camera` vs `gallery`, handling cancel and denial.

**Official path:** [image_picker](https://pub.dev/packages/image_picker)

---

## 11. uuid

**What it is:** Generates stable string IDs (`v4`).

**Why it is here:** Auto-increment integers are painful to sync later. UUIDs stay unique across devices.

**Learn next:** Why client-generated IDs matter for offline-first and future backup/sync.

---

## 12. intl

**What it is:** Dates, numbers, and locale-aware formatting.

**Why it is here:** List dates (`DateFormat.yMMMd('fa')`) and money display helpers.

**Learn next:** `DateFormat`, `NumberFormat`, initializing locale data (`initializeDateFormatting`).

**Official path:** [intl](https://pub.dev/packages/intl)

---

## 13. shared_preferences

**What it is:** Tiny key-value store.

**Why it is here:** Only onboarding “completed” in v1. Not for lists or money.

**Learn next:** When *not* to use it (anything relational belongs in SQLite).

---

## 14. flutter_riverpod testing + flutter_test

**What they are:** Widget and unit tests. Riverpod `overrides` let tests inject an in-memory database.

**In this app:** Money/date unit tests, Drift tests with `AppDatabase.memory()`, form validation widget tests.

**Learn next:** `testWidgets`, `ProviderScope(overrides: ...)`, `expectLater` on streams.

**Official path:** [Testing Flutter apps](https://docs.flutter.dev/testing)

---

## Suggested 4-week learning sequence

| Week | Focus | Done when you can… |
|------|--------|---------------------|
| 1 | Dart + Flutter layout + Material 3 | Rebuild the onboarding and empty-state screens from scratch |
| 2 | Riverpod + go_router | Add a new route and a `StreamProvider` without touching DAOs |
| 3 | SQL + Drift | Add a column with a migration and keep existing rows |
| 4 | Files + images + tests | Replace an item image and prove the old file is deleted |

Do not start cloud sync, Firebase, or auth until the local loop (create list → add items → total updates → delete cleans images) is solid.
