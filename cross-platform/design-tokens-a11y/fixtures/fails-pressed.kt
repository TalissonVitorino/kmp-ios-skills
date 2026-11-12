data class AppColorTokens(val background: Color)
val LightColorTokens = AppColorTokens(
    background = Color(0xFFFFFFFF),
    onBackground = Color(0xFF1B1B1F),
    primary = Color(0xFF3D5AFE),
    primaryPressed = Color(0xFF2A3FC0),
)

val DarkColorTokens = AppColorTokens(
    background = Color(0xFF121212),
    onBackground = Color(0xFFE6E1E5),
    primary = Color(0xFF8C9EFF),
    primaryPressed = Color(0xFF3D5AFE),
)
