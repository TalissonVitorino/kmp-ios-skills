package dev.kmpskills.sample.android

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import dev.kmpskills.sample.android.theme.AppTheme

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val viewModel = (application as SampleApplication).itemListViewModel
        setContent { AppTheme { ItemListRoute(viewModel) } }
    }
}
