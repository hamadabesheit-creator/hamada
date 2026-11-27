package com.aserphone.mdm

import android.app.*
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import androidx.core.app.NotificationCompat
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL
import kotlin.concurrent.thread

class MdmService : Service() {
    private val handler = Handler(Looper.getMainLooper())
    private val dbUrl = "https://aser-phone-default-rtdb.firebaseio.com/devices"
    private val checkRunnable = object : Runnable {
        override fun run() {
            checkServerStatus()
            handler.postDelayed(this, 5000)
        }
    }
    override fun onCreate() {
        super.onCreate()
        startForegroundNotif()
        handler.post(checkRunnable)
    }
    private fun startForegroundNotif() {
        val channelId = "aser_mdm"
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(channelId, "ASER PHONE MDM", NotificationManager.IMPORTANCE_LOW)
            getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
        }
        val notif = NotificationCompat.Builder(this, channelId)
            .setContentTitle("ASER PHONE")
            .setContentText("نظام حماية الأقساط متصل")
            .setSmallIcon(android.R.drawable.ic_lock_idle_lock)
            .setOngoing(true)
            .build()
        startForeground(1, notif)
    }
    private fun checkServerStatus() {
        val prefs = getSharedPreferences("AserMdm", Context.MODE_PRIVATE)
        val imei = prefs.getString("IMEI", "") ?: ""
        if (imei.isEmpty()) return
        thread {
            try {
                val url = URL("$dbUrl/$imei.json")
                val conn = url.openConnection() as HttpURLConnection
                conn.requestMethod = "GET"
                conn.connectTimeout = 4000
                if (conn.responseCode == 200) {
                    val response = conn.inputStream.bufferedReader().readText()
                    if (response != "null" && response.isNotEmpty()) {
                        val json = JSONObject(response)
                        val status = json.optString("status", "active")
                        val message = json.optString("message", "يرجى سداد القسط المستحق.")
                        val amount = json.optString("installmentAmount", "")
                        val name = json.optString("customerName", "")
                        prefs.edit()
                            .putString("STATUS", status)
                            .putString("MESSAGE", message)
                            .putString("AMOUNT", amount)
                            .putString("NAME", name)
                            .apply()
                        if (status == "locked") {
                            val lockIntent = Intent(this, MainActivity::class.java).apply {
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
                            }
                            startActivity(lockIntent)
                        }
                    }
                }
            } catch (_: Exception) {}
        }
    }
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int = START_STICKY
    override fun onBind(intent: Intent?): IBinder? = null
}
