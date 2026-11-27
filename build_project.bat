@echo off
chcp 65001 >nul
mkdir ".github\workflows" 2>nul
mkdir "app\src\main\res\xml" 2>nul
mkdir "app\src\main\java\com\aserphone\mdm" 2>nul

(
echo name: Build ASER PHONE APK
echo.
echo on:
echo   workflow_dispatch:
echo   push:
echo     branches: [ main ]
echo.
echo jobs:
echo   build:
echo     runs-on: ubuntu-latest
echo     steps:
echo       - name: Checkout code
echo         uses: actions/checkout@v4
echo       - name: Set up JDK 17
echo         uses: actions/setup-java@v4
echo         with:
echo           distribution: 'temurin'
echo           java-version: '17'
echo       - name: Setup Android SDK
echo         uses: android-actions/setup-android@v3
echo       - name: Create Gradle Wrapper and Build APK
echo         run: ^|
echo           gradle wrapper --gradle-version 8.4 --distribution-type bin
echo           chmod +x ./gradlew
echo           ./gradlew assembleDebug --stacktrace
echo       - name: Upload APK Artifact
echo         uses: actions/upload-artifact@v4
echo         if: always^(^)
echo         with:
echo           name: aser-phone-mdm-apk
echo           path: app/build/outputs/apk/debug/app-debug.apk
) > ".github\workflows\main.yml"

(
echo pluginManagement {
echo     repositories {
echo         google^(^)
echo         mavenCentral^(^)
echo         gradlePluginPortal^(^)
echo     }
echo }
echo dependencyResolutionManagement {
echo     repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS^)
echo     repositories {
echo         google^(^)
echo         mavenCentral^(^)
echo     }
echo }
echo rootProject.name = "AserPhoneMDM"
echo include ':app'
) > "settings.gradle"

(
echo plugins {
echo     id 'com.android.application' version '8.2.2' apply false
echo     id 'org.jetbrains.kotlin.android' version '1.9.22' apply false
echo }
) > "build.gradle"

(
echo plugins {
echo     id 'com.android.application'
echo     id 'org.jetbrains.kotlin.android'
echo }
echo.
echo android {
echo     namespace 'com.aserphone.mdm'
echo     compileSdk 34
echo.
echo     defaultConfig {
echo         applicationId "com.aserphone.mdm"
echo         minSdk 26
echo         targetSdk 34
echo         versionCode 1
echo         versionName "1.0"
echo     }
echo.
echo     buildTypes {
echo         release {
echo             minifyEnabled false
echo         }
echo     }
echo     compileOptions {
echo         sourceCompatibility JavaVersion.VERSION_17
echo         targetCompatibility JavaVersion.VERSION_17
echo     }
echo     kotlinOptions {
echo         jvmTarget = '17'
echo     }
echo }
echo.
echo dependencies {
echo     implementation 'androidx.core:core-ktx:1.12.0'
echo     implementation 'androidx.appcompat:appcompat:1.6.1'
echo }
) > "app\build.gradle"

(
echo ^<?xml version="1.0" encoding="utf-8"?^>
echo ^<manifest xmlns:android="http://schemas.android.com/apk/res/android"^>
echo     ^<uses-permission android:name="android.permission.INTERNET" /^>
echo     ^<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" /^>
echo     ^<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" /^>
echo     ^<uses-permission android:name="android.permission.FOREGROUND_SERVICE" /^>
echo     ^<uses-permission android:name="android.permission.FOREGROUND_SERVICE_DATA_SYNC" /^>
echo     ^<uses-permission android:name="android.permission.CALL_PHONE" /^>
echo     ^<uses-permission android:name="android.permission.SYSTEM_ALERT_WINDOW" /^>
echo     ^<application android:allowBackup="false" android:label="ASER PHONE MDM" android:theme="@style/Theme.AppCompat.NoActionBar"^>
echo         ^<activity android:name=".MainActivity" android:exported="true" android:launchMode="singleTask" android:lockTaskMode="if_whitelisted" android:screenOrientation="portrait" android:excludeFromRecents="true"^>
echo             ^<intent-filter^>
echo                 ^<action android:name="android.intent.action.MAIN" /^>
echo                 ^<category android:name="android.intent.category.HOME" /^>
echo                 ^<category android:name="android.intent.category.DEFAULT" /^>
echo                 ^<category android:name="android.intent.category.LAUNCHER" /^>
echo             ^</intent-filter^>
echo         ^</activity^>
echo         ^<receiver android:name=".AserDeviceAdminReceiver" android:exported="true" android:permission="android.permission.BIND_DEVICE_ADMIN"^>
echo             ^<meta-data android:name="android.app.device_admin" android:resource="@xml/device_admin_policies" /^>
echo             ^<intent-filter^>
echo                 ^<action android:name="android.app.action.DEVICE_ADMIN_ENABLED" /^>
echo                 ^<action android:name="android.app.action.PROFILE_PROVISIONING_COMPLETE" /^>
echo             ^</intent-filter^>
echo         ^</receiver^>
echo         ^<receiver android:name=".BootReceiver" android:enabled="true" android:exported="true"^>
echo             ^<intent-filter^>
echo                 ^<action android:name="android.intent.action.BOOT_COMPLETED" /^>
echo                 ^<action android:name="android.intent.action.LOCKED_BOOT_COMPLETED" /^>
echo             ^</intent-filter^>
echo         ^</receiver^>
echo         ^<service android:name=".MdmService" android:enabled="true" android:exported="false" android:foregroundServiceType="dataSync" /^>
echo     ^</application^>
echo ^</manifest^>
) > "app\src\main\AndroidManifest.xml"

(
echo ^<?xml version="1.0" encoding="utf-8"?^>
echo ^<device-admin xmlns:android="http://schemas.android.com/apk/res/android"^>
echo     ^<uses-policies^>
echo         ^<force-lock /^>
echo         ^<wipe-data /^>
echo         ^<reset-password /^>
echo     ^</uses-policies^>
echo ^</device-admin^>
) > "app\src\main\res\xml\device_admin_policies.xml"

(
echo package com.aserphone.mdm
echo.
echo import android.app.admin.DeviceAdminReceiver
echo import android.app.admin.DevicePolicyManager
echo import android.content.ComponentName
echo import android.content.Context
echo import android.content.Intent
echo import android.os.UserManager
echo.
echo class AserDeviceAdminReceiver : DeviceAdminReceiver^(^) {
echo     override fun onProfileProvisioningComplete^(context: Context, intent: Intent^) {
echo         super.onProfileProvisioningComplete^(context, intent^)
echo         lockDownDevice^(context^)
echo     }
echo     override fun onEnabled^(context: Context, intent: Intent^) {
echo         super.onEnabled^(context, intent^)
echo         lockDownDevice^(context^)
echo     }
echo     companion object {
echo         fun lockDownDevice^(context: Context^) {
echo             val dpm = context.getSystemService^(Context.DEVICE_POLICY_SERVICE^) as DevicePolicyManager
echo             val admin = ComponentName^(context, AserDeviceAdminReceiver::class.java^)
echo             if ^(dpm.isDeviceOwnerApp^(context.packageName^)^) {
echo                 dpm.addUserRestriction^(admin, UserManager.DISALLOW_FACTORY_RESET^)
echo                 dpm.addUserRestriction^(admin, UserManager.DISALLOW_DEBUGGING_FEATURES^)
echo                 dpm.addUserRestriction^(admin, UserManager.DISALLOW_SAFE_BOOT^)
echo                 dpm.setUninstallBlocked^(admin, context.packageName, true^)
echo                 dpm.setLockTaskPackages^(admin, arrayOf^(context.packageName^)^)
echo             }
echo         }
echo     }
echo }
) > "app\src\main\java\com\aserphone\mdm\AserDeviceAdminReceiver.kt"

(
echo package com.aserphone.mdm
echo.
echo import android.content.BroadcastReceiver
echo import android.content.Context
echo import android.content.Intent
echo import android.os.Build
echo.
echo class BootReceiver : BroadcastReceiver^(^) {
echo     override fun onReceive^(context: Context, intent: Intent^) {
echo         val serviceIntent = Intent^(context, MdmService::class.java^)
echo         if ^(Build.VERSION.SDK_INT ^>= Build.VERSION_CODES.O^) {
echo             context.startForegroundService^(serviceIntent^)
echo         } else {
echo             context.startService^(serviceIntent^)
echo         }
echo     }
echo }
) > "app\src\main\java\com\aserphone\mdm\BootReceiver.kt"

(
echo package com.aserphone.mdm
echo.
echo import android.app.*
echo import android.content.Context
echo import android.content.Intent
echo import android.os.Build
echo import android.os.Handler
echo import android.os.IBinder
echo import android.os.Looper
echo import androidx.core.app.NotificationCompat
echo import org.json.JSONObject
echo import java.net.HttpURLConnection
echo import java.net.URL
echo import kotlin.concurrent.thread
echo.
echo class MdmService : Service^(^) {
echo     private val handler = Handler^(Looper.getMainLooper^(^)^)
echo     private val dbUrl = "https://aser-phone-default-rtdb.firebaseio.com/devices"
echo     private val checkRunnable = object : Runnable {
echo         override fun run^(^) {
echo             checkServerStatus^(^)
echo             handler.postDelayed^(this, 5000^)
echo         }
echo     }
echo     override fun onCreate^(^) {
echo         super.onCreate^(^)
echo         startForegroundNotif^(^)
echo         handler.post^(checkRunnable^)
echo     }
echo     private fun startForegroundNotif^(^) {
echo         val channelId = "aser_mdm"
echo         if ^(Build.VERSION.SDK_INT ^>= Build.VERSION_CODES.O^) {
echo             val channel = NotificationChannel^(channelId, "ASER PHONE MDM", NotificationManager.IMPORTANCE_LOW^)
echo             getSystemService^(NotificationManager::class.java^).createNotificationChannel^(channel^)
echo         }
echo         val notif = NotificationCompat.Builder^(this, channelId^)
echo             .setContentTitle^("ASER PHONE"^)
echo             .setContentText^("نظام حماية الأقساط متصل"^)
echo             .setSmallIcon^(android.R.drawable.ic_lock_idle_lock^)
echo             .setOngoing^(true^)
echo             .build^(^)
echo         startForeground^(1, notif^)
echo     }
echo     private fun checkServerStatus^(^) {
echo         val prefs = getSharedPreferences^("AserMdm", Context.MODE_PRIVATE^)
echo         val imei = prefs.getString^("IMEI", ""^) ?: ""
echo         if ^(imei.isEmpty^(^)^) return
echo         thread {
echo             try {
echo                 val url = URL^("$dbUrl/$imei.json"^)
echo                 val conn = url.openConnection^(^) as HttpURLConnection
echo                 conn.requestMethod = "GET"
echo                 conn.connectTimeout = 4000
echo                 if ^(conn.responseCode == 200^) {
echo                     val response = conn.inputStream.bufferedReader^(^).readText^(^)
echo                     if ^(response != "null" ^&^& response.isNotEmpty^(^)^) {
echo                         val json = JSONObject^(response^)
echo                         val status = json.optString^("status", "active"^)
echo                         val message = json.optString^("message", "يرجى سداد القسط المستحق."^)
echo                         val amount = json.optString^("installmentAmount", ""^)
echo                         val name = json.optString^("customerName", ""^)
echo                         prefs.edit^(^)
echo                             .putString^("STATUS", status^)
echo                             .putString^("MESSAGE", message^)
echo                             .putString^("AMOUNT", amount^)
echo                             .putString^("NAME", name^)
echo                             .apply^(^)
echo                         if ^(status == "locked"^) {
echo                             val lockIntent = Intent^(this, MainActivity::class.java^).apply {
echo                                 addFlags^(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP^)
echo                             }
echo                             startActivity^(lockIntent^)
echo                         }
echo                     }
echo                 }
echo             } catch ^(_: Exception^) {}
echo         }
echo     }
echo     override fun onStartCommand^(intent: Intent?, flags: Int, startId: Int^): Int = START_STICKY
echo     override fun onBind^(intent: Intent?^): IBinder? = null
echo }
) > "app\src\main\java\com\aserphone\mdm\MdmService.kt"

(
echo package com.aserphone.mdm
echo.
echo import android.app.Activity
echo import android.app.admin.DevicePolicyManager
echo import android.content.Context
echo import android.content.Intent
echo import android.graphics.Color
echo import android.net.Uri
echo import android.os.Build
echo import android.os.Bundle
echo import android.text.InputType
echo import android.view.Gravity
echo import android.view.WindowManager
echo import android.widget.*
echo.
echo class MainActivity : Activity^(^) {
echo     override fun onCreate^(savedInstanceState: Bundle?^) {
echo         super.onCreate^(savedInstanceState^)
echo         window.addFlags^(
echo             WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON or
echo             WindowManager.LayoutParams.FLAG_DISMISS_KEYGUARD or
echo             WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED
echo         ^)
echo         val serviceIntent = Intent^(this, MdmService::class.java^)
echo         if ^(Build.VERSION.SDK_INT ^>= Build.VERSION_CODES.O^) {
echo             startForegroundService^(serviceIntent^)
echo         } else {
echo             startService^(serviceIntent^)
echo         }
echo         val prefs = getSharedPreferences^("AserMdm", Context.MODE_PRIVATE^)
echo         val imei = prefs.getString^("IMEI", ""^) ?: ""
echo         val status = prefs.getString^("STATUS", "active"^) ?: "active"
echo         if ^(imei.isEmpty^(^)^) {
echo             showSetupScreen^(prefs^)
echo         } else if ^(status == "locked"^) {
echo             showLockScreen^(prefs^)
echo         } else {
echo             showActiveScreen^(imei^)
echo         }
echo     }
echo     private fun showSetupScreen^(prefs: android.content.SharedPreferences^) {
echo         val layout = LinearLayout^(this^).apply {
echo             orientation = LinearLayout.VERTICAL
echo             gravity = Gravity.CENTER
echo             setBackgroundColor^(Color.parseColor^("#0F172A"^)^)
echo             setPadding^(50, 50, 50, 50^)
echo         }
echo         val title = TextView^(this^).apply {
echo             text = "ASER PHONE\nتفعيل نظام الأقساط"
echo             textSize = 22f
echo             setTextColor^(Color.WHITE^)
echo             gravity = Gravity.CENTER
echo         }
echo         val input = EditText^(this^).apply {
echo             hint = "أدخل سيريال الهاتف ^(IMEI - 15 رقم^)"
echo             setHintTextColor^(Color.GRAY^)
echo             setTextColor^(Color.WHITE^)
echo             inputType = InputType.TYPE_CLASS_NUMBER
echo         }
echo         val saveBtn = Button^(this^).apply {
echo             text = "ربط الهاتف بالسيرفر"
echo             setBackgroundColor^(Color.parseColor^("#2563EB"^)^)
echo             setTextColor^(Color.WHITE^)
echo             setOnClickListener {
echo                 val enteredImei = input.text.toString^(^).trim^(^)
echo                 if ^(enteredImei.length ^>= 10^) {
echo                     prefs.edit^(^).putString^("IMEI", enteredImei^).apply^(^)
echo                     AserDeviceAdminReceiver.lockDownDevice^(this@MainActivity^)
echo                     recreate^(^)
echo                 } else {
echo                     Toast.makeText^(this@MainActivity, "أدخل رقم IMEI صحيح", Toast.LENGTH_SHORT^).show^(^)
echo                 }
echo             }
echo         }
echo         layout.addView^(title^)
echo         layout.addView^(input^)
echo         layout.addView^(saveBtn^)
echo         setContentView^(layout^)
echo     }
echo     private fun showLockScreen^(prefs: android.content.SharedPreferences^) {
echo         val dpm = getSystemService^(Context.DEVICE_POLICY_SERVICE^) as DevicePolicyManager
echo         if ^(dpm.isLockTaskPermitted^(packageName^)^) {
echo             startLockTask^(^)
echo         }
echo         val name = prefs.getString^("NAME", "عميلنا العزيز"^)
echo         val amount = prefs.getString^("AMOUNT", ""^)
echo         val msg = prefs.getString^("MESSAGE", "تم إيقاف الهاتف مؤقتاً لتأخر سداد القسط."^)
echo         val layout = LinearLayout^(this^).apply {
echo             orientation = LinearLayout.VERTICAL
echo             gravity = Gravity.CENTER
echo             setBackgroundColor^(Color.parseColor^("#090D16"^)^)
echo             setPadding^(48, 48, 48, 48^)
echo         }
echo         val title = TextView^(this^).apply {
echo             text = "ASER PHONE\nالجهاز مقفل مؤقتاً"
echo             textSize = 24f
echo             setTextColor^(Color.parseColor^("#EF4444"^)^)
echo             gravity = Gravity.CENTER
echo         }
echo         val details = TextView^(this^).apply {
echo             text = "\nمرحباً $name\n$msg\n\nقيمة القسط: $amount ج.م\n\nطرق الدفع المعتمدة:\n• واتساب / فودافون كاش / إنستا باي:\n01008935594\n• مكالمات / فودافون كاش:\n01122855524"
echo             textSize = 16f
echo             setTextColor^(Color.WHITE^)
echo             gravity = Gravity.CENTER
echo         }
echo         val callBtn = Button^(this^).apply {
echo             text = "اتصال بالإدارة ^(01008935594^)"
echo             setBackgroundColor^(Color.parseColor^("#16A34A"^)^)
echo             setTextColor^(Color.WHITE^)
echo             setOnClickListener {
echo                 startActivity^(Intent^(Intent.ACTION_DIAL, Uri.parse^("tel:01008935594"^)^)^)
echo             }
echo         }
echo         layout.addView^(title^)
echo         layout.addView^(details^)
echo         layout.addView^(callBtn^)
echo         setContentView^(layout^)
echo     }
echo     private fun showActiveScreen^(imei: String^) {
echo         val layout = LinearLayout^(this^).apply {
echo             orientation = LinearLayout.VERTICAL
echo             gravity = Gravity.CENTER
echo             setBackgroundColor^(Color.parseColor^("#0F172A"^)^)
echo             setPadding^(48, 48, 48, 48^)
echo         }
echo         val info = TextView^(this^).apply {
echo             text = "ASER PHONE\nحماية الأقساط نشطة\n\nIMEI: $imei\nللدعم الفني: 01008935594"
echo             textSize = 18f
echo             setTextColor^(Color.parseColor^("#10B981"^)^)
echo             gravity = Gravity.CENTER
echo         }
echo         layout.addView^(info^)
echo         setContentView^(layout^)
echo     }
echo     override fun onBackPressed^(^) {
echo         val status = getSharedPreferences^("AserMdm", Context.MODE_PRIVATE^).getString^("STATUS", "active"^)
echo         if ^(status != "locked"^) {
echo             super.onBackPressed^(^)
echo         }
echo     }
echo }
) > "app\src\main\java\com\aserphone\mdm\MainActivity.kt"

echo Done!
pause