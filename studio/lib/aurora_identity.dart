part of 'main.dart';

// Offline artwork cropped from the owner-approved original concept board.
final linaConceptPortrait=base64Decode('UklGRhwJAABXRUJQVlA4IBAJAABQLQCdASqAAIAAPrlMn0qnJCKhrJo8sOAXCWgAssN2ztSwrl/t+KHe76QNvBzvHp0/wG/T0s3LtNUiId4qcqs4cI5r4IcYPwsBGX/arF9mqc68zXaI+1ArE6HosAnSeYOD0vggz4eu8hJeWX+FlLweNPYZvtSojekvH5///6mpUARCE6VcpsCkfyaIV8uA2X04nYu5AWQVRWPsRhG+qEoaIKAdHZf5Qf7ilxVA/k4IYEpUK0nBLQq9UgiR2W4qYR/8yOelG7iv6pXj49SDbZ0QueeN2SatJrkHd3uXk4YTeFQ7qNHbVcl6J8FABH65St1nzSBD7EJcsoWYqiONdd1G+z34OZrObd4u5bnFTk/hY2l4n3COuKnSzAqf4b7WgET1MfUsUDbQffIP4hIL3o7caiRp5VwsOgv7+eQdKzhH5aFQo9U7iiAO69ozouve9bD/6Rid17rC2qbjqpU90oB8PN4EKdKCmRcYIDBFjXl8iHKuAAD+8iPJo8wFrOT0sPZaPsRJgDSJbeILw/t5ZuGxqW5T+3gsGO1L/CU+sc1ytUszynKoknFIauk2/bQ83TJ6qffXLgvRBv0pC3/KFUIIbD2VW/OhY8Lfxjjacr/5FH5hk3OXb1J0rTTvczrSazXj4lM34mykKdpthA4NoTGd9a9F89grFwye8OPMQizM55agiqCCzT2wRy2KDF81ozB8I92bAPEI0sMeTERd04XAGI59WBLWRMRCn3iwGDiE00vZ8FIirqMFFjNNYtYDSCjn0MkX+o5nxfFYpGQ0XjK/w30t2AJ3dt2c0hTWB2GmucbpN7d441ACBaDe5j+lmPHUKWMt0aj8wclsm9qkIwz0DSE7jQ6nDbUG+F+/zqTQ8C3MsGf8fMZT8IyZN7FUfObNrHWtivQjzppGob0/kiNPvTLcokm8GbaJ33yISgv/vvt/jBmGsgMbDYTcgziyQTnoKSE11a9zT0NMmlumKuZ/X8QYRdlPE6MmOCl6RlRvFSp72Btxw3bkFSlZqnMscSkYSTdn/Tp1Pp5KAJsz5Pp9rRmCXTTu84j4ucicj60m2quYjKLQia7JzV4rFZDNrHOXx4Y/nkl4XXT3ntnMMDGv6gvBz3PohVN6nRnPyBZXorRp2SnMqqemtAEb+HPNxrTAGqotTKtnqbPNWFf0Y0j4P8+FxXLV5nHwtMIAL+G43X1Z/f2uPARkGr7UOs37slI24YNC27LS2Lf4cPNY8MpeNF1ZwBToUY+5cpeZJD7EerBIPs8uA0vhXVabTf9OQneJmPiY/L0DAyNTxLtcVDOj/6+3v46hEw2GfFopEOmvitO2EGzrfZSdtj9ut+zw3aIyEQSxQYM3++/+FJhQjaxCoj+dipJtyitDNaVfsbfTX21VBAdNHDdRGoHIYTuGnLD6PuGoe2f5FFSeu3bKEvo62bTpf7eyULiougiIPKvpdlO2XIMONYRde8jP9IDh7gEmJ10QwpoWGA1J+wApd5umy+dwh0V2WOesTULDhvJLxcamBmqA3Ts3Kr7OOV0txreqHwJPizdbyXqdqNw7gl2Z/HK/ZGEEXuzMj+3IJg20TtYzSwrgMhw4hE+TNh5BpZsORqiQNcCaRmHrEiDF/XUHPtJxrGqIgmHtPXUmn61/6TAQtgv1534Ox7wy/l3oHcIXuauQD4EYQacJOhU+R9mNm9ffx6uhNUaNa8IiemLoPM9K81o+Pdf3qfRWr9fpCNx1wK13qbUjmnq+n9HxHRNNUTi15v0BLRgZ2Pbotc8enCpBQn+O0EiZyrW2+eSrCeLtaFb7cP1aJklXMyS32wpyoXJe58tJ9KBwlkFzm5LacPzlCpO6pdLOvUmSGOTNUShMCmk2CGemh0/9oVhfPSKLBYvl5APLUcQIb4X4OkFSlScDh0H3DMBb1VY8PrhdssqDhJSx5kcTiewDUZqbypF+HRzF6ULelx0DvX+a0jQis6NfOajCcn6PtcW7ZWUEI+J3ZPFEOa7dLh+DdGg33/fzIR6Z3dCbxPr/mzr6R2MY4q1yp7fOCyrsWCLqBXoTYRYAaj7Y+WlgA6YOKaiwyVWA0apwmFm0PgRd81Qm4PM/SWf1VhvZ/eBRHwJ4MLi/X+12j9/YWbGyYmPFxjysGh+fxlUklZ0OVk40P2DxiOAihthFHX+zZkykZsH2ZRvJkPQk+ziMuR+GrpY3eQSrvcn1fb9f44TtvUncUwwvcnLJSXRHx35ol7Fz5MG9Hlkbya72GrathxqVBk97OI2YP3QP9iMQ4L2/fy4Kp+DvivWMNrj+s8Ynmk1gQyugEtisoca1ZhoSx4d9YdIbB9GQ8atbyXg8VPrALjiYP/ZuaspraKleQTSwVNZ9Dqjpf0X1KXu4H+dV0FyTUVYpMQLoYX2jl9+oB2tMSEDrWFtL9ZANL9nE+3Mp17mI6fH3VcV0CZalRoDkVqjM6F1jlRBbYxbncRyWbVnhqjz1ZgnPdrvn2Bnw8QJUmTfIWG37HpNMJ6lMVfacPYOye2FFxoYFv/0WA/lefjfMXupGoLeNqse5TyzhCukKyHcJ63dZjjermLbmZVh56hq9b3QmCtCOAuaEOimm+UWLl03B8nm9BmtBADpek4d5VAfPruCMTF3hZ2zgAz2QN3LTrhl0GCfCjHOx9Ii71q59yWtyNfPF2EuJsKslKMVgwyjVOEQCkqIzXFRyOUQd5/Wn2Hno2bjhHPs2S8ppJSMZTv9+bgs3EjOEqbUJdJ1UW2vaq6e3NmZnb+9f7wzLNDkovo/p377vzgSz4npQE5n/H9fh6ca+e4/ZVr/+FctmJ4qopK7PB0p5TSzUQVWChVTyTJm8g0eGfJSo90YrcjESc7YqkJfLuMAldl1m5Do7gK2znLb8mWYURYWq15LW0omFVm7l7/rsdv/zAOSD8t0fmZQUPY7A/Iad06gUmR+D/Vnfws/a/Utba36qTBy0prDDi14/O7Uvcwzzk1ktZBB0asDLcWvVowGoWMx+srB3YX29URbGzEkl//h0/K1wwD2kYvbMlnXbLNQz3sVPdu+24nCifrhCx3A5TQ6v8DVmctxL6WSfyFRIq5YCrxNEQ3QDHe4at/3URAAA');
const nightPreference='studio.aurora.night.v1';
const coachPreference='studio.aurora.voice.v1';
bool auroraNight(BuildContext context)=>Theme.of(context).brightness==Brightness.dark;
Color auroraInk(BuildContext context)=>auroraNight(context)?const Color(0xffedf3ff):ink;
Color auroraMuted(BuildContext context)=>auroraNight(context)?const Color(0xffb5c4db):muted;
Color auroraAccent(BuildContext context)=>auroraNight(context)?const Color(0xffd2b3ff):teal;

ThemeData auroraTheme(ThemeData base,bool night){
  if(!night)return base;
  final scheme=ColorScheme.fromSeed(seedColor:const Color(0xffc391f5),brightness:Brightness.dark,surface:const Color(0xff1b1932));
  return base.copyWith(brightness:Brightness.dark,
    appBarTheme:base.appBarTheme.copyWith(backgroundColor:const Color(0xff17142b),foregroundColor:scheme.onSurface,systemOverlayStyle:SystemUiOverlayStyle.light),
    canvasColor:scheme.surface,cardColor:scheme.surfaceContainer,
    dividerColor:scheme.outlineVariant,
    bottomSheetTheme:BottomSheetThemeData(backgroundColor:scheme.surface),
    inputDecorationTheme:InputDecorationTheme(filled:true,fillColor:scheme.surfaceContainerHigh,hintStyle:TextStyle(color:scheme.onSurfaceVariant)),
    colorScheme:scheme,scaffoldBackgroundColor:const Color(0xff111123),
    textTheme:base.textTheme.apply(bodyColor:const Color(0xffedf3ff),displayColor:const Color(0xffedf3ff)),
    navigationBarTheme:base.navigationBarTheme.copyWith(
      backgroundColor:Colors.transparent,indicatorColor:const Color(0xff574080),
      labelTextStyle:WidgetStateProperty.all(const TextStyle(color:Color(0xffeaf2ff),fontSize:11,fontWeight:FontWeight.w700)),
      iconTheme:WidgetStateProperty.all(const IconThemeData(color:Color(0xffeaf2ff),size:24))),
    iconTheme:const IconThemeData(color:Color(0xffd9e8fb)),
    filledButtonTheme:FilledButtonThemeData(style:(base.filledButtonTheme.style??const ButtonStyle()).copyWith(
      backgroundColor:WidgetStateProperty.resolveWith((states)=>states.contains(WidgetState.disabled)?const Color(0xff464052):const Color(0xffef94bc)),
      foregroundColor:WidgetStateProperty.resolveWith((states)=>states.contains(WidgetState.disabled)?const Color(0xffb1a9bd):const Color(0xff332033)))),

  );
}

/// The same portrait from the approved design board, rendered offline.
/// A small expressive badge and motion provide feedback, not a rigged 3D model.
class LinaAvatar extends StatelessWidget{
  const LinaAvatar({super.key,this.size=100,this.mood='welcome'});
  final double size;
  final String mood;
  @override Widget build(BuildContext context){
    final reduce=MediaQuery.disableAnimationsOf(context);
    return Semantics(label:'لينا',image:true,child:TweenAnimationBuilder<double>(
      key:ValueKey(mood),tween:Tween(begin:0,end:1),duration:reduce?Duration.zero:const Duration(milliseconds:480),curve:Curves.easeOutBack,
      builder:(context,value,child)=>Transform.translate(offset:Offset(0,8*(1-value)),child:Transform.scale(scale:.91+.09*value,child:child)),
      child:SizedBox.square(dimension:size,child:Stack(fit:StackFit.expand,children:[
        ClipRRect(borderRadius:BorderRadius.circular(size*.27),child:Image.memory(linaConceptPortrait,fit:BoxFit.cover,
          errorBuilder:(_,__,___)=>CustomPaint(painter:_LinaPortrait(mood)))),
        if(mood=='cheer'||mood=='retry')Positioned(bottom:0,right:0,child:Container(padding:const EdgeInsets.all(3),
          decoration:const BoxDecoration(color:Color(0xfff9d48d),shape:BoxShape.circle),
          child:Icon(mood=='cheer'?Icons.star_rounded:Icons.favorite_rounded,color:const Color(0xff6a3f8d),size:size*.2))),
      ])),
    ));
  }
}
class _LinaPortrait extends CustomPainter{
  const _LinaPortrait(this.mood);
  final String mood;
  @override void paint(Canvas c,Size size){
    c.save();c.scale(size.width/120,size.height/120);
    void oval(double x,double y,double w,double h,List<Color> colors){
      final r=Rect.fromLTWH(x,y,w,h);c.drawOval(r,Paint()..shader=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:colors).createShader(r));
    }
    void path(Path p,List<Color> colors){
      c.drawPath(p,Paint()..shader=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:colors).createShader(p.getBounds()));
    }
    void stroke(Path p,Color col,double width){c.drawPath(p,Paint()..color=col..style=PaintingStyle.stroke..strokeWidth=width..strokeCap=StrokeCap.round..strokeJoin=StrokeJoin.round);}
    oval(4,4,112,112,[const Color(0xffc8eafa),const Color(0xffb4a9ec)]);
    c.drawOval(const Rect.fromLTWH(19,100,83,12),Paint()..color=const Color(0x33433980));
    oval(26,12,69,79,[const Color(0xff5b3b37),const Color(0xff241d32)]);
    oval(22,42,26,53,[const Color(0xff6e4539),const Color(0xff302236)]);
    oval(75,42,25,52,[const Color(0xff5d3b34),const Color(0xff302236)]);
    path(Path()..moveTo(18,110)..quadraticBezierTo(20,88,44,83)..lineTo(76,83)..quadraticBezierTo(101,88,105,110)..close(),[const Color(0xff9283dd),const Color(0xff5845a0)]);
    oval(51,69,18,23,[const Color(0xffefb090),const Color(0xffbe755d)]);
    oval(31,24,58,59,[const Color(0xffffd8bb),const Color(0xffe0a17e),const Color(0xffc77c65)]);
    oval(28,49,9,15,[const Color(0xffeab191),const Color(0xffc77c65)]);
    oval(83,49,9,15,[const Color(0xffeab191),const Color(0xffc77c65)]);
    path(Path()..moveTo(28,49)..quadraticBezierTo(22,13,56,13)..quadraticBezierTo(93,8,95,50)..quadraticBezierTo(74,45,64,26)..quadraticBezierTo(47,48,28,49)..close(),[const Color(0xff775044),const Color(0xff39273a)]);
    stroke(Path()..moveTo(32,42)..quadraticBezierTo(44,24,61,21),const Color(0x997f5748),2.8);
    // Eyes, eyebrows and cheeks remain consistent across expressions.
    for(final x in [43.0,69.0]){
      stroke(Path()..moveTo(x-5,43)..quadraticBezierTo(x,40,x+5,43),const Color(0xff593a37),2);
      if(mood=='cheer'){
        stroke(Path()..moveTo(x-4,52)..quadraticBezierTo(x,47,x+4,52),const Color(0xff312639),2.4);
      }else{
        oval(x-4,46,9,11,[Colors.white,const Color(0xffead9da)]);
        oval(x-1,48,5,8,[const Color(0xff563944),const Color(0xff22263c)]);
        c.drawCircle(Offset(x+.8,49.7),1.2,Paint()..color=Colors.white);
      }
    }
    oval(35,58,10,5,[const Color(0x55f47d92),const Color(0x00f47d92)]);
    oval(76,58,10,5,[const Color(0x55f47d92),const Color(0x00f47d92)]);
    stroke(Path()..moveTo(57,54)..lineTo(55,60)..quadraticBezierTo(57,62,61,60),const Color(0xffc47b68),1.4);
    final smile=Path()..moveTo(49,67)..quadraticBezierTo(60,mood=='retry'?69:79,71,67);
    stroke(smile,const Color(0xff8d4650),2.8);
    // Turquoise headphones and scarf are Lina's recognizable signature.
    stroke(Path()..moveTo(31,49)..quadraticBezierTo(29,15,60,14)..quadraticBezierTo(91,15,89,49),const Color(0xff3e97a6),4.8);
    oval(25,43,11,24,[const Color(0xffb4f1ed),const Color(0xff398c9d)]);
    oval(84,43,11,24,[const Color(0xffb4f1ed),const Color(0xff398c9d)]);
    path(Path()..moveTo(43,86)..quadraticBezierTo(60,100,77,86)..lineTo(72,98)..lineTo(63,104)..lineTo(53,100)..close(),[const Color(0xff92e4df),const Color(0xff348e9d)]);
    c.drawCircle(const Offset(93,20),9,Paint()..color=const Color(0xffffdc92));
    stroke(Path()..moveTo(93,15)..lineTo(93,25)..moveTo(88,20)..lineTo(98,20),const Color(0xff94662e),1.8);
    c.restore();
  }
  @override bool shouldRepaint(covariant _LinaPortrait old)=>old.mood!=mood;
}

class LinaCoach extends StatelessWidget{
  const LinaCoach({super.key,required this.title,required this.message,this.mood='welcome',this.trailing});
  final String title,message,mood;
  final Widget? trailing;
  @override Widget build(BuildContext context)=>GlassPanel(
    padding:const EdgeInsets.all(12),
    child:Row(children:[
      LinaAvatar(size:76,mood:mood),
      const SizedBox(width:11),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(title,style:TextStyle(fontSize:16,fontWeight:FontWeight.w800,color:auroraInk(context))),
        const SizedBox(height:3),caption(message),
      ])),
      if(trailing!=null)trailing!,
    ]),
  );
}

class LinaGlyph extends StatelessWidget{
  const LinaGlyph({super.key,required this.icon,required this.accent});
  final IconData icon;
  final Color accent;
  @override Widget build(BuildContext context)=>SizedBox.square(dimension:52,
    child:CustomPaint(painter:_GlyphPainter(icon,accent)));
}
class _GlyphPainter extends CustomPainter{
  const _GlyphPainter(this.icon,this.accent);
  final IconData icon;
  final Color accent;
  @override void paint(Canvas c,Size size){
    final r=Offset.zero&size;
    final tile=RRect.fromRectAndRadius(r.deflate(2),const Radius.circular(17));
    c.drawRRect(tile,Paint()..shader=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Colors.white,accent]).createShader(r));
    final p=Paint()..color=const Color(0xff24375d)..strokeWidth=2.7..strokeCap=StrokeCap.round..strokeJoin=StrokeJoin.round..style=PaintingStyle.stroke;
    c.save();c.scale(size.width/52,size.height/52);
    if(icon==Icons.forum_outlined){
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(9,12,27,19),const Radius.circular(6)),p);
      c.drawPath(Path()..moveTo(13,31)..lineTo(13,36)..lineTo(20,31)..moveTo(39,20)..lineTo(42,20)..lineTo(42,37)..lineTo(35,33)..lineTo(24,33),p);
      for(final x in [16.0,23.0,30.0])c.drawCircle(Offset(x,21),1.1,p);
    }else if(icon==Icons.mic_none){
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(20,9,12,25),const Radius.circular(7)),p);
      c.drawPath(Path()..moveTo(15,25)..quadraticBezierTo(15,40,26,40)..quadraticBezierTo(37,40,37,25)..moveTo(26,40)..lineTo(26,45)..moveTo(20,45)..lineTo(32,45),p);
    }else if(icon==Icons.headphones_rounded){
      c.drawArc(const Rect.fromLTWH(11,10,30,31),3.14,3.14,false,p);
      for(final x in [10.0,34.0])c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x,24,8,16),const Radius.circular(4)),p);
    }else if(icon==Icons.edit_note_rounded){
      c.drawPath(Path()..moveTo(14,37)..lineTo(17,28)..lineTo(34,11)..lineTo(41,18)..lineTo(24,35)..close()..moveTo(17,28)..lineTo(24,35)..moveTo(11,42)..lineTo(39,42),p);
    }else if(icon==Icons.local_library_outlined){
      c.drawPath(Path()..moveTo(26,17)..quadraticBezierTo(18,10,10,15)..lineTo(10,37)..quadraticBezierTo(18,32,26,39)..quadraticBezierTo(34,32,42,37)..lineTo(42,15)..quadraticBezierTo(34,10,26,17)..close()..moveTo(26,17)..lineTo(26,39),p);
    }else{
      c.drawPath(Path()..moveTo(29,9)..lineTo(13,28)..lineTo(24,28)..lineTo(21,43)..lineTo(39,21)..lineTo(28,21)..close(),p);
    }
    c.restore();
  }
  @override bool shouldRepaint(covariant _GlyphPainter old)=>old.icon!=icon||old.accent!=accent;
}

int weeklyLessons(Learning l,{DateTime? now}){
  final date=now??DateTime.now(),ids=<String>{};
  final monday=DateTime(date.year,date.month,date.day-date.weekday+1);
  for(int i=0;i<7;i++){
    final day=DateTime(monday.year,monday.month,monday.day+i);
    if(Learning.date(day).compareTo(Learning.date(date))>0)break;
    ids.addAll((l.days[Learning.date(day)]??const <String>{}).where((id)=>l.byId(id)?.kind=='lesson'));
  }
  return ids.length;
}
class WeeklyMission extends StatelessWidget{
  const WeeklyMission({super.key,required this.l,required this.onTap});
  final Learning l;
  final VoidCallback onTap;
  @override Widget build(BuildContext context){
    final count=weeklyLessons(l);
    return GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Row(children:[const Icon(Icons.flag_rounded,color:Color(0xffc29b50)),const SizedBox(width:8),Expanded(child:heading('مهمة الأسبوع')),badge(count>=3?'مكتملة':'$count / 3')]),
      const SizedBox(height:6),
      caption(count>=3?'أكملت ثلاثة دروس مختلفة هذا الأسبوع. أحسنت!':'أكمل ثلاثة دروس مختلفة هذا الأسبوع لتكسب وسام التقدّم.'),
      const SizedBox(height:10),progress(count/3),
      if(count<3)Align(alignment:AlignmentDirectional.centerStart,child:TextButton(onPressed:onTap,child:const Text('تابع المهمة'))),
    ]));
  }
}

class AuroraReveal extends StatelessWidget{
  const AuroraReveal({super.key,required this.child,required this.identity});
  final Widget child;
  final String identity;
  @override Widget build(BuildContext context)=>TweenAnimationBuilder<double>(
    key:ValueKey(identity),tween:Tween(begin:0,end:1),
    duration:MediaQuery.disableAnimationsOf(context)?Duration.zero:const Duration(milliseconds:260),
    curve:Curves.easeOutCubic,builder:(_,v,content)=>Opacity(opacity:v,child:Transform.translate(offset:Offset(0,8*(1-v)),child:content)),child:child,
  );
}
