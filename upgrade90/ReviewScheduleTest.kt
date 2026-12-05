package app.khutwa.deutsch.lernen
import org.junit.Assert.*
import org.junit.Test
class ReviewScheduleTest {
    @Test fun firstSuccess() { assertEquals(1,ReviewSchedule.next(0,true));assertEquals(1001L,ReviewSchedule.due(1000,1)) }
    @Test fun failedReview() { assertEquals(0,ReviewSchedule.next(4,false));assertEquals(1000L,ReviewSchedule.due(1000,0)) }
    @Test fun cappedIntervals() { assertEquals(5,ReviewSchedule.next(5,true));assertEquals(1030L,ReviewSchedule.due(1000,5)) }
    @Test fun orderedIntervals() { assertEquals(listOf(0L,1L,3L,7L,14L,30L),(0..5).map{ReviewSchedule.due(0,it)}) }
}
