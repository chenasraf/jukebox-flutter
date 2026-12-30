package dev.casraf.jukebox

import android.app.PictureInPictureParams
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.os.Build
import android.util.Rational
import androidx.core.graphics.drawable.toBitmap
import java.io.ByteArrayOutputStream
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Shares its engine with the playback service, so an episode playing on with
 * the activity gone is still the same Dart player the app comes back to.
 */
class MainActivity : AudioServiceActivity() {
    private val appsChannel = "dev.casraf.jukebox/apps"
    private val pipChannel = "dev.casraf.jukebox/pip"
    private var pipOnLeave = false
    private val dataLayer by lazy { DataLayerChannel(applicationContext) }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        dataLayer.attachTo(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, appsChannel)
            .setMethodCallHandler { call, result ->
                if (call.method == "describe") {
                    val packages = call.argument<List<String>>("packages") ?: emptyList()
                    result.success(packages.mapNotNull(::describeApp))
                } else {
                    result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, pipChannel)
            .setMethodCallHandler { call, result ->
                if (call.method == "setAutoEnter") {
                    pipOnLeave = call.arguments as? Boolean ?: false
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }

    /**
     * Android 12 and later enter picture-in-picture on their own as the user
     * leaves (the `floating` plugin sets that up); before 12 the activity has
     * to ask as the user leaves it.
     */
    override fun onUserLeaveHint() {
        super.onUserLeaveHint()
        if (pipOnLeave &&
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            Build.VERSION.SDK_INT < Build.VERSION_CODES.S &&
            packageManager.hasSystemFeature(PackageManager.FEATURE_PICTURE_IN_PICTURE)
        ) {
            try {
                enterPictureInPictureMode(
                    PictureInPictureParams.Builder()
                        .setAspectRatio(Rational(16, 9))
                        .build(),
                )
            } catch (_: IllegalStateException) {
            }
        }
    }

    private fun describeApp(packageName: String): Map<String, Any>? {
        val info = try {
            packageManager.getApplicationInfo(packageName, 0)
        } catch (_: PackageManager.NameNotFoundException) {
            return null
        }
        val size = (48 * resources.displayMetrics.density).toInt()
        val bitmap = packageManager.getApplicationIcon(info).toBitmap(size, size)
        val png = ByteArrayOutputStream().use {
            bitmap.compress(Bitmap.CompressFormat.PNG, 100, it)
            it.toByteArray()
        }
        return mapOf(
            "package" to packageName,
            "label" to packageManager.getApplicationLabel(info).toString(),
            "icon" to png,
        )
    }

    override fun onDestroy() {
        dataLayer.detach()
        super.onDestroy()
    }
}
