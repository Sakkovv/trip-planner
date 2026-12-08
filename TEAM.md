# Team & Architecture Contract
## Owners
| Area | Owner | Reviewer |
|---|---|---|
| `lib/core/api` | Жұмабек Әскербекұлы (Sakkovv) | Жұмабек Әскербекұлы (Sakkovv) |
| `lib/core/storage` | Жұмабек Әскербекұлы (Sakkovv) | Жұмабек Әскербекұлы (Sakkovv) |
| `lib/core/widgets` | Жұмабек Әскербекұлы (Sakkovv) | Жұмабек Әскербекұлы (Sakkovv) |
| `lib/features/auth` | Жұмабек Әскербекұлы (Sakkovv) | Жұмабек Әскербекұлы (Sakkovv) |
| `lib/features/countries` | Жұмабек Әскербекұлы (Sakkovv) | Жұмабек Әскербекұлы (Sakkovv) |
| `lib/features/trips` | Жұмабек Әскербекұлы (Sakkovv) | Жұмабек Әскербекұлы (Sakkovv) |
| `lib/features/settings` | Жұмабек Әскербекұлы (Sakkovv) | Жұмабек Әскербекұлы (Sakkovv) |
| `test/` & Release | Жұмабек Әскербекұлы (Sakkovv) | Жұмабек Әскербекұлы (Sakkovv) |
## Workflow
- Solo execution; changes are developed on `feature/<name>` branches and merged into `main` via Pull Requests.
- Every commit describes a single logical unit of work; `flutter analyze` and `flutter test` must pass before merge.
## Backend Configuration
- Catalogue API: `themealdb.com` (public read-only REST API v3.1).
- Collection API: MockAPI.io (`/api/v1/trips` — configured via `TRIPS_HOST`).
## Contributions
Output of `git shortlog -sn` recorded prior to defence.
## Decisions
1. **Provider + ChangeNotifier for state** — minimal boilerplate, explicit `watch`/`read`/`select` boundaries, and constructor injection for offline testing (Жұмабек).
2. **Sealed `ApiException` hierarchy** — forces exhaustive `switch` handling across all UI screens at compile time (Жұмабек).
3. **Centralized `ApiClient` with `SecureStore`** — keeps `Authorization: Bearer` headers and 10-second timeouts isolated from repositories and screens (Жұмабек).
4. **Fake repositories first (`USE_FAKES=true`)** — guarantees deterministic offline demos and 100% network-free defence execution (Жұмабек).
5. **File cache in `getApplicationDocumentsDirectory()`** — persists the last successful country list across app restarts without risking OS temporary folder eviction (Жұмабек).
6. **Settings loaded before `runApp()`** — prevents theme flicker on cold start by reading `SharedPreferences` synchronously before widget tree mount (Жұмабек).