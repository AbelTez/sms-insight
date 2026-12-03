package com.smsinsight.sms_insight

import android.Manifest
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import com.smsinsight.sms_insight.sms.SmsStagingStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Hosts the Flutter UI and serves the SMS ingestion channel.
 *
 * The channel is intentionally thin: report whether messages can be received,
 * ask for permission, hand over what the receiver staged, and forget what the
 * app confirms it has stored. Parsing, validation and storage all live in
 * Dart, where they are covered by tests.
 */
class MainActivity : FlutterActivity() {

    /** Held while the permission dialog is up, answered in the callback. */
    private var pendingPermissionResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getIngestionCapability" -> result.success(capability())

                "requestPermission" -> requestSmsPermission(result)

                "getPendingMessages" -> {
                    if (hasPermission()) {
                        result.success(withStore { it.pending() })
                    } else {
                        // Without permission there is nothing legitimate to
                        // hand over, and the app should not act on a queue it
                        // is no longer allowed to fill.
                        result.success(emptyList<Map<String, Any?>>())
                    }
                }

                "dialUssd" -> {
                    val code = call.argument<String>("code")
                    if (code.isNullOrBlank()) {
                        result.error("invalid_code", "No code was given.", null)
                    } else {
                        result.success(dialUssd(code))
                    }
                }

                "markMessagesImported" -> {
                    val ids = call.argument<List<String>>("stagingIds").orEmpty()
                    withStore { it.markImported(ids) }
                    result.success(null)
                }

                else -> result.notImplemented()
            }
        }
    }

    /**
     * Dials a service code such as *804#.
     *
     * The reply is not read here. Ethio Telecom answers by SMS, which
     * arrives through the receiver from an address the app can verify, so
     * reading the USSD dialog's own text would be a second and weaker path
     * to the same figures.
     */
    private fun dialUssd(code: String): String {
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.CALL_PHONE) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            ActivityCompat.requestPermissions(
                this,
                arrayOf(Manifest.permission.CALL_PHONE),
                CALL_REQUEST_CODE
            )
            return "permissionRequired"
        }

        return try {
            // The hash has to be encoded, or the dialer treats the code as
            // ending at the "#" and nothing is sent.
            val uri = Uri.parse("tel:" + Uri.encode(code))
            startActivity(Intent(Intent.ACTION_CALL, uri))
            "dialled"
        } catch (error: Exception) {
            "failed"
        }
    }

    private fun <T> withStore(block: (SmsStagingStore) -> T): T {
        val store = SmsStagingStore(this)
        try {
            return block(store)
        } finally {
            store.close()
        }
    }

    private fun hasPermission(): Boolean =
        ContextCompat.checkSelfPermission(this, Manifest.permission.RECEIVE_SMS) ==
            PackageManager.PERMISSION_GRANTED

    /**
     * Distinguishing "not asked yet" from "denied for good" needs a record of
     * having asked: Android reports both as "no rationale to show".
     */
    private fun capability(): String = when {
        hasPermission() -> ACTIVE
        hasAskedBefore() &&
            !ActivityCompat.shouldShowRequestPermissionRationale(
                this,
                Manifest.permission.RECEIVE_SMS
            ) -> PERMANENTLY_DENIED
        else -> PERMISSION_REQUIRED
    }

    private fun requestSmsPermission(result: MethodChannel.Result) {
        if (hasPermission()) {
            result.success(ACTIVE)
            return
        }

        if (pendingPermissionResult != null) {
            // A dialog is already up; answering twice would break the channel.
            result.error(
                "request_in_progress",
                "A permission request is already in progress.",
                null
            )
            return
        }

        pendingPermissionResult = result
        rememberAsked()
        ActivityCompat.requestPermissions(
            this,
            arrayOf(Manifest.permission.RECEIVE_SMS),
            PERMISSION_REQUEST_CODE
        )
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != PERMISSION_REQUEST_CODE) return

        val result = pendingPermissionResult ?: return
        pendingPermissionResult = null
        result.success(capability())
    }

    private fun preferences() =
        getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE)

    private fun hasAskedBefore(): Boolean =
        preferences().getBoolean(KEY_ASKED, false)

    private fun rememberAsked() =
        preferences().edit().putBoolean(KEY_ASKED, true).apply()

    private companion object {
        const val CHANNEL = "com.smsinsight.sms_insight/sms.v1"
        const val PERMISSION_REQUEST_CODE = 4821
        const val CALL_REQUEST_CODE = 4822
        const val PREFERENCES = "sms_insight_ingestion"
        const val KEY_ASKED = "asked_for_receive_sms"

        // These strings are the channel contract; Dart parses them by name.
        const val ACTIVE = "active"
        const val PERMISSION_REQUIRED = "permissionRequired"
        const val PERMANENTLY_DENIED = "permissionPermanentlyDenied"
    }
}
