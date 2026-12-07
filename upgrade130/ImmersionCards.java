package app.khutwa.deutsch.lernen;
import android.content.SharedPreferences;
import org.json.JSONObject;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.Locale;

final class ImmersionCards {
    static boolean save(SharedPreferences prefs,String de,String ar){
        try{
            de=de.trim();ar=ar.trim();
            if(de.isEmpty()||ar.isEmpty()||de.length()>4000||ar.length()>4000)return false;
            byte[] bytes=MessageDigest.getInstance("SHA-256").digest(de.getBytes(StandardCharsets.UTF_8));
            StringBuilder id=new StringBuilder();
            for(byte b:bytes)id.append(String.format(Locale.ROOT,"%02x",b&255));
            prefs.edit().putString("i13card/"+id,new JSONObject().put("de",de).put("ar",ar).toString()).apply();
            return true;
        }catch(Exception e){return false;}
    }
}