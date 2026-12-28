package com.vossken.credentials

import android.content.Context
import android.content.pm.PackageManager
import androidx.annotation.DrawableRes
import androidx.annotation.StringRes

/** How the sheet calls this device's biometrics. */
internal enum class Biometrics(
    @StringRes val action: Int,
    @StringRes private val works: Int,
    @DrawableRes val icon: Int,
) {
    FINGERPRINT(
        R.string.vossken_unlock_with_fingerprint,
        R.string.vossken_fingerprint_works,
        R.drawable.vossken_ic_fingerprint,
    ),
    FACE(
        R.string.vossken_unlock_with_face,
        R.string.vossken_face_works,
        R.drawable.vossken_ic_face,
    ),
    ANY(
        R.string.vossken_unlock_with_biometrics,
        R.string.vossken_biometrics_work,
        R.drawable.vossken_ic_fingerprint,
    );

    /** Why the vault needs the master password now. */
    fun notice(context: Context, reason: String): String? {
        val text = when (reason) {
            "restart" -> R.string.vossken_after_restart
            "fourteenDays" -> R.string.vossken_password_too_old
            "lockout" -> R.string.vossken_lockout
            "unknown" -> R.string.vossken_password_once
            "changed" -> return context.getString(R.string.vossken_biometrics_changed)
            else -> return null
        }
        return context.getString(text, context.getString(works))
    }

    companion object {
        fun of(context: Context): Biometrics {
            val fingerprint =
                context.packageManager.hasSystemFeature(PackageManager.FEATURE_FINGERPRINT)
            val face = context.packageManager.hasSystemFeature(PackageManager.FEATURE_FACE)
            return when {
                fingerprint && !face -> FINGERPRINT
                face && !fingerprint -> FACE
                else -> ANY
            }
        }
    }
}
