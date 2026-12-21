package app.khutwa.deutsch.lernen;

import java.util.*;

/** Timeline shared by renderer and audio encoder; time is expressed in exact video frames. */
final class StudioTimeline {
    static final int FPS = 24, RATE = 48000, SAMPLES_PER_FRAME = RATE/FPS;
    static final int MAX_SCENES=6, MAX_FRAMES=90*FPS, MAX_TEXT=150;
    enum Kind { INTRO, LINE, QUIZ, ANSWER, OUTRO }
    static final class Scene {
        final String de, ar, audio; final int speaker;
        Scene(String de,String ar,int speaker,String audio) {
            this.de=de==null?"":de.trim(); this.ar=ar==null?"":ar.trim();
            this.speaker=speaker==1?1:0; this.audio=audio==null?"":audio;
            if(this.de.isEmpty()||this.ar.isEmpty()||this.de.length()>MAX_TEXT||this.ar.length()>MAX_TEXT)
                throw new IllegalArgumentException("كل مشهد يحتاج جملة ألمانية وترجمة عربية قصيرة.");
        }
    }
    static final class Clip {
        final float[] pcm; final int at; final int speaker;
        Clip(float[] pcm,int at,int speaker) {this.pcm=pcm;this.at=at;this.speaker=speaker;}
    }
    static final class Part {
        final Kind kind; final Scene scene; final int index,start,end;
        final List<Clip> clips=new ArrayList<>();
        Part(Kind kind,Scene scene,int index,int start,int frames){this.kind=kind;this.scene=scene;this.index=index;this.start=start;end=start+frames;}
    }
    static final class Narration {
        final float[] german,arabic,imported;
        Narration(float[] german,float[] arabic,float[] imported){this.german=german;this.arabic=arabic;this.imported=imported;}
        static Narration silent(){return new Narration(null,null,null);}
    }
    final String title;final int theme; final List<Part> parts;final int frames,totalScenes; final boolean hasSpeech;
    StudioTimeline(String title,int theme,List<Scene> scenes,List<Narration> narration,boolean quiz,boolean repeat) {
        this.title=title==null?"":title.trim();
        if(this.title.isEmpty()||this.title.length()>70)throw new IllegalArgumentException("اكتب عنوانًا قصيرًا (حتى 70 حرفًا).");
        if(scenes.size()<1||scenes.size()>MAX_SCENES||scenes.size()!=narration.size())throw new IllegalArgumentException("أضف من مشهد واحد إلى ستة مشاهد.");
        this.theme=Math.max(0,Math.min(2,theme));totalScenes=scenes.size();
        List<Part> out=new ArrayList<>();int at=0;boolean speech=false;
        Part intro=new Part(Kind.INTRO,null,-1,at,3*FPS);out.add(intro);at=intro.end;
        for(int i=0;i<scenes.size();i++){
            Scene s=scenes.get(i); Narration n=narration.get(i); int offset=FPS/4;
            List<Clip> list=new ArrayList<>();
            if(n.imported!=null){list.add(new Clip(n.imported,offset,s.speaker));offset+=clipFrames(n.imported)+FPS/3;}
            else{
                if(n.german!=null){list.add(new Clip(n.german,offset,s.speaker));offset+=clipFrames(n.german)+FPS/2;}
                if(n.arabic!=null){list.add(new Clip(n.arabic,offset,-1));offset+=clipFrames(n.arabic)+FPS/2;}
                if(repeat&&n.german!=null){list.add(new Clip(n.german,offset,s.speaker));offset+=clipFrames(n.german)+FPS/3;}
            }
            speech|=!list.isEmpty();
            Part p=new Part(Kind.LINE,s,i,at,Math.max(5*FPS,offset+FPS/2));p.clips.addAll(list);out.add(p);at=p.end;
        }
        if(quiz){
            Scene s=scenes.get(scenes.size()-1);Narration n=narration.get(narration.size()-1);
            Part q=new Part(Kind.QUIZ,s,scenes.size()-1,at,4*FPS);out.add(q);at=q.end;
            int offset=FPS/3;float[] answer=n.german!=null?n.german:n.imported;
            Part p=new Part(Kind.ANSWER,s,scenes.size()-1,at,Math.max(4*FPS,offset+clipFrames(answer)+FPS));
            if(answer!=null)p.clips.add(new Clip(answer,offset,s.speaker));out.add(p);at=p.end;
        }
        Part end=new Part(Kind.OUTRO,null,-1,at,2*FPS);out.add(end);at=end.end;
        if(at>MAX_FRAMES)throw new IllegalArgumentException("الفيديو أطول من 90 ثانية. اختصر الجمل أو التسجيلات.");
        frames=at;parts=Collections.unmodifiableList(out);hasSpeech=speech;
    }
    static int clipFrames(float[] pcm){return pcm==null?0:(pcm.length+SAMPLES_PER_FRAME-1)/SAMPLES_PER_FRAME;}
    Part part(int frame){for(Part p:parts)if(frame<p.end)return p;return parts.get(parts.size()-1);}
    float mouth(int frame,int speaker){
        Part p=part(frame);int local=frame-p.start;
        for(Clip clip:p.clips)if(clip.speaker==speaker){
            int from=(local-clip.at)*SAMPLES_PER_FRAME;
            if(from<0||from>=clip.pcm.length)continue;
            int end=Math.min(clip.pcm.length,from+SAMPLES_PER_FRAME);double sum=0;
            for(int i=from;i<end;i+=8)sum+=clip.pcm[i]*clip.pcm[i];
            return Math.min(1f,(float)Math.sqrt(sum/Math.max(1,(end-from+7)/8))*7f);
        }
        return 0;
    }
}
