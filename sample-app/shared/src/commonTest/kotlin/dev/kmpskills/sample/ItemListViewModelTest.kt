package dev.kmpskills.sample

import app.cash.turbine.ReceiveTurbine
import app.cash.turbine.test
import dev.kmpskills.sample.model.Item
import dev.kmpskills.sample.ui.ItemListState
import dev.kmpskills.sample.ui.ItemListViewModel
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.runTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull
import kotlin.test.assertTrue

class ItemListViewModelTest {

    private val repository = FakeItemRepository()
    private val item = Item(id = "1", title = "Write tests", done = false)

    private fun TestScope.viewModel() = ItemListViewModel(repository, backgroundScope)

    private suspend fun ReceiveTurbine<ItemListState>.awaitSettled(): ItemListState {
        var state = awaitItem()
        while (state.isLoading) state = awaitItem()
        return state
    }

    @Test
    fun movesFromLoadingToLoaded() = runTest {
        repository.nextRefresh = Result.success(listOf(item))

        viewModel().state.test {
            val initial = awaitItem()
            assertTrue(initial.isLoading)
            assertEquals(emptyList(), initial.items)

            val loaded = awaitSettled()
            assertEquals(listOf(item), loaded.items)
            assertNull(loaded.error)
        }
    }

    @Test
    fun exposesAnErrorWhenTheRefreshFails() = runTest {
        repository.nextRefresh = Result.failure(IllegalStateException("offline"))

        viewModel().state.test {
            val failed = awaitSettled()
            assertEquals("offline", failed.error)
            assertEquals(emptyList(), failed.items)
        }
    }

    @Test
    fun retryAfterErrorLoadsTheItemsAndClearsTheError() = runTest {
        repository.nextRefresh = Result.failure(IllegalStateException("offline"))
        val viewModel = viewModel()

        viewModel.state.test {
            assertEquals("offline", awaitSettled().error)

            repository.nextRefresh = Result.success(listOf(item))
            viewModel.retry()

            val retrying = awaitItem()
            assertTrue(retrying.isLoading)
            assertNull(retrying.error)

            val loaded = awaitSettled()
            assertEquals(listOf(item), loaded.items)
            assertNull(loaded.error)
        }
        assertEquals(2, repository.refreshCalls)
    }
}
