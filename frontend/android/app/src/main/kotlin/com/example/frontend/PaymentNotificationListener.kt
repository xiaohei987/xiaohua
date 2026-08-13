package com.example.frontend

import android.app.Notification
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import android.util.Log
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL
import java.security.MessageDigest
import java.util.concurrent.Executors

class PaymentNotificationListener : NotificationListenerService() {
    private val executor = Executors.newSingleThreadExecutor()
    private val amountPattern = Regex("(?:￥|¥)?\\s*(\\d+(?:\\.\\d{1,2})?)\\s*元")

    override fun onNotificationPosted(sbn: StatusBarNotification) {
        val channel = when (sbn.packageName) {
            "com.tencent.mm" -> "wechat"
            "com.eg.android.AlipayGphone" -> "alipay"
            else -> return
        }
        val extras = sbn.notification?.extras ?: return
        val title = extras.getCharSequence(Notification.EXTRA_TITLE)?.toString().orEmpty()
        val text = extras.getCharSequence(Notification.EXTRA_TEXT)?.toString().orEmpty()
        val fullText = "$title $text"
        if (!isReceipt(channel, fullText)) return
        val amount = amountPattern.find(fullText)?.groupValues?.getOrNull(1) ?: return
        val eventId = sha256("${sbn.packageName}|${sbn.key}|${sbn.postTime}|$amount")
        executor.execute { report(eventId, channel, amount, sbn.postTime) }
    }

    private fun isReceipt(channel: String, text: String): Boolean = when (channel) {
        "wechat" -> listOf("微信支付", "微信收款助手", "收款到账", "已收款", "收款通知")
            .any { text.contains(it) }
        "alipay" -> listOf("成功收款", "收钱到账", "通过扫码向你付款", "收款到账")
            .any { text.contains(it) }
        else -> false
    }

    private fun report(eventId: String, channel: String, amount: String, notificationTime: Long) {
        val prefs = getSharedPreferences("payment_monitor", MODE_PRIVATE)
        val apiBase = prefs.getString("api_base", "").orEmpty()
        val deviceId = prefs.getString("device_id", "").orEmpty()
        val secret = prefs.getString("device_secret", "").orEmpty()
        if (apiBase.isBlank() || deviceId.isBlank() || secret.isBlank()) return
        var connection: HttpURLConnection? = null
        try {
            connection = URL("$apiBase/payment-monitor/report").openConnection() as HttpURLConnection
            connection.requestMethod = "POST"
            connection.connectTimeout = 10_000
            connection.readTimeout = 10_000
            connection.doOutput = true
            connection.setRequestProperty("Content-Type", "application/json; charset=UTF-8")
            val body = JSONObject()
                .put("deviceId", deviceId)
                .put("deviceSecret", secret)
                .put("eventId", eventId)
                .put("channel", channel)
                .put("amount", amount)
                .put("notificationTime", notificationTime)
                .toString()
            connection.outputStream.use { it.write(body.toByteArray(Charsets.UTF_8)) }
            Log.i("PaymentMonitor", "到账上报完成: channel=$channel amount=$amount http=${connection.responseCode}")
        } catch (e: Exception) {
            Log.w("PaymentMonitor", "到账上报失败: ${e.message}")
        } finally {
            connection?.disconnect()
        }
    }

    private fun sha256(value: String): String = MessageDigest.getInstance("SHA-256")
        .digest(value.toByteArray(Charsets.UTF_8)).joinToString("") { "%02x".format(it) }

    override fun onDestroy() {
        executor.shutdown()
        super.onDestroy()
    }
}
