package app.khutwa.deutsch.lernen;

import java.util.*;
import java.util.regex.*;

public final class LearningRules {
    private LearningRules(){}
    static final String[][] RULES={
        {"\\b[Ii]ch\\s+(?:sind|bist|seid)\\b","مع ich نستخدم bin من الفعل sein، مثل Ich bin müde."},
        {"\\b[Dd]u\\s+(?:bin|sind|seid)\\b","مع du نستخدم bist، مثل Du bist hier."},
        {"\\b[Ww]ir\\s+(?:bin|bist|seid)\\b","مع wir نستخدم sind، مثل Wir sind bereit."},
        {"\\b[Ii]ch\\s+(?:hast|habt)\\b","مع ich نستخدم habe من الفعل haben."},
        {"\\b[Dd]u\\s+(?:habe|habt)\\b","مع du نستخدم hast."},
        {"\\b(?:mit|von|bei|nach|zu|aus)\\s+(?:den|einen|meinen)\\s+(?:Mann|Vater|Freund|Bruder)\\b","في هذا المثال حرف الجر يأخذ Dativ: dem/einem/meinem مع الاسم المذكر."},
        {"\\b[Ff]ür\\s+(?:dem|einem|meinem)\\b","für يأخذ Akkusativ، راجع أداة الاسم بعده."},
        {"\\b[Ii]ch\\s+(?:möchte|kann|muss|will|soll)\\s+(?:zu\\s+)?(?:gehe|lerne|arbeite|mache|kaufe)\\b","بعد الفعل الناقص يأتي الفعل الثاني في المصدر، مثل Ich möchte Deutsch lernen."}
    };
    public static List<String> check(String text){
        ArrayList<String> out=new ArrayList<>();
        if(text==null||text.trim().isEmpty())return out;
        String t=text.trim();
        for(String[] r:RULES)if(Pattern.compile(r[0],Pattern.UNICODE_CHARACTER_CLASS).matcher(t).find())out.add(r[1]);
        if(Character.isLowerCase(t.codePointAt(0)))out.add("راجع الحرف الكبير في بداية الجملة.");
        if(!t.matches("(?s).*[.!?…»”\\\"]$"))out.add("راجع علامة الترقيم في نهاية الجملة.");
        return out;
    }
    public static int priority(int wrong,int correct,int total,boolean selectedLevel){
        int bounded=Math.min(Math.max(0,wrong),100);
        return (selectedLevel?10000:0)+bounded*10+Math.max(0,total-correct);
    }
    public static String term(String text){
        return text.trim().replaceFirst("^(?i:der|die|das|ein|eine)\\s+","").toLowerCase(Locale.ROOT);
    }
}