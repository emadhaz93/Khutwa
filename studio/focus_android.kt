package __PACKAGE__

import android.Manifest
import android.app.*
import android.content.*
import android.content.pm.PackageManager
import android.os.Build
import java.util.Calendar
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var permissionResult: MethodChannel.Result? = null
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "khutwa/focus").setMethodCallHandler { call, result ->
            when (call.method) {
                "status" -> result.success(FocusReminder.enabled(this) && FocusReminder.allowed(this))
                "disable" -> { FocusReminder.disable(this); result.success(false) }
                "preview" -> result.success(FocusReminder.preview(this))
                "settings" -> result.success(FocusReminder.settings(this))
                "setTime" -> {
                    val hour = call.argument<Int>("hour")
                    val minute = call.argument<Int>("minute")
                    result.success(hour != null && minute != null && FocusReminder.setTime(this, hour, minute))
                }
                "enable" -> {
                    if (Build.VERSION.SDK_INT >= 33 && checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
                        if (permissionResult != null) { result.error("BUSY", "Permission request already open", null) }
                        else { permissionResult = result; requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 734) }
                    } else if (FocusReminder.allowed(this)) { FocusReminder.enable(this); result.success(true) }
                    else { result.success(false) }
                }
                else -> result.notImplemented()
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "khutwa/update").setMethodCallHandler { call, result ->
            when (call.method) {
                "version" -> {
                    try {
                        @Suppress("DEPRECATION")
                        val info = packageManager.getPackageInfo(packageName, 0)
                        @Suppress("DEPRECATION")
                        val code = if (Build.VERSION.SDK_INT >= 28) info.longVersionCode else info.versionCode.toLong()
                        result.success(mapOf("package" to packageName, "versionCode" to code))
                    } catch (_: Exception) {
                        result.error("VERSION", "Installed version unavailable", null)
                    }
                }
                "openStore" -> {
                    val market = Intent(Intent.ACTION_VIEW, android.net.Uri.parse("market://details?id=" + packageName))
                    market.setPackage("com.android.vending")
                    try {
                        startActivity(market)
                        result.success(true)
                    } catch (_: ActivityNotFoundException) {
                        try {
                            startActivity(Intent(Intent.ACTION_VIEW, android.net.Uri.parse("https://play.google.com/store/apps/details?id=" + packageName)))
                            result.success(true)
                        } catch (_: Exception) { result.success(false) }
                    } catch (_: Exception) { result.success(false) }
                }
                else -> result.notImplemented()
            }
        }
        LinaOcr.install(this, flutterEngine.dartExecutor.binaryMessenger)
        if (FocusReminder.enabled(this) && FocusReminder.allowed(this)) FocusReminder.schedule(this)
    }
    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 734) {
            val ok = grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED && FocusReminder.allowed(this)
            if (ok) FocusReminder.enable(this)
            permissionResult?.success(ok)
            permissionResult = null
        }
    }
}
data class FocusQuestion(val prompt: String, val a: String, val b: String, val correct: Int, val explanation: String)
object FocusReminder {
    private const val PREF = "lina_focus_local"
    private const val CHANNEL = "lina_focus_questions"
    private const val ID = 823
    private const val PREVIEW_ID = 824
    private val questions = listOf(
        FocusQuestion("ما معنى Guten Abend؟", "مساء الخير", "صباح الخير", 0, "Guten Abend = مساء الخير."),
        FocusQuestion("أكمل: Ich ___ Zeit.", "hast", "habe", 1, "مع ich نقول habe."),
        FocusQuestion("كم الساعة؟ halb acht", "7:30", "8:30", 0, "halb acht تعني السابعة والنصف."),
        FocusQuestion("ما أداة تعريف Bahnhof؟", "die", "der", 1, "der Bahnhof = محطة القطار."),
        FocusQuestion("أكمل: Ich fahre ___ Berlin.", "nach", "aus", 0, "nach Berlin تعني إلى برلين."),
        FocusQuestion("ما معنى trotzdem؟", "مع ذلك", "لأن", 0, "trotzdem رابط استدراك."),
        FocusQuestion("أكمل: Wir fahren mit ___ Bus.", "den", "dem", 1, "mit يتبعه Dativ: dem Bus."),
        FocusQuestion("ما معنى geschlossen؟", "مغلق", "مفتوح", 0, "geschlossen = مغلق."),
        FocusQuestion("أكمل: Du ___ Deutsch.", "lerne", "lernst", 1, "مع du نقول lernst."),
        FocusQuestion("ما جمع das Buch؟", "Bücher", "Buche", 0, "die Bücher = الكتب."),
        FocusQuestion("ما معنى pünktlich؟", "في الموعد", "متأخر", 0, "pünktlich تعني في الموعد."),
        FocusQuestion("أكمل: Ich warte ___ den Bus.", "mit", "auf", 1, "warten auf + Akkusativ."),
        FocusQuestion("أي جملة صحيحة؟", "Heute ich arbeite.", "Heute arbeite ich.", 1, "الفعل المصرف في الموقع الثاني."),
        FocusQuestion("ما معنى obwohl؟", "رغم أن", "لكي", 0, "obwohl تربط بين أمرين متناقضين."),
        FocusQuestion("أكمل: Der Brief ___ geschrieben.", "wird", "hat", 0, "المبني للمجهول: wird geschrieben."),
        FocusQuestion("ما معنى spätestens؟", "على أبعد تقدير", "في وقت مبكر", 0, "spätestens = على أبعد تقدير."),
        FocusQuestion("اختر معنى lediglich.", "دائمًا", "فقط", 1, "lediglich = فقط."),
        FocusQuestion("ما معنى nicht zwangsläufig؟", "ليس بالضرورة", "مستحيل", 0, "ينفي ضرورة النتيجة، لا إمكانها."),
        FocusQuestion("أكمل: Ich habe vor, Deutsch ___ lernen.", "zu", "um", 0, "vorhaben + Infinitiv mit zu.")
    )
    private fun prefs(c: Context) = c.getSharedPreferences(PREF, Context.MODE_PRIVATE)
    private fun manager(c: Context) = c.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
    private fun alarm(c: Context) = c.getSystemService(Context.ALARM_SERVICE) as AlarmManager
    fun enabled(c: Context) = prefs(c).getBoolean("enabled", false)
    fun allowed(c: Context): Boolean {
        if (Build.VERSION.SDK_INT >= 33 && c.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) return false
        if (Build.VERSION.SDK_INT >= 24 && !manager(c).areNotificationsEnabled()) return false
        if (Build.VERSION.SDK_INT >= 26 && manager(c).getNotificationChannel(CHANNEL)?.importance == NotificationManager.IMPORTANCE_NONE) return false
        return true
    }
    private fun tick(c: Context): PendingIntent = PendingIntent.getBroadcast(c, 101, Intent(c, FocusReceiver::class.java).setAction("khutwa.focus.tick"), PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
    fun settings(c: Context): Map<String, Int> = mapOf(
        "hour" to prefs(c).getInt("hour",19),
        "minute" to prefs(c).getInt("minute",0),
        "answered" to prefs(c).getInt("answered",0),
        "correct" to prefs(c).getInt("correct",0)
    )
    fun setTime(c: Context, hour: Int, minute: Int): Boolean {
        if (hour !in 0..23 || minute !in 0..59) return false
        val ok = prefs(c).edit().putInt("hour",hour).putInt("minute",minute).commit()
        if (ok && enabled(c)) schedule(c)
        return ok
    }
    fun schedule(c: Context) {
        if (!enabled(c)) return
        val next = Calendar.getInstance().apply { set(Calendar.HOUR_OF_DAY,prefs(c).getInt("hour",19)); set(Calendar.MINUTE,prefs(c).getInt("minute",0)); set(Calendar.SECOND,0); set(Calendar.MILLISECOND,0); if(timeInMillis <= System.currentTimeMillis()) add(Calendar.DAY_OF_YEAR,1) }
        alarm(c).setInexactRepeating(AlarmManager.RTC_WAKEUP, next.timeInMillis, AlarmManager.INTERVAL_DAY, tick(c))
    }
    fun enable(c: Context) { prefs(c).edit().putBoolean("enabled",true).apply(); schedule(c) }
    fun disable(c: Context) { prefs(c).edit().putBoolean("enabled",false).remove("question_day").apply(); alarm(c).cancel(tick(c)); manager(c).cancel(ID); manager(c).cancel(PREVIEW_ID); prefs(c).edit().remove("preview_pending").apply() }
    private fun day(): Int { val d=Calendar.getInstance();return d.get(Calendar.YEAR)*1000+d.get(Calendar.DAY_OF_YEAR) }
    private fun builder(c: Context): Notification.Builder {
        if (Build.VERSION.SDK_INT >= 26) {
            manager(c).createNotificationChannel(NotificationChannel(CHANNEL,"Lina daily focus",NotificationManager.IMPORTANCE_DEFAULT))
            return Notification.Builder(c,CHANNEL)
        }
        @Suppress("DEPRECATION")
        return Notification.Builder(c)
    }
    private fun open(c: Context): PendingIntent = PendingIntent.getActivity(c,104,Intent(c,MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP),PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
    private fun answer(c: Context, day: Int, index: Int, selected: Int): PendingIntent = PendingIntent.getBroadcast(c,110+selected,
        Intent(c,FocusReceiver::class.java).setAction("khutwa.focus.answer").putExtra("day",day).putExtra("index",index).putExtra("choice",selected),PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
    fun show(c: Context) {
        if (!enabled(c)||!allowed(c)) return
        val d=day()
        if(prefs(c).getInt("last_shown",-1)==d)return
        val i=d%questions.size
        val q=questions[i]
        prefs(c).edit().putInt("last_shown",d).putInt("question_day",d).putInt("question_index",i).apply()
        try {
            manager(c).notify(ID,builder(c).setSmallIcon(android.R.drawable.ic_dialog_info)
                .setContentTitle("Khutwa Lina · سؤال اليوم").setContentText(q.prompt)
                .setStyle(Notification.BigTextStyle().bigText(q.prompt))
                .setContentIntent(open(c)).setAutoCancel(true)
                .addAction(Notification.Action.Builder(android.R.drawable.ic_menu_edit,q.a,answer(c,d,i,0)).build())
                .addAction(Notification.Action.Builder(android.R.drawable.ic_menu_edit,q.b,answer(c,d,i,1)).build()).build())
        } catch (_: SecurityException) {}
    }
    // A manually requested preview is separate from the scheduled daily question.
    // It does not consume today's question or change its answer.
    private fun previewAnswer(c: Context, nonce: Long, selected: Int): PendingIntent =
        PendingIntent.getBroadcast(c, 120+selected, Intent(c,FocusReceiver::class.java)
            .setAction("khutwa.focus.previewAnswer").putExtra("nonce",nonce).putExtra("choice",selected),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
    fun preview(c: Context): Boolean {
        if (!enabled(c)||!allowed(c)) return false
        val q=questions[1]
        val nonce=System.nanoTime()
        prefs(c).edit().putLong("preview_pending",nonce).apply()
        return try {
            manager(c).notify(PREVIEW_ID,builder(c).setSmallIcon(android.R.drawable.ic_dialog_info)
                .setContentTitle("Khutwa Lina · سؤال تجريبي").setContentText(q.prompt)
                .setStyle(Notification.BigTextStyle().bigText(q.prompt)).setContentIntent(open(c))
                .setAutoCancel(true).setOnlyAlertOnce(true)
                .addAction(Notification.Action.Builder(android.R.drawable.ic_menu_edit,q.a,previewAnswer(c,nonce,0)).build())
                .addAction(Notification.Action.Builder(android.R.drawable.ic_menu_edit,q.b,previewAnswer(c,nonce,1)).build()).build())
            true
        } catch (_: SecurityException) { prefs(c).edit().remove("preview_pending").apply(); false }
    }
    fun respondPreview(c: Context,intent: Intent) {
        if (!enabled(c)||!allowed(c)) return
        val nonce=intent.getLongExtra("nonce",Long.MIN_VALUE)
        val choice=intent.getIntExtra("choice",-1)
        if (nonce==Long.MIN_VALUE||nonce!=prefs(c).getLong("preview_pending",Long.MIN_VALUE)||choice !in 0..1) return
        prefs(c).edit().remove("preview_pending").apply()
        val q=questions[1]
        try { manager(c).notify(PREVIEW_ID,builder(c).setSmallIcon(android.R.drawable.ic_dialog_info)
            .setContentTitle(if(choice==q.correct) "أحسنت!" else "تعلّم من الإجابة")
            .setContentText(q.explanation).setStyle(Notification.BigTextStyle().bigText(q.explanation))
            .setContentIntent(open(c)).setAutoCancel(true).setOnlyAlertOnce(true).build()) }
        catch (_: SecurityException) {}
    }
    fun respond(c: Context, intent: Intent) {
        if(!enabled(c)||!allowed(c))return
        val d=intent.getIntExtra("day",-1);val i=intent.getIntExtra("index",-1);val a=intent.getIntExtra("choice",-1)
        if(d!=day()||d!=prefs(c).getInt("question_day",-2)||i!=prefs(c).getInt("question_index",-2)||i !in questions.indices||a !in 0..1)return
        val q=questions[i]
        val stored = prefs(c).edit().remove("question_day")
            .putInt("answered",prefs(c).getInt("answered",0)+1)
            .putInt("correct",prefs(c).getInt("correct",0)+(if(a==q.correct) 1 else 0)).commit()
        if(!stored)return
        try { manager(c).notify(ID,builder(c).setSmallIcon(android.R.drawable.ic_dialog_info)
            .setContentTitle(if(a==q.correct) "أحسنت!" else "تعلّم من الإجابة")
            .setContentText(q.explanation).setStyle(Notification.BigTextStyle().bigText(q.explanation))
            .setContentIntent(open(c)).setAutoCancel(true).setOnlyAlertOnce(true).build()) }
        catch (_: SecurityException) {}
    }
}
class FocusReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when(intent.action) {
            "khutwa.focus.tick" -> FocusReminder.show(context)
            "khutwa.focus.answer" -> FocusReminder.respond(context,intent)
            "khutwa.focus.previewAnswer" -> FocusReminder.respondPreview(context,intent)
            Intent.ACTION_BOOT_COMPLETED, Intent.ACTION_TIMEZONE_CHANGED, Intent.ACTION_TIME_CHANGED -> FocusReminder.schedule(context)
        }
    }
}
