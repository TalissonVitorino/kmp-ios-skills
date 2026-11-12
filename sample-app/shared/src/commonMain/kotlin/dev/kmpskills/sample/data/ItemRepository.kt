package dev.kmpskills.sample.data

import app.cash.sqldelight.coroutines.asFlow
import app.cash.sqldelight.coroutines.mapToList
import dev.kmpskills.sample.SampleDatabase
import dev.kmpskills.sample.model.Item
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.withContext

interface ItemRepository {
    /** The cached items; emits again whenever the cache changes. */
    fun items(): Flow<List<Item>>

    /** Fetches from the network and replaces the cache. Throws on failure, leaving the cache untouched. */
    suspend fun refresh()
}

class ItemRepositoryImpl(
    private val api: ItemApi,
    database: SampleDatabase,
) : ItemRepository {
    private val queries = database.itemQueries

    override fun items(): Flow<List<Item>> =
        queries.selectAll().asFlow().mapToList(Dispatchers.Default).map { rows ->
            rows.map { Item(id = it.id, title = it.title, done = it.done) }
        }

    override suspend fun refresh() {
        val fetched = api.fetchItems()
        withContext(Dispatchers.Default) {
            queries.transaction {
                queries.deleteAll()
                fetched.forEach { queries.insertItem(it.id, it.title, it.done) }
            }
        }
    }
}
