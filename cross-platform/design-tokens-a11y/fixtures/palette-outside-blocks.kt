val Purple80 = Color(0xFFD0BCFF)
val Pink40 = Color(0xFF7D5260)
data class AppColorTokens(val background: Color)
val LightColorTokens = AppColorTokens(
    background = Color(0xFFFFFFFF),
    onBackground = Color(0xFF1B1B1F),
    primary = Color(0xFF3D5AFE),
)

val DarkColorTokens = AppColorTokens(
    background = Color(0xFF121212),
    onBackground = Color(0xFFE6E1E5),
    primary = Color(0xFF8C9EFF),
)
