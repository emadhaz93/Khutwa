package app.khutwa.deutsch.lernen

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.Alignment
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import org.json.JSONObject

@Composable fun auroraBackground():Brush{
    val dark=MaterialTheme.colorScheme.background.red<.3f
    return Brush.linearGradient(if(dark) listOf(Color(0xFF0B243E),Color(0xFF20374F),Color(0xFF252C48)) else listOf(Color(0xFFE4EDF8),Color(0xFFFFF8F0),Color(0xFFE8E5F4)))
}
@Composable fun AuroraCard(content:@Composable ColumnScope.()->Unit){
    val dark=MaterialTheme.colorScheme.background.red<.3f
    val shape=RoundedCornerShape(21.dp)
    Column(Modifier.fillMaxWidth().shadow(4.dp,shape).clip(shape).background(Brush.linearGradient(if(dark)listOf(Color(0xFF304459),Color(0xFF223448))else listOf(Color.White,Color(0xFFF0F1F7),Color(0xFFFCF7F4)))).border(1.dp,if(dark)Color(0xFF49617A)else Color.White,shape),content=content)
}
@Composable fun AuroraIcon(id:Int,description:String?=null,tint:Color=MaterialTheme.colorScheme.primary){
    Icon(painterResource(id),description,modifier=Modifier.size(23.dp),tint=tint)
}
/** Four or five interactive native nodes. Positions use LTR diagram coordinates even in Arabic. */
@Composable fun MemoryMapDiagram(map:JSONObject,selected:Int,onSelect:(Int)->Unit){
    val nodes=map.getJSONArray("branches")
    val count=nodes.length().coerceIn(4,5)
    val five=count==5
    val shades=listOf(Color(0xFFFFE1BB),Color(0xFFE4DAFF),Color(0xFFD6F3EC),Color(0xFFFFE5D1),Color(0xFFDCD9FC))
    val lines=listOf(Color(0xFFD68B30),Color(0xFF7760D0),Color(0xFF15978B),Color(0xFFE29B50),Color(0xFF7667CF))
    val icons=listOf(R.drawable.kh21_chat,R.drawable.kh21_user,R.drawable.kh21_briefcase,R.drawable.kh21_flag,R.drawable.kh21_calendar)
    val pts=if(five)listOf(.50f to .16f,.83f to .37f,.81f to .79f,.19f to .79f,.17f to .37f)else listOf(.20f to .20f,.80f to .20f,.80f to .80f,.20f to .80f)
    CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Ltr){
        BoxWithConstraints(Modifier.fillMaxWidth().height(326.dp)){
            val w=maxWidth;val h=maxHeight
            val diameter=minOf(w*.29f,100.dp)
            val centerWidth=minOf(w*.43f,138.dp)
            Canvas(Modifier.fillMaxSize()){
                val mid=Offset(size.width/2,size.height*.49f)
                pts.forEachIndexed{i,p->
                    val end=Offset(size.width*p.first,size.height*p.second)
                    val path=Path().apply{moveTo(mid.x,mid.y);quadraticBezierTo(end.x,mid.y,end.x,end.y)}
                    drawPath(path,lines[i],style=androidx.compose.ui.graphics.drawscope.Stroke(width=2.2.dp.toPx()))
                }
            }
            for(i in 0 until count){
                val n=nodes.getJSONObject(i);val p=pts[i];val shape=RoundedCornerShape(50)
                val nodeX=w*p.first-diameter/2;val nodeY=h*p.second-diameter/2
                Column(Modifier.offset(x=nodeX,y=nodeY).size(diameter).shadow(if(i==selected)7.dp else 4.dp,shape).clip(shape)
                    .background(Brush.linearGradient(listOf(Color.White,shades[i])))
                    .border(if(selected==i)2.dp else 1.dp,if(selected==i)lines[i]else Color.White,shape)
                    .clickable{onSelect(i)},horizontalAlignment=Alignment.CenterHorizontally,verticalArrangement=Arrangement.Center){
                    AuroraIcon(icons[i],null,lines[i])
                    Text(n.getString("title"),color=Color(0xFF15314F),fontSize=12.sp,fontWeight=androidx.compose.ui.text.font.FontWeight.SemiBold,textAlign=TextAlign.Center,maxLines=2)
                    if(five)Text(n.optString("short"),color=Color(0xFF253A5B),fontSize=10.sp,textAlign=TextAlign.Center,maxLines=2,modifier=Modifier.padding(horizontal=5.dp))
                }
            }
            val shape=RoundedCornerShape(46)
            Column(Modifier.offset(x=w*.5f-centerWidth/2,y=h*.49f-45.dp).width(centerWidth).heightIn(min=90.dp).shadow(8.dp,shape).clip(shape).background(Brush.linearGradient(listOf(Color(0xFF34B7B1),Color(0xFF077D87),Color(0xFF0C3459)))).border(1.dp,Color(0xFF9AE4DF),shape).padding(10.dp),horizontalAlignment=Alignment.CenterHorizontally,verticalArrangement=Arrangement.Center){
                AuroraIcon(R.drawable.kh21_map,null,Color.White)
                Text(map.getString("title"),color=Color.White,fontSize=15.sp,fontWeight=androidx.compose.ui.text.font.FontWeight.Bold,textAlign=TextAlign.Center,maxLines=2)
                Text(map.getString("de"),color=Color.White,fontSize=11.sp,textAlign=TextAlign.Center,maxLines=2)
            }
        }
    }
}
