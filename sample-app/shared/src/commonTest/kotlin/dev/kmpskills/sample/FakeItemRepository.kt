package dev.kmpskills.sample

import dev.kmpskills.sample.data.ItemRepository
import dev.kmpskills.sample.model.Item
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow

class FakeItemRepository : ItemRepository {
    private val cache = MutableStateFlow<List<Item>>(emptyList())

    /** What the next refresh() does: publish these items, or throw. */
    var nextRefresh: Result<List<Item>> = Result.success(emptyList())
    var refreshCalls = 0
        private set

    override fun items(): Flow<List<Item>> = cache

    override suspend fun refresh() {
        refreshCalls++
        cache.value = nextRefresh.getOrThrow()
    }
}
