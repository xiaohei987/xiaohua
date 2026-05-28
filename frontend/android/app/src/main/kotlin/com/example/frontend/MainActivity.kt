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
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.frontend/update"
    private var downloadReceiver: BroadcastReceiver? = null
    private var pendingDownloadId: Long = -1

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
                        val id = enqueueDownload(url, fileName)
                        if (id != -1L) {
                            result.success(id)
                        } else {
                            result.error("DOWNLOAD_ERROR", "无法启动下载", null)
                        }
                    }
                    "getDownloadStatus" -> {
                        val id = call.argument<Long>("downloadId") ?: -1L
                        val status = getDownloadStatus(id)
                        result.success(status)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onDestroy() {
        super.onDestroy()
        downloadReceiver?.let { unregisterReceiver(it) }
    }

    /**
     * 使用系统 DownloadManager 在后台下载 APK
     */
    private fun enqueueDownload(url: String, fileName: String): Long {
        val request = DownloadManager.Request(Uri.parse(url)).apply {
            setTitle("小桦补习班 更新")
            setDescription("正在下载新版本...")
            setNotificationVisibility(
                DownloadManager.Request.VISIBILITY_VISIBLE_NOTIFY_COMPLETED
            )
            setDestinationInExternalPublicDir(Environment.DIRECTORY_DOWNLOADS, fileName)
            // 允许明文 HTTP
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                // Android 10+ 不需要 WRITE_EXTERNAL_STORAGE，但需要设置这段
            }
        }

        val dm = getSystemService(Context.DOWNLOAD_SERVICE) as DownloadManager
        val downloadId = dm.enqueue(request)
        pendingDownloadId = downloadId

        // 注册下载完成广播
        registerDownloadCompleteReceiver(dm, fileName)

        return downloadId
    }

    /**
     * 注册下载完成广播，下载完成后自动弹出安装
     */
    private fun registerDownloadCompleteReceiver(dm: DownloadManager, fileName: String) {
        downloadReceiver?.let { unregisterReceiver(it) }

        downloadReceiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context, intent: Intent) {
                val id = intent.getLongExtra(DownloadManager.EXTRA_DOWNLOAD_ID, -1)
                if (id != pendingDownloadId) return

                val filePath = "${Environment.getExternalStoragePublicDirectory(
                    Environment.DIRECTORY_DOWNLOADS
                ).absolutePath}/$fileName"
                installApk(filePath)
            }
        }

        registerReceiver(
            downloadReceiver,
            IntentFilter(DownloadManager.ACTION_DOWNLOAD_COMPLETE),
            Context.RECEIVER_NOT_EXPORTED
        )
    }

    /**
     * 查询下载进度，返回 Map: {status, progress, filePath}
     * status: "running" | "paused" | "success" | "failed"
     */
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
        val bytesTotalIndex = cursor.getColumnIndex(DownloadManager.COLUMN_LOCAL_URI)

        val status = cursor.getInt(statusIndex)
        val bytesDownloaded = cursor.getLong(bytesDownloadedIndex)
        val localUri = if (bytesTotalIndex >= 0) cursor.getString(bytesTotalIndex) else ""

        cursor.close()

        // 查询总大小
        val totalQuery = DownloadManager.Query().setFilterById(downloadId)
        val totalCursor = dm.query(totalQuery)
        var bytesTotal = 0L
        if (totalCursor.moveToFirst()) {
            val totalIndex = totalCursor.getColumnIndex(DownloadManager.COLUMN_TOTAL_SIZE_BYTES)
            if (totalIndex >= 0) bytesTotal = totalCursor.getLong(totalIndex)
        }
        totalCursor.close()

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
            "filePath" to (localUri ?: "")
        )
    }

    private fun installApk(filePath: String) {
        val file = File(filePath)
        if (!file.exists()) return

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
