package ir.sharif.mp.s403110241

import android.Manifest
import android.app.Activity
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import android.util.Base64
import java.io.ByteArrayOutputStream
import android.content.pm.PackageManager
import android.os.Build
import android.app.NotificationManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var pickerResult: MethodChannel.Result? = null
    private var exportText: String? = null
    private val security by lazy { LocalSecurity(this) }
    private var permissionResult: MethodChannel.Result? = null
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        security.register(flutterEngine.dartExecutor.binaryMessenger)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "campuslife/files").setMethodCallHandler { call, result ->
            if (pickerResult != null) {
                result.error("busy", "A document picker is already open", null)
            } else {
                try {
                    val request = when (call.method) {
                        "export" -> 3081
                        "import" -> 3082
                        "image" -> 3083
                        else -> 0
                    }
                    if (request == 0) { result.notImplemented(); return@setMethodCallHandler }
                    val intent = if (request == 3081) {
                        exportText = call.arguments as? String ?: throw IllegalArgumentException("Missing backup")
                        Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "application/json"
                            putExtra(Intent.EXTRA_TITLE, "CampusLife-backup.json")
                        }
                    } else Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = if (request == 3083) "image/*" else "*/*"
                    }
                    pickerResult = result
                    startActivityForResult(intent, request)
                } catch (e: Exception) {
                    pickerResult = null; exportText = null
                    result.error("picker", e.message, null)
                }
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "campuslife/reminders").setMethodCallHandler { call, result ->
            when (call.method) {
                "permission" -> {
                    if (Build.VERSION.SDK_INT >= 33 && checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
                        if (permissionResult != null) result.error("busy", "Permission request pending", null)
                        else { permissionResult = result; requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 3071) }
                    } else result.success((getSystemService(NOTIFICATION_SERVICE) as NotificationManager).areNotificationsEnabled())
                }
                "sync" -> try {
                    val rows = call.arguments as? List<*> ?: emptyList<Any>()
                    ReminderReceiver.replace(this, rows)
                    result.success(null)
                } catch (e: Exception) { result.error("schedule", e.message, null) }
                "test" -> result.success(ReminderReceiver.post(this, "CampusLife", "اعلان آزمایشی", 3072))
                else -> result.notImplemented()
            }
        }
    }
    @Deprecated("Activity result callback used for the Android document picker")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode !in 3081..3083) return
        val result = pickerResult ?: return
        val text = exportText
        pickerResult = null; exportText = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) { result.success(null); return }
        // File I/O and bitmap decoding must not block Flutter's UI thread.
        Thread {
            try {
                val value: Any = when (requestCode) {
                    3081 -> {
                        contentResolver.openOutputStream(uri, "wt")?.use { it.write((text ?: error("Missing backup")).toByteArray(Charsets.UTF_8)) }
                            ?: error("Unable to open destination")
                        true
                    }
                    3082 -> contentResolver.openInputStream(uri)?.use { input ->
                        val output = ByteArrayOutputStream()
                        val buffer = ByteArray(8192)
                        var total = 0
                        while (true) {
                            val n = input.read(buffer)
                            if (n < 0) break
                            total += n
                            require(total <= 32 * 1024 * 1024) { "Backup exceeds 32 MB" }
                            output.write(buffer, 0, n)
                        }
                        output.toString("UTF-8")
                    } ?: error("Unable to open backup")
                    else -> loadImage(uri)
                }
                runOnUiThread { result.success(value) }
            } catch (e: Exception) {
                runOnUiThread { result.error("file", e.message, null) }
            }
        }.start()
    }
    private fun loadImage(uri: Uri): String {
        val options = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        contentResolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, options) }
        require(options.outWidth > 0 && options.outHeight > 0) { "Invalid image" }
        var sample = 1
        while (maxOf(options.outWidth, options.outHeight) / sample > 1600) sample *= 2
        options.inJustDecodeBounds = false; options.inSampleSize = sample
        val bitmap = contentResolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, options) } ?: error("Unable to decode image")
        val output = ByteArrayOutputStream()
        try { check(bitmap.compress(Bitmap.CompressFormat.JPEG, 82, output)) } finally { bitmap.recycle() }
        return Base64.encodeToString(output.toByteArray(), Base64.NO_WRAP)
    }
    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 3071) { permissionResult?.success(grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED); permissionResult = null }
    }
}
