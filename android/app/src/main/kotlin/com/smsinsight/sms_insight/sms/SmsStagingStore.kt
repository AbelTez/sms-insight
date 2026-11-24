package com.smsinsight.sms_insight.sms

import android.content.ContentValues
import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper
import java.util.UUID

/**
 * Durable queue of received messages waiting to be imported.
 *
 * A broadcast receiver has only seconds to run and the process can be killed
 * at any moment, so the receiver's whole job is to write the message here and
 * return. The Flutter side drains the queue later and acknowledges each
 * message only once it is stored, which means a crash in between costs
 * nothing: the message is simply offered again.
 *
 * This is deliberately separate from the app's own database. Two writers on
 * one file, one of them a short-lived broadcast receiver, is a locking problem
 * nobody needs; and the staging rows are transient, not records.
 */
internal class SmsStagingStore(context: Context) :
    SQLiteOpenHelper(context.applicationContext, DATABASE_NAME, null, DATABASE_VERSION) {

    override fun onCreate(db: SQLiteDatabase) {
        db.execSQL(
            "CREATE TABLE $TABLE (" +
                "$COLUMN_STAGING_ID TEXT PRIMARY KEY NOT NULL, " +
                "$COLUMN_SENDER TEXT, " +
                "$COLUMN_BODY TEXT NOT NULL, " +
                "$COLUMN_RECEIVED_AT INTEGER NOT NULL, " +
                "$COLUMN_STAGED_AT INTEGER NOT NULL)"
        )
    }

    override fun onUpgrade(db: SQLiteDatabase, oldVersion: Int, newVersion: Int) {
        // Staged rows are in-flight messages, never the record of them, so
        // there is nothing here worth migrating.
        db.execSQL("DROP TABLE IF EXISTS $TABLE")
        onCreate(db)
    }

    fun stage(sender: String?, body: String, receivedAtMillis: Long) {
        val values = ContentValues().apply {
            put(COLUMN_STAGING_ID, UUID.randomUUID().toString())
            put(COLUMN_SENDER, sender)
            put(COLUMN_BODY, body)
            put(COLUMN_RECEIVED_AT, receivedAtMillis)
            put(COLUMN_STAGED_AT, System.currentTimeMillis())
        }
        writableDatabase.insert(TABLE, null, values)
    }

    /** Oldest first, so messages are imported in the order they arrived. */
    fun pending(): List<Map<String, Any?>> {
        val rows = ArrayList<Map<String, Any?>>()
        val cursor = readableDatabase.query(
            TABLE,
            arrayOf(COLUMN_STAGING_ID, COLUMN_SENDER, COLUMN_BODY, COLUMN_RECEIVED_AT),
            null,
            null,
            null,
            null,
            "$COLUMN_STAGED_AT ASC"
        )
        cursor.use {
            val idIndex = it.getColumnIndexOrThrow(COLUMN_STAGING_ID)
            val senderIndex = it.getColumnIndexOrThrow(COLUMN_SENDER)
            val bodyIndex = it.getColumnIndexOrThrow(COLUMN_BODY)
            val receivedIndex = it.getColumnIndexOrThrow(COLUMN_RECEIVED_AT)
            while (it.moveToNext()) {
                rows.add(
                    mapOf(
                        "stagingId" to it.getString(idIndex),
                        "sender" to if (it.isNull(senderIndex)) null else it.getString(senderIndex),
                        "body" to it.getString(bodyIndex),
                        "receivedAtMillis" to it.getLong(receivedIndex)
                    )
                )
            }
        }
        return rows
    }

    fun markImported(stagingIds: List<String>) {
        if (stagingIds.isEmpty()) return
        val placeholders = stagingIds.joinToString(",") { "?" }
        writableDatabase.delete(
            TABLE,
            "$COLUMN_STAGING_ID IN ($placeholders)",
            stagingIds.toTypedArray()
        )
    }

    private companion object {
        const val DATABASE_NAME = "sms_staging.db"
        const val DATABASE_VERSION = 1
        const val TABLE = "staged_messages"
        const val COLUMN_STAGING_ID = "staging_id"
        const val COLUMN_SENDER = "sender"
        const val COLUMN_BODY = "body"
        const val COLUMN_RECEIVED_AT = "received_at_millis"
        const val COLUMN_STAGED_AT = "staged_at_millis"
    }
}
