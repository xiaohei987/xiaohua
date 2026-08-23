package com.example.frontend

import android.app.DownloadManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.database.Cursor
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import android.provider.Settings
import android.content.ComponentName
import android.content.res.Configuration
import android.view.WindowManager
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.frontend/update"
    private var downloadReceiver: BroadcastReceiver? = null
    private var pendingDownloadId: Long = -1
    private var pendingFileName: String = "xiaohua.apk"
    private val paymentMonitorChannel = "com.example.frontend/payment_monitor"
    private val antiCheatChannelName = "com.example.frontend/anti_cheat"
    private var antiCheatChannel: MethodChannel? = null
    private var antiCheatEnabled = false
    private var antiCheatInMultiWindow = false
    private val antiCheatHandler = Handler(Looper.getMainLooper())
    private var pendingLeaveEvent: Runnable? = null
    private val antiCheatWindowPoll = object : Runnable {
        override fun run() {
            if (!antiCheatEnabled) return
            handleMultiWindowModeChanged(currentMultiWindowState())
            antiCheatHandler.postDelayed(this, 250L)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "installApk" -> {
                        val path = call.argument<String>("path") ?: ""
                        installApk(path)
                        result.success(true)
                    }
                    "enqueueDownload" -> {
                        val url = call.argument<String>("url") ?: ""
                        val fileName = call.argument<String>("fileName") ?: "xiaohua.apk"
                        pendingFileName = fileName
                        val id = enqueueDownload(url, fileName)
                        if (id != -1L) {
                            result.success(id)
                        } else {
                            result.error("DOWNLOAD_ERROR", "无法启动下载", null)
                        }
                    }
                    "getDownloadStatus" -> {
                        val id = call.argument<Int>("downloadId")?.toLong() ?: -1L
                        val status = getDownloadStatus(id)
                        result.success(status)
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, paymentMonitorChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getStatus" -> result.success(mapOf(
                        "deviceId" to Settings.Secure.getString(contentResolver, Settings.Secure.ANDROID_ID),
                        "permissionGranted" to isNotificationAccessGranted(),
                        "configured" to getSharedPreferences("payment_monitor", MODE_PRIVATE)
                            .getString("device_secret", "").orEmpty().isNotEmpty()
                    ))
                    "configure" -> {
                        val prefs = getSharedPreferences("payment_monitor", MODE_PRIVATE).edit()
                        prefs.putString("api_base", call.argument<String>("apiBase").orEmpty().trimEnd('/'))
                        prefs.putString("device_id", call.argument<String>("deviceId").orEmpty())
                        prefs.putString("device_secret", call.argument<String>("deviceSecret").orEmpty())
                        prefs.apply()
                        result.success(true)
                    }
                    "openNotificationAccess" -> {
                        startActivity(Intent("android.settings.ACTION_NOTIFICATION_LISTENER_SETTINGS"))
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
        antiCheatChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            antiCheatChannelName
        ).also { channel ->
            channel.setMethodCallHandler { call, result ->
                when (call.method) {
                    "setEnabled" -> {
                        antiCheatEnabled = call.argument<Boolean>("enabled") == true
                        cancelPendingLeaveEvent()
                        if (antiCheatEnabled) {
                            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                            startAntiCheatWindowPolling()
                        } else {
                            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                            stopAntiCheatWindowPolling()
                        }
                        antiCheatInMultiWindow = currentMultiWindowState()
                        result.success(mapOf(
                            "enabled" to antiCheatEnabled,
                            "inMultiWindow" to antiCheatInMultiWindow
                        ))
                    }
                    "isInMultiWindow" -> result.success(currentMultiWindowState())
                    else -> result.notImplemented()
                }
            }
        }
    }

    override fun onUserLeaveHint() {
        super.onUserLeaveHint()
        if (!antiCheatEnabled) return
        cancelPendingLeaveEvent()
        val event = Runnable {
            pendingLeaveEvent = null
            if (antiCheatEnabled && !currentMultiWindowState()) {
                emitAntiCheatEvent("app_switch")
            }
        }
        pendingLeaveEvent = event
        antiCheatHandler.postDelayed(event, 600L)
    }

    override fun onMultiWindowModeChanged(isInMultiWindowMode: Boolean, newConfig: Configuration) {
        super.onMultiWindowModeChanged(isInMultiWindowMode, newConfig)
        handleMultiWindowModeChanged(isInMultiWindowMode)
    }

    @Suppress("DEPRECATION")
    override fun onMultiWindowModeChanged(isInMultiWindowMode: Boolean) {
        super.onMultiWindowModeChanged(isInMultiWindowMode)
        handleMultiWindowModeChanged(isInMultiWindowMode)
    }

    override fun onResume() {
        super.onResume()
        if (antiCheatEnabled) handleMultiWindowModeChanged(currentMultiWindowState())
    }

    private fun handleMultiWindowModeChanged(inMultiWindow: Boolean) {
        if (antiCheatInMultiWindow == inMultiWindow) return
        antiCheatInMultiWindow = inMultiWindow
        if (!antiCheatEnabled) return
        if (inMultiWindow) cancelPendingLeaveEvent()
        antiCheatChannel?.invokeMethod(
            "onMultiWindowChanged",
            mapOf("inMultiWindow" to inMultiWindow)
        )
        if (inMultiWindow) emitAntiCheatEvent("multi_window")
    }

    private fun currentMultiWindowState(): Boolean {
        val frameworkMultiWindow =
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.N && isInMultiWindowMode
        return frameworkMultiWindow || isWindowBoundsReduced()
    }

    private fun isWindowBoundsReduced(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return false
        val manager = getSystemService(WindowManager::class.java)
        val current = manager.currentWindowMetrics.bounds
        val maximum = manager.maximumWindowMetrics.bounds
        if (maximum.width() <= 0 || maximum.height() <= 0) return false
        return current.width() * 100 < maximum.width() * 90 ||
            current.height() * 100 < maximum.height() * 90
    }

    private fun startAntiCheatWindowPolling() {
        antiCheatHandler.removeCallbacks(antiCheatWindowPoll)
        antiCheatHandler.postDelayed(antiCheatWindowPoll, 250L)
    }

    private fun stopAntiCheatWindowPolling() {
        antiCheatHandler.removeCallbacks(antiCheatWindowPoll)
    }

    private fun cancelPendingLeaveEvent() {
        pendingLeaveEvent?.let(antiCheatHandler::removeCallbacks)
        pendingLeaveEvent = null
    }

    private fun emitAntiCheatEvent(type: String) {
        antiCheatChannel?.invokeMethod(
            "onEvent",
            mapOf("type" to type, "occurredAt" to System.currentTimeMillis())
        )
    }

    private fun isNotificationAccessGranted(): Boolean {
        val enabled = Settings.Secure.getString(contentResolver, "enabled_notification_listeners") ?: return false
        return enabled.split(':').any {
            ComponentName.unflattenFromString(it)?.packageName == packageName
        }
    }

    override fun onDestroy() {
        antiCheatEnabled = false
        stopAntiCheatWindowPolling()
        cancelPendingLeaveEvent()
        window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
        antiCheatChannel?.setMethodCallHandler(null)
        antiCheatChannel = null
        super.onDestroy()
        downloadReceiver?.let {
            try { unregisterReceiver(it) } catch (_: Exception) {}
        }
    }

    private fun enqueueDownload(url: String, fileName: String): Long {
        val request = DownloadManager.Request(Uri.parse(url)).apply {
            setTitle("小桦补习班 更新")
            setDescription("正在下载新版本...")
            setNotificationVisibility(
                DownloadManager.Request.VISIBILITY_VISIBLE_NOTIFY_COMPLETED
            )
            setDestinationInExternalPublicDir(Environment.DIRECTORY_DOWNLOADS, fileName)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                // Android 10+ 不需要 WRITE_EXTERNAL_STORAGE
            }
        }

        val dm = getSystemService(Context.DOWNLOAD_SERVICE) as DownloadManager
        val downloadId = dm.enqueue(request)
        pendingDownloadId = downloadId

        registerDownloadCompleteReceiver()

        return downloadId
    }

    private fun registerDownloadCompleteReceiver() {
        downloadReceiver?.let {
            try { unregisterReceiver(it) } catch (_: Exception) {}
        }

        downloadReceiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context, intent: Intent) {
                val id = intent.getLongExtra(DownloadManager.EXTRA_DOWNLOAD_ID, -1)
                if (id != pendingDownloadId) return

                val filePath = getDownloadedFilePath(id)
                if (filePath != null) {
                    installApk(filePath)
                }
            }
        }

        registerReceiver(
            downloadReceiver,
            IntentFilter(DownloadManager.ACTION_DOWNLOAD_COMPLETE),
            Context.RECEIVER_NOT_EXPORTED
        )
    }

    /**
     * 通过 DownloadManager 查询下载完成的文件真实路径
     */
    private fun getDownloadedFilePath(downloadId: Long): String? {
        val dm = getSystemService(Context.DOWNLOAD_SERVICE) as DownloadManager
        val query = DownloadManager.Query().setFilterById(downloadId)
        val cursor: Cursor = dm.query(query)

        if (!cursor.moveToFirst()) {
            cursor.close()
            // fallback 到默认路径
            return "${Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS).absolutePath}/$pendingFileName"
        }

        val statusIndex = cursor.getColumnIndex(DownloadManager.COLUMN_STATUS)
        val status = cursor.getInt(statusIndex)
        if (status != DownloadManager.STATUS_SUCCESSFUL) {
            cursor.close()
            return null
        }

        // 优先用 COLUMN_LOCAL_URI
        val localUriIndex = cursor.getColumnIndex(DownloadManager.COLUMN_LOCAL_URI)
        var filePath: String? = null
        if (localUriIndex >= 0) {
            val localUri = cursor.getString(localUriIndex)
            if (localUri != null) {
                filePath = if (localUri.startsWith("file://")) {
                    Uri.parse(localUri).path
                } else if (localUri.startsWith("content://")) {
                    // content:// URI，尝试解析
                    resolveContentPath(localUri)
                } else {
                    localUri
                }
            }
        }

        cursor.close()

        // fallback
        if (filePath == null) {
            filePath = "${Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS).absolutePath}/$pendingFileName"
        }

        return filePath
    }

    private fun resolveContentPath(contentUri: String): String? {
        return try {
            val projection = arrayOf(MediaStore.Downloads.DATA)
            contentResolver.query(Uri.parse(contentUri), projection, null, null, null)?.use { cursor ->
                if (cursor.moveToFirst()) {
                    val dataIndex = cursor.getColumnIndexOrThrow(MediaStore.Downloads.DATA)
                    cursor.getString(dataIndex)
                } else null
            }
        } catch (e: Exception) {
            null
        }
    }

    private fun getDownloadStatus(downloadId: Long): Map<String, Any> {
        val dm = getSystemService(Context.DOWNLOAD_SERVICE) as DownloadManager
        val query = DownloadManager.Query().setFilterById(downloadId)
        val cursor: Cursor = dm.query(query)

        if (!cursor.moveToFirst()) {
            cursor.close()
            return mapOf("status" to "failed", "progress" to 0.0, "filePath" to "")
        }

        val statusIndex = cursor.getColumnIndex(DownloadManager.COLUMN_STATUS)
        val bytesDownloadedIndex = cursor.getColumnIndex(DownloadManager.COLUMN_BYTES_DOWNLOADED_SO_FAR)

        val status = cursor.getInt(statusIndex)
        val bytesDownloaded = cursor.getLong(bytesDownloadedIndex)

        // 获取文件路径
        val localUriIndex = cursor.getColumnIndex(DownloadManager.COLUMN_LOCAL_URI)
        var filePath = ""
        if (localUriIndex >= 0) {
            val localUri = cursor.getString(localUriIndex)
            if (localUri != null) {
                filePath = if (localUri.startsWith("file://")) {
                    Uri.parse(localUri).path ?: ""
                } else {
                    localUri
                }
            }
        }

        // 查询总大小
        val totalIndex = cursor.getColumnIndex(DownloadManager.COLUMN_TOTAL_SIZE_BYTES)
        var bytesTotal = 0L
        if (totalIndex >= 0) bytesTotal = cursor.getLong(totalIndex)

        cursor.close()

        val progress = if (bytesTotal > 0) bytesDownloaded.toDouble() / bytesTotal.toDouble() else 0.0

        val statusStr = when (status) {
            DownloadManager.STATUS_RUNNING -> "running"
            DownloadManager.STATUS_PAUSED -> "paused"
            DownloadManager.STATUS_SUCCESSFUL -> "success"
            DownloadManager.STATUS_FAILED -> "failed"
            else -> "unknown"
        }

        return mapOf(
            "status" to statusStr,
            "progress" to progress,
            "bytesDownloaded" to bytesDownloaded,
            "bytesTotal" to bytesTotal,
            "filePath" to filePath
        )
    }

    private fun installApk(filePath: String) {
        val file = File(filePath)
        if (!file.exists()) {
            // 尝试 fallback 路径
            val fallback = File("${Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS).absolutePath}/$pendingFileName")
            if (fallback.exists()) {
                triggerInstall(fallback)
            }
            return
        }
        triggerInstall(file)
    }

    private fun triggerInstall(file: File) {
        val intent = Intent(Intent.ACTION_VIEW)
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            val uri = FileProvider.getUriForFile(
                this,
                "${applicationContext.packageName}.fileprovider",
                file
            )
            intent.setDataAndType(uri, "application/vnd.android.package-archive")
        } else {
            intent.setDataAndType(Uri.fromFile(file), "application/vnd.android.package-archive")
        }

        startActivity(intent)
    }
}
