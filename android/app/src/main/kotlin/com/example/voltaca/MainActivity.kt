package com.example.voltaca

import android.content.ActivityNotFoundException
import android.content.ClipData
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {

    private val channelName = "wa_direct_share"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "isInstalled" -> {
                            val pkg = call.argument<String>("package")
                            if (pkg.isNullOrBlank()) {
                                result.error("INVALID_ARGS", "Missing package name", null)
                                return@setMethodCallHandler
                            }
                            result.success(isInstalled(pkg))
                        }

                        "share" -> {
                            val phone = call.argument<String>("phone")
                            val pkg = call.argument<String>("package")
                            if (phone.isNullOrBlank() || pkg.isNullOrBlank()) {
                                result.error("INVALID_ARGS", "Missing phone or package", null)
                                return@setMethodCallHandler
                            }
                            shareToChat(
                                phone = phone,
                                paths = call.argument<List<String>>("filePaths") ?: emptyList(),
                                text = call.argument<String>("text") ?: "",
                                pkg = pkg,
                            )
                            result.success(null)
                        }

                        "openChat" -> {
                            val phone = call.argument<String>("phone")
                            val pkg = call.argument<String>("package")
                            if (phone.isNullOrBlank() || pkg.isNullOrBlank()) {
                                result.error("INVALID_ARGS", "Missing phone or package", null)
                                return@setMethodCallHandler
                            }
                            openChatWithText(
                                phone = phone,
                                text = call.argument<String>("text") ?: "",
                                pkg = pkg,
                            )
                            result.success(null)
                        }

                        else -> result.notImplemented()
                    }
                } catch (e: ActivityNotFoundException) {
                    result.error("NOT_INSTALLED", "WhatsApp is not installed", null)
                } catch (e: Exception) {
                    result.error("SHARE_FAILED", e.message, null)
                }
            }
    }

    private fun isInstalled(pkg: String): Boolean = try {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            packageManager.getPackageInfo(pkg, PackageManager.PackageInfoFlags.of(0))
        } else {
            @Suppress("DEPRECATION")
            packageManager.getPackageInfo(pkg, 0)
        }
        true
    } catch (e: PackageManager.NameNotFoundException) {
        false
    }

    private fun buildShareIntent(
        uris: ArrayList<Uri>,
        paths: List<String>,
        text: String,
        pkg: String
    ): Intent {
        val intent = when {
            uris.isEmpty() -> Intent(Intent.ACTION_SEND).apply { type = "text/plain" }
            uris.size == 1 -> Intent(Intent.ACTION_SEND).apply {
                putExtra(Intent.EXTRA_STREAM, uris[0])
                type = mimeFor(paths)
            }
            else -> Intent(Intent.ACTION_SEND_MULTIPLE).apply {
                putParcelableArrayListExtra(Intent.EXTRA_STREAM, uris)
                type = mimeFor(paths)
            }
        }
        if (text.isNotEmpty()) intent.putExtra(Intent.EXTRA_TEXT, text)
        if (uris.isNotEmpty()) {
            val clip = ClipData.newRawUri("", uris[0])
            uris.drop(1).forEach { clip.addItem(ClipData.Item(it)) }
            intent.clipData = clip
        }
        intent.setPackage(pkg)
        intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        return intent
    }

    private fun shareToChat(phone: String, paths: List<String>, text: String, pkg: String) {
        if (!isInstalled(pkg)) throw ActivityNotFoundException()

        val files = paths.map { File(it) }
        require(files.isNotEmpty()) { "No file to share" }
        files.forEach { f ->
            require(f.isFile && f.length() > 0) { "File missing or empty" }
            require(f.extension.equals("pdf", ignoreCase = true)) { "Only PDF files" }
            require(f.canonicalFile.parentFile?.name == "wa_share_pdfs") {
                "File must be in wa_share_pdfs"
            }
        }

        val authority = "$packageName.fileprovider"
        val uris = ArrayList<Uri>(
            files.map { FileProvider.getUriForFile(this, authority, it) }
        )

        val directIntent = buildShareIntent(uris, paths, text, pkg).apply {
            putExtra("jid", "$phone@s.whatsapp.net")
        }

        try {
            startActivity(directIntent)
        } catch (e: Exception) {
            val fallbackIntent = buildShareIntent(uris, paths, text, pkg)
            startActivity(fallbackIntent)
        }
    }

    private fun openChatWithText(phone: String, text: String, pkg: String) {
        if (!isInstalled(pkg)) throw ActivityNotFoundException()

        val url = "https://api.whatsapp.com/send?phone=$phone&text=${Uri.encode(text)}"
        val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url)).apply {
            setPackage(pkg)
        }
        startActivity(intent)
    }

    private fun mimeFor(paths: List<String>): String {
        val ext = paths.map { it.substringAfterLast('.', "").lowercase() }
        val images = setOf("jpg", "jpeg", "png", "webp", "gif", "heic")
        return when {
            ext.all { it == "pdf" } -> "application/pdf"
            ext.all { it in images } -> "image/*"
            else -> "*/*"
        }
    }
}
