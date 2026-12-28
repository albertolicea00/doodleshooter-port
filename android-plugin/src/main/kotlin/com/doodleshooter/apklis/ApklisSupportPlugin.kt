package com.doodleshooter.apklis

import android.app.Activity
import android.app.Application
import android.content.Context
import android.content.pm.PackageManager
import android.net.ConnectivityManager
import android.os.Bundle
import cu.uci.android.apklis_license_validator.ApklisLicenseValidator
import cu.uci.android.apklis_license_validator.QrDialogActivity
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch
import kotlinx.coroutines.suspendCancellableCoroutine
import kotlinx.coroutines.withTimeoutOrNull
import org.godotengine.godot.Godot
import org.godotengine.godot.plugin.GodotPlugin
import org.godotengine.godot.plugin.SignalInfo
import org.godotengine.godot.plugin.UsedByGodot
import kotlin.coroutines.resume

private const val APKLIS_PACKAGE = "cu.uci.android.apklis"
private const val PURCHASE_TIMEOUT_MILLIS = 10 * 60_000L
private const val FINISHED_SIGNAL = "contribution_finished"

/**
 * Voluntary contributions, sold as one-day Apklis licenses. They unlock nothing, so the game
 * never checks them. Bundled only in the Apklis export.
 */
class ApklisSupportPlugin(godot: Godot) : GodotPlugin(godot) {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)

    override fun getPluginName() = "ApklisSupport"

    override fun getPluginSignals() = setOf(SignalInfo(FINISHED_SIGNAL, String::class.java))

    @UsedByGodot
    fun contribute(licenseUuid: String) {
        scope.launch { emitSignal(FINISHED_SIGNAL, purchase(licenseUuid)) }
    }

    private suspend fun purchase(licenseUuid: String): String {
        val application = activity?.application ?: return SupportResult.FAILED
        try {
            application.packageManager.getPackageInfo(APKLIS_PACKAGE, 0)
        } catch (_: PackageManager.NameNotFoundException) {
            return SupportResult.APKLIS_MISSING
        }
        // Not requiring a validated network: Cuban national-only data may not pass that check.
        if (application.getSystemService(ConnectivityManager::class.java).activeNetwork == null) {
            return SupportResult.OFFLINE
        }

        val qrWatcher = QrWatcher()
        application.registerActivityLifecycleCallbacks(qrWatcher)
        try {
            val response = withTimeoutOrNull(PURCHASE_TIMEOUT_MILLIS) { requestLicense(application, licenseUuid) }
            return interpretPurchase(response, qrWatcher.shown)
        } finally {
            application.unregisterActivityLifecycleCallbacks(qrWatcher)
        }
    }

    private suspend fun requestLicense(context: Context, licenseUuid: String): Map<String, Any>? =
        suspendCancellableCoroutine { continuation ->
            fun finish(response: Map<String, Any>?) {
                if (continuation.isActive) continuation.resume(response)
            }
            val callback = object : ApklisLicenseValidator.LicenseCallback {
                override fun onSuccess(response: Map<String, Any>) = finish(response)
                override fun onError(error: ApklisLicenseValidator.LicenseError) = finish(null)
            }
            try {
                ApklisLicenseValidator().purchaseLicense(context, licenseUuid, callback)
            } catch (_: Exception) {
                finish(null)
            }
        }
}

private class QrWatcher : Application.ActivityLifecycleCallbacks {
    @Volatile
    var shown = false
        private set

    override fun onActivityCreated(activity: Activity, savedInstanceState: Bundle?) {
        if (activity is QrDialogActivity) shown = true
    }

    override fun onActivityStarted(activity: Activity) = Unit
    override fun onActivityResumed(activity: Activity) = Unit
    override fun onActivityPaused(activity: Activity) = Unit
    override fun onActivityStopped(activity: Activity) = Unit
    override fun onActivitySaveInstanceState(activity: Activity, outState: Bundle) = Unit
    override fun onActivityDestroyed(activity: Activity) = Unit
}
