import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(SummerApp(prefs: prefs));
}

class SummerApp extends StatelessWidget {
  final SharedPreferences prefs;
  const SummerApp({super.key, required this.prefs});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'あの夏のつづき',
    theme: ThemeData.dark(useMaterial3: true).copyWith(
      scaffoldBackgroundColor: const Color(0xff141917),
      colorScheme: const ColorScheme.dark(primary: Color(0xffa7bfa9), surface: Color(0xff1c2420)),
    ),
    home: SummerHome(prefs: prefs),
  );
}

class Scene {
  final String title, location, sound;
  final IconData icon;
  final int hours;
  final bool paid;
  const Scene(this.title,this.location,this.sound,this.icon,{this.hours=0,this.paid=false});
}
const scenes = [
  Scene('久しぶりの再会','無人駅','セミ・夏の風',Icons.train),
  Scene('懐かしい帰り道','田んぼのあぜ道','稲穂・そよ風',Icons.landscape,hours:1),
  Scene('あの日の川辺','川辺','川のせせらぎ',Icons.water,hours:3),
  Scene('何気ない午後','縁側','風鈴・セミ',Icons.home,hours:5),
  Scene('二人の秘密基地','森の中','木の葉・鳥の声',Icons.forest,hours:8),
  Scene('夏休みの夜、自習','夜の勉強部屋','夜の虫・扇風機',Icons.nightlight),
  Scene('二人の勉強会','幼馴染と夜の勉強','鉛筆・夜の虫',Icons.menu_book,paid:true),
  Scene('夏祭りの夜','神社の夏祭り','祭囃子',Icons.celebration,paid:true),
  Scene('二人で見た花火','河川敷','花火・夜の風',Icons.auto_awesome,paid:true),
];

class SummerHome extends StatefulWidget {
  final SharedPreferences prefs;
  const SummerHome({super.key, required this.prefs});
  @override
  State<SummerHome> createState() => _SummerHomeState();
}

class _SummerHomeState extends State<SummerHome> {
  int page=0, scene=5, minutes=25, remaining=1500, period=1, filter=0;
  bool playing=true, immersive=false, motion=true, complete=false;
  double bgm=.35, ambient=.8;
  Timer? timer;
  DateTime? started, deadline;
  List<String> records=[];
  Set<int> owned={};
  SharedPreferences get prefs=>widget.prefs;
  @override
  void initState(){
    super.initState();
    records=prefs.getStringList('records')??[];
    owned=(prefs.getStringList('demoOwned')??[]).map(int.parse).toSet();
    complete=prefs.getBool('demoComplete')??false;
    bgm=prefs.getDouble('bgm')??.35;
    ambient=prefs.getDouble('ambient')??.8;
    motion=prefs.getBool('motion')??true;
  }
  @override
  void dispose(){timer?.cancel();super.dispose();}
  int secondsSince(DateTime? cutoff){
    var sum=0;
    for(final r in records){
      final p=r.split('|');
      if(p.length!=2) continue;
      final date=DateTime.tryParse(p[0]);
      if(date!=null&&(cutoff==null||!date.isBefore(cutoff))) sum+=int.tryParse(p[1])??0;
    }
    return sum;
  }
  String fmt(int s)=>'${s~/3600}時間${s%3600~/60}分';
  bool unlocked(int i)=>scenes[i].paid?owned.contains(i):secondsSince(null)>=scenes[i].hours*3600;
  void choose(int i){setState((){scene=i;page=0;playing=true;});}
  void step(int direction){
    final list=List.generate(scenes.length,(i)=>i).where(unlocked).toList();
    choose(list[(list.indexOf(scene)+direction+list.length)%list.length]);
  }
  void toggleTimer(){
    if(started!=null){finish();return;}
    setState((){
      started=DateTime.now();deadline=started!.add(Duration(minutes:minutes));remaining=minutes*60;
      timer=Timer.periodic(const Duration(milliseconds:250),(_){
        if(!mounted)return;
        final left=(deadline!.difference(DateTime.now()).inMilliseconds/1000).ceil();
        if(left<=0){finish();}else if(left!=remaining){setState(()=>remaining=left);}
      });
    });
  }
  void finish(){
    final elapsed=DateTime.now().difference(started!).inSeconds.clamp(0,minutes*60).toInt();
    timer?.cancel();
    setState((){
      if(elapsed>0) records.add('${DateTime.now().toIso8601String()}|$elapsed');
      started=null;deadline=null;remaining=minutes*60;
    });
    prefs.setStringList('records',records);
  }
  Future<void> purchase(int i) async {
    final result=await showDialog<int>(context:context,builder:(c)=>AlertDialog(
      title:Text(scenes[i].title),
      content:const Text('デモ購入です。実際の決済は発生しません。'),
      actions:[
        TextButton(onPressed:()=>Navigator.pop(c),child:const Text('戻る')),
        TextButton(onPressed:()=>Navigator.pop(c,1),child:const Text('個別 480円（デモ）')),
        TextButton(onPressed:()=>Navigator.pop(c,2),child:const Text('セット 980円（デモ）')),
      ],
    ));
    if(!mounted||result==null)return;
    setState((){if(result==2){owned.addAll([6,7,8]);complete=true;}else{owned.add(i);}});
    await prefs.setStringList('demoOwned',owned.map((e)=>e.toString()).toList());
    await prefs.setBool('demoComplete',complete);
    if(mounted)choose(i);
  }
  Widget ad()=>complete?const SizedBox.shrink():const Card(child:Padding(padding:EdgeInsets.all(16),child:Center(child:Text('広告スペース（仮）'))));
  Widget scenery(int i)=>Container(
    height:immersive?480:330,
    width:double.infinity,
    decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,
      colors:i>=5?[const Color(0xff13263e),const Color(0xff34443c)]:[const Color(0xff486b83),const Color(0xff34443c)])),
    child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
      Icon(scenes[i].icon,size:92,color:const Color(0xffa7bfa9)),
      const SizedBox(height:16),Text(scenes[i].location),
      const Text('風景素材準備中',style:TextStyle(color:Colors.white54)),
    ]),
  );
  Widget volume(String name,double value,ValueChanged<double> change)=>Row(children:[
    SizedBox(width:72,child:Text(name)),Expanded(child:Slider(value:value,onChanged:change)),Text('${(value*100).round()}%')
  ]);
  Widget soundControls()=>Column(children:[
    volume('BGM',bgm,(v){setState(()=>bgm=v);prefs.setDouble('bgm',v);}),
    volume('環境音',ambient,(v){setState(()=>ambient=v);prefs.setDouble('ambient',v);}),
    SwitchListTile(title:const Text('風景アニメーション'),value:motion,onChanged:(v){setState(()=>motion=v);prefs.setBool('motion',v);}),
    const Text('音声・動画は未接続',style:TextStyle(color:Colors.white54)),
  ]);
  Widget home()=>ListView(children:[
    scenery(scene),
    Padding(padding:const EdgeInsets.all(20),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[Expanded(child:Text(scenes[scene].title,style:Theme.of(context).textTheme.headlineSmall)),IconButton(onPressed:()=>setState(()=>immersive=!immersive),icon:Icon(immersive?Icons.fullscreen_exit:Icons.fullscreen))]),
      Text(scenes[scene].sound),
      if(!immersive)...[
        Row(mainAxisAlignment:MainAxisAlignment.center,children:[
          IconButton(onPressed:()=>step(-1),icon:const Icon(Icons.skip_previous)),
          IconButton.filled(onPressed:()=>setState(()=>playing=!playing),icon:Icon(playing?Icons.pause:Icons.play_arrow)),
          IconButton(onPressed:()=>step(1),icon:const Icon(Icons.skip_next)),
        ]),
        ExpansionTile(title:const Text('サウンド設定'),children:[soundControls()]),
        const Divider(),
        Row(children:[const Expanded(child:Text('集中タイマー')),DropdownButton<int>(value:minutes,items:[15,25,30,45,60].map((v)=>DropdownMenuItem(value:v,child:Text('$v分'))).toList(),onChanged:started!=null?null:(v){if(v!=null)setState((){minutes=v;remaining=v*60;});})]),
        Row(children:[Expanded(child:Text('${(remaining~/60).toString().padLeft(2,'0')}:${(remaining%60).toString().padLeft(2,'0')}',style:Theme.of(context).textTheme.headlineMedium)),FilledButton(onPressed:toggleTimer,child:Text(started==null?'集中を始める':'集中を終了'))]),
      ]
    ])),
  ]);
  Widget mapPage()=>ListView(padding:const EdgeInsets.all(16),children:[
    Text('夏めぐり',style:Theme.of(context).textTheme.headlineMedium),
    Text('${List.generate(scenes.length,(i)=>i).where(unlocked).length} / ${scenes.length} 風景解放'),
    const SizedBox(height:12),
    SegmentedButton<int>(segments:const [ButtonSegment(value:0,label:Text('すべて')),ButtonSegment(value:1,label:Text('日常')),ButtonSegment(value:2,label:Text('特別な夏'))],selected:{filter},onSelectionChanged:(s)=>setState(()=>filter=s.first)),
    for(int i=0;i<scenes.length;i++) if(filter==0||(filter==1&&!scenes[i].paid)||(filter==2&&scenes[i].paid))
      Card(child:ListTile(leading:Icon(scenes[i].icon),title:Text(scenes[i].title),subtitle:Text(unlocked(i)?'解放済み':scenes[i].paid?'480円・買い切り':'累計${scenes[i].hours}時間で解放'),trailing:Icon(unlocked(i)?Icons.chevron_right:Icons.lock_outline),onTap:unlocked(i)?()=>choose(i):scenes[i].paid?()=>purchase(i):null)),
    if(!complete) Card(child:ListTile(title:const Text('特別な夏 コンプリートセット'),subtitle:const Text('3風景＋広告解除・980円'),onTap:()=>purchase(6))),
    ad(),
  ]);
  Widget stats(){
    final now=DateTime.now();
    final today=DateTime(now.year,now.month,now.day);
    final start=[today,today.subtract(Duration(days:today.weekday-1)),DateTime(now.year,now.month)][period];
    final total=secondsSince(start);
    return ListView(padding:const EdgeInsets.all(20),children:[
      Text('集中記録',style:Theme.of(context).textTheme.headlineMedium),
      Card(child:Padding(padding:const EdgeInsets.all(20),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('累計集中時間'),Text(fmt(secondsSince(null)),style:Theme.of(context).textTheme.headlineMedium),Text('累計 ${records.length} 回')]))),
      SegmentedButton<int>(segments:const [ButtonSegment(value:0,label:Text('日間')),ButtonSegment(value:1,label:Text('週間')),ButtonSegment(value:2,label:Text('月間'))],selected:{period},onSelectionChanged:(s)=>setState(()=>period=s.first)),
      const SizedBox(height:20),Text(fmt(total),style:Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height:12),
      for(final r in records.reversed.take(20)) ListTile(leading:const Icon(Icons.history),title:Text(fmt(int.tryParse(r.split('|').last)??0)),subtitle:Text(r.split('|').first.split('T').first)),
      ad(),
    ]);
  }
  Widget settings()=>ListView(padding:const EdgeInsets.all(20),children:[
    Text('設定',style:Theme.of(context).textTheme.headlineMedium),
    soundControls(),const Divider(),
    const ListTile(title:Text('外観'),subtitle:Text('ダークテーマ')),
    ListTile(title:const Text('購入済み風景（デモ）'),subtitle:Text('${owned.length}種類')),
    ListTile(title:const Text('広告'),subtitle:Text(complete?'解除済み':'表示あり')),
    const ListTile(title:Text('あの夏のつづき'),subtitle:Text('v0.1.0 サンプル')),
  ]);
  @override
  Widget build(BuildContext context)=>Scaffold(
    appBar:immersive?null:AppBar(title:const Text('あの夏のつづき'),actions:[IconButton(onPressed:()=>setState(()=>page=3),icon:const Icon(Icons.settings_outlined))]),
    body:SafeArea(child:[home,mapPage,stats,settings][page]()),
    bottomNavigationBar:immersive?null:NavigationBar(selectedIndex:page,onDestinationSelected:(i)=>setState(()=>page=i),destinations:const [
      NavigationDestination(icon:Icon(Icons.home_outlined),label:'ホーム'),
      NavigationDestination(icon:Icon(Icons.map_outlined),label:'夏めぐり'),
      NavigationDestination(icon:Icon(Icons.bar_chart),label:'記録'),
      NavigationDestination(icon:Icon(Icons.settings_outlined),label:'設定'),
    ]),
  );
}
