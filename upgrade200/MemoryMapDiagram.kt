package app.khutwa.deutsch.lernen

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.Alignment
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import org.json.JSONObject

/** Real clickable map nodes with separate expanded details and accessible native controls. */
@Composable
fun MemoryMapDiagram(map:JSONObject,selected:Int,onSelect:(Int)->Unit){
    val nodes=map.getJSONArray("branches")
    val shades=listOf(Color(0xFFD7F1E5),Color(0xFFFFE4CC),Color(0xFFE7DFFF),Color(0xFFDCEEFF))
    val lines=listOf(Color(0xFF2C9C85),Color(0xFFE8A25B),Color(0xFF8870C8),Color(0xFF5895CA))
    BoxWithConstraints(Modifier.fillMaxWidth().height(278.dp)){
        val w=maxWidth
        val nodeWidth=(w/2)-8.dp
        Canvas(Modifier.fillMaxSize()){
            val center=Offset(size.width/2,size.height/2)
            val points=listOf(Offset(size.width*.25f,size.height*.15f),Offset(size.width*.75f,size.height*.15f),Offset(size.width*.25f,size.height*.85f),Offset(size.width*.75f,size.height*.85f))
            points.forEachIndexed{i,p->drawLine(lines[i],center,p,strokeWidth=3.dp.toPx())}
        }
        val alignments=listOf(Alignment.TopStart,Alignment.TopEnd,Alignment.BottomStart,Alignment.BottomEnd)
        for(i in 0 until 4){
            val node=nodes.getJSONObject(i)
            OutlinedButton(onClick={onSelect(i)},modifier=Modifier.align(alignments[i]).width(nodeWidth).heightIn(min=70.dp),shape=RoundedCornerShape(18.dp),
                colors=ButtonDefaults.outlinedButtonColors(containerColor=shades[i],contentColor=Color(0xFF202941)),
                border=androidx.compose.foundation.BorderStroke(if(selected==i)3.dp else 1.dp,lines[i])){
                Text(node.getString("title"),textAlign=TextAlign.Center,style=MaterialTheme.typography.titleSmall)
            }
        }
        Surface(Modifier.align(Alignment.Center).widthIn(max=w*.63f).heightIn(min=64.dp),shape=RoundedCornerShape(24.dp),color=Color(0xFF26366A),contentColor=Color.White){
            Column(Modifier.padding(10.dp),horizontalAlignment=Alignment.CenterHorizontally,verticalArrangement=Arrangement.Center){
                Text(map.getString("title"),textAlign=TextAlign.Center,style=MaterialTheme.typography.titleMedium)
                Text(map.getString("de"),textAlign=TextAlign.Center,style=MaterialTheme.typography.bodySmall)
            }
        }
    }
}
