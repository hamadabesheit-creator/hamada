package com.aserphone.mdm

import android.app.Activity
import android.app.admin.DevicePolicyManager
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.text.InputType
import android.view.Gravity
import android.view.WindowManager
import android.widget.*

class MainActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.addFlags(
            WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON or
            WindowManager.LayoutParams.FLAG_DISMISS_KEYGUARD or
            WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED
        )
        val serviceIntent = Intent(this, MdmService::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            startForegroundService(serviceIntent)
        } else {
            startService(serviceIntent)
        }
        val prefs = getSharedPreferences("AserMdm", Context.MODE_PRIVATE)
        val imei = prefs.getString("IMEI", "") ?: ""
        val status = prefs.getString("STATUS", "active") ?: "active"
        if (imei.isEmpty()) {
            showSetupScreen(prefs)
        } else if (status == "locked") {
            showLockScreen(prefs)
        } else {
            showActiveScreen(imei)
        }
    }
    private fun showSetupScreen(prefs: android.content.SharedPreferences) {
        val layout = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setBackgroundColor(Color.parseColor("#0F172A"))
            setPadding(50, 50, 50, 50)
        }
        val title = TextView(this).apply {
            text = "ASER PHONE\nتفعيل نظام الأقساط"
            textSize = 22f
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
        }
        val input = EditText(this).apply {
            hint = "أدخل سيريال الهاتف ^(IMEI - 15 رقم^)"
            setHintTextColor(Color.GRAY)
            setTextColor(Color.WHITE)
            inputType = InputType.TYPE_CLASS_NUMBER
        }
        val saveBtn = Button(this).apply {
            text = "ربط الهاتف بالسيرفر"
            setBackgroundColor(Color.parseColor("#2563EB"))
            setTextColor(Color.WHITE)
            setOnClickListener {
                val enteredImei = input.text.toString().trim()
                if (enteredImei.length >= 10) {
                    prefs.edit().putString("IMEI", enteredImei).apply()
                    AserDeviceAdminReceiver.lockDownDevice(this@MainActivity)
                    recreate()
                } else {
                    Toast.makeText(this@MainActivity, "أدخل رقم IMEI صحيح", Toast.LENGTH_SHORT).show()
                }
            }
        }
        layout.addView(title)
        layout.addView(input)
        layout.addView(saveBtn)
        setContentView(layout)
    }
    private fun showLockScreen(prefs: android.content.SharedPreferences) {
        val dpm = getSystemService(Context.DEVICE_POLICY_SERVICE) as DevicePolicyManager
        if (dpm.isLockTaskPermitted(packageName)) {
            startLockTask()
        }
        val name = prefs.getString("NAME", "عميلنا العزيز")
        val amount = prefs.getString("AMOUNT", "")
        val msg = prefs.getString("MESSAGE", "تم إيقاف الهاتف مؤقتاً لتأخر سداد القسط.")
        val layout = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setBackgroundColor(Color.parseColor("#090D16"))
            setPadding(48, 48, 48, 48)
        }
        val title = TextView(this).apply {
            text = "ASER PHONE\nالجهاز مقفل مؤقتاً"
            textSize = 24f
            setTextColor(Color.parseColor("#EF4444"))
            gravity = Gravity.CENTER
        }
        val details = TextView(this).apply {
            text = "\nمرحباً $name\n$msg\n\nقيمة القسط: $amount ج.م\n\nطرق الدفع المعتمدة:\n• واتساب / فودافون كاش / إنستا باي:\n01008935594\n• مكالمات / فودافون كاش:\n01122855524"
            textSize = 16f
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
        }
        val callBtn = Button(this).apply {
            text = "اتصال بالإدارة ^(01008935594^)"
            setBackgroundColor(Color.parseColor("#16A34A"))
            setTextColor(Color.WHITE)
            setOnClickListener {
                startActivity(Intent(Intent.ACTION_DIAL, Uri.parse("tel:01008935594")))
            }
        }
        layout.addView(title)
        layout.addView(details)
        layout.addView(callBtn)
        setContentView(layout)
    }
    private fun showActiveScreen(imei: String) {
        val layout = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setBackgroundColor(Color.parseColor("#0F172A"))
            setPadding(48, 48, 48, 48)
        }
        val info = TextView(this).apply {
            text = "ASER PHONE\nحماية الأقساط نشطة\n\nIMEI: $imei\nللدعم الفني: 01008935594"
            textSize = 18f
            setTextColor(Color.parseColor("#10B981"))
            gravity = Gravity.CENTER
        }
        layout.addView(info)
        setContentView(layout)
    }
    override fun onBackPressed() {
        val status = getSharedPreferences("AserMdm", Context.MODE_PRIVATE).getString("STATUS", "active")
        if (status != "locked") {
            super.onBackPressed()
        }
    }
}
