package dev.kmpskills.sample.android

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.Button
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import dev.kmpskills.sample.android.theme.LocalColorTokens
import dev.kmpskills.sample.model.Item
import dev.kmpskills.sample.ui.ItemListState
import dev.kmpskills.sample.ui.ItemListViewModel

/**
 * Accessibility labels. The text is mirrored 1:1 by the SwiftUI accessibilityLabel values in
 * iosApp/iosApp/ItemListView.swift; keep the two files in sync.
 */
const val LOADING_LABEL = "Loading items"
const val RETRY_LABEL = "Retry"

fun itemLabel(item: Item): String = "${item.title}, ${if (item.done) "done" else "not done"}"

@Composable
fun ItemListRoute(viewModel: ItemListViewModel) {
    val state by viewModel.state.collectAsStateWithLifecycle()
    ItemListScreen(state = state, onRetry = viewModel::retry)
}

@Composable
fun ItemListScreen(state: ItemListState, onRetry: () -> Unit) {
    val tokens = LocalColorTokens.current
    val error = state.error
    Box(Modifier.fillMaxSize().padding(16.dp), contentAlignment = Alignment.Center) {
        when {
            state.isLoading -> CircularProgressIndicator(
                color = tokens.primary,
                modifier = Modifier.semantics { contentDescription = LOADING_LABEL },
            )
            error != null -> Column(
                verticalArrangement = Arrangement.spacedBy(12.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
            ) {
                Text(error, color = tokens.error)
                Button(onClick = onRetry) { Text(RETRY_LABEL) }
            }
            else -> LazyColumn(Modifier.fillMaxSize(), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                items(state.items, key = { it.id }) { item -> ItemRow(item) }
            }
        }
    }
}

@Composable
private fun ItemRow(item: Item) {
    val tokens = LocalColorTokens.current
    Row(
        Modifier
            .fillMaxWidth()
            .semantics(mergeDescendants = true) { contentDescription = itemLabel(item) },
        horizontalArrangement = Arrangement.SpaceBetween,
    ) {
        Text(item.title, color = tokens.onBackground)
        Text(if (item.done) "✓" else "", color = tokens.done)
    }
}
