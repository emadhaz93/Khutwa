part of 'main.dart';

// One task context at a time, rather than mounting every practice category.
class PracticeModeSelector extends StatelessWidget{
 const PracticeModeSelector({super.key,required this.selected,required this.onSelect});
 final int selected;final ValueChanged<int> onSelect;
 @override Widget build(BuildContext context)=>SegmentedButton<int>(
  showSelectedIcon:false,
  segments:const [
   ButtonSegment(value:0,label:Text('تحدّث')),
   ButtonSegment(value:1,label:Text('راجع')),
   ButtonSegment(value:2,label:Text('العب')),
  ],
  selected:{selected},onSelectionChanged:(v)=>onSelect(v.first),
  style:ButtonStyle(textStyle:WidgetStateProperty.all(const TextStyle(fontWeight:FontWeight.w700,fontSize:13))),
 );
}
class AcademyLibraryPage extends StatelessWidget{
 const AcademyLibraryPage({super.key,required this.learning});
 final Learning learning;
 void open(BuildContext context,Widget page)=>Navigator.push(context,MaterialPageRoute(builder:(_)=>page));
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('مكتبة الأكاديمية')),body:ListView(padding:const EdgeInsets.all(16),children:[
  const Text('مراجعك التعليمية',style:TextStyle(fontSize:25,fontWeight:FontWeight.w800,color:ink)),
  const SizedBox(height:4),caption('ارجع إليها عند الحاجة، دون قطع مسار دروسك.'),
  const SizedBox(height:16),
  PracticeUtilityRow(title:'منهاج خطوة الخاص',subtitle:'الفصول التعليمية',icon:Icons.menu_book_outlined,onTap:()=>open(context,MethodLibraryPage(l:learning))),
  PracticeUtilityRow(title:'أكاديمية القواعد',subtitle:'شرح وتدريب A1–C2',icon:Icons.auto_stories_outlined,onTap:()=>open(context,GrammarLibrary(l:learning))),
  PracticeUtilityRow(title:'قاموس خطوة',subtitle:'بحث ونطق المفردات',icon:Icons.translate_rounded,onTap:()=>open(context,LexiconPage(l:learning))),
  PracticeUtilityRow(title:'دليل الحياة',subtitle:'عبارات ومواقف عملية',icon:Icons.map_outlined,onTap:()=>open(context,LifeGuide(l:learning))),
  PracticeUtilityRow(title:'خطتي التعليمية',subtitle:'اختبار استرشادي وخطة',icon:Icons.explore_outlined,onTap:()=>open(context,StudyPlan(l:learning))),
  PracticeUtilityRow(title:'أكاديميات خطوة',subtitle:'اللغات المتوفرة',icon:Icons.language_rounded,onTap:()=>open(context,LanguageLibrary(l:learning))),
 ]));
}
