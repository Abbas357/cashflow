package com.finance.cash_flow

import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.provider.ContactsContract
import android.telephony.TelephonyManager
import android.util.AtomicFile
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.TimeZone

// A fragment activity: the fingerprint prompt (local_auth) opens over nothing else.
class MainActivity : FlutterFragmentActivity() {
    private var contactResult: MethodChannel.Result? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        // Android starts an app it had stopped, or one opened from the recent apps, with the intent of its first
        // start. If that was a shortcut on the icon, it would open the form again without being asked.
        val again = intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        if (savedInstanceState != null || again) intent.removeExtra(SHORTCUT)
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        // Tells the app which country the phone is in. None of this needs a permission.
        MethodChannel(messenger, "com.finance.cash_flow/region")
            .setMethodCallHandler { call, result ->
                if (call.method != "hints") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val phone = getSystemService(Context.TELEPHONY_SERVICE) as? TelephonyManager
                result.success(
                    mapOf(
                        "sim" to phone?.simCountryIso,
                        "network" to phone?.networkCountryIso,
                        "zone" to TimeZone.getDefault().id,
                    ),
                )
            }

        // For a crash report and Send feedback. None of this needs a permission.
        MethodChannel(messenger, "com.finance.cash_flow/phone")
            .setMethodCallHandler { call, result ->
                if (call.method != "info") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                result.success(mapOf("model" to Build.MODEL, "android" to Build.VERSION.RELEASE))
            }

        // The app lock (lib/services/lock_phone.dart).
        MethodChannel(messenger, "com.finance.cash_flow/lock")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "read" -> result.success(readLock())
                    "write" -> {
                        writeLock(call.arguments as String?)
                        result.success(null)
                    }
                    "hidingStopsScreenshots" -> result.success(Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU)
                    "hideInRecents" -> {
                        hideInRecents(call.arguments as Boolean)
                        result.success(null)
                    }
                    "leave" -> result.success(moveTaskToBack(true))
                    else -> result.notImplemented()
                }
            }

        // Opens the phone's own contact list to pick one person.
        // The phone hands back only the row that was tapped, so the app
        // needs no permission to read contacts and never sees the others.
        MethodChannel(messenger, "com.finance.cash_flow/contacts")
            .setMethodCallHandler { call, result ->
                if (call.method != "pick") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val list = if (call.argument<String>("kind") == "email") {
                    ContactsContract.CommonDataKinds.Email.CONTENT_URI
                } else {
                    ContactsContract.CommonDataKinds.Phone.CONTENT_URI
                }
                contactResult?.success(null)
                contactResult = result
                try {
                    startActivityForResult(Intent(Intent.ACTION_PICK, list), PICK_CONTACT)
                } catch (e: ActivityNotFoundException) {
                    contactResult = null
                    result.success(null)
                }
            }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != PICK_CONTACT) {
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val result = contactResult ?: return
        contactResult = null
        val row = data?.data
        if (resultCode != RESULT_OK || row == null) {
            result.success(null)
            return
        }
        var picked: Map<String, String?>? = null
        try {
            // DATA1 is the number in a phone row and the address in an email row.
            val columns = arrayOf(ContactsContract.Contacts.DISPLAY_NAME, ContactsContract.Data.DATA1)
            contentResolver.query(row, columns, null, null, null)?.use { c ->
                if (c.moveToFirst()) picked = mapOf("name" to c.getString(0), "value" to c.getString(1))
            }
        } catch (e: Exception) {
            // Nothing picked: the form stays as it was.
        }
        result.success(picked)
    }

    // Android leaves this folder out of its backup, so a new phone starts without a lock.
    private fun lockFile() = AtomicFile(File(noBackupFilesDir, "app_lock.json"))

    private fun readLock(): String? {
        val file = lockFile()
        return if (file.baseFile.exists()) file.readFully().decodeToString() else null
    }

    private fun writeLock(text: String?) {
        val file = lockFile()
        if (text == null) return file.delete()
        val out = file.startWrite()
        try {
            out.write(text.encodeToByteArray())
            file.finishWrite(out)
        } catch (e: Exception) {
            file.failWrite(out)
            throw e
        }
    }

    private fun hideInRecents(hide: Boolean) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            setRecentsScreenshotEnabled(!hide)
        } else if (hide) {
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        } else {
            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
    }

    private companion object {
        const val PICK_CONTACT = 4701

        // What the package quick_actions names a shortcut's extra (EXTRA_ACTION in its QuickActions.java).
        const val SHORTCUT = "some unique action key"
    }
}
