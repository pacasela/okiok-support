package ru.okiok.okiok_support

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val PUSH_CHANNEL = "ru.okiok.okiok_support/push"
        private const val REQUEST_POST_NOTIFICATIONS = 1001
    }

    private var pendingLink: String? = null
    private var pendingType: String? = null
    private var pushChannel: MethodChannel? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        createNotificationChannels()
        requestNotificationPermission()
        // Cold start from a push: keep the payload until Flutter asks for it.
        if (savedInstanceState == null) handlePushIntent(intent)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        pushChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, PUSH_CHANNEL)
        pushChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "getInitialLink" -> {
                    val link = pendingLink
                    val type = pendingType ?: ""
                    pendingLink = null
                    pendingType = null
                    if (link.isNullOrBlank()) {
                        result.success(null)
                    } else {
                        result.success(mapOf("link" to link, "type" to type))
                    }
                }
                "getPushProjectId" -> {
                    val meta = packageManager
                        .getApplicationInfo(packageName, PackageManager.GET_META_DATA)
                        .metaData
                    result.success(meta?.getString("ru.rustore.sdk.pushclient.project_id") ?: "")
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handlePushIntent(intent)
    }

    /** Forwards a push deep link to Flutter (delivered once Flutter is ready). */
    private fun handlePushIntent(intent: Intent?) {
        if (intent == null) return
        val link = extractLink(intent) ?: return
        val type = intent.getStringExtra("type") ?: ""
        val payload = mapOf("link" to link, "type" to type)
        val channel = pushChannel
        if (channel != null) {
            channel.invokeMethod("onPushClick", payload)
        } else {
            pendingLink = link
            pendingType = type
        }
    }

    private fun extractLink(intent: Intent?): String? {
        if (intent == null) return null
        val direct = intent.getStringExtra("link")
        if (!direct.isNullOrBlank()) return direct
        val data = intent.dataString
        return if (data.isNullOrBlank()) null else data
    }

    /**
     * Channels match the server payload mapping (server/rustorePush.js):
     * messages, moderation, promo.
     */
    private fun createNotificationChannels() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = getSystemService(NOTIFICATION_SERVICE) as NotificationManager
        val channels = listOf(
            Triple("messages", "Сообщения", "Сообщения и обращения в поддержку"),
            Triple("moderation", "Модерация", "Решения по объявлениям, жалобам и запросам"),
            Triple("promo", "Акции и новости", "Новости OkiOk и специальные предложения"),
        )
        for ((id, name, description) in channels) {
            val channel = NotificationChannel(id, name, NotificationManager.IMPORTANCE_DEFAULT)
            channel.description = description
            manager.createNotificationChannel(channel)
        }
    }

    private fun requestNotificationPermission() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) {
            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), REQUEST_POST_NOTIFICATIONS)
        }
    }
}
