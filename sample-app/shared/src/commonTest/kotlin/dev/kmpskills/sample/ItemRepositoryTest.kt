package dev.kmpskills.sample

import app.cash.turbine.test
import dev.kmpskills.sample.data.ItemRepository
import dev.kmpskills.sample.data.ItemRepositoryImpl
import dev.kmpskills.sample.model.Item
import kotlinx.coroutines.test.runTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith

class ItemRepositoryTest {

    private val api = FakeItemApi()
    private val repository: ItemRepository =
        ItemRepositoryImpl(api, SampleDatabase(createInMemoryDriver()))

    private val first = Item(id = "1", title = "Write tests", done = true)
    private val second = Item(id = "2", title = "Ship it", done = false)

    @Test
    fun itemsStartsEmptyBeforeAnyRefresh() = runTest {
        repository.items().test {
            assertEquals(emptyList(), awaitItem())
        }
    }

    @Test
    fun refreshPopulatesTheCache() = runTest {
        api.result = Result.success(listOf(first, second))

        repository.items().test {
            assertEquals(emptyList(), awaitItem())
            repository.refresh()
            assertEquals(listOf(first, second), awaitItem())
        }
    }

    @Test
    fun refreshReplacesStaleCachedItems() = runTest {
        api.result = Result.success(listOf(first, second))
        repository.refresh()

        api.result = Result.success(listOf(second.copy(done = true)))
        repository.refresh()

        repository.items().test {
            assertEquals(listOf(second.copy(done = true)), awaitItem())
        }
    }

    @Test
    fun networkErrorIsRethrownAndKeepsTheCache() = runTest {
        api.result = Result.success(listOf(first))
        repository.refresh()

        api.result = Result.failure(IllegalStateException("offline"))
        val error = assertFailsWith<IllegalStateException> { repository.refresh() }

        assertEquals("offline", error.message)
        repository.items().test {
            assertEquals(listOf(first), awaitItem())
        }
    }
}
