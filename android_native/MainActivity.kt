package com.animematerial.anime_material

import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.content.pm.ResolveInfo
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraManager
import android.media.AudioManager
import android.net.Uri
import android.os.BatteryManager
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

class MainActivity : FlutterActivity() {
    private val channelName = "anime_material/launcher"
    private var flashlightOn = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getInstalledApps" -> {
                        Thread {
                            try {
                                val apps = loadInstalledApps()
                                runOnUiThread { result.success(apps) }
                            } catch (e: Exception) {
                                runOnUiThread {
                                    result.error("LOAD_ERROR", e.message, null)
                                }
                            }
                        }.start()
                    }

                    "launchApp" -> {
                        val pkg = call.argument<String>("packageName")
                        result.success(if (pkg.isNullOrBlank()) false else launchPackage(pkg))
                    }

                    "openAppInfo" -> {
                        val pkg = call.argument<String>("packageName")
                        if (!pkg.isNullOrBlank()) {
                            safeStartActivity(
                                Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                                    data = Uri.parse("package:$pkg")
                                }
                            )
                        }
                        result.success(null)
                    }

                    "uninstallApp" -> {
                        val pkg = call.argument<String>("packageName")
                        if (!pkg.isNullOrBlank()) {
                            safeStartActivity(
                                Intent(Intent.ACTION_DELETE).apply {
                                    data = Uri.parse("package:$pkg")
                                }
                            )
                        }
                        result.success(null)
                    }

                    "isDefaultLauncher" -> {
                        result.success(checkIsDefaultLauncher())
                    }

                    "openDefaultLauncherSettings" -> {
                        if (!safeStartActivity(Intent(Settings.ACTION_HOME_SETTINGS))) {
                            safeStartActivity(Intent(Settings.ACTION_SETTINGS))
                        }
                        result.success(null)
                    }

                    "getBatteryInfo" -> {
                        result.success(readBatteryInfo())
                    }

                    "getControlState" -> {
                        result.success(readControlState())
                    }

                    "setMediaVolume" -> {
                        val value = call.argument<Double>("value") ?: 0.5
                        result.success(setMediaVolume(value))
                    }

                    "cycleRingerMode" -> {
                        result.success(cycleRingerMode())
                    }

                    "toggleFlashlight" -> {
                        result.success(toggleFlashlight())
                    }

                    "setBrightness" -> {
                        val value = call.argument<Double>("value") ?: 0.5
                        result.success(setBrightness(value))
                    }

                    "openWriteSettings" -> {
                        safeStartActivity(
                            Intent(Settings.ACTION_MANAGE_WRITE_SETTINGS).apply {
                                data = Uri.parse("package:$packageName")
                            }
                        )
                        result.success(null)
                    }

                    "openQuickSetting" -> {
                        val target = call.argument<String>("target") ?: "settings"
                        openQuickSetting(target)
                        result.success(null)
                    }

                    "isNotificationAccessEnabled" -> {
                        result.success(isNotificationAccessEnabled())
                    }

                    "openNotificationAccessSettings" -> {
                        if (!safeStartActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS))) {
                            safeStartActivity(Intent(Settings.ACTION_SETTINGS))
                        }
                        result.success(null)
                    }

                    "getNotifications" -> {
                        result.success(AnimeNotificationListener.getActiveNotificationsList(this))
                    }

                    "dismissNotification" -> {
                        val key = call.argument<String>("key") ?: ""
                        result.success(if (key.isNotEmpty()) AnimeNotificationListener.dismiss(key) else false)
                    }

                    "clearAllNotifications" -> {
                        result.success(AnimeNotificationListener.clearAll())
                    }

                    "openNotification" -> {
                        val key = call.argument<String>("key") ?: ""
                        result.success(if (key.isNotEmpty()) AnimeNotificationListener.open(this, key) else false)
                    }

                    else -> result.notImplemented()
                }
            }
    }

    private fun safeStartActivity(intent: Intent): Boolean {
        return try {
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            startActivity(intent)
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun openQuickSetting(target: String) {
        val intent = when (target) {
            "wifi" -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                Intent(Settings.Panel.ACTION_INTERNET_CONNECTIVITY)
            } else {
                Intent(Settings.ACTION_WIFI_SETTINGS)
            }
            "bluetooth" -> Intent(Settings.ACTION_BLUETOOTH_SETTINGS)
            "airplane" -> Intent(Settings.ACTION_AIRPLANE_MODE_SETTINGS)
            "sound" -> Intent(Settings.ACTION_SOUND_SETTINGS)
            else -> Intent(Settings.ACTION_SETTINGS)
        }
        if (!safeStartActivity(intent)) {
            safeStartActivity(Intent(Settings.ACTION_SETTINGS))
        }
    }

    private fun readControlState(): Map<String, Any> {
        val audio = getSystemService(Context.AUDIO_SERVICE) as AudioManager
        val maxVol = audio.getStreamMaxVolume(AudioManager.STREAM_MUSIC).coerceAtLeast(1)
        val curVol = audio.getStreamVolume(AudioManager.STREAM_MUSIC)
        val volumeRatio = curVol.toDouble() / maxVol.toDouble()

        val canWrite = Settings.System.canWrite(this)
        val rawBright = try {
            Settings.System.getInt(contentResolver, Settings.System.SCREEN_BRIGHTNESS)
        } catch (_: Exception) {
            140
        }
        val brightRatio = (rawBright.toDouble() / 255.0).coerceIn(0.05, 1.0)

        return mapOf(
            "volume" to volumeRatio,
            "ringerMode" to audio.ringerMode,
            "brightness" to brightRatio,
            "canWriteBrightness" to canWrite,
            "flashlightOn" to flashlightOn,
            "notificationAccess" to isNotificationAccessEnabled()
        )
    }

    private fun setMediaVolume(ratio: Double): Double {
        return try {
            val audio = getSystemService(Context.AUDIO_SERVICE) as AudioManager
            val maxVol = audio.getStreamMaxVolume(AudioManager.STREAM_MUSIC).coerceAtLeast(1)
            val target = (ratio.coerceIn(0.0, 1.0) * maxVol).toInt().coerceIn(0, maxVol)
            audio.setStreamVolume(AudioManager.STREAM_MUSIC, target, 0)
            target.toDouble() / maxVol.toDouble()
        } catch (_: Exception) {
            ratio.coerceIn(0.0, 1.0)
        }
    }

    private fun cycleRingerMode(): Int {
        val audio = getSystemService(Context.AUDIO_SERVICE) as AudioManager
        val nextMode = when (audio.ringerMode) {
            AudioManager.RINGER_MODE_NORMAL -> AudioManager.RINGER_MODE_VIBRATE
            AudioManager.RINGER_MODE_VIBRATE -> AudioManager.RINGER_MODE_SILENT
            else -> AudioManager.RINGER_MODE_NORMAL
        }
        return try {
            audio.ringerMode = nextMode
            audio.ringerMode
        } catch (_: SecurityException) {
            try {
                audio.ringerMode = if (audio.ringerMode == AudioManager.RINGER_MODE_NORMAL) {
                    AudioManager.RINGER_MODE_VIBRATE
                } else {
                    AudioManager.RINGER_MODE_NORMAL
                }
                audio.ringerMode
            } catch (_: Exception) {
                safeStartActivity(Intent(Settings.ACTION_SOUND_SETTINGS))
                audio.ringerMode
            }
        } catch (_: Exception) {
            audio.ringerMode
        }
    }

    private fun toggleFlashlight(): Boolean {
        return try {
            val cm = getSystemService(Context.CAMERA_SERVICE) as CameraManager
            val torchId = cm.cameraIdList.firstOrNull { id ->
                val chars = cm.getCameraCharacteristics(id)
                chars.get(CameraCharacteristics.FLASH_INFO_AVAILABLE) == true &&
                    chars.get(CameraCharacteristics.LENS_FACING) == CameraCharacteristics.LENS_FACING_BACK
            } ?: cm.cameraIdList.firstOrNull { id ->
                cm.getCameraCharacteristics(id).get(CameraCharacteristics.FLASH_INFO_AVAILABLE) == true
            }

            if (torchId != null) {
                flashlightOn = !flashlightOn
                cm.setTorchMode(torchId, flashlightOn)
            }
            flashlightOn
        } catch (_: Exception) {
            false
        }
    }

    private fun setBrightness(ratio: Double): Double {
        val clamped = ratio.coerceIn(0.05, 1.0)
        try {
            val lp = window.attributes
            lp.screenBrightness = clamped.toFloat()
            window.attributes = lp
        } catch (_: Exception) {
        }
        if (Settings.System.canWrite(this)) {
            try {
                val sysVal = (clamped * 255).toInt().coerceIn(12, 255)
                Settings.System.putInt(
                    contentResolver,
                    Settings.System.SCREEN_BRIGHTNESS_MODE,
                    Settings.System.SCREEN_BRIGHTNESS_MODE_MANUAL
                )
                Settings.System.putInt(
                    contentResolver,
                    Settings.System.SCREEN_BRIGHTNESS,
                    sysVal
                )
            } catch (_: Exception) {
            }
        }
        return clamped
    }

    private fun isNotificationAccessEnabled(): Boolean {
        return try {
            val flat = Settings.Secure.getString(contentResolver, "enabled_notification_listeners")
            flat != null && flat.contains(packageName)
        } catch (_: Exception) {
            false
        }
    }

    private fun loadInstalledApps(): List<Map<String, Any?>> {
        val pm = packageManager
        val mainIntent = Intent(Intent.ACTION_MAIN, null).apply {
            addCategory(Intent.CATEGORY_LAUNCHER)
        }

        val resolved: List<ResolveInfo> = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            pm.queryIntentActivities(mainIntent, PackageManager.ResolveInfoFlags.of(0))
        } else {
            @Suppress("DEPRECATION")
            pm.queryIntentActivities(mainIntent, 0)
        }

        val seen = HashSet<String>()
        val items = ArrayList<Map<String, Any?>>()

        for (info in resolved) {
            val pkg = info.activityInfo?.packageName ?: continue
            if (pkg == packageName || !seen.add(pkg)) continue

            val label = try {
                info.loadLabel(pm).toString()
            } catch (_: Exception) {
                pkg
            }

            val iconBytes = try {
                val drawable = info.loadIcon(pm)
                drawableToPngBytes(drawable, 96)
            } catch (_: Exception) {
                null
            }

            items.add(
                mapOf(
                    "name" to label,
                    "packageName" to pkg,
                    "icon" to iconBytes
                )
            )
        }

        items.sortBy { (it["name"] as? String ?: "").lowercase() }
        return items
    }

    private fun drawableToPngBytes(drawable: Drawable, size: Int): ByteArray {
        val bitmap: Bitmap = if (drawable is BitmapDrawable && drawable.bitmap != null) {
            Bitmap.createScaledBitmap(drawable.bitmap, size, size, true)
        } else {
            val bmp = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
            val canvas = Canvas(bmp)
            drawable.setBounds(0, 0, canvas.width, canvas.height)
            drawable.draw(canvas)
            bmp
        }
        val stream = ByteArrayOutputStream()
        bitmap.compress(Bitmap.CompressFormat.PNG, 90, stream)
        return stream.toByteArray()
    }

    private fun launchPackage(pkg: String): Boolean {
        return try {
            val launchIntent = packageManager.getLaunchIntentForPackage(pkg) ?: return false
            launchIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            startActivity(launchIntent)
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun checkIsDefaultLauncher(): Boolean {
        return try {
            val intent = Intent(Intent.ACTION_MAIN).apply {
                addCategory(Intent.CATEGORY_HOME)
            }
            val resolveInfo = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                packageManager.resolveActivity(intent, PackageManager.ResolveInfoFlags.of(0))
            } else {
                @Suppress("DEPRECATION")
                packageManager.resolveActivity(intent, 0)
            }
            resolveInfo?.activityInfo?.packageName == packageName
        } catch (_: Exception) {
            false
        }
    }

    private fun readBatteryInfo(): Map<String, Any> {
        return try {
            val bm = getSystemService(Context.BATTERY_SERVICE) as BatteryManager
            val level = bm.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
            val statusIntent = registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
            val status = statusIntent?.getIntExtra(BatteryManager.EXTRA_STATUS, -1) ?: -1
            val isCharging = status == BatteryManager.BATTERY_STATUS_CHARGING ||
                status == BatteryManager.BATTERY_STATUS_FULL
            mapOf(
                "level" to level,
                "isCharging" to isCharging
            )
        } catch (_: Exception) {
            mapOf(
                "level" to -1,
                "isCharging" to false
            )
        }
    }
}
