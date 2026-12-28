// ignore_for_file: deprecated_member_use
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/mindgrove_ads.dart';
import 'games_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Start the Flutter UI first. Ad SDK initialization must never prevent
  // the app from opening, especially on first launch or without network.
  runApp(const MindgroveApp());
  try {
    await MindgroveAds.initialize();
  } catch (error, stackTrace) {
    debugPrint('Mindgrove ads initialization failed: $error');
    debugPrintStack(stackTrace: stackTrace);
  }
}
const ink=Color(0xFF16444D),mist=Color(0xFFEAF4F5),teal=Color(0xFF7FC8CC),sky=Color(0xFFBFE3F2),leaf=Color(0xFF7FC29A),amber=Color(0xFFF5C96B),sand=Color(0xFFF6F3EC),night=Color(0xFF1B2A33),muted=Color(0xFF668087);
const btn=ButtonStyle(backgroundColor:WidgetStatePropertyAll(ink),foregroundColor:WidgetStatePropertyAll(Colors.white),padding:WidgetStatePropertyAll(EdgeInsets.all(16)),shape:WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius:BorderRadius.all(Radius.circular(28)))));
class MindgroveApp extends StatelessWidget{const MindgroveApp({super.key});@override Widget build(BuildContext c)=>MaterialApp(title:'Mindgrove',debugShowCheckedModeBanner:false,theme:ThemeData(useMaterial3:true,scaffoldBackgroundColor:sand,colorScheme:ColorScheme.fromSeed(seedColor:teal,primary:ink),textTheme:const TextTheme(headlineLarge:TextStyle(fontSize:32,fontWeight:FontWeight.w800,color:ink),headlineMedium:TextStyle(fontSize:25,fontWeight:FontWeight.w800,color:ink),titleLarge:TextStyle(fontSize:20,fontWeight:FontWeight.w800,color:ink))),home:const Shell());}
enum TabKey{grove,map,insights,calm}
class Shell extends StatefulWidget{const Shell({super.key});@override State<Shell> createState()=>_ShellState();}
class _ShellState extends State<Shell>{
  TabKey tab=TabKey.grove;
  bool started=false,_loading=true;
  int drops=0,level=1,gamesPlayed=0;
  @override void initState(){super.initState();_loadLocal();}
  Future<void> _loadLocal() async {
    final prefs=await SharedPreferences.getInstance();
    if(!mounted)return;
    setState((){
      drops=prefs.getInt('mindgrove.drops')??0;
      level=prefs.getInt('mindgrove.level')??1;
      gamesPlayed=prefs.getInt('mindgrove.gamesPlayed')??0;
      started=prefs.getBool('mindgrove.onboarded')??false;
      _loading=false;
    });
  }
  Future<void> _saveLocal() async {
    final prefs=await SharedPreferences.getInstance();
    await prefs.setInt('mindgrove.drops',drops);
    await prefs.setInt('mindgrove.level',level);
    await prefs.setInt('mindgrove.gamesPlayed',gamesPlayed);
  }
  Future<void> _finishGame() async {
    setState((){drops+=12;level+=1;gamesPlayed+=1;});
    await _saveLocal();
  }
  void play()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>Game(onFinish:_finishGame)));
  @override Widget build(BuildContext c){
    if(_loading)return const Scaffold(body:Center(child:CircularProgressIndicator()));
    if (!started) {
      return Welcome(onStart: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Onboard(onDone: () async {
      final prefs=await SharedPreferences.getInstance();
      await prefs.setBool('mindgrove.onboarded',true);
      if(mounted){setState(()=>started=true);Navigator.pop(context);}
    }))));
    }
    final pages=<Widget>[
      Home(drops:drops,play:play,library:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const Library())),premium:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const Plus()))),
      MapPage(level:level,play:play),const Insights(),const Calm()
    ];
    return Scaffold(
      body:SafeArea(child:IndexedStack(index:tab.index,children:pages)),
      bottomNavigationBar:NavigationBar(selectedIndex:tab.index,onDestinationSelected:(i)=>setState(()=>tab=TabKey.values[i]),backgroundColor:Colors.white,indicatorColor:mist,destinations:const[
        NavigationDestination(icon:Icon(Icons.spa_outlined),label:'Grove'),
        NavigationDestination(icon:Icon(Icons.map_outlined),label:'Map'),
        NavigationDestination(icon:Icon(Icons.insights_outlined),label:'Insights'),
        NavigationDestination(icon:Icon(Icons.self_improvement_outlined),label:'Calm')
      ])
    );
  }
}
class Welcome extends StatelessWidget{const Welcome({super.key,required this.onStart});final VoidCallback onStart;@override Widget build(BuildContext c)=>Scaffold(backgroundColor:sky,body:SafeArea(child:Padding(padding:const EdgeInsets.all(24),child:Column(children:[const Brand(),const Spacer(),const IslandArt(height:260),Text('Grow your mind.\nCalm your day.',textAlign:TextAlign.center,style:Theme.of(c).textTheme.headlineLarge?.copyWith(fontSize:38)),const SizedBox(height:12),const Text('A little play, a little peace, a brighter you.',style:TextStyle(color:ink)),const Spacer(),SizedBox(width:double.infinity,child:FilledButton(onPressed:onStart,style:btn,child:const Text('Get started'))),TextButton(onPressed:onStart,child:const Text('I already have an account',style:TextStyle(color:ink)))]))));}
class Onboard extends StatefulWidget{const Onboard({super.key,required this.onDone});final VoidCallback onDone;@override State<Onboard> createState()=>_OnboardState();}
class _OnboardState extends State<Onboard>{String goal='Focus';bool reminder=true;@override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('A little about you'),backgroundColor:sand),body:Padding(padding:const EdgeInsets.all(22),child:ListView(padding:EdgeInsets.zero,children:[const LinearProgressIndicator(value:.7,color:teal,backgroundColor:mist),const SizedBox(height:24),Text('What would you like to grow?',style:Theme.of(c).textTheme.headlineLarge),const Text('Choose what feels right today. You can change this anytime.',style:TextStyle(color:muted)),RadioGroup<String>(groupValue:goal,onChanged:(x){if(x!=null)setState(()=>goal=x);},child:Column(children:[for(final v in ['Focus','Memory','Calm','Sleep wind-down'])Card(color:goal==v?mist:Colors.white,elevation:0,child:RadioListTile<String>(value:v,title:Text(v)))])),SwitchListTile(value:reminder,onChanged:(v)=>setState(()=>reminder=v),title:const Text('Daily gentle reminder')),const SizedBox(height:16),FilledButton(onPressed:widget.onDone,style:btn,child:const Text('Continue'))])));}
class Home extends StatelessWidget{const Home({super.key,required this.drops,required this.play,required this.library,required this.premium});final int drops;final VoidCallback play,library,premium;@override Widget build(BuildContext c)=>ListView(padding:const EdgeInsets.all(20),children:[Row(children:[const Brand(),const Spacer(),const Icon(Icons.local_fire_department,color:amber),const Text('7 day streak',style:TextStyle(color:ink,fontWeight:FontWeight.w800)),const SizedBox(width:12),const Icon(Icons.water_drop,color:teal),Text('$drops',style:const TextStyle(color:ink,fontWeight:FontWeight.w800))]),const IslandArt(height:200),Text('Your grove',style:Theme.of(c).textTheme.headlineLarge),const Text('Every small session helps your grove grow.',style:TextStyle(color:muted)),const SizedBox(height:16),const Row(children:[Expanded(child:Skill('Memory','L7',Icons.lightbulb_outline)),SizedBox(width:8),Expanded(child:Skill('Focus','L5',Icons.center_focus_strong)),SizedBox(width:8),Expanded(child:Skill('All games','18',Icons.grid_view))]),const SizedBox(height:20),Row(children:[Text('Today’s session',style:Theme.of(c).textTheme.titleLarge),const Spacer(),TextButton(onPressed:library,child:const Text('Game library'))]),Card(color:Colors.white,elevation:0,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(24)),child:Padding(padding:const EdgeInsets.all(18),child:Column(children:[const ListTile(leading:CircleAvatar(backgroundColor:mist,child:Icon(Icons.auto_awesome,color:ink)),title:Text('A fresh little challenge',style:TextStyle(color:ink,fontWeight:FontWeight.w800)),subtitle:Text('4 games · about 8 minutes')),const LinearProgressIndicator(value:.25,color:leaf,backgroundColor:mist),const SizedBox(height:14),SizedBox(width:double.infinity,child:FilledButton(onPressed:play,style:btn,child:const Text('Continue session')))]))),const SizedBox(height:16),const Center(child:MindgroveBannerAd()),Card(color:const Color(0xFFFFF8E8),elevation:0,child:ListTile(leading:const Icon(Icons.workspace_premium,color:amber),title:const Text('Explore Mindgrove Plus'),trailing:TextButton(onPressed:premium,child:const Text('Explore'))))]);}
class Skill extends StatelessWidget{const Skill(this.label,this.value,this.icon,{super.key});final String label,value;final IconData icon;@override Widget build(BuildContext c)=>Container(padding:const EdgeInsets.all(10),decoration:BoxDecoration(color:mist,borderRadius:BorderRadius.circular(18)),child:Column(children:[Icon(icon,color:ink),Text(label,style:const TextStyle(color:muted,fontSize:11)),Text(value,style:const TextStyle(color:ink,fontWeight:FontWeight.w800))]));}
class MapPage extends StatelessWidget{const MapPage({super.key,required this.level,required this.play});final int level;final VoidCallback play;@override Widget build(BuildContext c)=>ListView(padding:const EdgeInsets.all(20),children:[const Brand(),Text('Meadow Island',style:Theme.of(c).textTheme.headlineLarge),const Text('Follow the path. Every step counts.',style:TextStyle(color:muted)),Container(height:520,margin:const EdgeInsets.only(top:18),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFFDDF0E2),Color(0xFFBFE3D0)]),borderRadius:BorderRadius.circular(28)),child:Stack(children:[for(int i=0;i<10;i++)Positioned(left:i.isEven?28:null,right:i.isOdd?28:null,top:18.0+i*49.0,child:GestureDetector(onTap:play,child:Column(children:[CircleAvatar(backgroundColor:i<level?amber:Colors.white,child:Icon(i<level?Icons.star:Icons.lock_outline,color:ink)),const Text('Level',style:TextStyle(color:ink,fontSize:11,fontWeight:FontWeight.w800))]))),const Positioned(right:20,bottom:20,child:Text('🦋',style:TextStyle(fontSize:44)))]))]);}
class Insights extends StatelessWidget{const Insights({super.key});@override Widget build(BuildContext c)=>ListView(padding:const EdgeInsets.all(20),children:[Text('Mind insights',style:Theme.of(c).textTheme.headlineLarge),const Text('Notice the little ways you’re growing.',style:TextStyle(color:muted)),Card(color:Colors.white,elevation:0,child:Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Your mind at a glance',style:TextStyle(color:ink,fontWeight:FontWeight.w800,fontSize:18)),const SizedBox(height:12),const SizedBox(height:230,child:Center(child:CustomPaint(size:Size(240,220),painter:Radar()))),const Wrap(spacing:12,children:[Dot(teal,'Memory'),Dot(leaf,'Focus'),Dot(amber,'Speed'),Dot(Color(0xFF9D9ACB),'Logic'),Dot(Color(0xFFDBA6A0),'Language'),Dot(muted,'Calm')])] ))),const Card(color:mist,elevation:0,child:ListTile(title:Text('Your week in a nutshell',style:TextStyle(color:ink,fontWeight:FontWeight.w800)),subtitle:Text('You showed up consistently this week. Your focus sessions are becoming steadier.'))),const Row(children:[Expanded(child:Metric('Calm score','82','/100')),SizedBox(width:10),Expanded(child:Metric('Best time','8:42','min'))])]);}
class Calm extends StatefulWidget{const Calm({super.key});@override State<Calm> createState()=>_CalmState();}
class _CalmState extends State<Calm>{String mode='Balance';bool active=false;@override Widget build(BuildContext c)=>Container(color:night,child:SafeArea(child:Padding(padding:const EdgeInsets.all(22),child:Column(children:[const Align(alignment:Alignment.centerLeft,child:Text('A moment for you',style:TextStyle(color:Colors.white,fontSize:26,fontWeight:FontWeight.w800))),const Text('Choose a gentle breathing rhythm.',style:TextStyle(color:Colors.white70)),const SizedBox(height:22),Wrap(spacing:8,children:['Balance','Unwind','Focus'].map((v)=>ChoiceChip(label:Text(v),selected:mode==v,onSelected:(_)=>setState(()=>mode=v),selectedColor:teal,backgroundColor:const Color(0xFF31454D),labelStyle:TextStyle(color:mode==v?ink:Colors.white))).toList()),const Spacer(),AnimatedContainer(duration:const Duration(milliseconds:900),width:active?240:200,height:active?240:200,decoration:BoxDecoration(shape:BoxShape.circle,color:teal.withValues(alpha:.15),border:Border.all(color:teal,width:2),boxShadow:[BoxShadow(color:teal.withValues(alpha:.2),blurRadius:45,spreadRadius:15)]),child:Center(child:Text(active?'Breathe\nslowly':'Breathe',textAlign:TextAlign.center,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w800,fontSize:20)))),const Spacer(),FilledButton(onPressed:()=>setState(()=>active=!active),style:FilledButton.styleFrom(backgroundColor:teal,foregroundColor:ink),child:Text(active?'End session':'Begin breathing'))]))));}
class Library extends StatefulWidget{const Library({super.key});@override State<Library> createState()=>_LibraryState();}
class _LibraryState extends State<Library>{String filter='All';final games=const[('Daily Grid','Find patterns in a grid.',Icons.grid_3x3,'Classic'),('Rule Grid','Discover the rule.',Icons.dashboard,'Original'),('Trail Link','Connect the dots.',Icons.route,'Original'),('Tile Fit','Fit shapes into place.',Icons.extension,'Classic'),('Sort Streams','Order moving colors.',Icons.waterfall_chart,'Original'),('Pair Match','Find matching pairs.',Icons.grid_view,'Classic'),('Pattern Pulse','Remember the sequence.',Icons.bolt,'Original'),('Word Trail','Find your way through words.',Icons.spellcheck,'Classic'),('Color Clash','Spot the different color.',Icons.palette,'Original'),('Quick Look','What do you remember?',Icons.visibility,'Classic'),('Echo Stones','Repeat the rhythm.',Icons.graphic_eq,'Original'),('Breath Orb','Reset your attention.',Icons.circle,'Calm')];@override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('Game library'),backgroundColor:sand),body:ListView(padding:const EdgeInsets.all(16),children:[const Text('Find your next little challenge.',style:TextStyle(color:muted)),Wrap(spacing:8,children:['All','Classics','Originals','Calm'].map((v)=>ChoiceChip(label:Text(v),selected:filter==v,onSelected:(_)=>setState(()=>filter=v),selectedColor:teal)).toList()),...games.where((g)=>filter=='All'||(filter=='Classics'?g.$4=='Classic':filter=='Originals'?g.$4=='Original':g.$4=='Calm')).map((g)=>Card(color:Colors.white,elevation:0,child:ListTile(leading:CircleAvatar(backgroundColor:mist,child:Icon(g.$3,color:ink)),title:Text(g.$1,style:const TextStyle(color:ink,fontWeight:FontWeight.w800)),subtitle:Text(g.$2),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>Game(gameName:g.$1,onFinish:(){ }))))))]));}
class Game extends StatelessWidget {
 const Game({super.key, required this.onFinish, this.gameName = 'Pattern Pulse'});
 final VoidCallback onFinish;
 final String gameName;
 @override Widget build(BuildContext context) => GameScreen(gameName: gameName, onFinish: onFinish);
}
class Result extends StatelessWidget{const Result({super.key,required this.onDone});final VoidCallback onDone;@override Widget build(BuildContext c)=>Scaffold(backgroundColor:sky,body:SafeArea(child:Padding(padding:const EdgeInsets.all(20),child:Column(children:[const Spacer(),const Icon(Icons.stars_rounded,color:amber,size:70),Text('Nice work!',style:Theme.of(c).textTheme.headlineLarge),const Text('You gave your mind a lovely workout.'),const Row(children:[Expanded(child:Metric('Accuracy','90','%')),Expanded(child:Metric('Best sequence','8','tiles')),Expanded(child:Metric('Drops earned','12',''))]),const IslandArt(height:140),const Spacer(),FilledButton(onPressed:(){onDone();Navigator.popUntil(c,(r)=>r.isFirst);},style:btn,child:const Text('Back to grove'))]))));}
class Plus extends StatelessWidget{const Plus({super.key});@override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('Mindgrove Plus'),backgroundColor:sand),body:ListView(padding:const EdgeInsets.all(20),children:[const IslandArt(height:160),Text('More space to grow.',textAlign:TextAlign.center,style:Theme.of(c).textTheme.headlineLarge),const Text('A calmer, more curious daily routine.',textAlign:TextAlign.center,style:TextStyle(color:muted)),const Benefit('Unlimited daily sessions',Icons.spa),const Benefit('Deeper mind insights',Icons.insights),const Benefit('All islands and games',Icons.explore),const Benefit('Ad-free experience',Icons.cloud_off),const Card(color:Colors.white,child:ListTile(title:Text('Annual plan'),subtitle:Text('Local pricing · 7-day free trial'))),FilledButton(onPressed:()=>ScaffoldMessenger.of(c).showSnackBar(const SnackBar(content:Text('Purchases are not enabled yet.'))),style:btn,child:const Text('Start free trial')),TextButton(onPressed:(){},child:const Text('Restore purchases · Terms · Privacy'))]));}
class Brand extends StatelessWidget{const Brand({super.key});@override Widget build(BuildContext c)=>const Row(children:[Icon(Icons.spa,color:ink,size:27),SizedBox(width:6),Text('mindgrove',style:TextStyle(color:ink,fontSize:20,fontWeight:FontWeight.w800))]);}
class IslandArt extends StatelessWidget{const IslandArt({super.key,this.height=210});final double height;@override Widget build(BuildContext c)=>SizedBox(height:height,child:Stack(alignment:Alignment.center,children:[Positioned(bottom:10,child:Container(width:height*1.4,height:height*.4,decoration:BoxDecoration(color:leaf,borderRadius:BorderRadius.circular(99)))),Positioned(bottom:height*.3,left:height*.42,child:Tree(height*.3)),Positioned(bottom:height*.3,right:height*.42,child:Tree(height*.27)),Positioned(bottom:height*.34,child:Tree(height*.38)),Positioned(top:height*.1,right:height*.17,child:Icon(Icons.wb_sunny,color:amber,size:height*.16)),Positioned(top:height*.2,left:height*.2,child:Icon(Icons.cloud,color:Colors.white,size:height*.2))]));}
class Tree extends StatelessWidget{const Tree(this.s,{super.key});final double s;@override Widget build(BuildContext c)=>Container(width:s,height:s,decoration:const BoxDecoration(color:Color(0xFF4F9875),shape:BoxShape.circle));}
class Metric extends StatelessWidget{const Metric(this.label,this.value,this.unit,{super.key});final String label,value,unit;@override Widget build(BuildContext c)=>Card(color:Colors.white,elevation:0,child:Padding(padding:const EdgeInsets.all(10),child:Column(children:[Text(label,style:const TextStyle(color:muted,fontSize:11)),Text('$value$unit',style:const TextStyle(color:ink,fontWeight:FontWeight.w800,fontSize:20))])));}
class Dot extends StatelessWidget{const Dot(this.color,this.label,{super.key});final Color color;final String label;@override Widget build(BuildContext c)=>Row(mainAxisSize:MainAxisSize.min,children:[CircleAvatar(radius:4,backgroundColor:color),Text(label,style:const TextStyle(color:muted,fontSize:12))]);}
class Benefit extends StatelessWidget{const Benefit(this.label,this.icon,{super.key});final String label;final IconData icon;@override Widget build(BuildContext c)=>ListTile(leading:Icon(icon,color:teal),title:Text(label,style:const TextStyle(color:ink,fontWeight:FontWeight.w700)),trailing:const Icon(Icons.check_circle,color:leaf));}
class Radar extends CustomPainter{const Radar();@override void paint(Canvas canvas,Size s){final center=Offset(s.width/2,s.height/2),r=s.shortestSide*.38;final grid=Paint()..color=mist..style=PaintingStyle.stroke;for(int ring=1;ring<=4;ring++){final p=Path();for(int i=0;i<6;i++){final a=-math.pi/2+i*math.pi/3;final q=center+Offset(math.cos(a),math.sin(a))*(r*ring/4);if(i==0){p.moveTo(q.dx,q.dy);}else{p.lineTo(q.dx,q.dy);}}p.close();canvas.drawPath(p,grid);}const vals=[.83,.69,.75,.58,.71,.88];final p=Path();for(int i=0;i<6;i++){final a=-math.pi/2+i*math.pi/3;final q=center+Offset(math.cos(a),math.sin(a))*(r*vals[i]);if(i==0){p.moveTo(q.dx,q.dy);}else{p.lineTo(q.dx,q.dy);}}p.close();canvas.drawPath(p,Paint()..color=teal.withValues(alpha:.3));canvas.drawPath(p,Paint()..color=ink..style=PaintingStyle.stroke..strokeWidth=2);}@override bool shouldRepaint(covariant CustomPainter oldDelegate)=>false;}
