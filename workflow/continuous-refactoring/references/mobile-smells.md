# Mobile / KMP smells catalog

Each smell: what it looks like, why it matters, the safe change. Apply one per pass, gated by the project's tests (see [SKILL.md](../SKILL.md)).

Each smell is tagged **[pure]** (structure only; green suite before/after is the gate) or **[hardening]** (changes behavior under some condition: race, threading, cancellation, lifecycle, fallback; a suite that was already green does not validate it, so first write a test that characterizes or fails on the current behavior, then change, in a separate commit).

Examples labeled `sample-app` are illustrative, from this library's own fixture (`sample-app/`); they are not context for your project. This skill never edits that app.

Verify any API you rely on against the project's pinned version first (version-anchoring); Compose compiler behavior (strong skipping, stable-by-default) differs by version.

## Compose

### C1. Unstable parameter defeats skipping [pure]
- **Looks like:** a composable takes `List<Item>`, a class from another module, or a `var`-holding class; `ItemListScreen(state: ItemListState, ...)` where `ItemListState` holds a `List<Item>`.
- **Why:** an unstable parameter can force recomposition of the whole subtree whenever the parent recomposes, even with equal data (depends on compiler version and strong-skipping setting).
- **Safe refactor:** confirm with the compiler report (`-P...reportsDestination`) or the Layout Inspector recomposition counts before changing. Then make the type stable: `@Immutable`/`@Stable`, `kotlinx.collections.immutable` `ImmutableList`, or enable stability config for shared-module types. Behavior-neutral.

### C2. Missing or unstable `key` in a lazy list [pure]
- **Looks like:** `items(state.items) { ... }` with no `key`, or `key = { index }`. The good shape is already in `ItemListScreen`: `items(state.items, key = { it.id })`.
- **Why:** without a stable key, inserts and reorders recompose and reset state of every shifted row, and break scroll position and animations.
- **Safe refactor:** add `key = { it.id }` using a unique, stable domain id. Check ids really are unique first (duplicates crash).

### C3. State read too high [pure]
- **Looks like:** a parent reads `val offset = scrollState.value` (or an animated value's `.value`) in composition and passes the raw number down, so the parent recomposes on every frame.
- **Why:** reading state in composition invalidates the whole scope that read it.
- **Safe refactor:** defer the read: pass a lambda (`offset: () -> Int`) or read inside `Modifier.offset { }` / `graphicsLayer { }` (layout/draw phase). Also collect `StateFlow` at the lowest composable that needs it; `ItemListRoute` collecting once and passing plain `state` to a stateless `ItemListScreen` is the right split.

### C4. Side effect in composition [hardening]
- **Looks like:** `viewModel.load()`, logging, or a callback invoked directly in a composable body.
- **Why:** composition can run many times and out of order; the effect repeats.
- **Safe change:** this changes when the effect fires, so characterize the current firing first (a test counting calls). Then move to `LaunchedEffect(key)`, `DisposableEffect`, or an event handler. Pick keys that express "when should this re-run".

### C5. Unstable lambda / allocation in a hot path [pure]
- **Looks like:** `onClick = { viewModel.select(item) }` created per row, or `remember`-less `Modifier`/object construction inside a lazy item.
- **Why:** new instances each recomposition defeat skipping (only matters when the callee is skippable and the list is large). With strong skipping, default since Kotlin 2.0.20, lambdas are remembered automatically and this advice is mostly obsolete; check your compiler version before touching it.
- **Safe refactor:** pass a stable reference (`viewModel::retry` as in `ItemListRoute`), or `remember(item.id) { ... }`. Measure first; do not scatter `remember` everywhere.

### C6. Business logic in the composable [pure]
- **Looks like:** mapping, sorting, formatting or filtering in the `@Composable` body.
- **Why:** reruns on every recomposition, untestable without UI.
- **Safe refactor:** move to the ViewModel or a pure function (`itemLabel(item)` is the right shape: pure, top-level, unit-testable); expose the result in state.

## ViewModel and state (shared Kotlin)

### V1. God ViewModel [pure]
- **Looks like:** one ViewModel owning several screens' state, network calls, formatting, navigation and analytics; dozens of public functions; a constructor with many dependencies.
- **Why:** every change risks everything; tests need huge fakes.
- **Safe refactor:** extract one cohesive responsibility at a time into a collaborator (use case, mapper, sub-state holder) that the ViewModel delegates to, keeping the public state and API unchanged. Existing ViewModel tests are the oracle. `ItemListViewModel` is the healthy size to compare against.

### V2. Misused `StateFlow` / `MutableStateFlow` [pure step, then hardening]
- **Looks like:** exposing `MutableStateFlow` publicly; `state.value = state.value.copy(...)` (racy read-modify-write); one-shot events (navigation, snackbar) modeled as state; several flags that can contradict (`isLoading` and `error` both set).
- **Why:** lost updates under concurrency, events replayed on rotation or re-collection, impossible UI states.
- **Safe refactor:** expose `asStateFlow()` and mutate via `_state.update { it.copy(...) }` (both already in `ItemListViewModel`); fold exclusive flags into a sealed state; model events as a `Channel`/`SharedFlow` or consume-once state. Pure: make the flow private and expose `asStateFlow()`. Hardening: `update {}` and sealed-state/event changes alter concurrency or UI semantics, so write the characterizing test (for example concurrent updates) first, as its own pass.

### V3. Retry/refresh that does not cancel the in-flight job [hardening]
- **Looks like:** `ItemListViewModel.retry()` does `scope.launch { load() }` and keeps no `Job`, so two taps start two overlapping loads and an older, slower one can overwrite a newer result.
- **Why:** race between loads; out-of-order state.
- **Safe change:** this fixes a race, so it is not a refactor: first add a test that fires two overlapping `retry()` calls with a controllable fake and shows the old result can win, then keep `private var loadJob: Job?` and `loadJob?.cancel(); loadJob = scope.launch { load() }` (the `CancellationException` rethrow in `load()` already makes cancellation safe). Cited as a legitimate example only; this skill does not edit the sample app.

### V4. Blocking call on the main thread [hardening]
- **Looks like:** disk, database, JSON parsing of big payloads, `runBlocking`, `Thread.sleep`, or a synchronous network call on `Dispatchers.Main` / the main actor.
- **Why:** dropped frames, ANR on Android, watchdog or hangs on iOS.
- **Safe refactor:** make the function `suspend` and wrap the blocking part in `withContext(Dispatchers.Default or IO)` at the data layer, as `ItemRepositoryImpl.refresh()` does for the SQLDelight transaction. Never `runBlocking` in shared code. Keep the dispatcher injectable so tests stay deterministic.

### V5. Swallowed cancellation / over-broad catch [hardening]
- **Looks like:** `catch (e: Exception)` around suspend code without rethrowing `CancellationException`.
- **Why:** breaks structured concurrency; cancelled work keeps running or reports a bogus error.
- **Safe refactor:** add `catch (e: CancellationException) { throw e }` before the generic catch, exactly as `load()` does.

### V6. Unscoped coroutines in shared code [hardening]
- **Looks like:** `GlobalScope.launch`, or a scope that is never cancelled.
- **Why:** leaks after the screen is gone, work with no owner.
- **Safe refactor:** inject a `CoroutineScope`, and cancel it from an explicit `clear()` that the platform calls (as `ItemListViewModel.clear()` is called from `ItemListObserver.deinit`).

## Kotlin Multiplatform boundaries

### K1. `expect/actual` leaking platform detail into shared code [pure]
- **Looks like:** an `expect` declaration whose signature mentions `Context`, `UIViewController`, `NSUserDefaults`, or `Activity`; `if (Platform.isAndroid)` branches in `commonMain`; actuals that contain business logic.
- **Why:** shared code stops being shared; every platform change touches commonMain; hard to fake in tests.
- **Safe refactor:** shrink the `expect` to the smallest capability (`fun now(): Instant`), or replace it with an interface in `commonMain` plus platform implementations injected via DI; move logic back into common code. Existing common tests are the oracle, and they must run on every target (`:shared:testDebugUnitTest` and `:shared:iosSimulatorArm64Test`).

### K2. Shared API shaped for one platform [pure]
- **Looks like:** `commonMain` exposing Android types, or Kotlin-only constructs that are painful from Swift (default arguments, `value` classes, generics-heavy sealed hierarchies, bare `Flow`).
- **Why:** iOS consumers write brittle bridges (see the hand-written `StateCollector` in `ItemListObserver.swift`).
- **Safe refactor:** keep Kotlin API simple and concrete; add the interop layer (SKIE or KMP-NativeCoroutines) in a separate, iOS-only pass so the Kotlin change stays behavior-neutral. Verify on both platforms.

### K3. Logic duplicated per platform [pure]
- **Looks like:** the same mapping or label rule written in Kotlin and Swift (`itemLabel` in `ItemListScreen.kt` and `ItemLabel.item` in `ItemListView.swift`, kept in sync by comment).
- **Why:** drift, and one side gets the bug fix.
- **Safe refactor:** move the rule to `commonMain` as a pure function with a test, call it from both UIs. Needs both platforms' suites green; do it as two passes (add shared function and test, then switch each platform).

## SwiftUI

### S1. Side effects in `body` [hardening]
- **Looks like:** network calls, logging, mutation of `@State`, or `DispatchQueue` work in `body` or in a computed property it uses. (Cheap value construction in `body` is normal.)
- **Why:** `body` re-evaluates freely; the effect repeats or loops.
- **Safe change:** moving it changes when it runs, so characterize first. Then move to `.task { }`, `.task(id:)`, `.onChange`, or the observable model. `ItemListView.body` is pure; keep it so.

### S2. Force-unwraps and force-casts [hardening]
- **Looks like:** `x!`, `as!`, `try!` outside tests. Example: `viewModel.state.value as! ItemListState` in `ItemListObserver.init` (already carries a deliberate `swiftlint:disable` for the seed value).
- **Why:** crashes at runtime on interop surprises (Kotlin generics erase to `Any`).
- **Safe change:** replacing a crash with a fallback is a behavior change; decide the fallback, test the nil/failed-cast path, then use `guard let`/`if let`/`as?` with a sane fallback or a typed accessor; if the cast is truly an invariant, keep it in one documented place rather than spread around. SwiftLint `force_cast`/`force_unwrapping` flags the rest.

### S3. Misused observation (`@Observable`, `@Published`, `@StateObject`) [hardening]
- **Looks like:** a model created inside `body` (reset on every refresh) or held with `@ObservedObject` where the view owns it (needs `@StateObject`/`@State` for `@Observable`); one giant observable whose every property change invalidates every view; mixing `ObservableObject` and `@Observable` in one hierarchy.
- **Why:** lost state, extra re-renders, confusing ownership.
- **Safe refactor:** the owning view holds it with `@StateObject` (or `@State` with `@Observable`); children take it as a plain parameter or `@Bindable`/`@ObservedObject`. Split fat models by what each view reads. Only convert `ObservableObject` to `@Observable` when the deployment target allows it, as its own pass.

### S4. Fat `body`, no subviews [pure]
- **Looks like:** a `body` of 100+ lines with nested closures and inline logic.
- **Why:** hard to read, wide invalidation scope, can hit type-checker timeouts.
- **Safe refactor:** extract subviews that take only the values they render, like `private struct ItemRow` in `ItemListView.swift`. Pure extraction, no behavior change.

### S5. `@MainActor` and concurrency leaks [hardening]
- **Looks like:** UI state mutated from a background Task; `Task { }` capturing `self` strongly in a long-lived observer; missing cancellation in `deinit`.
- **Why:** data races, retain cycles, work after the screen is gone.
- **Safe refactor:** mark the observer `@MainActor` (as `ItemListObserver` is), capture `[weak self]`, cancel the stored `Task` in `deinit`.

## Cross-cutting

### X1. Dead code and duplicated mappers [pure]
- **Looks like:** unused functions, params, or branches; the same DTO-to-model mapping in two places.
- **Safe refactor:** delete unused code (compiler/IDE confirms it is unreferenced; run tests); extract the mapping to one function. Smallest, safest pass; do these first.

### X2. Test-only seams missing [pure]
- **Looks like:** hard-coded dispatchers, `Clock`, or `Dispatchers.Default` default arguments with no override.
- **Safe refactor:** make them constructor parameters with the same production default (`scope` in `ItemListViewModel` is the model), so existing behavior is unchanged and tests gain control.

## Order of attack

Pure first: X1 dead code, C2 keys, S4 extraction, X2 seams, C1/C6. Hardening only after its characterizing test exists: V5, V2, V3, V4, S2, C4. Leave V1, K1-K3, S3 conversions for last, as multi-pass campaigns with the suite green after each step.
