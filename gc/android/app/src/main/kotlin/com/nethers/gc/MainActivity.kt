package com.nethers.gc

import android.content.Intent
import android.os.Build
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
  private val channelName = "com.nethers.gc/voice_background"

  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)

    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName).setMethodCallHandler { call, result ->
      when (call.method) {
        "start" -> {
          startVoiceForegroundService()
          result.success(null)
        }
        "stop" -> {
          stopVoiceForegroundService()
          result.success(null)
        }
        else -> result.notImplemented()
      }
    }
  }

  override fun onBackPressed() {
    // Make back behave like "minimize" on the root Flutter route, so the app stays warm in the background.
    moveTaskToBack(true)
  }

  private fun startVoiceForegroundService() {
    try {
      val intent = Intent(this, VoiceForegroundService::class.java)
      if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
        ContextCompat.startForegroundService(this, intent)
      } else {
        startService(intent)
      }
    } catch (_: Throwable) {
      // Ignore: if notifications are blocked the OS may reject a foreground service start.
    }
  }

  private fun stopVoiceForegroundService() {
    try {
      val intent = Intent(this, VoiceForegroundService::class.java)
      stopService(intent)
    } catch (_: Throwable) {
      // Ignore
    }
  }
}
