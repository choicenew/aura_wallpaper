package com.yours.aura_wallpaper

import android.app.WallpaperManager
import android.content.Intent
import android.graphics.BitmapFactory
import android.provider.MediaStore
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import java.io.File
import java.io.IOException

class MainActivity : FlutterActivity(), WallpaperHostApi {

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // 挂载 Pigeon 强类型通信宿主实现
        WallpaperHostApi.setUp(flutterEngine.dartExecutor.binaryMessenger, this)
    }

    override fun setHomeScreenWallpaper(filePath: String, callback: (Result<Boolean>) -> Unit) {
        try {
            val bitmap = BitmapFactory.decodeFile(filePath)
            val wallpaperManager = WallpaperManager.getInstance(context)
            wallpaperManager.setBitmap(bitmap, null, true, WallpaperManager.FLAG_SYSTEM)
            callback(Result.success(true))
        } catch (e: IOException) {
            callback(Result.failure(FlutterError("IO_ERROR", e.message, null)))
        } catch (e: Exception) {
            callback(Result.failure(FlutterError("UNKNOWN_ERROR", e.message, null)))
        }
    }

    override fun setLockScreenWallpaper(filePath: String, callback: (Result<Boolean>) -> Unit) {
        try {
            val bitmap = BitmapFactory.decodeFile(filePath)
            val wallpaperManager = WallpaperManager.getInstance(context)
            wallpaperManager.setBitmap(bitmap, null, true, WallpaperManager.FLAG_LOCK)
            callback(Result.success(true))
        } catch (e: IOException) {
            callback(Result.failure(FlutterError("IO_ERROR", e.message, null)))
        } catch (e: Exception) {
            callback(Result.failure(FlutterError("UNKNOWN_ERROR", e.message, null)))
        }
    }

    override fun setBothWallpapers(filePath: String, callback: (Result<Boolean>) -> Unit) {
        try {
            val bitmap = BitmapFactory.decodeFile(filePath)
            val wallpaperManager = WallpaperManager.getInstance(context)
            wallpaperManager.setBitmap(bitmap)
            callback(Result.success(true))
        } catch (e: IOException) {
            callback(Result.failure(FlutterError("IO_ERROR", e.message, null)))
        } catch (e: Exception) {
            callback(Result.failure(FlutterError("UNKNOWN_ERROR", e.message, null)))
        }
    }

    override fun shareWallpaper(filePath: String, callback: (Result<Boolean>) -> Unit) {
        try {
            val file = File(filePath)
            if (file.exists()) {
                val uri = FileProvider.getUriForFile(
                    context,
                    "${context.packageName}.fileprovider",
                    file
                )
                val intent = Intent(Intent.ACTION_SEND).apply {
                    type = "image/*"
                    putExtra(Intent.EXTRA_STREAM, uri)
                    addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                }
                startActivity(Intent.createChooser(intent, "Share Wallpaper"))
                callback(Result.success(true))
            } else {
                callback(Result.failure(FlutterError("FILE_NOT_FOUND", "File does not exist: $filePath", null)))
            }
        } catch (e: Exception) {
            callback(Result.failure(FlutterError("SHARE_ERROR", e.message, null)))
        }
    }

    override fun saveWallpaperToGallery(filePath: String, callback: (Result<Boolean>) -> Unit) {
        try {
            val file = File(filePath)
            val bitmap = BitmapFactory.decodeFile(filePath)
            val savedImageURL = MediaStore.Images.Media.insertImage(
                contentResolver,
                bitmap,
                file.name,
                "Downloaded via Aura Wallpaper"
            )
            if (savedImageURL != null) {
                callback(Result.success(true))
            } else {
                callback(Result.failure(FlutterError("SAVE_FAILED", "Failed to save image to gallery", null)))
            }
        } catch (e: Exception) {
            callback(Result.failure(FlutterError("SAVE_FAILED", e.message, null)))
        }
    }
}
