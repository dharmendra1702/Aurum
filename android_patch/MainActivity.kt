package __PKG__

import android.Manifest
import android.content.ContentResolver
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Aurum SMS bridge. Exposes one method, "readInbox", that returns inbox
 * messages newer than a timestamp. Messages are read on-device and handed to
 * Dart for parsing; nothing is stored or sent anywhere from here.
 */
class MainActivity : FlutterFragmentActivity() {
    private val channelName = "aurum/sms"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "aurum/widget")
            .setMethodCallHandler { call, result ->
                if (call.method == "update") {
                    AurumWidgetProvider.save(
                        applicationContext,
                        call.argument<String>("title") ?: "AURUM",
                        call.argument<String>("amount") ?: "Aurum",
                        call.argument<String>("sub") ?: "",
                        (call.argument<Number>("accent") ?: 0xFFD4AF37).toInt()
                    )
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }

        // Hides Aurum from the recent-apps view and blocks screenshots while App lock is on.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "aurum/secure")
            .setMethodCallHandler { call, result ->
                if (call.method == "setSecure") {
                    val on = call.argument<Boolean>("on") ?: false
                    runOnUiThread {
                        if (on) window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        else window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    }
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                if (call.method != "readInbox") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }

                if (checkSelfPermission(Manifest.permission.READ_SMS)
                    != PackageManager.PERMISSION_GRANTED
                ) {
                    result.error("PERMISSION", "READ_SMS is not granted", null)
                    return@setMethodCallHandler
                }

                val since = (call.argument<Number>("since") ?: 0).toLong()
                val limit = (call.argument<Number>("limit") ?: 600).toInt()

                Thread {
                    try {
                        val rows = readInbox(since, limit)
                        runOnUiThread { result.success(rows) }
                    } catch (e: Exception) {
                        runOnUiThread { result.error("READ", e.message, null) }
                    }
                }.start()
            }
    }

    private fun readInbox(since: Long, limit: Int): List<Map<String, Any?>> {
        val uri = Uri.parse("content://sms/inbox")
        val projection = arrayOf("address", "body", "date")
        val out = ArrayList<Map<String, Any?>>()

        val cursor = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val args = Bundle().apply {
                putString(ContentResolver.QUERY_ARG_SQL_SELECTION, "date > ?")
                putStringArray(
                    ContentResolver.QUERY_ARG_SQL_SELECTION_ARGS,
                    arrayOf(since.toString())
                )
                putString(ContentResolver.QUERY_ARG_SQL_SORT_ORDER, "date DESC")
                putInt(ContentResolver.QUERY_ARG_LIMIT, limit)
            }
            contentResolver.query(uri, projection, args, null)
        } else {
            contentResolver.query(
                uri, projection, "date > ?", arrayOf(since.toString()), "date DESC"
            )
        }

        cursor?.use { c ->
            val iAddress = c.getColumnIndex("address")
            val iBody = c.getColumnIndex("body")
            val iDate = c.getColumnIndex("date")
            while (c.moveToNext() && out.size < limit) {
                out.add(
                    mapOf(
                        "address" to c.getString(iAddress),
                        "body" to c.getString(iBody),
                        "date" to c.getLong(iDate)
                    )
                )
            }
        }
        return out
    }
}
