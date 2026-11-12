# Recurring KMP/iOS decisions

What to record for each. The options are prompts for the Alternatives table; keep only the ones actually considered.

| Decision | Typical options | Record |
|---|---|---|
| Persistence | SQLDelight, Room KMP, CoreData / SwiftData per platform | Where the schema lives (commonMain `.sq` vs per-platform), driver per target, migration story, testability on JVM |
| Platform boundary | `expect/actual` vs interface in commonMain + injected implementation | Number of call sites, need for test fakes, `-Xexpect-actual-classes` flag if classes are used |
| DI | Manual wiring (a graph object), Koin, kotlin-inject | Who builds the graph on each platform, how Swift obtains objects, size of the graph |
| UI | Native Compose + SwiftUI over shared ViewModels, or Compose Multiplatform | Accessibility parity, iOS look and feel, team skills, what logic is shared |
| iOS framework export | `embedAndSign` direct framework, kotlin-cocoapods, SwiftPM / KMMBridge; static vs dynamic; SKIE / KMP-NativeCoroutines or none | How Xcode builds it (run-script phase), Swift ergonomics for suspend/Flow, CI impact |
| Serialization / networking | kotlinx.serialization, Ktor engines per platform, Codable on the Swift side | Engines in androidMain/iosMain, where DTOs live |
| Toolchain pins | `jvmTarget`, `compileSdk`, `android.suppressUnsupportedCompileSdk`, Kotlin/AGP versions | The concrete constraint that forced it (which dependency, which tool) and the condition to remove the pin |

For toolchain pins, always write the **exit condition** ("remove when AGP supports compileSdk 37") so the pin does not become permanent by accident.
