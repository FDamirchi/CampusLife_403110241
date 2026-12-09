package ir.sharif.mp.s403110241

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import org.json.JSONArray
import org.json.JSONObject

class ReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED) {
            scheduleSaved(context)
            return
        }
        val id = intent.getStringExtra("id") ?: return
        val rows = saved(context)
        for (i in 0 until rows.length()) {
            val row = rows.getJSONObject(i)
            if (row.getString("id") == id && row.getLong("at") == intent.getLongExtra("at", -1L)) {
                post(context, "CampusLife", row.getString("title"), id.hashCode())
                break
            }
        }
    }
    companion object {
        private const val CHANNEL = "campuslife_due_dates"
        private fun prefs(c: Context) = c.getSharedPreferences("campuslife_native_reminders", Context.MODE_PRIVATE)
        private fun saved(c: Context) = JSONArray(prefs(c).getString("plan", "[]") ?: "[]")
        private fun pending(c: Context, id: String, at: Long): PendingIntent {
            val i = Intent(c, ReminderReceiver::class.java).setAction("campuslife.REMIND").setData(Uri.Builder().scheme("campuslife").authority("reminder").appendPath(id).build()).putExtra("id", id).putExtra("at", at)
            return PendingIntent.getBroadcast(c, 0, i, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        }
        fun replace(c: Context, rows: List<*>) {
            val old = saved(c)
            val alarms = c.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val next = JSONArray()
            for (raw in rows) {
                val row = raw as? Map<*, *> ?: continue
                val id = row["id"] as? String ?: continue
                val title = row["title"] as? String ?: continue
                val at = (row["at"] as? Number)?.toLong() ?: continue
                next.put(JSONObject().put("id", id).put("title", title).put("at", at))
            }
            // Avoid postponing unchanged alarms whenever unrelated settings change.
            if (old.toString() == next.toString()) return
            for (i in 0 until old.length()) {
                val row = old.getJSONObject(i)
                val token = pending(c, row.getString("id"), row.getLong("at"))
                alarms.cancel(token); token.cancel()
            }
            prefs(c).edit().putString("plan", next.toString()).commit()
            scheduleSaved(c)
        }
        private fun scheduleSaved(c: Context) {
            val rows = saved(c)
            val alarms = c.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            for (i in 0 until rows.length()) {
                val row = rows.getJSONObject(i)
                val at = row.getLong("at")
                if (at > System.currentTimeMillis()) {
                    alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pending(c, row.getString("id"), at))
                }
            }
        }
        fun post(c: Context, title: String, body: String, id: Int): Boolean {
            val nm = c.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            if (!nm.areNotificationsEnabled()) return false
            if (Build.VERSION.SDK_INT >= 26) nm.createNotificationChannel(NotificationChannel(CHANNEL, "CampusLife reminders", NotificationManager.IMPORTANCE_HIGH))
            val launch = c.packageManager.getLaunchIntentForPackage(c.packageName)
            val open = PendingIntent.getActivity(c, 0, launch ?: Intent(c, MainActivity::class.java), PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
            val builder = if (Build.VERSION.SDK_INT >= 26) Notification.Builder(c, CHANNEL) else Notification.Builder(c)
            val notification = builder.setSmallIcon(android.R.drawable.ic_dialog_info).setContentTitle(title).setContentText(body).setStyle(Notification.BigTextStyle().bigText(body)).setContentIntent(open).setAutoCancel(true).build()
            return try { nm.notify(id, notification); true } catch (e: SecurityException) { false }
        }
    }
}
