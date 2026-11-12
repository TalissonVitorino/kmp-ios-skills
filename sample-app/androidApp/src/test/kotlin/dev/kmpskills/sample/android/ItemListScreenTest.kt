package dev.kmpskills.sample.android

import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import dev.kmpskills.sample.android.theme.AppTheme
import dev.kmpskills.sample.model.Item
import dev.kmpskills.sample.ui.ItemListState
import org.junit.Assert.assertEquals
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner

@RunWith(RobolectricTestRunner::class)
class ItemListScreenTest {
    @get:Rule
    val compose = createComposeRule()

    private val items = listOf(
        Item("1", "Buy milk", done = false),
        Item("2", "Walk dog", done = true),
    )

    @Test
    fun loadingStateShowsLoadingIndicator() {
        compose.setContent { AppTheme { ItemListScreen(ItemListState(isLoading = true), onRetry = {}) } }

        compose.onNodeWithContentDescription("Loading items").assertIsDisplayed()
    }

    @Test
    fun errorStateShowsMessageAndRetryInvokesCallback() {
        var retries = 0
        compose.setContent {
            AppTheme { ItemListScreen(ItemListState(error = "No connection"), onRetry = { retries++ }) }
        }

        compose.onNodeWithText("No connection").assertIsDisplayed()
        compose.onNodeWithText("Retry").performClick()
        assertEquals(1, retries)
    }

    @Test
    fun successStateExposesPairedContentDescriptionPerItem() {
        compose.setContent { AppTheme { ItemListScreen(ItemListState(items = items), onRetry = {}) } }

        compose.onNodeWithContentDescription("Buy milk, not done").assertIsDisplayed()
        compose.onNodeWithContentDescription("Walk dog, done").assertIsDisplayed()
    }

    @Test
    fun successStateRendersInDarkTheme() {
        compose.setContent {
            AppTheme(darkTheme = true) { ItemListScreen(ItemListState(items = items), onRetry = {}) }
        }

        compose.onNodeWithContentDescription("Buy milk, not done").assertIsDisplayed()
    }
}
