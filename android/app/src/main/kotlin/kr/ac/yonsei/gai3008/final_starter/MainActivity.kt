package kr.ac.yonsei.gai3008.final_starter

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.ContentValues
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.ImageDecoder
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

/** 사진 고르기 — lib/data/photo_picker_channel.dart가 부른다. JPEG로 줄여 돌려준다(긴 변은 기본 800px). */
class MainActivity : FlutterActivity() {
    private var pending: MethodChannel.Result? = null
    private var photoUri: Uri? = null
    private var maxSide = 800

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "codi_palette/photo")
            .setMethodCallHandler { call, result ->
                if (pending != null) {
                    result.success(null) // 이미 고르는 중
                    return@setMethodCallHandler
                }
                maxSide = call.arguments as? Int ?: 800
                when (call.method) {
                    "camera" -> open(cameraIntent(), CAMERA, result)
                    "gallery" -> open(
                        Intent(Intent.ACTION_GET_CONTENT).setType("image/*"), GALLERY, result
                    )
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "codi_palette/link")
            .setMethodCallHandler { call, result ->
                if (call.method == "open") result.success(openLink(call.arguments as? String))
                else result.notImplemented()
            }
    }

    /** 상품 페이지 열기 — lib/data/link_opener_channel.dart가 부른다. https만 열고, 열었는지를 돌려준다. */
    private fun openLink(link: String?): Boolean {
        val uri = Uri.parse(link ?: return false)
        if (!uri.scheme.equals("https", ignoreCase = true)) return false
        return try {
            startActivity(Intent(Intent.ACTION_VIEW, uri).addCategory(Intent.CATEGORY_BROWSABLE))
            true
        } catch (e: ActivityNotFoundException) {
            false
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
        } catch (e: OutOfMemoryError) {
            result.error("failed", "사진이 너무 큽니다.", null)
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
            ImageDecoder.decodeBitmap(ImageDecoder.createSource(contentResolver, uri)) { decoder, info, _ ->
                decoder.allocator = ImageDecoder.ALLOCATOR_SOFTWARE
                // 큰 사진을 통째로 펼치지 않고 읽을 때부터 줄인다
                decoder.setTargetSampleSize(maxOf(1, maxOf(info.size.width, info.size.height) / maxSide))
            }
        } else {
            contentResolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it) }
        }

    private fun shrink(bitmap: Bitmap): ByteArray {
        val scale = minOf(1f, maxSide.toFloat() / maxOf(bitmap.width, bitmap.height))
        val small = Bitmap.createScaledBitmap(
            bitmap, (bitmap.width * scale).toInt(), (bitmap.height * scale).toInt(), true
        )
        // 투명한 그림은 흰 바탕에 얹는다
        val flat = Bitmap.createBitmap(small.width, small.height, Bitmap.Config.ARGB_8888)
        Canvas(flat).apply {
            drawColor(Color.WHITE)
            drawBitmap(small, 0f, 0f, null)
        }
        return ByteArrayOutputStream().use {
            flat.compress(Bitmap.CompressFormat.JPEG, 82, it)
            it.toByteArray()
        }
    }

    private companion object {
        const val CAMERA = 7101
        const val GALLERY = 7102
    }
}
