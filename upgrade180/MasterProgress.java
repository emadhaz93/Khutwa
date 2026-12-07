package app.khutwa.deutsch.lernen;
public final class MasterProgress {
    private MasterProgress(){}
    public static boolean advance(int correct,int count){
        return count==4&&correct>=3&&correct<=count;
    }
    public static int recommended(int stage,int correct){
        int safe=Math.max(0,Math.min(6,stage));
        return advance(correct,4)?Math.min(6,safe+1):safe;
    }
    public static boolean mastered(int correct,int count){
        return count==3&&correct==count;
    }
    public static int next(int current,int count,boolean repeat){
        if(count<=0||current<0||current>=count)return -1;
        if(repeat)return current;
        return current+1<count?current+1:-1;
    }
}