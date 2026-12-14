package com.quivro.app

import android.app.Activity
import com.google.android.play.core.appupdate.AppUpdateInfo
import com.google.android.play.core.appupdate.AppUpdateManagerFactory
import com.google.android.play.core.appupdate.AppUpdateOptions
import com.google.android.play.core.install.InstallStateUpdatedListener
import com.google.android.play.core.install.model.AppUpdateType
import com.google.android.play.core.install.model.ActivityResult
import com.google.android.play.core.install.model.InstallStatus
import com.google.android.play.core.install.model.UpdateAvailability
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

class PlayUpdates(private val activity: Activity, messenger: BinaryMessenger) {
    private val manager = AppUpdateManagerFactory.create(activity)
    private val channel = MethodChannel(messenger, "quivro/updates")
    private var update: AppUpdateInfo? = null
    private var startReply: MethodChannel.Result? = null
    private val listener = InstallStateUpdatedListener { state ->
        channel.invokeMethod("state", snapshot(
            status(state.installStatus()), state.bytesDownloaded(), state.totalBytesToDownload(), update?.availableVersionCode(),
        ))
    }

    init {
        manager.registerListener(listener)
        channel.setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "check" -> manager.appUpdateInfo
                        .addOnSuccessListener { info ->
                            update = info
                            val current = status(info.installStatus()).takeUnless { it == "canceled" } ?: if (
                                    info.updateAvailability() == UpdateAvailability.UPDATE_AVAILABLE &&
                                    info.isUpdateTypeAllowed(AppUpdateType.FLEXIBLE)
                                ) "available" else "unavailable"
                            result.success(snapshot(current, info.bytesDownloaded(), info.totalBytesToDownload(), info.availableVersionCode()))
                        }
                        .addOnFailureListener { result.error("play_update", it.message, null) }
                    "start" -> {
                        val info = checkNotNull(update) { "Check for an update first" }
                        check(startReply == null) { "Update consent is already open" }
                        check(info.isUpdateTypeAllowed(AppUpdateType.FLEXIBLE)) { "Flexible update is unavailable" }
                        check(manager.startUpdateFlowForResult(
                            info, activity,
                            AppUpdateOptions.newBuilder(AppUpdateType.FLEXIBLE).build(),
                            7311,
                        )) { "Google Play could not start the update" }
                        startReply = result
                    }
                    "complete" -> manager.completeUpdate()
                        .addOnSuccessListener { result.success(null) }
                        .addOnFailureListener { result.error("play_update", it.message, null) }
                    else -> result.notImplemented()
                }
            } catch (error: Exception) {
                result.error("play_update", error.message, null)
            }
        }
    }

    private fun status(value: Int): String? = when (value) {
        InstallStatus.PENDING -> "pending"
        InstallStatus.DOWNLOADING -> "downloading"
        InstallStatus.DOWNLOADED -> "downloaded"
        InstallStatus.INSTALLING -> "installing"
        InstallStatus.FAILED -> "failed"
        InstallStatus.CANCELED -> "canceled"
        else -> null
    }

    private fun snapshot(status: String?, downloaded: Long, total: Long, versionCode: Int? = null) = mapOf(
        "status" to (status ?: "unavailable"),
        "downloaded" to downloaded,
        "total" to total,
        "versionCode" to versionCode,
    )

    fun activityResult(requestCode: Int, resultCode: Int) {
        if (requestCode != 7311) return
        val reply = startReply
        startReply = null
        if (resultCode == ActivityResult.RESULT_IN_APP_UPDATE_FAILED) {
            reply?.error("play_update", "Google Play could not start the update", null)
        } else {
            reply?.success(resultCode == Activity.RESULT_OK)
        }
    }

    fun close() {
        startReply?.error("play_update", "Update connection closed", null)
        startReply = null
        manager.unregisterListener(listener)
        channel.setMethodCallHandler(null)
    }
}
