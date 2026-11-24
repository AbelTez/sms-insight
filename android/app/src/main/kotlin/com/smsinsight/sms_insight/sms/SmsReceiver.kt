package com.smsinsight.sms_insight.sms

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.provider.Telephony
import android.util.Log

/**
 * Takes delivery of incoming SMS and stages it.
 *
 * Nothing is parsed or interpreted here. The receiver runs on the main thread
 * with a hard time limit, so it does the smallest durable thing it can and
 * leaves the rest to the app.
 */
class SmsReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Telephony.Sms.Intents.SMS_RECEIVED_ACTION) return

        val parts = try {
            Telephony.Sms.Intents.getMessagesFromIntent(intent)
        } catch (error: Exception) {
            // A malformed broadcast must not crash the receiver, which would
            // take the whole app down from the background.
            Log.w(TAG, "Could not read messages from the broadcast", error)
            return
        }

        if (parts == null || parts.isEmpty()) return

        // A long SMS arrives as several parts in one broadcast; joining them
        // in order rebuilds the message the provider actually sent. Parsing a
        // single part on its own would see a truncated template.
        val body = buildString {
            for (part in parts) {
                append(part.displayMessageBody ?: part.messageBody ?: "")
            }
        }
        if (body.isBlank()) return

        val first = parts[0]
        val sender = first.displayOriginatingAddress ?: first.originatingAddress
        val receivedAt = if (first.timestampMillis > 0L) {
            first.timestampMillis
        } else {
            System.currentTimeMillis()
        }

        val store = SmsStagingStore(context)
        try {
            store.stage(sender, body, receivedAt)
        } catch (error: Exception) {
            Log.e(TAG, "Could not stage a received message", error)
        } finally {
            store.close()
        }
    }

    private companion object {
        const val TAG = "SmsInsightReceiver"
    }
}
