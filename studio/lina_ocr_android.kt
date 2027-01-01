package __PACKAGE__

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Typeface
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.util.Log
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File

// The bundled Latin model is the only recognizer reachable from this channel.
// It never requires a model download or sends an image to the app server.
object LinaOcr {
    private val worker = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())
    private const val TAG = "LinaOcr"

    fun install(context: Context, messenger: BinaryMessenger) {
        val app = context.applicationContext
        val busy = AtomicBoolean(false)
        MethodChannel(messenger, "khutwa/ocr").setMethodCallHandler { call, result ->
            if (call.method != "recognize" && call.method != "sample") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            if (!busy.compareAndSet(false, true)) {
                result.error("BUSY", "Recognition already running", null)
                return@setMethodCallHandler
            }
            val method = call.method
            val path = call.argument<String>("path")
            worker.execute {
            val started = SystemClock.elapsedRealtime()
            Log.i(TAG, "Starting recognition: " + method)
            var sample: Bitmap? = null
            fun finish(text: String?, code: String?) {
                sample?.recycle()
                Log.i(TAG, "Recognition finished in " + (SystemClock.elapsedRealtime() - started) + "ms; status=" + (code ?: "OK"))
                busy.set(false)
                main.post {
                    if (code == null) result.success(text ?: "")
                    else result.error(code, "Unable to read image", null)
                }
            }
            try {
                val image = if (method == "sample") {
                    val bitmap = Bitmap.createBitmap(960, 360, Bitmap.Config.ARGB_8888)
                    sample = bitmap
                    val canvas = Canvas(bitmap)
                    canvas.drawColor(Color.WHITE)
                    val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                        color = Color.BLACK
                        textSize = 64f
                        typeface = Typeface.create("sans-serif", Typeface.BOLD)
                    }
                    canvas.drawText("Guten Morgen", 45f, 120f, paint)
                    canvas.drawText("Danke", 45f, 250f, paint)
                    InputImage.fromBitmap(bitmap, 0)
                } else {
                    val file = File(path ?: throw IllegalArgumentException()).canonicalFile
                    // image_picker gives the app a cached copy; no arbitrary filesystem reads.
                    val roots = listOfNotNull(app.cacheDir, app.externalCacheDir)
                    require(roots.any { file.path.startsWith(it.canonicalPath + File.separator) })
                    require(file.isFile && file.length() in 1L..20000000L)
                    val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
                    BitmapFactory.decodeFile(file.path, bounds)
                    require(bounds.outWidth in 1..4096 && bounds.outHeight in 1..4096)
                    InputImage.fromFilePath(app, Uri.fromFile(file))
                }
                Log.i(TAG, "Image ready; initializing bundled recognizer")
                val recognizer = TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)
                try {
                    recognizer.process(image).addOnCompleteListener(worker) { task ->
                        val text = if (task.isSuccessful) task.result.text.take(5000) else null
                        try { recognizer.close() } finally { finish(text, if (text == null) "OCR" else null) }
                    }
                } catch (e: Exception) {
                    recognizer.close()
                    throw e
                }
            } catch (e: Exception) {
                Log.w(TAG, "Recognition error: " + e.javaClass.simpleName)
                finish(null, "IMAGE")
            } catch (e: LinkageError) {
                Log.e(TAG, "Native linkage error: " + e.javaClass.simpleName)
                finish(null, "NATIVE")
            }
            }
        }
    }
}
