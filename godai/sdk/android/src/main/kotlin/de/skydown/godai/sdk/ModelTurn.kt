package de.skydown.godai.sdk

import de.skydown.godai.sdk.Godai.Budget
import android.app.ActivityManager
import android.content.Context
import android.os.Build
import android.os.ParcelFileDescriptor
import android.os.PowerManager
import android.system.ErrnoException
import android.system.Os
import android.system.OsConstants
import java.io.File
import java.io.IOException
import java.security.MessageDigest

internal fun Godai.Model.fits(context: Context) = deviceBudget(context) == Budget.READY

internal fun Godai.Model.deviceBudget(context: Context): Budget {
    val manager = context.getSystemService(ActivityManager::class.java) ?: return Budget.UNAVAILABLE
    val power = context.getSystemService(PowerManager::class.java) ?: return Budget.UNAVAILABLE
    val ram = ActivityManager.MemoryInfo().also { manager.getMemoryInfo(it) }
    val thermal = if (Build.VERSION.SDK_INT >= 29) power.currentThermalStatus else null
    if (thermal != null && thermal >= PowerManager.THERMAL_STATUS_CRITICAL) return Budget.THERMAL
    if (manager.isLowRamDevice || ram.totalMem < 3_500_000_000L) return Budget.HARDWARE
    if (ram.lowMemory || ram.availMem < 1_200_000_000L) return Budget.MEMORY
    if (this == Godai.Model.CHI) return Budget.READY
    val cores = Runtime.getRuntime().availableProcessors()
    if (power.isPowerSaveMode) return Budget.POWER
    if (thermal != null && thermal >= PowerManager.THERMAL_STATUS_MODERATE) return Budget.THERMAL
    if (ram.totalMem < 5_000_000_000L || cores < 4) return Budget.HARDWARE
    if (ram.availMem < 1_900_000_000L) return Budget.MEMORY
    if (this == Godai.Model.KA) return Budget.READY
    if (thermal == null) return Budget.UNAVAILABLE
    if (thermal != PowerManager.THERMAL_STATUS_NONE) return Budget.THERMAL
    if (ram.totalMem < 7_000_000_000L || cores < 6) return Budget.HARDWARE
    if (ram.availMem < 3_600_000_000L) return Budget.MEMORY
    return Budget.READY
}

internal fun <T> withWeights(context: Context, model: Godai.Model, name: String, block: (Int) -> T): T? {
    if (!model.fits(context)) return null
    val folder = File(context.noBackupFilesDir, "godai")
    return try {
        if (folder.canonicalFile != folder.absoluteFile) return null
        val raw = Os.open(File(folder, name).path, OsConstants.O_RDONLY or OsConstants.O_CLOEXEC or
            OsConstants.O_NOFOLLOW or OsConstants.O_NONBLOCK, 0)
        try {
            ParcelFileDescriptor.dup(raw).use { block(it.fd) }
        } finally { Os.close(raw) }
    } catch (_: ErrnoException) { null } catch (_: IOException) { null } catch (_: SecurityException) { null }
}

internal class ModelTurn(private val context: Context, private val model: Godai.Model,
                         private val token: Godai.Cancellation) {
    var text = ""
        private set
    fun cancelled(): Boolean = token.cancelled || Thread.currentThread().isInterrupted
    fun verify(fd: Int, expected: String): Boolean {
        val hash = MessageDigest.getInstance("SHA-256")
        val block = ByteArray(262144)
        return try {
            ParcelFileDescriptor.AutoCloseInputStream(ParcelFileDescriptor.fromFd(fd)).use { stream ->
                var offset = 0L
                while (!cancelled()) {
                    val n = Os.pread(stream.fd, block, 0, block.size, offset)
                    if (n == 0) break
                    if (n < 0) return false
                    hash.update(block, 0, n)
                    offset += n
                }
            }
            !cancelled() && hash.digest().joinToString("") { (it.toInt() and 255).toString(16).padStart(2, '0') } == expected &&
                model.fits(context)
        } catch (_: IOException) { false } catch (_: ErrnoException) { false }
    }
    fun accept(bytes: ByteArray): Boolean {
        if (cancelled()) return false
        return try {
            text = bytes.decodeToString(throwOnInvalidSequence = true)
            true
        } catch (_: java.nio.charset.CharacterCodingException) { false }
    }
}
