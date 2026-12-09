package ir.sharif.mp.s403110241

import android.app.Activity
import android.content.Context
import android.hardware.biometrics.BiometricManager
import android.hardware.biometrics.BiometricPrompt
import android.os.Build
import android.os.CancellationSignal
import android.util.Base64
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.security.MessageDigest
import java.security.SecureRandom
import javax.crypto.SecretKeyFactory
import javax.crypto.spec.PBEKeySpec

/** Optional on-device UI lock, independent of login, cloud and exported data. */
class LocalSecurity(private val activity: Activity) {
    private val prefs = activity.getSharedPreferences("campuslife_local_lock", Context.MODE_PRIVATE)
    private var unlocked = false
    private var busy = false
    private fun hasPin() = prefs.contains("hash") && prefs.contains("salt")
    private fun available(): Boolean {
        if (Build.VERSION.SDK_INT < 30) return false
        val manager = activity.getSystemService(BiometricManager::class.java) ?: return false
        return manager.canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_STRONG) == BiometricManager.BIOMETRIC_SUCCESS
    }
    private fun status() = mapOf("pin" to hasPin(), "bio" to (hasPin() && prefs.getBoolean("bio", false)), "available" to available())
    private fun encode(value: ByteArray) = Base64.encodeToString(value, Base64.NO_WRAP)
    private fun decode(value: String) = Base64.decode(value, Base64.DEFAULT)
    private fun hash(pin: String, salt: ByteArray): ByteArray {
        val spec = PBEKeySpec(pin.toCharArray(), salt, 120000, 256)
        return try { SecretKeyFactory.getInstance("PBKDF2WithHmacSHA1").generateSecret(spec).encoded } finally { spec.clearPassword() }
    }
    private fun valid(pin: String) = pin.matches(Regex("[0-9]{4}"))
    private fun checkPin(pin: String): Boolean {
        if (!hasPin() || !valid(pin)) return false
        if (System.currentTimeMillis() < prefs.getLong("blockedUntil", 0)) return false
        val salt = decode(prefs.getString("salt", "")!!)
        val expected = decode(prefs.getString("hash", "")!!)
        val ok = MessageDigest.isEqual(expected, hash(pin, salt))
        if (ok) prefs.edit().remove("attempts").remove("blockedUntil").apply()
        else {
            val count = prefs.getInt("attempts", 0) + 1
            val editor = prefs.edit()
            if (count >= 5) editor.putInt("attempts", 0).putLong("blockedUntil", System.currentTimeMillis() + 30000)
            else editor.putInt("attempts", count)
            editor.apply()
        }
        return ok
    }
    private fun biometric(result: MethodChannel.Result, english: Boolean, enable: Boolean) {
        if (Build.VERSION.SDK_INT < 30 || !available() || !hasPin() || busy || (!enable && !prefs.getBoolean("bio", false)) || (enable && !unlocked)) {
            result.success(false); return
        }
        busy = true
        fun finish(ok: Boolean) {
            if (!busy) return
            busy = false
            if (ok) {
                unlocked = true
                if (enable) prefs.edit().putBoolean("bio", true).apply()
            }
            result.success(ok)
        }
        try {
            val prompt = BiometricPrompt.Builder(activity)
                .setTitle(if (english) "Unlock CampusLife" else "ورود به کمپس‌لایف")
                .setAllowedAuthenticators(BiometricManager.Authenticators.BIOMETRIC_STRONG)
                .setNegativeButton(if (english) "Cancel" else "انصراف", activity.mainExecutor) { _, _ -> finish(false) }
                .build()
            prompt.authenticate(CancellationSignal(), activity.mainExecutor, object : BiometricPrompt.AuthenticationCallback() {
                override fun onAuthenticationSucceeded(result: BiometricPrompt.AuthenticationResult) { finish(true) }
                override fun onAuthenticationError(errorCode: Int, errString: CharSequence) { finish(false) }
            })
        } catch (_: Exception) { finish(false) }
    }
    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, "campuslife/security").setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "status" -> result.success(status())
                    "locked" -> result.success(hasPin() && !unlocked)
                    "unlock" -> {
                        val ok = checkPin(call.arguments as? String ?: "")
                        if (ok) unlocked = true
                        result.success(ok)
                    }
                    "setPin" -> {
                        val pin = call.argument<String>("pin") ?: ""
                        val current = call.argument<String>("current") ?: ""
                        if (!valid(pin) || (hasPin() && (!unlocked || !checkPin(current)))) result.success(false)
                        else {
                            val salt = ByteArray(16).also { SecureRandom().nextBytes(it) }
                            prefs.edit().putString("salt", encode(salt)).putString("hash", encode(hash(pin, salt))).remove("attempts").remove("blockedUntil").apply()
                            unlocked = true
                            result.success(true)
                        }
                    }
                    "disablePin" -> {
                        val ok = unlocked && checkPin(call.arguments as? String ?: "")
                        if (ok) { prefs.edit().clear().apply(); unlocked = true }
                        result.success(ok)
                    }
                    "enableBio" -> biometric(result, call.arguments == true, true)
                    "unlockBio" -> biometric(result, call.arguments == true, false)
                    "disableBio" -> {
                        if (!unlocked) result.success(false) else { prefs.edit().putBoolean("bio", false).apply(); result.success(true) }
                    }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) { result.error("security", e.message, null) }
        }
    }
}
