package com.nash.skyos.ui.component

import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color

/** Decorative room identities, not success/error feedback. HEX/geometry matches iOS. */
enum class SkydownAtmosphereWorld(val light: Color, val horizon: Float) {
    Home(Color(0xFF236FFF), .43f),
    Music(Color(0xFF753CFF), .57f),
    Video(Color(0xFFE46B37), .46f),
    Shop(Color(0xFFE5A32A), .64f),
    Intelligence(Color(0xFF00A9AF), .50f),
    Administration(Color(0xFF6D8BA6), .60f),
    Connection(Color(0xFF22C998), .54f),
    Identity(Color(0xFFC45D9A), .62f),
}

internal data class SkydownAtmospherePalette(
    val top: Color,
    val middle: Color,
    val floor: Color,
    val key: Color,
    val rim: Color,
)

internal fun SkydownAtmosphereWorld.palette(isDark: Boolean): SkydownAtmospherePalette =
    when (this) {
        SkydownAtmosphereWorld.Home -> if (isDark) {
            SkydownAtmospherePalette(Color(0xFF0C1119), Color(0xFF1C2B40), Color(0xFF070A10), Color(0xFF236FFF), Color(0xFFBF9A6F))
        } else {
            SkydownAtmospherePalette(Color(0xFFE8EAF0), Color(0xFFF7F7F5), Color(0xFFDBDFE6), Color(0xFF2C66B5), Color(0xFFB79A7F))
        }
        SkydownAtmosphereWorld.Music -> if (isDark) {
            SkydownAtmospherePalette(Color(0xFF111018), Color(0xFF2B2435), Color(0xFF090A0F), Color(0xFF753CFF), Color(0xFFA68AA4))
        } else {
            SkydownAtmospherePalette(Color(0xFFE9E6EC), Color(0xFFF8F6F8), Color(0xFFDDD8E3), Color(0xFF6A50B7), Color(0xFF9A7C96))
        }
        SkydownAtmosphereWorld.Video -> if (isDark) {
            SkydownAtmospherePalette(Color(0xFF191211), Color(0xFF382925), Color(0xFF0D0B0B), Color(0xFFE46B37), Color(0xFFA58279))
        } else {
            SkydownAtmospherePalette(Color(0xFFEFE9E4), Color(0xFFFAF7F4), Color(0xFFE3DCD5), Color(0xFFAB593B), Color(0xFF977D77))
        }
        SkydownAtmosphereWorld.Shop -> if (isDark) {
            SkydownAtmospherePalette(Color(0xFF191711), Color(0xFF332D20), Color(0xFF0D0C09), Color(0xFFE5A32A), Color(0xFFA89570))
        } else {
            SkydownAtmospherePalette(Color(0xFFEFECE5), Color(0xFFFAF8F2), Color(0xFFE2DDD0), Color(0xFFAD7E2D), Color(0xFF94856B))
        }
        SkydownAtmosphereWorld.Intelligence -> if (isDark) {
            SkydownAtmospherePalette(Color(0xFF0E171B), Color(0xFF233239), Color(0xFF080D10), Color(0xFF00A9AF), Color(0xFF8B9FA9))
        } else {
            SkydownAtmospherePalette(Color(0xFFE7EDEE), Color(0xFFF7FAF9), Color(0xFFD6E0E2), Color(0xFF267F88), Color(0xFF7B929C))
        }
        SkydownAtmosphereWorld.Administration -> if (isDark) {
            SkydownAtmospherePalette(Color(0xFF121820), Color(0xFF29333D), Color(0xFF0A1017), Color(0xFF6D8BA6), Color(0xFF8B99AB))
        } else {
            SkydownAtmospherePalette(Color(0xFFE8ECF0), Color(0xFFF7F8FA), Color(0xFFDCE2E8), Color(0xFF607D98), Color(0xFF7C8899))
        }
        SkydownAtmosphereWorld.Connection -> if (isDark) {
            SkydownAtmospherePalette(Color(0xFF101A17), Color(0xFF25382F), Color(0xFF090F0C), Color(0xFF22C998), Color(0xFF8DA69D))
        } else {
            SkydownAtmospherePalette(Color(0xFFE8EFEB), Color(0xFFF7FAF7), Color(0xFFD8E1DB), Color(0xFF267A5E), Color(0xFF7B9587))
        }
        SkydownAtmosphereWorld.Identity -> if (isDark) {
            SkydownAtmospherePalette(Color(0xFF1A141B), Color(0xFF352A34), Color(0xFF0E0B10), Color(0xFFC45D9A), Color(0xFFA397AB))
        } else {
            SkydownAtmospherePalette(Color(0xFFEEE8EC), Color(0xFFFBF7FA), Color(0xFFE0D8DE), Color(0xFF985575), Color(0xFF8F818E))
        }
    }

internal data class SkydownAtmosphereGeometry(
    val keySource: Offset,
    val rimSource: Offset,
    val keySpread: Float,
    val rimSpread: Float,
)

internal val SkydownAtmosphereWorld.roomGeometry: SkydownAtmosphereGeometry get() = when (this) {
    SkydownAtmosphereWorld.Home -> SkydownAtmosphereGeometry(Offset(.16f, .20f), Offset(.90f, .42f), 1.02f, .74f)
    SkydownAtmosphereWorld.Music -> SkydownAtmosphereGeometry(Offset(.91f, .12f), Offset(.08f, .48f), .82f, .62f)
    SkydownAtmosphereWorld.Video -> SkydownAtmosphereGeometry(Offset(.10f, .10f), Offset(.94f, .39f), .88f, .64f)
    SkydownAtmosphereWorld.Shop -> SkydownAtmosphereGeometry(Offset(.48f, .10f), Offset(.08f, .60f), .90f, .70f)
    SkydownAtmosphereWorld.Intelligence -> SkydownAtmosphereGeometry(Offset(.74f, .24f), Offset(.08f, .56f), .68f, .62f)
    SkydownAtmosphereWorld.Administration -> SkydownAtmosphereGeometry(Offset(.38f, .12f), Offset(.94f, .48f), 1.08f, .78f)
    SkydownAtmosphereWorld.Connection -> SkydownAtmosphereGeometry(Offset(.12f, .26f), Offset(.90f, .50f), .76f, .72f)
    SkydownAtmosphereWorld.Identity -> SkydownAtmosphereGeometry(Offset(.66f, .14f), Offset(.10f, .54f), .84f, .68f)
}

internal val SkydownAtmosphereWorld.lightIntensity: Float
    get() = if (this == SkydownAtmosphereWorld.Administration) .62f else 1f

/** The opaque three-plane base carries the identity; lights add spatial contrast. */
internal object SkydownAtmosphereLighting {
    const val darkKeyAlpha = .58f
    const val lightKeyAlpha = .34f
    const val darkRimAlpha = .32f
    const val lightRimAlpha = .16f
    const val darkArchitectureAlpha = .14f
    const val lightArchitectureAlpha = .08f
    const val darkHorizonAlpha = .20f
    const val lightHorizonAlpha = .14f
    const val darkForegroundAlpha = .58f
    const val lightForegroundAlpha = .32f
    const val horizonBandFraction = .14f
    const val darkPerspectiveAlpha = .34f
    const val lightPerspectiveAlpha = .18f
}
