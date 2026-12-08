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

public class MainActivity extends Activity {
    private WebView web;
    private TextToSpeech tts;
    private volatile boolean germanReady;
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
    @Override public void onBackPressed() {
        web.evaluateJavascript("window.khBack ? window.khBack() : false", result -> {
            if ("false".equals(result)) finish();
        });
    }
    @Override protected void onPause() { if (tts != null) tts.stop(); super.onPause(); }
    @Override protected void onDestroy() {
        germanReady = false;
        if (tts != null) { tts.stop(); tts.shutdown(); }
        if (web != null) { web.removeJavascriptInterface("NativeSpeech"); web.destroy(); }
        super.onDestroy();
    }
}
