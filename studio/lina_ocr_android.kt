package __PACKAGE__

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Typeface
import android.net.Uri
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File

// The bundled Latin model is the only recognizer reachable from this channel.
// It never requires a model download or sends an image to the app server.
object LinaOcr {
    fun install(context: Context, messenger: BinaryMessenger) {
        val app = context.applicationContext
        var busy = false
        MethodChannel(messenger, "khutwa/ocr").setMethodCallHandler { call, result ->
            if (call.method != "recognize" && call.method != "sample") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            if (busy) {
                result.error("BUSY", "Recognition already running", null)
                return@setMethodCallHandler
            }
            var sample: Bitmap? = null
            try {
                val image = if (call.method == "sample") {
                    val bitmap = Bitmap.createBitmap(1200, 500, Bitmap.Config.ARGB_8888)
                    sample = bitmap
                    val canvas = Canvas(bitmap)
                    canvas.drawColor(Color.WHITE)
                    val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                        color = Color.BLACK
                        textSize = 86f
                        typeface = Typeface.create("sans-serif", Typeface.BOLD)
                    }
                    canvas.drawText("Guten Morgen", 65f, 170f, paint)
                    canvas.drawText("Danke", 65f, 320f, paint)
                    InputImage.fromBitmap(bitmap, 0)
                } else {
                    val path = call.argument<String>("path") ?: throw IllegalArgumentException()
                    val file = File(path).canonicalFile
                    // image_picker gives the app a cached copy; no arbitrary filesystem reads.
                    val roots = listOfNotNull(app.cacheDir, app.externalCacheDir)
                    require(roots.any { file.path.startsWith(it.canonicalPath + File.separator) })
                    require(file.isFile && file.length() in 1L..20000000L)
                    val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
                    BitmapFactory.decodeFile(file.path, bounds)
                    require(bounds.outWidth in 1..4096 && bounds.outHeight in 1..4096)
                    InputImage.fromFilePath(app, Uri.fromFile(file))
                }
                busy = true
                val recognizer = TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)
                try {
                    recognizer.process(image).addOnCompleteListener { task ->
                        try {
                            if (task.isSuccessful) result.success(task.result.text.take(5000))
                            else result.error("OCR", "Text recognition failed", null)
                        } finally {
                            recognizer.close()
                            sample?.recycle()
                            busy = false
                        }
                    }
                } catch (e: Exception) {
                    recognizer.close()
                    throw e
                }
            } catch (_: Exception) {
                sample?.recycle()
                busy = false
                result.error("IMAGE", "Unable to read image", null)
            }
        }
    }
}
