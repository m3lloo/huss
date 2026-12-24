package com.huss.huss

import android.app.Activity
import android.content.Intent
import android.media.MediaMetadataRetriever
import android.net.Uri
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import kotlin.concurrent.thread
import kotlin.math.abs

/**
 * A person's own music for a film: picks a sound file, checks that it is as
 * long as the film and keeps a copy that only this app on this phone can read.
 */
class FilmBridge(private val activity: Activity, messenger: BinaryMessenger) {
    private var waiting: MethodChannel.Result? = null
    private var id = ""
    private var length = 0L

    init {
        MethodChannel(messenger, "huss/film").setMethodCallHandler { call, result ->
            when (call.method) {
                "path" -> {
                    val f = file(call.arguments as? String ?: "")
                    result.success(if (f.isFile) f.absolutePath else null)
                }
                // Where music that comes from the other phone goes.
                "place" -> result.success(file(call.arguments as? String ?: "").absolutePath)
                "remove" -> {
                    file(call.arguments as? String ?: "").delete()
                    result.success(null)
                }
                "pick" -> pick(call.argument("id") ?: "", call.argument<Number>("ms"), result)
                else -> result.notImplemented()
            }
        }
    }

    // Not in the phone's backup: it is far too big for it.
    private fun file(id: String) =
        File(activity.noBackupFilesDir, "film_" + id.filter { it.isLetterOrDigit() })

    private fun pick(id: String, ms: Number?, result: MethodChannel.Result) {
        waiting?.success("cancelled")
        waiting = result
        this.id = id
        length = ms?.toLong() ?: 0
        val ask = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("*/*")
            .putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("audio/*", "application/ogg"))
        try {
            activity.startActivityForResult(ask, REQUEST)
        } catch (e: Exception) {
            answer("failed")
        }
    }

    /** True when the answer was for this. */
    fun onResult(request: Int, code: Int, data: Intent?): Boolean {
        if (request != REQUEST) return false
        val from = data?.data
        if (code != Activity.RESULT_OK || from == null) {
            answer("cancelled")
            return true
        }
        val to = file(id)
        val wanted = length
        thread {
            val said = keep(from, to, wanted)
            activity.runOnUiThread { answer(said) }
        }
        return true
    }

    private fun keep(from: Uri, to: File, wanted: Long): String {
        val part = File(to.path + ".part")
        return try {
            val info = MediaMetadataRetriever()
            val long = try {
                info.setDataSource(activity, from)
                info.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)?.toLongOrNull()
            } finally {
                info.release()
            }
            if (long == null || abs(long - wanted) > 5000) return "wrongLength"
            val source = activity.contentResolver.openInputStream(from) ?: return "failed"
            source.use { i -> part.outputStream().use { o -> i.copyTo(o) } }
            if (part.renameTo(to)) "saved" else "failed"
        } catch (e: Exception) {
            "failed"
        } finally {
            part.delete()
        }
    }

    private fun answer(said: String) {
        waiting?.success(said)
        waiting = null
    }

    private companion object {
        const val REQUEST = 7341
    }
}
