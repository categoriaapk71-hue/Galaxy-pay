package br.galaxypay.app.ui.theme

import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Shapes
import androidx.compose.material3.Typography
import androidx.compose.material3.darkColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

// Identidade Galaxy Pay: espaço profundo, ciano e dourado.
// Nada de roxo nem marca de outro banco.
val EspacoProfundo = Color(0xFF04081A)
val EspacoCard = Color(0xFF0E1730)
val EspacoCardClaro = Color(0xFF16224A)
val CianoGalaxy = Color(0xFF22D3EE)
val DouradoGalaxy = Color(0xFFF5C451)
val TextoPrincipal = Color(0xFFF4F7FF)
val TextoSecundario = Color(0xFFA8B3CF)
val VerdeOk = Color(0xFF34D399)
val VermelhoAlerta = Color(0xFFF87171)

private val GalaxyColors = darkColorScheme(
    primary = CianoGalaxy,
    onPrimary = EspacoProfundo,
    secondary = DouradoGalaxy,
    onSecondary = EspacoProfundo,
    background = EspacoProfundo,
    onBackground = TextoPrincipal,
    surface = EspacoCard,
    onSurface = TextoPrincipal,
    surfaceVariant = EspacoCardClaro,
    onSurfaceVariant = TextoSecundario,
    error = VermelhoAlerta
)

private val GalaxyTypography = Typography(
    headlineMedium = TextStyle(
        fontFamily = FontFamily.SansSerif,
        fontWeight = FontWeight.Bold,
        fontSize = 28.sp
    ),
    titleLarge = TextStyle(
        fontFamily = FontFamily.SansSerif,
        fontWeight = FontWeight.Bold,
        fontSize = 22.sp
    ),
    titleMedium = TextStyle(
        fontFamily = FontFamily.SansSerif,
        fontWeight = FontWeight.SemiBold,
        fontSize = 18.sp
    ),
    bodyLarge = TextStyle(fontFamily = FontFamily.SansSerif, fontSize = 16.sp),
    bodyMedium = TextStyle(fontFamily = FontFamily.SansSerif, fontSize = 14.sp),
    labelMedium = TextStyle(
        fontFamily = FontFamily.SansSerif,
        fontWeight = FontWeight.Medium,
        fontSize = 13.sp
    )
)

private val GalaxyShapes = Shapes(
    small = RoundedCornerShape(10.dp),
    medium = RoundedCornerShape(16.dp),
    large = RoundedCornerShape(24.dp)
)

@Composable
fun GalaxyPayTheme(content: @Composable () -> Unit) {
    MaterialTheme(
        colorScheme = GalaxyColors,
        typography = GalaxyTypography,
        shapes = GalaxyShapes,
        content = content
    )
}
