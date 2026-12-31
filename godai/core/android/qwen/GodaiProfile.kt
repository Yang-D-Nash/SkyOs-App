package godai.local

import android.app.ActivityManager
import android.content.Context
import android.os.Build
import android.os.PowerManager

/** Selection is ephemeral. Never persist hardware data or tie capability to an account. */
internal enum class GodaiProfile(val output: Int, val threads: Int, val intervalMs: Long) {
    Lite(192, 2, 100),
    Standard(384, 3, 50),
    Advanced(768, 4, 40);

    companion object {
        fun current(context: Context): GodaiProfile? {
            val manager = context.getSystemService(ActivityManager::class.java) ?: return null
            val ram = ActivityManager.MemoryInfo().also(manager::getMemoryInfo)
            val power = context.getSystemService(PowerManager::class.java) ?: return null
            val thermal = if (Build.VERSION.SDK_INT >= 29) power.currentThermalStatus else null
            if (manager.isLowRamDevice || ram.lowMemory || ram.totalMem < 3_500_000_000L ||
                ram.availMem < 1_200_000_000L || (thermal != null && thermal >= PowerManager.THERMAL_STATUS_CRITICAL)
            ) return null
            val cores = Runtime.getRuntime().availableProcessors()
            return when {
                power.isPowerSaveMode || (thermal != null && thermal >= PowerManager.THERMAL_STATUS_MODERATE) -> Lite
                ram.totalMem < 5_000_000_000L || ram.availMem < 1_800_000_000L || cores < 4 -> Lite
                ram.totalMem >= 7_000_000_000L && ram.availMem >= 3_000_000_000L &&
                    cores >= 6 && thermal == PowerManager.THERMAL_STATUS_NONE -> Advanced
                else -> Standard
            }
        }
    }
}
