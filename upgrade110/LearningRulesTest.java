package app.khutwa.deutsch.lernen;
import org.junit.Test;
import static org.junit.Assert.*;
public class LearningRulesTest {
    @Test public void checksAgreement(){assertFalse(LearningRules.check("Ich bist müde.").isEmpty());assertTrue(LearningRules.check("Ich bin müde.").isEmpty());}
    @Test public void flagsCase(){assertFalse(LearningRules.check("Ich spreche mit den Mann.").isEmpty());assertTrue(LearningRules.check("Ich spreche mit dem Mann.").isEmpty());}
    @Test public void handlesEmpty(){assertTrue(LearningRules.check("").isEmpty());}
    @Test public void adaptiveRanking(){assertTrue(LearningRules.priority(2,1,3,true)>LearningRules.priority(0,1,3,true));assertTrue(LearningRules.priority(0,0,3,true)>LearningRules.priority(9,0,3,false));}
    @Test public void lookupNormalization(){assertEquals("bahnhof",LearningRules.term("der Bahnhof"));}
}