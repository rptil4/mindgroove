// ignore_for_file: deprecated_member_use
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
const ink=Color(0xFF16444D),teal=Color(0xFF7FC8CC),mist=Color(0xFFEAF4F5),amber=Color(0xFFF5C96B);

class GameScreen extends StatefulWidget {
 const GameScreen({super.key,required this.gameName,required this.onFinish});
 final String gameName; final VoidCallback onFinish;
 @override State<GameScreen> createState()=>_GameScreenState();
}
class _GameScreenState extends State<GameScreen> {
 final rng=Random();
 final grid=<int>[1,0,3,0,0,4,0,2,2,0,4,0,0,3,0,1];
 final cards=<int>[1,2,3,4,1,2,3,4];
 final opened=<int>{},matched=<int>{},selectedPath=<int>{};
 late List<int> sequence;
 late int odd,symbol;
 List<int> stream=<int>[3,1,4,2];
 int cell=1,glow=-1,step=0,round=1,score=0,trailStep=1,wordStep=0,breathCycles=0;
 bool busy=false,quickVisible=true,done=false,breathing=false;
 String note='Ready when you are.';
 Timer? mismatch;
 String get n=>widget.gameName.toLowerCase();
 bool get daily=>n=='daily grid';
 bool get rule=>n=='rule grid';
 bool get trail=>n=='trail link';
 bool get tile=>n=='tile fit';
 bool get sort=>n=='sort streams';
 bool get pair=>n=='pair match';
 bool get pulse=>n=='pattern pulse'||n=='echo stones';
 bool get word=>n=='word trail';
 bool get color=>n=='color clash'||n=='grid glow';
 bool get quick=>n=='quick look';
 bool get calm=>n=='breath orb'||n=='sand trace';

 @override void initState(){super.initState();cards.shuffle(rng);sequence=List.generate(3,(_)=>rng.nextInt(9));odd=rng.nextInt(9);symbol=rng.nextInt(4);if(quick)Timer(const Duration(seconds:2),(){if(mounted)setState(()=>quickVisible=false);});}
 @override void dispose(){mismatch?.cancel();super.dispose();}

 String get heading=>daily?'Complete the 4 × 4 grid':rule?'Find the missing number':trail?'Connect the numbered trail':tile?'Fit the shape':sort?'Sort the stream':pair?'Find matching pairs':pulse?'Watch, then repeat':word?'Trace the hidden word':color?'Spot the different tile':quick?'Remember the symbol':'A moment of calm';
 String get hint=>daily?'Each row, column and 2 × 2 box needs 1–4.':rule?'Find the number that completes the pattern.':trail?'Tap 1 through 6 in order.':tile?'Choose the shape that completes the sequence.':sort?'Tap numbers from smallest to largest.':pair?'Turn over two tiles and remember their positions.':pulse?'Watch the glowing tiles, then repeat the sequence.':word?'Tap letters in order to spell MIND.':color?'Find the slightly lighter tile.':quick?'Remember the symbol, then choose it below.':'Follow the breathing circle at your own pace.';

 @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:Text(widget.gameName),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Exit'))]),body:SafeArea(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Text('Round $round of 5     Score $score'),const SizedBox(height:8),Text(heading,style:Theme.of(c).textTheme.headlineMedium),Text(hint),const SizedBox(height:10),Text(note,style:const TextStyle(color:ink,fontWeight:FontWeight.bold)),const SizedBox(height:8),Expanded(child:done?_finish():_board()),if(daily)_numberPad(),if(pulse)FilledButton(onPressed:busy?null:_showSequence,child:const Text('Show sequence')),if(quick&&!quickVisible)_symbols(),if(calm)FilledButton(onPressed:_breathe,child:Text(breathing?'Pause breathing':'Begin breathing'))]))));

 Widget _cell(String text,Color color,VoidCallback action)=>InkWell(onTap:action,child:Container(margin:const EdgeInsets.all(5),decoration:BoxDecoration(color:color,borderRadius:BorderRadius.circular(15),border:Border.all(color:ink)),child:Center(child:Text(text,style:const TextStyle(fontSize:25,color:ink,fontWeight:FontWeight.bold)))));
 Widget _button(String text,VoidCallback action)=>FilledButton(onPressed:action,style:FilledButton.styleFrom(backgroundColor:ink),child:Text(text,style:const TextStyle(fontSize:22)));
 Widget _board(){
  if(daily)return GridView.count(crossAxisCount:4,children:List.generate(16,(i){final fixed=<int>[0,2,5,7,8,10,13,15].contains(i);return _cell(grid[i]==0?'':grid[i].toString(),cell==i?teal:Colors.white, fixed?(){}:()=>setState(()=>cell=i));}));
  if(rule)return Center(child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[const Text('2   4   6\n3   6   9\n4   8   ?',textAlign:TextAlign.center,style:TextStyle(fontSize:32,height:1.7)),Wrap(spacing:8,children:[10,11,12,14].map((v)=>_button(v.toString(),()=>v==12?_advance('Pattern solved!'):_wrong('Try the same multiplier.'))).toList())]));
  if(trail)return GridView.count(crossAxisCount:3,children:List.generate(9,(i)=>_cell(i<6?(i+1).toString():'·',selectedPath.contains(i)?amber:mist,()=>{if(i+1==trailStep){setState((){selectedPath.add(i);trailStep++;score+=5;note='Connected.';});if(trailStep==7)_advance('Trail connected!');}else{_wrong('Follow the numbers in order.');}})));
  if(tile)return Center(child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[const Text('▲   ▲   ●   ▲   ▲   ?',style:TextStyle(fontSize:26)),Wrap(spacing:10,children:[_button('▲',()=>_wrong('Look at the alternating shape.')),_button('●',()=>_advance('Shape fitted!')),_button('■',()=>_wrong('Try again.'))])]));
  if(sort)return Center(child:Wrap(spacing:12,children:stream.map((v)=>_button(v.toString(),(){if(v==selectedPath.length+1){setState((){selectedPath.add(v);stream.remove(v);score+=5;});if(stream.isEmpty)_advance('Stream sorted!');}else{_wrong('Start with the smallest number.');}})).toList()));
  if(pair)return GridView.count(crossAxisCount:4,children:List.generate(8,(i)=>_cell(opened.contains(i)||matched.contains(i)?['☀','☾','✿','◆'][cards[i]-1]:'?',matched.contains(i)?mist:opened.contains(i)?amber:Colors.white,()=>_flip(i))));
  if(pulse)return GridView.count(crossAxisCount:3,children:List.generate(9,(i)=>_cell('✦',glow==i?amber:mist,()=>_tapSequence(i))));
  if(word){const letters=<String>['M','I','N','D','A','R','E','S','T'];return GridView.count(crossAxisCount:3,children:List.generate(9,(i)=>_cell(letters[i],selectedPath.contains(i)?amber:mist,()=>{if(i==wordStep){setState((){selectedPath.add(i);wordStep++;score+=5;});if(wordStep==4)_advance('You found MIND!');}else{_wrong('Follow M-I-N-D.');}})));}
  if(color)return GridView.count(crossAxisCount:3,children:List.generate(9,(i)=>_cell('',i==odd?const Color(0xFF9ACFC7):const Color(0xFF68B7AE),()=>i==odd?_advance('Sharp eyes!'):_wrong('Find the lighter tile.'))));
  if(quick)return Center(child:Text(quickVisible?['☀','☾','✿','◆'][symbol]:'Choose below',style:const TextStyle(fontSize:76)));
  if(calm)return Center(child:AnimatedContainer(duration:const Duration(seconds:2),width:breathing?230:150,height:breathing?230:150,decoration:BoxDecoration(shape:BoxShape.circle,color:teal.withOpacity(.2),border:Border.all(color:teal,width:3)),child:Center(child:Text(breathing?'Breathe in':'Breathe out',style:const TextStyle(color:ink)))));
  return const SizedBox.shrink();
 }
 Widget _numberPad()=>Row(children:List.generate(4,(i)=>Expanded(child:Padding(padding:const EdgeInsets.all(3),child:FilledButton(onPressed:grid[cell]==0?()=>_enter(i+1):null,child:Text((i+1).toString()))))));
 void _enter(int v){setState(()=>grid[cell]=v);if(grid.every((x)=>x>0)){if(_valid()){setState((){score=100;done=true;note='Grid solved!';});}else{setState((){grid[cell]=0;note='That breaks a row, column or box.';});}}else{setState((){cell=grid.indexWhere((x)=>x==0);note='Good move.';});}}
 bool _valid(){for(int r=0;r<4;r++){if({grid[r*4],grid[r*4+1],grid[r*4+2],grid[r*4+3]}.length!=4)return false;}for(int c=0;c<4;c++){if({grid[c],grid[c+4],grid[c+8],grid[c+12]}.length!=4)return false;}for(final r in [0,2]){for(final c in [0,2]){final s=<int>{};for(int y=0;y<2;y++){for(int x=0;x<2;x++){s.add(grid[(r+y)*4+c+x]);}}if(s.length!=4)return false;}}return true;}
 void _breathe(){if(breathing){setState(()=>breathing=false);return;}setState(()=>{breathing=true;breathCycles++;score+=2;note='Breathe in slowly, then breathe out.';});if(breathCycles>=5){_advance('Five mindful breaths complete!');breathCycles=0;}}\n void _wrong(String text)=>setState(()=>note=text);
 void _advance(String text){setState((){score+=10;note=text;});if(round>=5){setState(()=>done=true);return;}setState((){round++;selectedPath.clear();trailStep=1;wordStep=0;stream=<int>[1,2,3,4]..shuffle(rng);odd=rng.nextInt(9);symbol=rng.nextInt(4);if(pair){opened.clear();matched.clear();cards.shuffle(rng);}if(pulse){step=0;sequence=List.generate(round+2,(_)=>rng.nextInt(9));}});}
 Future<void> _showSequence()async{setState((){busy=true;step=0;note='Watch carefully…';});sequence=List.generate(round+2,(_)=>rng.nextInt(9));await Future<void>.delayed(const Duration(milliseconds:350));for(final v in sequence){if(!mounted)return;setState(()=>glow=v);await Future<void>.delayed(const Duration(milliseconds:600));if(!mounted)return;setState(()=>glow=-1);await Future<void>.delayed(const Duration(milliseconds:220));}if(mounted)setState((){busy=false;note='Your turn. Repeat it.';});}
 void _tapSequence(int v){if(busy)return;if(sequence[step]!=v){setState((){step=0;note='Not quite. Watch again.';});return;}step++;if(step==sequence.length)_advance('Perfect sequence!');}
 void _flip(int i){if(opened.contains(i)||matched.contains(i)||opened.length==2)return;setState(()=>opened.add(i));if(opened.length==2){final a=opened.toList();if(cards[a[0]]==cards[a[1]]){setState((){matched.addAll(a);opened.clear();score+=10;});if(matched.length==8)_advance('All pairs found!');}else{mismatch?.cancel();mismatch=Timer(const Duration(milliseconds:750),(){if(mounted)setState(()=>opened.clear());});}}}
 Widget _symbols()=>Wrap(alignment:WrapAlignment.center,spacing:8,children:List.generate(4,(i)=>_button(['☀','☾','✿','◆'][i],()=>i==symbol?_advance('Great memory!'):_wrong('Try to recall the symbol.'))));
 Widget _finish()=>Center(child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[const Icon(Icons.stars_rounded,size:72,color:amber),const Text('Lovely work!',style:TextStyle(fontSize:28,color:ink,fontWeight:FontWeight.bold)),Text('Final score: $score'),FilledButton(onPressed:(){widget.onFinish();Navigator.pop(context);},child:const Text('Finish session'))]));
}