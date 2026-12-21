package app.khutwa.deutsch.lernen;
import org.junit.Test;
import java.util.*;
import static org.junit.Assert.*;
public class StudioTimelineTest {
 @Test public void lessonAndQuizHaveExactOrderedFrameBoundaries(){
    StudioTimeline.Scene s=new StudioTimeline.Scene("Guten Morgen!","صباح الخير",0,"");
    float[] de=new float[48000];Arrays.fill(de,.2f);
    float[] ar=new float[72000];
    StudioTimeline t=new StudioTimeline("التحية",0,List.of(s),List.of(new StudioTimeline.Narration(de,ar,null)),true,true);
    assertTrue(t.hasSpeech);assertEquals(5,t.parts.size());
    int last=0;for(StudioTimeline.Part p:t.parts){assertEquals(last,p.start);assertTrue(p.end>p.start);last=p.end;for(StudioTimeline.Clip c:p.clips)assertTrue(c.at+StudioTimeline.clipFrames(c.pcm)<=p.end-p.start);}
    assertEquals(t.frames,last);assertEquals(StudioTimeline.Kind.QUIZ,t.parts.get(2).kind);
    StudioTimeline.Part first=t.parts.get(1);assertTrue(t.mouth(first.start+first.clips.get(0).at+2,0)>.3f);
    assertEquals(0f,t.mouth(first.start,0),.001f);assertEquals(0f,t.mouth(first.start+9,1),.001f);
 }
 @Test public void importedAudioDrivesLengthAndHasSpeech(){
    StudioTimeline.Scene s=new StudioTimeline.Scene("Hallo!","مرحبًا",1,"local.mp3");
    StudioTimeline t=new StudioTimeline("المقهى",2,List.of(s),List.of(new StudioTimeline.Narration(null,null,new float[9*48000])),false,true);
    assertTrue(t.hasSpeech);assertEquals(3,t.parts.size());assertTrue(t.parts.get(1).end-t.parts.get(1).start>=9*24);
 }
 @Test public void musicOnlyIsNotMisrepresentedAsSpeech(){
    StudioTimeline.Scene s=new StudioTimeline.Scene("Hallo","مرحبًا",0,"");
    StudioTimeline t=new StudioTimeline("التحية",0,List.of(s),List.of(StudioTimeline.Narration.silent()),false,true);
    assertFalse(t.hasSpeech);assertEquals(10*24,t.frames);
 }
 @Test(expected=IllegalArgumentException.class) public void rejectsBlankTranslation(){new StudioTimeline.Scene("Hallo"," ",0,"");}
 @Test(expected=IllegalArgumentException.class) public void rejectsExcessiveRuntime(){
    StudioTimeline.Scene s=new StudioTimeline.Scene("Lernen","تعلّم",0,"");
    List<StudioTimeline.Scene> scenes=new ArrayList<>();List<StudioTimeline.Narration> n=new ArrayList<>();
    float[] big=new float[20*48000];for(int i=0;i<6;i++){scenes.add(s);n.add(new StudioTimeline.Narration(null,null,big));}
    new StudioTimeline("دروس",0,scenes,n,true,false);
 }
}
