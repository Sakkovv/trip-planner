Flutter Junior Interview Bank & Project Stories

Twenty Questions (Three Sentences Each)

StatelessWidget vs. StatefulWidget
A StatelessWidget is an immutable UI description whose configuration depends solely on constructor arguments, whereas a StatefulWidget pairs an immutable widget shell with a mutable State object that persists across rebuilds. In trip-planner, AboutScreen (lib/features/settings/about_screen.dart) is stateless, while TripFormScreen (lib/features/trips/trip_form_screen.dart) is stateful to manage TextEditingController lifecycles. Internally, Flutter keeps the Element and State instances alive in the element tree as long as the widget's runtimeType and Key match on rebuild.

The Widget, Element, and RenderObject Trees
Flutter separates configuration (Widget), lifecycle and parent-child state (Element), and layout/painting (RenderObject) into three parallel trees. When MealsScreen (lib/features/meals/meals_screen.dart) rebuilds, Flutter creates lightweight Widget structs without recreating expensive RenderObject nodes. This architecture makes declarative rebuilds cheap because Element.update() diffs properties and mutates the underlying RenderObject only when layout or paint constraints actually change.

BuildContext
BuildContext is the handle to a widget's specific Element location in the widget tree, enabling ancestor lookups such as Theme.of(context) and Provider.of(context). In lib/features/settings/settings_screen.dart, context is used both to read theme preferences and to push AboutScreen onto the Navigator. Because BuildContext is tied to an Element, storing it across an await boundary without checking context.mounted risks accessing an unmounted element.

Widget Keys (ValueKey, ObjectKey, GlobalKey)
Keys preserve Element and State identity when sibling widgets are reordered, inserted, or removed in a collection. In lib/features/trips/trip_form_screen.dart, a GlobalKey<FormState> uniquely identifies the form element so validate() can be invoked imperatively from the submit button. Without explicit keys on dynamic lists, Flutter matches children by type and index, which can attach old state to the wrong item.

Lifecycle of a StatefulWidget
A StatefulWidget's State follows initState → didChangeDependencies → build → didUpdateWidget → dispose. In lib/features/trips/trip_form_screen.dart, controllers are initialized once in initState and released in dispose to prevent memory leaks. didChangeDependencies runs immediately after initState and whenever an InheritedWidget the state depends on notifies of a change.

Asynchronous Dart: Future, async/await, and the Event Loop
Dart executes on a single-threaded event loop, where Future represents a value or error that will become available later without blocking UI frame rendering. In lib/core/api/api_client.dart, http.Client.get is awaited inside async methods so network I/O yields back to the event loop while waiting for packets. Microtasks always drain before the next event-queue item runs, keeping UI frames responsive at 60/120 fps.

Handling async Gaps and mounted Checks
When an asynchronous operation completes after the user has navigated away, the widget's State may already be unmounted and disposed. In lib/features/trips/trip_form_screen.dart, if (!mounted) return; guards Navigator.pop(context) after awaiting TripsNotifier.saveTrip(). Ignoring mounted after an await throws a FlutterError when attempting to look up Navigator or ScaffoldMessenger on a defunct element.

State Management with Provider and ChangeNotifier
ChangeNotifier is an observable model class that calls notifyListeners() when its internal state changes, and Provider exposes it down the widget tree via InheritedWidget. In lib/main.dart, MultiProvider registers MealsNotifier, TripsNotifier, and SettingsNotifier above MaterialApp. Subscribing widgets rebuild selectively rather than re-rendering the entire application route stack.

Separation of UI, State (ChangeNotifier), and Data (Repository)
Layering separates widget rendering from business state transitions and raw network/storage I/O. In lib/features/meals/, MealsScreen renders UI states, MealsNotifier orchestrates loading and caching, and MealRepository abstracts TheMealDB HTTP calls. This boundary lets test/features/meals_screen_test.dart inject a fake repository and verify UI states deterministically with zero network traffic.

context.watch vs. context.read vs. context.select ⭐
context.watch<T>() subscribes the calling widget to rebuild whenever T notifies, context.read<T>() fetches T once without subscribing, and context.select<T, R>() rebuilds only when a projected sub-value R changes. In lib/features/meals/meals_screen.dart, build uses context.watch<MealsNotifier>() to render the list, while refresh buttons use context.read<MealsNotifier>() inside onPressed. Calling context.watch inside an event callback throws a Provider assertion error because callbacks execute outside the build phase.

REST Networking with http.Client and Timeouts
http.Client manages persistent TCP connections for REST requests and should be injected rather than instantiated per call so it can be closed and mocked. In lib/core/api/api_client.dart, every request builds safe query parameters with Uri.https, attaches the Bearer token header, and enforces a 10-second .timeout(). Passing a MockClient in unit tests exercises full request header and URL construction without opening sockets.

Typed Error Mapping (ApiException)
Instead of letting raw SocketException, TimeoutException, or HTTP 500 responses leak into widgets, network errors should be normalized into domain-specific exception types. In lib/core/api/api_client.dart, transport failures and non-2xx status codes are caught and mapped into ApiException instances with user-safe messages. Notifiers catch ApiException cleanly and expose an error string that ErrorView (lib/core/widgets/error_view.dart) renders with a retry action.

JSON Serialization and Defensive Parsing
JSON payloads from external APIs are untyped Map<String, dynamic> structures that must be parsed into strongly typed immutable Dart models. In lib/features/meals/meal_model.dart, Meal.fromJson safely extracts fields with fallback defaults so missing optional keys do not crash the parser. Centralizing fromJson in model classes keeps schema changes isolated to a single file.

Handling JSON int vs. double Safely in Dart ⭐
In Dart, casting an integer JSON value directly with as double throws a TypeError at runtime because int is not a subtype of double. In lib/features/trips/trip_model.dart, numeric fields like budget are parsed via (json['budget'] as num?)?.toDouble() ?? 0.0 so both 100 and 100.5 deserialize safely. Using the common supertype num prevents crashes when REST backends omit .0 on whole numbers.

Local Persistence: shared_preferences vs. flutter_secure_storage vs. File Cache
Each storage mechanism serves a distinct security and payload profile: shared_preferences stores lightweight non-sensitive flags, flutter_secure_storage encrypts secrets in Android Keystore / iOS Keychain, and file caching persists larger JSON payloads on disk. In trip-planner, theme mode lives in shared_preferences, the auth token lives in flutter_secure_storage, and offline meal responses live in FileCache (lib/core/storage/file_cache.dart). Never storing tokens in shared_preferences protects credentials from plain-text XML backups on rooted devices.

Offline-First Fallback Strategy
An offline-capable client tries fresh network data first (or serves cached data immediately) and falls back to disk cache when a network exception occurs. In lib/features/meals/meals_notifier.dart, when MealRepository throws ApiException, the notifier checks FileCache for previously saved meals before showing ErrorView. This guarantees the user can still inspect their saved meal catalogue in airplane mode.

Widget Testing with WidgetTester and Fake Dependencies
Widget tests render a widget subtree in an isolated headless environment (testWidgets) and simulate taps, text entry, and frames via pump and pumpAndSettle. In test/features/meals_screen_test.dart, MealsScreen is wrapped in a ChangeNotifierProvider backed by a fake repository to verify loading, empty, error, and populated states. Using pumpAndSettle advances all scheduled animations and microtasks until the frame tree stabilizes.

Compile-Time Configuration with --dart-define and String.fromEnvironment
String.fromEnvironment and bool.fromEnvironment read key-value flags passed via --dart-define or --dart-define-from-file during compilation. In lib/core/env.dart, Env.host, Env.name, and Env.useFakes are defined as static const fields so environment switching requires zero code edits. Because these values are constants, the Dart compiler can tree-shake unreachable branches in production builds.

Android Release Signing (upload-keystore.jks and key.properties)
Android requires every APK and App Bundle to be cryptographically signed with a private certificate whose identity must remain consistent across all future app updates. In android/app/build.gradle.kts, signingConfigs.release reads keystore credentials from android/key.properties, which is excluded from Git via .gitignore. Separating credentials into an ignored properties file prevents private signing keys from ever leaking into public version control history.

Dart Code Obfuscation and Split Debug Info
Building with --obfuscate --split-debug-info=build/symbols renames Dart class, method, and library identifiers in the compiled binary and exports a symbol map externally. In trip-planner, release builds archive releases/1.0.1+2/symbols/ alongside app-arm64-v8a-release.apk so production stack traces can still be decoded via flutter symbolize. Removing human-readable symbol tables raises the reverse-engineering bar while keeping crash diagnostics actionable.

Three Stories from the Semester

1. A Bug in Five Beats

Symptom: After installing the signed release APK on an Android emulator, opening SettingsScreen left the entire screen unresponsive to taps, while the DEBUG banner was still visible in the corner.

Wrong first guess: I initially assumed GestureDetector or ListTile callbacks in lib/features/settings/settings_screen.dart were broken or covered by an invisible modal barrier after opening the avatar picker.

What actually found it: Inspecting the top-right corner of the screen and checking adb package info revealed that flutter install had left the previous debug task running in memory, and the embedded Android 17 emulator input surface had frozen after a cold state restore.

The fix: I performed a cold boot of the emulator, installed the split app-x86_64-release.apk explicitly via adb install -r, and verified that SettingsScreen toggles (Dark Mode, About, Sign Out) responded immediately without the DEBUG ribbon.

The habit: Before testing any release artifact, always verify the version string and release mode badge on AboutScreen first so you never debug a stale binary.

2. A Design Decision

Decision: Using Provider + ChangeNotifier with repository interfaces (MealRepository, TripRepository) instead of calling http.get directly inside StatefulWidget.setState().

Alternative and its cost: Keeping network calls and JSON parsing inside State classes would have been faster for a single screen, but sharing trip counts across SettingsScreen and TripsScreen would have required prop-drilling callbacks and made widget tests impossible without live HTTP servers.

Payoff: With ChangeNotifier sitting above MaterialApp and repositories accepting an injected http.Client, all 11 unit and widget tests run offline in seconds and USE_FAKES=true works without touching UI widgets.

3. One Thing I Would Do Differently

Concrete regret: I would build the fake repositories (FakeMealRepository, FakeTripRepository) and all four UI states (loading, empty, error, data) first before wiring the live TheMealDB and MockAPI endpoints.

Why: Connecting real APIs early meant several screens initially assumed happy-path JSON shapes, forcing refactoring later when adding offline FileCache fallbacks and error-mapping tests. Starting with interfaces and fakes makes edge-case states first-class from day one.