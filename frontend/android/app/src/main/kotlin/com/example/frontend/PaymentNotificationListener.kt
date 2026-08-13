package com.example.frontend

import android.app.Notification
import android.os.Bundle
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import android.util.Log
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL
import java.security.MessageDigest
import java.util.concurrent.Executors

class PaymentNotificationListener : NotificationListenerService() {
    companion object {
        private const val TAG = "PaymentMonitor"
    }

    private val executor = Executors.newSingleThreadExecutor()
    private val currencyAmountPattern = Regex("(?:￥|¥|RMB)\\s*(\\d+(?:[.,]\\d{1,2})?)", RegexOption.IGNORE_CASE)
    private val yuanAmountPattern = Regex("(\\d+(?:[.,]\\d{1,2})?)\\s*(?:元|人民币|块)")
    private val receiptAmountPattern = Regex("(?:收款|到账|入账|付款)[^0-9]{0,24}(\\d+(?:[.,]\\d{1,2})?)")

    override fun onListenerConnected() {
        Log.i(TAG, "通知监听服务已连接")
        super.onListenerConnected()
    }

    override fun onListenerDisconnected() {
        Log.w(TAG, "通知监听服务已断开")
        super.onListenerDisconnected()
    }

    override fun onNotificationPosted(sbn: StatusBarNotification) {
        val channel = when (sbn.packageName) {
            "com.tencent.mm" -> "wechat"
            "com.eg.android.AlipayGphone" -> "alipay"
            else -> return
        }
        val texts = notificationTexts(sbn.notification)
        val fullText = texts.joinToString(" ")
        if (!isReceipt(channel, fullText)) {
            Log.d(TAG, "忽略非收款通知: channel=$channel text=${fullText.take(160)}")
            return
        }
        val amount = extractAmount(fullText)
        if (amount == null) {
            Log.w(TAG, "识别到收款通知但未识别金额: channel=$channel text=${fullText.take(240)}")
            return
        }
        val eventId = sha256("${sbn.packageName}|${sbn.key}|${sbn.postTime}|$amount")
        Log.i(TAG, "识别到账通知: channel=$channel amount=$amount fields=${texts.size}")
        executor.execute { report(eventId, channel, amount, sbn.postTime) }
    }

    private fun isReceipt(channel: String, text: String): Boolean = when (channel) {
        "wechat" -> listOf("微信支付", "微信收款助手", "收款到账", "已收款", "收款通知", "收款成功", "到账通知", "入账")
            .any { text.contains(it) }
        "alipay" -> listOf("成功收款", "收钱到账", "通过扫码向你付款", "收款到账", "收款成功", "到账通知")
            .any { text.contains(it) }
        else -> false
    }

    /**
     * 微信在不同版本/系统上会把正文放在 text、bigText、textLines、summary 或 ticker 中，
     * 不能只读取 EXTRA_TEXT，否则通知监听器已收到通知但业务层会静默丢弃。
     */
    private fun notificationTexts(notification: Notification): List<String> {
        val values = linkedSetOf<String>()
        fun add(value: Any?) {
            when (value) {
                is CharSequence -> value.toString().trim().takeIf { it.isNotEmpty() }?.let(values::add)
                is Array<*> -> value.forEach(::add)
                is Iterable<*> -> value.forEach(::add)
            }
        }

        val extras: Bundle = notification.extras ?: Bundle()
        add(notification.tickerText)
        add(extras.getCharSequence(Notification.EXTRA_TITLE))
        add(extras.getCharSequence(Notification.EXTRA_TEXT))
        add(extras.getCharSequence(Notification.EXTRA_BIG_TEXT))
        add(extras.getCharSequence(Notification.EXTRA_SUB_TEXT))
        add(extras.getCharSequence(Notification.EXTRA_INFO_TEXT))
        add(extras.getCharSequence(Notification.EXTRA_SUMMARY_TEXT))
        add(extras.getCharSequenceArray(Notification.EXTRA_TEXT_LINES))

        // 兼容厂商/微信自定义字段，只读取可能承载文本的字段，避免把无关 Bundle 内容拼入正文。
        for (key in extras.keySet()) {
            if (key.contains("text", ignoreCase = true)
                || key.contains("title", ignoreCase = true)
                || key.contains("summary", ignoreCase = true)
                || key.contains("ticker", ignoreCase = true)) {
                add(extras.get(key))
            }
        }
        return values.toList()
    }

    private fun extractAmount(text: String): String? {
        val raw = listOf(currencyAmountPattern, yuanAmountPattern, receiptAmountPattern)
            .asSequence()
            .mapNotNull { it.find(text)?.groupValues?.getOrNull(1) }
            .firstOrNull()
            ?: return null
        return raw.replace(',', '.')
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
            Log.i(TAG, "到账上报完成: channel=$channel amount=$amount http=${connection.responseCode}")
        } catch (e: Exception) {
            Log.w(TAG, "到账上报失败: ${e.message}")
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
