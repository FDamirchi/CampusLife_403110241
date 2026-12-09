package ir.sharif.mp.s403110241

import android.Manifest
import android.content.pm.PackageManager
import android.os.Build
import android.app.NotificationManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var permissionResult: MethodChannel.Result? = null
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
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
    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 3071) { permissionResult?.success(grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED); permissionResult = null }
    }
}
