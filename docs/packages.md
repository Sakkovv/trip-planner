# Selected Packages & Rationale

| Package | Version | Why chosen |
|---|---|---|
| `http` | ^1.6.0 | Direct HTTP verbs, `MockClient` support in unit tests, zero reflection overhead. |
| `provider` | ^6.1.5 | Explicit `watch`/`read`/`select` rebuild boundaries and clean constructor injection. |
| `shared_preferences` | ^2.5.6 | Lightweight key-value storage for theme mode, default region, and avatar path. |
| `flutter_secure_storage` | ^11.2.0 | OS Keystore/Keychain encryption for authentication tokens. |
| `path_provider` | ^2.1.6 | Resolves `getApplicationDocumentsDirectory()` for persistent offline cache and saved photos. |
| `url_launcher` | ^6.3.3 | Opens external `https:` recipe links and `mailto:` intents safely via platform handlers. |
| `image_picker` | ^1.2.4 | Native gallery picker for user profile avatar selection. |
| `permission_handler` | ^13.1.1 | Explicit runtime permission checks with `permanentlyDenied` fallback to `openAppSettings()`. |
| `package_info_plus` | ^10.2.2 | Reads runtime `version` and `buildNumber` for the About screen. |