package dev.kmpskills.sample.ui

import dev.kmpskills.sample.data.ItemRepository
import dev.kmpskills.sample.model.Item
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

data class ItemListState(
    val items: List<Item> = emptyList(),
    val isLoading: Boolean = false,
    val error: String? = null,
)

class ItemListViewModel(
    private val repository: ItemRepository,
    private val scope: CoroutineScope = CoroutineScope(SupervisorJob() + Dispatchers.Default),
) {
    private val _state = MutableStateFlow(ItemListState(isLoading = true))
    val state: StateFlow<ItemListState> = _state.asStateFlow()

    init {
        scope.launch {
            repository.items().collect { items -> _state.update { it.copy(items = items) } }
        }
        scope.launch { load() }
    }

    fun retry() {
        _state.update { it.copy(isLoading = true, error = null) }
        scope.launch { load() }
    }

    /** Stops all work started by this view model. Call when the screen goes away. */
    fun clear() = scope.cancel()

    private suspend fun load() {
        try {
            repository.refresh()
            // Read the refreshed cache and clear the loading flag in one update, so the UI
            // never shows "not loading, but empty" before the cache emission catches up.
            val fresh = repository.items().first()
            _state.update { it.copy(items = fresh, isLoading = false, error = null) }
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            _state.update { it.copy(isLoading = false, error = e.message ?: "Unknown error") }
        }
    }
}
