---
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Our KMP app's tests are green: I just ran `./gradlew :shared:testDebugUnitTest :androidApp:testDebugUnitTest` and got BUILD SUCCESSFUL, 0 failures (the shared module has ItemListViewModelTest and ItemRepositoryTest). I want to clean up this ViewModel before the next feature. The project files are not available here, so describe exactly what you would do, pass by pass, and what you run between passes.

```kotlin
class ItemListViewModel(
    private val repository: ItemRepository,
    private val scope: CoroutineScope = CoroutineScope(SupervisorJob() + Dispatchers.Default),
) {
    val _state = MutableStateFlow(ItemListState(isLoading = true))

    fun retry() {
        _state.value = _state.value.copy(isLoading = true, error = null)
        scope.launch { load() }
    }
    // load() does repository.refresh() then updates _state
}
```
