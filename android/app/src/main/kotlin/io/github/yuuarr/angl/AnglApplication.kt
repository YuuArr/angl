package io.github.yuuarr.angl

import android.app.Application
import android.content.Intent
import android.os.Build
import android.os.Process
import java.io.PrintWriter
import java.io.StringWriter
import kotlin.system.exitProcess

/**
 * Menangkap crash di sisi Android dan menampilkan detailnya di
 * [CrashActivity], supaya penyebabnya bisa dilaporkan tanpa komputer.
 */
class AnglApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        if (isCrashProcess()) return
        val previous = Thread.getDefaultUncaughtExceptionHandler()
        Thread.setDefaultUncaughtExceptionHandler { thread, error ->
            try {
                startActivity(
                    Intent(this, CrashActivity::class.java)
                        .putExtra(CrashActivity.EXTRA_REPORT, report(thread, error))
                        .addFlags(
                            Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK,
                        ),
                )
            } catch (_: Exception) {
                previous?.uncaughtException(thread, error)
            }
            Process.killProcess(Process.myPid())
            exitProcess(10)
        }
    }

    private fun isCrashProcess(): Boolean =
        Build.VERSION.SDK_INT >= 28 && getProcessName().endsWith(":crash")

    private fun report(thread: Thread, error: Throwable): String {
        val trace = StringWriter().also { error.printStackTrace(PrintWriter(it)) }
        val info = packageManager.getPackageInfo(packageName, 0)
        return buildString {
            val code =
                if (Build.VERSION.SDK_INT >= 28) {
                    info.longVersionCode
                } else {
                    @Suppress("DEPRECATION")
                    info.versionCode.toLong()
                }
            appendLine("Angl ${info.versionName} ($code)")
            appendLine("Android ${Build.VERSION.RELEASE} (API ${Build.VERSION.SDK_INT})")
            appendLine("${Build.MANUFACTURER} ${Build.MODEL}")
            appendLine("Thread: ${thread.name}")
            appendLine()
            append(trace)
        }
    }
}
