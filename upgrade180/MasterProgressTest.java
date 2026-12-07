package app.khutwa.deutsch.lernen;
import org.junit.Test;
import static org.junit.Assert.*;
public class MasterProgressTest {
 @Test public void diagnosticThreshold(){assertFalse(MasterProgress.advance(2,4));assertTrue(MasterProgress.advance(3,4));assertFalse(MasterProgress.advance(3,3));}
 @Test public void boundedRecommendation(){assertEquals(2,MasterProgress.recommended(2,2));assertEquals(3,MasterProgress.recommended(2,4));assertEquals(6,MasterProgress.recommended(6,4));}
 @Test public void mastery(){assertTrue(MasterProgress.mastered(3,3));assertFalse(MasterProgress.mastered(2,3));assertFalse(MasterProgress.mastered(0,0));}
 @Test public void playback(){assertEquals(1,MasterProgress.next(0,2,false));assertEquals(-1,MasterProgress.next(1,2,false));assertEquals(1,MasterProgress.next(1,2,true));assertEquals(-1,MasterProgress.next(0,0,true));}
}