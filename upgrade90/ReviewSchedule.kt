package app.khutwa.deutsch.lernen
object ReviewSchedule {
    private val days = intArrayOf(0,1,3,7,14,30)
    fun next(stage:Int, remembered:Boolean):Int = if(remembered) (stage.coerceIn(0,5)+1).coerceAtMost(5) else 0
    fun due(today:Long,stage:Int):Long = today+days[stage.coerceIn(0,5)]
}
