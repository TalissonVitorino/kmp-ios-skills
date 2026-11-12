package dev.kmpskills.sample.android.theme

import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.graphics.Color

/**
 * Color tokens. The token names (background, onBackground, primary, error, done) and their
 * hex values are mirrored 1:1 in iosApp/iosApp/Theme.swift; keep the two files in sync.
 */
data class AppColorTokens(
    val background: Color,
    val onBackground: Color,
    val primary: Color,
    val error: Color,
    val done: Color,
)

val LightColorTokens = AppColorTokens(
    background = Color(0xFFFFFFFF),
    onBackground = Color(0xFF1B1B1F),
    primary = Color(0xFF3D5AFE),
    error = Color(0xFFB3261E),
    done = Color(0xFF2E7D32),
)

val DarkColorTokens = AppColorTokens(
    background = Color(0xFF121212),
    onBackground = Color(0xFFE6E1E5),
    primary = Color(0xFF8C9EFF),
    error = Color(0xFFF2B8B5),
    done = Color(0xFF81C784),
)

val LocalColorTokens = staticCompositionLocalOf { LightColorTokens }

@Composable
fun AppTheme(darkTheme: Boolean = isSystemInDarkTheme(), content: @Composable () -> Unit) {
    val tokens = if (darkTheme) DarkColorTokens else LightColorTokens
    val scheme = if (darkTheme) {
        darkColorScheme(
            primary = tokens.primary,
            background = tokens.background,
            onBackground = tokens.onBackground,
            error = tokens.error,
        )
    } else {
        lightColorScheme(
            primary = tokens.primary,
            background = tokens.background,
            onBackground = tokens.onBackground,
            error = tokens.error,
        )
    }
    CompositionLocalProvider(LocalColorTokens provides tokens) {
        MaterialTheme(colorScheme = scheme, content = content)
    }
}
