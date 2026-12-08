package app.khutwa.next;

import android.app.Activity;
import android.os.Bundle;
import android.graphics.Color;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.webkit.WebChromeClient;
import android.webkit.WebResourceRequest;
import android.webkit.JavascriptInterface;
import android.speech.tts.TextToSpeech;
import android.speech.tts.Voice;
import java.util.Locale;
import java.io.File;
import android.Manifest;
import android.content.pm.PackageManager;
import android.media.MediaRecorder;
import android.media.MediaPlayer;
import android.os.Handler;
import android.os.Looper;
import org.json.JSONObject;

public class MainActivity extends Activity {
    private WebView web;
    private TextToSpeech tts;
    private volatile boolean germanReady;
    private MediaRecorder recorder;
    private MediaPlayer playback;
    private File recording;
    private boolean recorded;
    private boolean active = true;
    private final Handler handler = new Handler(Looper.getMainLooper());
    private final Runnable maxDuration = () -> finishRecording();
    private static final int MIC_REQUEST = 411;
    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        getWindow().setStatusBarColor(Color.rgb(247,249,246));
        getWindow().setNavigationBarColor(Color.WHITE);
        getWindow().getDecorView().setSystemUiVisibility(android.view.View.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR | android.view.View.SYSTEM_UI_FLAG_LIGHT_NAVIGATION_BAR);
        web = new WebView(this);
        web.setBackgroundColor(Color.rgb(247,249,246));
        web.getSettings().setJavaScriptEnabled(true);
        web.getSettings().setDomStorageEnabled(true);
        web.getSettings().setAllowFileAccess(false);
        web.getSettings().setAllowContentAccess(false);
        web.getSettings().setAllowFileAccessFromFileURLs(false);
        web.getSettings().setAllowUniversalAccessFromFileURLs(false);
        web.setWebViewClient(new WebViewClient() {
            @Override public boolean shouldOverrideUrlLoading(WebView view, WebResourceRequest request) {
                return !request.getUrl().toString().equals("file:///android_asset/index.html");
            }
        });
        web.setWebChromeClient(new WebChromeClient());
        web.addJavascriptInterface(new Speech(), "NativeSpeech");
        web.addJavascriptInterface(new Practice(), "NativePractice");
        // Remove any temporary audio remaining after an unexpected process death.
        File[] stale = getCacheDir().listFiles((dir, name) -> name.startsWith("khutwa-practice-") && name.endsWith(".m4a"));
        if (stale != null) for (File item : stale) item.delete();
        setContentView(web);
        web.loadUrl("file:///android_asset/index.html");
        tts = new TextToSpeech(this, result -> {
            if (result != TextToSpeech.SUCCESS || tts == null) return;
            try {
                int availability = tts.setLanguage(Locale.GERMANY);
                if (availability < TextToSpeech.LANG_AVAILABLE) return;
                // Never claim an offline voice is available when only a network voice exists.
                Voice offline = null;
                if (tts.getVoices() != null) for (Voice v : tts.getVoices()) {
                    if ("de".equals(v.getLocale().getLanguage()) && !v.isNetworkConnectionRequired() &&
                        !v.getFeatures().contains("notInstalled")) {
                        if (offline == null || v.getQuality() > offline.getQuality()) offline = v;
                    }
                }
                if (offline == null) return;
                if (tts.setVoice(offline) != TextToSpeech.SUCCESS) return;
                tts.setSpeechRate(.85f);
                germanReady = true;
            } catch (RuntimeException ignored) { germanReady = false; }
        });
    }
    private final class Speech {
        @JavascriptInterface public boolean speak(String text) {
            if (!germanReady || tts == null || text == null || text.isEmpty() || text.length() > 200) return false;
            return tts.speak(text, TextToSpeech.QUEUE_FLUSH, null, "khutwa-practice") == TextToSpeech.SUCCESS;
        }
        @JavascriptInterface public void stop() { if (tts != null) tts.stop(); }
    }
    private void report(String status) {
        if (web != null && active) web.evaluateJavascript("window.khRecording && window.khRecording(" + JSONObject.quote(status) + ")", null);
    }
    private void releasePlayer() {
        if (playback != null) {
            try { playback.release(); } catch (RuntimeException ignored) {}
            playback = null;
        }
    }
    private void clearRecording() {
        handler.removeCallbacks(maxDuration);
        releasePlayer();
        if (recorder != null) {
            try { recorder.stop(); } catch (RuntimeException ignored) {}
            try { recorder.release(); } catch (RuntimeException ignored) {}
            recorder = null;
        }
        recorded = false;
        if (recording != null) recording.delete();
        recording = null;
    }
    private void beginRecording() {
        if (!active || recorder != null) return;
        if (checkSelfPermission(Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) {
            requestPermissions(new String[]{Manifest.permission.RECORD_AUDIO}, MIC_REQUEST);
            return;
        }
        clearRecording();
        if (tts != null) tts.stop();
        try {
            recording = File.createTempFile("khutwa-practice-", ".m4a", getCacheDir());
            recorder = new MediaRecorder();
            recorder.setAudioSource(MediaRecorder.AudioSource.MIC);
            recorder.setOutputFormat(MediaRecorder.OutputFormat.MPEG_4);
            recorder.setAudioEncoder(MediaRecorder.AudioEncoder.AAC);
            recorder.setOutputFile(recording.getAbsolutePath());
            recorder.prepare();
            recorder.start();
            handler.postDelayed(maxDuration, 15000);
            report("recording");
        } catch (Exception e) { clearRecording(); report("error"); }
    }
    private void finishRecording() {
        handler.removeCallbacks(maxDuration);
        if (recorder == null) return;
        try {
            recorder.stop();
            recorded = recording != null && recording.length() > 0;
        } catch (RuntimeException e) { recorded = false; }
        finally {
            try { recorder.release(); } catch (RuntimeException ignored) {}
            recorder = null;
        }
        if (!recorded) { clearRecording(); report("error"); }
        else report("recorded");
    }
    private void playRecording() {
        if (!recorded || recording == null || recorder != null) return;
        releasePlayer();
        if (tts != null) tts.stop();
        try {
            playback = new MediaPlayer();
            playback.setDataSource(recording.getAbsolutePath());
            playback.setOnCompletionListener(p -> { releasePlayer(); report("recorded"); });
            playback.setOnErrorListener((p,what,extra) -> { releasePlayer(); report("error"); return true; });
            playback.prepare();
            playback.start();
            report("playing");
        } catch (Exception e) { releasePlayer(); report("error"); }
    }
    private final class Practice {
        @JavascriptInterface public void start() { runOnUiThread(() -> beginRecording()); }
        @JavascriptInterface public void stop() { runOnUiThread(() -> finishRecording()); }
        @JavascriptInterface public void play() { runOnUiThread(() -> playRecording()); }
        @JavascriptInterface public void clear() { runOnUiThread(() -> { clearRecording(); report("idle"); }); }
    }
    @Override public void onRequestPermissionsResult(int request,String[] permissions,int[] result) {
        super.onRequestPermissionsResult(request,permissions,result);
        if(request == MIC_REQUEST) {
            if(result.length > 0 && result[0] == PackageManager.PERMISSION_GRANTED) report("granted");
            else report("denied");
        }
    }
    @Override public void onBackPressed() {
        web.evaluateJavascript("window.khBack ? window.khBack() : false", result -> {
            if ("false".equals(result)) finish();
        });
    }
    @Override protected void onResume() { super.onResume(); active = true; }
    @Override protected void onPause() { clearRecording(); report("idle"); active = false; if (tts != null) tts.stop(); super.onPause(); }
    @Override protected void onDestroy() {
        germanReady = false;
        clearRecording();
        if (tts != null) { tts.stop(); tts.shutdown(); }
        if (web != null) { web.removeJavascriptInterface("NativeSpeech"); web.removeJavascriptInterface("NativePractice"); web.destroy(); web = null; }
        super.onDestroy();
    }
}
