package com.animematerial.anime_material

import android.app.Notification
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification

class AnimeNotificationListener : NotificationListenerService() {

    companion object {
        @Volatile
        private var instance: AnimeNotificationListener? = null

        fun getActiveNotificationsList(context: Context): List<Map<String, Any?>> {
            val service = instance ?: return emptyList()
            val pm = context.packageManager
            val list = ArrayList<Map<String, Any?>>()

            val active = try {
                service.activeNotifications ?: emptyArray()
            } catch (_: Exception) {
                emptyArray()
            }

            for (sbn in active) {
                val notification = sbn.notification ?: continue
                if (sbn.packageName == context.packageName) continue
                if ((notification.flags and Notification.FLAG_GROUP_SUMMARY) != 0) continue

                val extras = notification.extras ?: continue
                val title = extras.getCharSequence(Notification.EXTRA_TITLE)?.toString()?.trim() ?: ""
                val text = extras.getCharSequence(Notification.EXTRA_TEXT)?.toString()?.trim()
                    ?: extras.getCharSequence(Notification.EXTRA_BIG_TEXT)?.toString()?.trim()
                    ?: ""

                if (title.isEmpty() && text.isEmpty()) continue

                val appName = try {
                    val appInfo = pm.getApplicationInfo(sbn.packageName, 0)
                    pm.getApplicationLabel(appInfo).toString()
                } catch (_: PackageManager.NameNotFoundException) {
                    sbn.packageName
                } catch (_: Exception) {
                    sbn.packageName
                }

                list.add(
                    mapOf(
                        "key" to sbn.key,
                        "packageName" to sbn.packageName,
                        "appName" to appName,
                        "title" to title,
                        "text" to text,
                        "postTime" to sbn.postTime,
                        "color" to notification.color,
                        "isClearable" to sbn.isClearable
                    )
                )
            }

            list.sortByDescending { (it["postTime"] as? Long) ?: 0L }
            return list
        }

        fun dismiss(key: String): Boolean {
            val service = instance ?: return false
            return try {
                service.cancelNotification(key)
                true
            } catch (_: Exception) {
                false
            }
        }

        fun clearAll(): Boolean {
            val service = instance ?: return false
            return try {
                service.cancelAllNotifications()
                true
            } catch (_: Exception) {
                false
            }
        }

        fun open(context: Context, key: String): Boolean {
            val service = instance ?: return false
            return try {
                val sbn: StatusBarNotification? = service.activeNotifications?.firstOrNull { it.key == key }
                if (sbn != null) {
                    val pi: PendingIntent? = sbn.notification?.contentIntent
                    if (pi != null) {
                        pi.send()
                        return true
                    }
                    val launch = context.packageManager.getLaunchIntentForPackage(sbn.packageName)
                    if (launch != null) {
                        launch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        context.startActivity(launch)
                        return true
                    }
                }
                false
            } catch (_: Exception) {
                false
            }
        }
    }

    override fun onCreate() {
        super.onCreate()
        instance = this
    }

    override fun onListenerConnected() {
        super.onListenerConnected()
        instance = this
    }

    override fun onListenerDisconnected() {
        instance = null
        super.onListenerDisconnected()
    }

    override fun onDestroy() {
        instance = null
        super.onDestroy()
    }
}
