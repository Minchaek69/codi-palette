package kr.ac.yonsei.gai3008.final_starter

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.ContentValues
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.ImageDecoder
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

/** 사진 고르기 — lib/data/photo_picker_channel.dart가 부른다. 긴 변 800px JPEG로 줄여 돌려준다. */
class MainActivity : FlutterActivity() {
    private var pending: MethodChannel.Result? = null
    private var photoUri: Uri? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "codi_palette/photo")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "camera" -> open(cameraIntent(), CAMERA, result)
                    "gallery" -> open(
                        Intent(Intent.ACTION_GET_CONTENT).setType("image/*"), GALLERY, result
                    )
                    else -> result.notImplemented()
                }
            }
    }

    private fun cameraIntent(): Intent {
        val intent = Intent(MediaStore.ACTION_IMAGE_CAPTURE)
        // Android 10+: 권한 없이 사진첩에 원본을 저장한다. 그보다 낮으면 작은 미리보기만 받는다.
        photoUri = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            contentResolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, ContentValues())
        } else {
            null
        }
        photoUri?.let { intent.putExtra(MediaStore.EXTRA_OUTPUT, it) }
        return intent
    }

    private fun open(intent: Intent, code: Int, result: MethodChannel.Result) {
        if (pending != null) {
            result.success(null)
            return
        }
        try {
            @Suppress("DEPRECATION")
            startActivityForResult(intent, code)
            pending = result
        } catch (e: ActivityNotFoundException) {
            discardPhoto()
            result.error("unavailable", "사진을 가져올 앱이 없습니다.", null)
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != CAMERA && requestCode != GALLERY) {
            @Suppress("DEPRECATION")
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val result = pending ?: return
        pending = null
        if (resultCode != Activity.RESULT_OK) {
            if (requestCode == CAMERA) discardPhoto()
            result.success(null)
            return
        }
        try {
            val uri = if (requestCode == CAMERA) photoUri else data?.data
            @Suppress("DEPRECATION")
            val bitmap = if (uri != null) decode(uri) else data?.extras?.get("data") as? Bitmap
            result.success(bitmap?.let { shrink(it) })
        } catch (e: Exception) {
            result.error("failed", "사진을 읽지 못했습니다.", null)
        }
    }

    /** 찍지 않고 닫으면 미리 만든 빈 사진 항목을 지운다 */
    private fun discardPhoto() {
        photoUri?.let { contentResolver.delete(it, null, null) }
        photoUri = null
    }

    private fun decode(uri: Uri): Bitmap? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            // ImageDecoder는 사진의 회전 정보까지 적용한다
            ImageDecoder.decodeBitmap(ImageDecoder.createSource(contentResolver, uri)) { decoder, _, _ ->
                decoder.allocator = ImageDecoder.ALLOCATOR_SOFTWARE
            }
        } else {
            contentResolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it) }
        }

    private fun shrink(bitmap: Bitmap): ByteArray {
        val scale = minOf(1f, 800f / maxOf(bitmap.width, bitmap.height))
        val small = Bitmap.createScaledBitmap(
            bitmap, (bitmap.width * scale).toInt(), (bitmap.height * scale).toInt(), true
        )
        return ByteArrayOutputStream().use {
            small.compress(Bitmap.CompressFormat.JPEG, 82, it)
            it.toByteArray()
        }
    }

    private companion object {
        const val CAMERA = 7101
        const val GALLERY = 7102
    }
}
