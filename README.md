# Developer Notes

## Flutter Version

- **Flutter:** 3.38.7 (stable channel)
- **Dart:** 3.10.7
- **DevTools:** 2.51.1

---

## Bugs Fixed

| # | Location | Bug | Fix |
|---|----------|-----|-----|
| 1 | `CakeListView.onTap` | Hardcoded `Cake(title: 'failed cake', description: 'soggy bottom')` was passed to the detail screen regardless of which item was tapped | Replaced with `cake.toJson()` from the correct list index |
| 2 | `CakeListView.fetchCakes` | Artificial `await Future.delayed(Duration(seconds: 2))` introduced a 2-second stutter on every load | Removed entirely |
| 3 | `SettingsView` | Dark Theme `DropdownMenuItem` had `value: ThemeMode.light` — selecting dark mode had no effect | Changed to `value: ThemeMode.dark` |
| 4 | `CakeDetailsView` | Detail screen showed only title and description — the large image requirement was not implemented | Added full-width `AspectRatio(16/9)` image with loading and error states |
| 5 | `CakeListView` (Image) | `Image.network` was used as a `child` inside `CircleAvatar`, ignoring the avatar's clip boundary and causing overflow | Replaced with `CircleAvatar(backgroundImage: ...)` which clips correctly |
| 6 | `Cake.fromJson` | Fields were nullable (`String?`) — forced null checks throughout the codebase | Made fields non-nullable with empty-string fallbacks in `fromJson` |

---

## Architecture Decisions

### BLoC + Repository pattern

I chose a **Repository + BLoC** pattern rather than full Clean Architecture.

Full Clean Architecture (domain entities, use cases, abstract repository interfaces, separate DTOs) would be over-engineered for a 2-screen app fetching a single endpoint. It adds indirection with no benefit at this scale. The pattern I chose gives the right properties:

- **Repository** (`CakeRepository`) — isolates all HTTP logic from the UI. The widget tree never imports `http`.
- **BLoC** (`CakeListBloc`) — separates state transitions from rendering. The view is a pure function of state.
- **Typed exceptions** (`NetworkException`, `ServerException`) — the BLoC catches specific failure types so the UI can show contextual error messages.

If the app grew to include local caching, offline support, or multiple data sources, I would introduce a domain layer and abstract repository interfaces at that point.

### Folder structure

```
lib/src/
  core/
    constants/    # API URLs — single source of truth
    error/        # Typed exceptions
    network/      # AppHttpClient wrapper — centralises SocketException handling
  data/
    models/       # Cake model
    repositories/ # CakeRepository
  features/
    cake_list/
      bloc/       # Events, states, BLoC
      view/       # CakeListView
      widgets/    # CakeListItem (extracted for reuse and testability)
    cake_detail/
      view/       # CakeDetailView
  settings/       # Unchanged — SettingsController, SettingsView
```

### Pull-to-refresh

Two separate BLoC events handle load vs refresh:

- `LoadCakeList` — emits a `loading` state, showing a full-screen spinner. Used on cold start.
- `RefreshCakeList` — does **not** emit `loading`. The existing list stays visible while data reloads silently behind the platform's native indicator.

Platform-adaptive rendering:

- **Android:** `RefreshIndicator` (Material design pull-to-refresh)
- **iOS:** `CupertinoSliverRefreshControl` inside a `CustomScrollView` (native bounce + spinner)

### Image loading

Flutter's built-in `ImageCache` is tuned in `main.dart`:

```dart
PaintingBinding.instance.imageCache.maximumSize = 50;
PaintingBinding.instance.imageCache.maximumSizeBytes = 50 << 20; // 50MB
```

Thumbnails in the list use `ResizeImage` to decode images at 80×80px rather than full resolution, reducing memory usage on lower-end devices. This is in-memory only and is cleared on app restart — see *Future Improvements* for the production approach.

### Hero animation

A `Hero` widget wraps the thumbnail in `CakeListItem` and the full image in `CakeDetailView` using a shared tag (`cake-image-${cake.title}`). This gives a smooth shared-element transition between screens with no additional packages.

---

## Packages Used

| Package | Why |
|---------|-----|
| `flutter_bloc: ^9.1.1` | State management — clean separation of events, states, and business logic. Explicitly permitted by the test brief. |
| `http: ^0.13.6` | HTTP requests — already included in the original project. `http/testing.dart` (bundled) is used in tests via `MockClient`. |

---

## Packages I Would Use in Production

| Package | Purpose |
|---------|---------|
| `cached_network_image` | Persistent disk image caching with cache eviction, ETag support, and placeholder/error widgets. The built-in `ImageCache` used here is in-memory only. |
| `go_router` | Type-safe, declarative routing. The current `onGenerateRoute` switch statement does not scale well past a few routes. |
| `freezed` | Immutable, union-type state classes with generated `copyWith`. Eliminates boilerplate in BLoC states and models. |
| `path_provider` | Access to correct platform cache/document directories. Needed for a proper disk image cache (`getApplicationSupportDirectory`). |
| `connectivity_plus` | Detect network state changes to proactively show offline banners rather than only showing errors after a failed request. |

---

## What I Would Add With More Time

- **Persistent settings** — `SettingsService` currently does not persist the theme preference. I would implement this using `shared_preferences`.
- **Disk image cache** — A custom `ImageProvider` using `dart:io` + `path_provider` for true persistence across app launches.
- **Offline banner** — Show a non-blocking banner when the device has no connectivity, using `connectivity_plus`.
- **Pagination** — The current API returns all cakes in a single request. For a larger dataset I would implement infinite scroll with page-based fetching.
- **Integration tests** — Add `integration_test` tests covering the full navigation flow (list → detail → back).
- **CI/CD** — A GitHub Actions workflow running `flutter analyze`, `flutter test`, and `flutter build` on every PR.
- **Accessibility** — Add `Semantics` labels to images and interactive elements, and verify with the Flutter accessibility scanner.
