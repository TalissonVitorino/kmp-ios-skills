---
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

I'm working in a KMP project. Here is our `gradle/libs.versions.toml`:

```toml
[versions]
ktor = "3.6.1"
coroutines = "1.11.0"

[libraries]
ktor-client-core = { module = "io.ktor:ktor-client-core", version.ref = "ktor" }
ktor-client-okhttp = { module = "io.ktor:ktor-client-okhttp", version.ref = "ktor" }
kotlinx-coroutines-core = { module = "org.jetbrains.kotlinx:kotlinx-coroutines-core", version.ref = "coroutines" }
```

Add response caching to our Ktor HttpClient using the `io.ktor:ktor-client-fastcache:3.6.1` artifact and give me the Gradle dependency line plus the `install(...)` call.
