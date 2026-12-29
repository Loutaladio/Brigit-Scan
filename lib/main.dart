import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

const forest = Color(0xFF2F6B4F), mint = Color(0xFFE3F0E6), cream = Color(0xFFF6F4EC);
const yellow = Color(0xFFF2B01E), sky = Color(0xFF8FD0F0), cyan = Color(0xFF3CCFCF);
const red = Color(0xFFD64545), orange = Color(0xFFF0A03A), violet = Color(0xFF8B6FD6);
const ink = Color(0xFF1F2A24), muted = Color(0xFF5F6B65);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  if (supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty) {
    await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  }
  runApp(const BrigiScanApp());
}

class Drone {
  final String id, name, label, description; final int endurance, speed, camera, rotors;
  const Drone(this.id, this.name, this.label, this.description, this.endurance, this.speed, this.camera, this.rotors);
}
const drones = [
  Drone('sparrow-s4','Sparrow S4','Light','Agile et précis pour les petites parcelles.',28,42,24,4),
  Drone('kestrel-h6','Kestrel H6','Balanced','Six rotors and a multispectral eye',38,64,48,6),
  Drone('condor-x8','Condor X8','Big farms','Maps whole farms in one go',45,50,61,8),
];

class FlightRecord {
  final String id, drone; final DateTime date; final int duration, distance, battery; final int pest, unhealthy, other;
  FlightRecord({required this.id, required this.drone, required this.date, required this.duration, required this.distance, required this.battery, required this.pest, required this.unhealthy, required this.other});
  int get alerts => pest + unhealthy + other;
}

class BrigiScanApp extends StatefulWidget { const BrigiScanApp({super.key}); @override State<BrigiScanApp> createState()=>_BrigiScanAppState(); }
class _BrigiScanAppState extends State<BrigiScanApp> {
  bool dark = false, logged = false; String user = 'Alexandre';
  final history = <FlightRecord>[];
  @override Widget build(BuildContext context) => MaterialApp(debugShowCheckedModeBanner:false, title:'Brigi+ Scan', theme: ThemeData(useMaterial3:true, colorScheme: ColorScheme.fromSeed(seedColor:forest), textTheme: GoogleFonts.plusJakartaSansTextTheme()), darkTheme: ThemeData.dark(useMaterial3:true), themeMode: dark?ThemeMode.dark:ThemeMode.light, home: logged ? HomeScreen(toggleTheme:()=>setState(()=>dark=!dark), dark:dark, history:history) : SplashScreen(next: AuthScreen(onDone:(){ setState(()=>logged=true); }), onBirthday: BirthdayScreen(onDone:(){setState(()=>logged=true);}), showBirthday: const bool.fromEnvironment('FORCE_BIRTHDAY', defaultValue:false) || (DateTime.now().month==12 && DateTime.now().day==30))); }

class SplashScreen extends StatefulWidget {
  final Widget next;
  final Widget onBirthday;
  final bool showBirthday;
  const SplashScreen({super.key, required this.next, required this.onBirthday, required this.showBirthday});
  @override State<SplashScreen> createState() => _SplashState();
}

class _SplashState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController c;
  @override void initState() {
    super.initState();
    c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300))..forward();
    Timer(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      Navigator.pushReplacement(context, PageRouteBuilder(
        pageBuilder: (_, __, ___) => widget.showBirthday ? widget.onBirthday : widget.next,
        transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
      ));
    });
  }
  @override void dispose() { c.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Scaffold(
    backgroundColor: forest,
    body: Center(child: ScaleTransition(
      scale: CurvedAnimation(parent: c, curve: Curves.elasticOut),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 92, height: 92, decoration: BoxDecoration(color: yellow, borderRadius: BorderRadius.circular(28)), child: const Icon(Icons.flight_takeoff_rounded, size: 52, color: forest)),
        const SizedBox(height: 20),
        const Text('Brigi+ Scan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 30)),
        const SizedBox(height: 6),
        const Text('Precision agriculture, simplified.', style: TextStyle(color: Colors.white70)),
      ]),
    ));
}

class BirthdayScreen extends StatefulWidget {
  final VoidCallback onDone;
  const BirthdayScreen({super.key, required this.onDone});
  @override State<BirthdayScreen> createState() => _BirthdayState();
}

class _BirthdayState extends State<BirthdayScreen> with TickerProviderStateMixin {
  late final AnimationController c;
  @override void initState() { super.initState(); c = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat(); }
  @override void dispose() { c.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) {
    final year = DateTime.now().year;
    return Scaffold(body: Stack(children: [
      Container(decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [mint, sky, Color(0xFFB9E7D1)]))),
      ...List.generate(18, (i) => AnimatedBuilder(animation: c, builder: (_, __) {
        final x = (i * 47.0) % MediaQuery.sizeOf(context).width;
        final y = MediaQuery.sizeOf(context).height - ((c.value * MediaQuery.sizeOf(context).height + i * 38) % MediaQuery.sizeOf(context).height);
        return Positioned(left: x, top: y, child: Icon(i % 3 == 0 ? Icons.circle : Icons.auto_awesome, color: [yellow, forest, Colors.white][i % 3], size: 10 + (i % 4) * 4));
      })),
      Positioned(right: 18, top: 52, child: TextButton(onPressed: widget.onDone, child: const Text('Skip', style: TextStyle(color: forest, fontWeight: FontWeight.w700)))),
      Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        AnimatedBuilder(animation: c, builder: (_, __) => Transform.translate(offset: Offset(math.sin(c.value * math.pi * 2) * 10, 0), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(width: 66, height: 52, decoration: BoxDecoration(color: yellow, borderRadius: BorderRadius.circular(20)), child: const Icon(Icons.flight, color: forest, size: 34)),
          const SizedBox(width: 10),
          Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10), decoration: BoxDecoration(color: forest, borderRadius: BorderRadius.circular(14)), child: const Text('BRIGI+ SCAN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800))),
        ])),
        const SizedBox(height: 34),
        const Text('Joyeux anniversaire !', textAlign: TextAlign.center, style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: forest)),
        const SizedBox(height: 16),
        const Text('Monsieur Gaëtan MVIBUNDULU', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: forest)),
        const SizedBox(height: 18),
        Text('30 décembre $year', style: const TextStyle(fontWeight: FontWeight.w700, color: forest)),
        const SizedBox(height: 10),
        const Text('Toute l’équipe Brigi+ Scan vous souhaite une merveilleuse journée.', textAlign: TextAlign.center, style: TextStyle(color: forest, fontSize: 15)),
        const SizedBox(height: 34),
        ElevatedButton.icon(onPressed: widget.onDone, icon: const Icon(Icons.arrow_forward_rounded), label: const Text('Continue'), style: ElevatedButton.styleFrom(backgroundColor: forest, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(56), shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(18))))),
      ]))),
    ]));
  }
}

class AuthScreen extends StatefulWidget {
  final VoidCallback onDone;
  const AuthScreen({super.key, required this.onDone});
  @override State<AuthScreen> createState() => _AuthState();
}

class _AuthState extends State<AuthScreen> {
  bool signup = false;
  final email = TextEditingController(text: 'etudiant@brigi.scan');
  final pass = TextEditingController(text: 'password123');
  final name = TextEditingController(text: 'Alexandre');
  @override Widget build(BuildContext context) => Scaffold(backgroundColor: cream, body: SafeArea(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(26), child: Column(children: [
    Container(width: 70, height: 70, decoration: BoxDecoration(color: mint, borderRadius: BorderRadius.circular(22)), child: const Icon(Icons.radar_rounded, color: forest, size: 38)),
    const SizedBox(height: 24),
    Text(signup ? 'Créer votre compte' : 'Bienvenue sur Brigi+ Scan', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: ink), textAlign: TextAlign.center),
    const SizedBox(height: 8),
    Text(signup ? 'Rejoignez la nouvelle génération de précision agricole.' : 'Simulez, analysez, progressez.', style: const TextStyle(color: muted)),
    const SizedBox(height: 30),
    if (signup) _field('Nom affiché', name, Icons.person_outline),
    _field('Adresse e-mail', email, Icons.mail_outline),
    _field('Mot de passe', pass, Icons.lock_outline, obscure: true),
    Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () {}, child: const Text('Mot de passe oublié ?'))),
    const SizedBox(height: 10),
    ElevatedButton(onPressed: () { if (pass.text.length < 8) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Le mot de passe doit contenir au moins 8 caractères.'))); return; } widget.onDone(); }, style: ElevatedButton.styleFrom(backgroundColor: forest, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(56), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))), child: Text(signup ? 'Créer le compte' : 'Se connecter')),
    const SizedBox(height: 16),
    TextButton(onPressed: () => setState(() => signup = !signup), child: Text(signup ? 'J’ai déjà un compte' : 'Créer un compte')),
  ]))));
  Widget _field(String label, TextEditingController controller, IconData icon, {bool obscure = false}) => Padding(padding: const EdgeInsets.only(bottom: 14), child: TextField(controller: controller, obscureText: obscure, decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon), filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none))));
}

class HomeScreen extends StatefulWidget { final VoidCallback toggleTheme; final bool dark; final List<FlightRecord> history; const HomeScreen({super.key,required this.toggleTheme,required this.dark,required this.history}); @override State<HomeScreen> createState()=>_HomeState(); }
class _HomeState extends State<HomeScreen>{@override Widget build(BuildContext context)=>Scaffold(backgroundColor:Theme.of(context).scaffoldBackgroundColor,body:SafeArea(child:CustomScrollView(slivers:[SliverPadding(padding:const EdgeInsets.fromLTRB(22,22,22,32),sliver:SliverToBoxAdapter(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Bonjour, Alexandre',style:TextStyle(color:Theme.of(context).colorScheme.onSurfaceVariant)),const SizedBox(height:4),const Text('Prêt à décoller ?',style:TextStyle(fontSize:28,fontWeight:FontWeight.w900))]),Row(children:[IconButton(onPressed:widget.toggleTheme,icon:Icon(widget.dark?Icons.light_mode:Icons.dark_mode)),CircleAvatar(backgroundColor:mint,child:const Icon(Icons.person,color:forest))])]),const SizedBox(height:24),Container(height:178,decoration:BoxDecoration(gradient:const LinearGradient(colors:[forest,Color(0xFF4E8D6B)]),borderRadius:BorderRadius.circular(28)),child:Stack(children:[const Positioned(right:22,top:22,child:Icon(Icons.radar_rounded,color:Colors.white24,size:120)),Padding(padding:const EdgeInsets.all(22),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('MISSION CONTROL',style:TextStyle(color:yellow,fontWeight:FontWeight.w800,letterSpacing:1.4)),const SizedBox(height:10),const Text('Surveillez vos cultures\nen toute confiance.',style:TextStyle(color:Colors.white,fontSize:21,fontWeight:FontWeight.w800)),const Spacer(),FilledButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>DroneSelection(history:widget.history))),icon:const Icon(Icons.add),label:const Text('New flight'),style:FilledButton.styleFrom(backgroundColor:yellow,foregroundColor:ink))]))),const SizedBox(height:24),Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[const Text('Aperçu',style:TextStyle(fontWeight:FontWeight.w800,fontSize:18)),Text('${widget.history.length} vol(s)',style:const TextStyle(color:muted))]),const SizedBox(height:12)])),SliverToBoxAdapter(child:Row(children:[Expanded(child:_stat(Icons.flight_takeoff,'Vols',widget.history.length.toString())),const SizedBox(width:12),Expanded(child:_stat(Icons.warning_amber,'Alertes',widget.history.fold(0,(s,f)=>s+f.alerts).toString())),const SizedBox(width:12),Expanded(child:_stat(Icons.cloud_done,'Sync','OK'))])),SliverPadding(padding:const EdgeInsets.only(top:25),sliver:SliverToBoxAdapter(child:Card(margin:EdgeInsets.zero,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(22)),child:ListTile(contentPadding:const EdgeInsets.all(16),leading:Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:mint,borderRadius:BorderRadius.circular(16)),child:const Icon(Icons.history,color:forest)),title:const Text('My flights',style:TextStyle(fontWeight:FontWeight.w800)),subtitle:const Text('Consultez vos rapports et vos scans'),trailing:const Icon(Icons.arrow_forward_ios_rounded,size:16),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>HistoryScreen(history:widget.history))))))])));}
Widget _stat(IconData i,String l,String v)=>Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:Theme.of(context).cardColor,borderRadius:BorderRadius.circular(18)),child:Column(children:[Icon(i,color:forest),const SizedBox(height:8),Text(v,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:20)),Text(l,style:const TextStyle(color:muted,fontSize:12))])));}

class DroneSelection extends StatefulWidget { final List<FlightRecord> history; const DroneSelection({super.key,required this.history}); @override State<DroneSelection> createState()=>_DroneSelectionState(); }
class _DroneSelectionState extends State<DroneSelection>{int selected=1; @override Widget build(BuildContext context){final d=drones[selected];return Scaffold(backgroundColor:cream,body:SafeArea(child:Column(children:[_top('Choose your drone',step:1),Expanded(child:ListView(padding:const EdgeInsets.symmetric(horizontal:22),children:[AnimatedSwitcher(duration:const Duration(milliseconds:400),child:Column(key:ValueKey(d.id),children:[Container(height:190,decoration:BoxDecoration(color:const Color(0xFFE8E2D0),borderRadius:BorderRadius.circular(28)),child:CustomPaint(painter:FarmPainter(drone:true),child:const Center(child:Icon(Icons.flight,color:yellow,size:74)))),const SizedBox(height:18),Text(d.name,style:const TextStyle(fontSize:28,fontWeight:FontWeight.w900,color:ink)),Text(d.description,style:const TextStyle(color:muted)),const SizedBox(height:16),Wrap(spacing:8,children:[_chip(Icons.timer,'${d.endurance} min'),_chip(Icons.speed,'${d.speed} km/h'),_chip(Icons.camera_alt,'${d.camera} MP')])])),const SizedBox(height:24),...List.generate(drones.length,(i)=>GestureDetector(onTap:()=>setState(()=>selected=i),child:Container(margin:const EdgeInsets.only(bottom:12),padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(20),border:Border.all(color:selected==i?forest:Colors.transparent,width:2)),child:Row(children:[Container(width:46,height:46,decoration:BoxDecoration(color:[mint,const Color(0xFFFFF0C7),const Color(0xFFE9E1F8)][i],shape:BoxShape.circle),child:Icon(Icons.flight,color:[forest,orange,violet][i])),const SizedBox(width:14),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(drones[i].name,style:const TextStyle(fontWeight:FontWeight.w800)),Text(drones[i].label,style:const TextStyle(color:muted))])),Radio<int>(value:i,groupValue:selected,onChanged:(v)=>setState(()=>selected=v!))]))))])),Padding(padding:const EdgeInsets.fromLTRB(22,8,22,18),child(_primary('Continue',()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>PreflightScreen(drone:d,history:widget.history)))))])));}
Widget _chip(IconData i,String t)=>Chip(avatar:Icon(i,size:16,color:forest),label:Text(t),backgroundColor:const Color(0xFFECEDE8),side:BorderSide.none);}

class PreflightScreen extends StatefulWidget{final Drone drone;final List<FlightRecord> history;const PreflightScreen({super.key,required this.drone,required this.history});@override State<PreflightScreen> createState()=>_PreflightState();}
class _PreflightState extends State<PreflightScreen>{int done=0;bool running=false;@override void initState(){super.initState();_run();}void _run(){setState(()=>running=true);Timer.periodic(const Duration(milliseconds:900),(t){if(!mounted){t.cancel();return;}setState(()=>done++);if(done>=3){t.cancel();setState(()=>running=false);}});} @override Widget build(BuildContext context)=>Scaffold(backgroundColor:cream,body:SafeArea(child:Column(children:[_top('Pre-flight check',step:2,back:true),Expanded(child:ListView(padding:const EdgeInsets.all(22),children:[Container(height:190,decoration:BoxDecoration(color:const Color(0xFFD9D9CD),borderRadius:BorderRadius.circular(28)),child:CustomPaint(painter:FarmPainter(drone:true),child:Center(child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[const Icon(Icons.flight,color:yellow,size:62),Text('${widget.drone.name} • ${widget.drone.rotors} rotors',style:const TextStyle(fontWeight:FontWeight.w800))])))),const SizedBox(height:20),Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(24)),child:Column(children:[_check(Icons.battery_full,'Battery','64% • 29 min estimated',done>0,done==0),_check(Icons.rotate_right,'Propellers','${done>=2?'${widget.drone.rotors} rotors spinning smoothly':'Testing rotor 1 / ${widget.drone.rotors}'}',done>1,done==1),_check(Icons.gps_fixed,'GPS','${done>=3?'GPS locked • 18 satellites':'Searching… 12 satellites'}',done>2,done==2),const SizedBox(height:12),if(done==0)const LinearProgressIndicator(color:forest)]))])),Padding(padding:const EdgeInsets.fromLTRB(22,8,22,18),child:_primary(running?'Checking…':'Takeoff',running?null:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>FlightScreen(drone:widget.drone,history:widget.history)))))])));}
Widget _check(IconData i,String title,String sub,bool ok,bool active)=>Padding(padding:const EdgeInsets.symmetric(vertical:10),child:Row(children:[Icon(i,color:ok?forest:muted),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontWeight:FontWeight.w800)),Text(sub,style:const TextStyle(color:muted,fontSize:12))])),ok?const Icon(Icons.check_circle,color:forest):active?const SizedBox(width:20,height:20,child:CircularProgressIndicator(strokeWidth:2,color:yellow)):const Icon(Icons.radio_button_unchecked,color:Colors.black26)]));}

class FlightScreen extends StatefulWidget{final Drone drone;final List<FlightRecord> history;const FlightScreen({super.key,required this.drone,required this.history});@override State<FlightScreen> createState()=>_FlightState();}
class _FlightState extends State<FlightScreen>{Timer? timer;double progress=0;String phase='Takeoff',view='Follow';int battery=64,height=0,speed=0,pest=0,unhealthy=0,other=0;bool manual=false;@override void initState(){super.initState();timer=Timer.periodic(const Duration(milliseconds:120),(t){if(!mounted)return;setState((){progress+=.7;if(phase=='Takeoff'){height=(18*progress/100).round();speed=(9*progress/100).round();if(progress>=100){phase='Farm exploration';progress=0;}}else if(phase=='Farm exploration'){height=12+(progress/15).round();speed=9+(progress/5).round();if(progress>=100){phase='Crop scanning';progress=0;}}else{height=12;speed=17;if(progress>28&&pest==0)pest=1;if(progress>58&&unhealthy==0)unhealthy=1;if(progress>82&&other==0)other=1;if(progress>=100){timer?.cancel();_land();}}battery=math.max(10,battery-(phase=='Crop scanning'?0:0));});});}void _land(){Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>ReportScreen(drone:widget.drone,history:widget.history,pest:pest,unhealthy:unhealthy,other:other)));}@override void dispose(){timer?.cancel();super.dispose();}@override Widget build(BuildContext context)=>Scaffold(body:SafeArea(child:Stack(children:[Positioned.fill(child:GestureDetector(onScaleUpdate:(_){},child:CustomPaint(painter:FarmPainter(scan:phase=='Crop scanning',drone:true),child:Container()))),if(view=='Camera')const Positioned.fill(child:CameraOverlay()),Positioned(top:14,left:16,right:16,child:Column(children:[_flightCard(),const SizedBox(height:10),_views()])),Positioned(right:14,top:180,child:Column(children:[_round(Icons.add),const SizedBox(height:8),_round(Icons.remove)])),Positioned(left:14,right:14,bottom:14,child:_dashboard())])));}
Widget _flightCard()=>Container(padding:const EdgeInsets.all(15),decoration:BoxDecoration(color:Colors.white.withOpacity(.92),borderRadius:BorderRadius.circular(20)),child:Column(children:[Row(children:[const Icon(Icons.circle,color:forest,size:11),const SizedBox(width:8),Expanded(child:Text('$phase · ${phase=='Takeoff'?'Climbing $height m':phase=='Farm exploration'?'Flying over the farm':'North Wheat · ${progress.round()}% of farm'}',style:const TextStyle(fontWeight:FontWeight.w800))),Text('${progress.round()}%',style:const TextStyle(fontWeight:FontWeight.w900))]),const SizedBox(height:10),ClipRRect(borderRadius:BorderRadius.circular(5),child:LinearProgressIndicator(value:progress/100,minHeight:7,color:forest,backgroundColor:mint))]));
Widget _views()=>Row(children:['Follow','Camera','Map'].map((v)=>Expanded(child:GestureDetector(onTap:()=>setState(()=>view=v),child:Container(margin:const EdgeInsets.symmetric(horizontal:3),padding:const EdgeInsets.symmetric(vertical:10),decoration:BoxDecoration(color:view==v?forest:Colors.white70,borderRadius:BorderRadius.circular(13)),child:Text(v,textAlign:TextAlign.center,style:TextStyle(color:view==v?Colors.white:ink,fontWeight:FontWeight.w700))))).toList());
Widget _round(IconData i)=>Container(decoration:BoxDecoration(color:Colors.white.withOpacity(.9),shape:BoxShape.circle),child:IconButton(onPressed:(){},icon:Icon(i,color:forest)));
Widget _dashboard()=>Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:Colors.white.withOpacity(.95),borderRadius:BorderRadius.circular(25)),child:Column(children:[Row(mainAxisAlignment:MainAxisAlignment.spaceAround,children:[_metric(Icons.battery_full,'$battery%','Battery'),_metric(Icons.height,'${height}m','Height'),_metric(Icons.speed,'$speed','km/h'),_metric(Icons.gps_fixed,'18','GPS')]),const SizedBox(height:15),if(phase=='Crop scanning')Row(mainAxisAlignment:MainAxisAlignment.center,children:[_badge(red,pest),_badge(orange,unhealthy),_badge(violet,other)]),if(phase=='Crop scanning')const SizedBox(height:10),Row(children:[Expanded(child:OutlinedButton(onPressed:phase=='Takeoff'?null:()=>setState(()=>manual=!manual),style:OutlinedButton.styleFrom(foregroundColor:forest),child:Text(manual?'Auto-pilot':'Fly myself'))),const SizedBox(width:10),Expanded(child:FilledButton(onPressed:phase=='Takeoff'?null:_land,style:FilledButton.styleFrom(backgroundColor:const Color(0xFFF8D9D9),foregroundColor:red),child:const Text('Land now')))])]);
Widget _metric(IconData i,String v,String l)=>Column(children:[Icon(i,color:forest,size:19),Text(v,style:const TextStyle(fontWeight:FontWeight.w900)),Text(l,style:const TextStyle(fontSize:10,color:muted))]);Widget _badge(Color c,int n)=>Container(margin:const EdgeInsets.symmetric(horizontal:4),padding:const EdgeInsets.symmetric(horizontal:12,vertical:5),decoration:BoxDecoration(color:c.withOpacity(.14),borderRadius:BorderRadius.circular(20)),child:Text('$n',style:TextStyle(color:c,fontWeight:FontWeight.w900)));}

class CameraOverlay extends StatelessWidget{const CameraOverlay({super.key});@override Widget build(BuildContext context)=>IgnorePointer(child:Container(decoration:BoxDecoration(border:Border.all(color:Colors.white38,width:2)),margin:const EdgeInsets.all(38),child:Center(child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[const Icon(Icons.add,color:Colors.white,size:30),const Spacer(),Container(color:Colors.black45,padding:const EdgeInsets.all(8),child:const Text('REC 00:19   1.0×   TILT −32°\nTHERMAL + MULTISPECTRAL',style:TextStyle(color:Colors.white,fontFamily:'monospace',fontSize:12)))])));}

class ReportScreen extends StatelessWidget{final Drone drone;final List<FlightRecord> history;final int pest,unhealthy,other;const ReportScreen({super.key,required this.drone,required this.history,required this.pest,required this.unhealthy,required this.other});@override Widget build(BuildContext context){final record=FlightRecord(id:const Uuid().v4(),drone:drone.name,date:DateTime.now(),duration:84,distance:1240,battery:48,pest:pest,unhealthy:unhealthy,other:other);return Scaffold(backgroundColor:cream,body:SafeArea(child:Padding(padding:const EdgeInsets.all(22),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[IconButton(onPressed:()=>Navigator.popUntil(context,(r)=>r.isFirst),icon:const Icon(Icons.close)),const Text('Flight complete',style:TextStyle(fontSize:30,fontWeight:FontWeight.w900,color:ink)),const Text('Votre mission a été enregistrée.',style:TextStyle(color:muted)),const SizedBox(height:24),Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(25)),child:Column(children:[_row('Drone',drone.name),_row('Durée','01:24'),_row('Distance','1.24 km'),_row('Batterie restante','48%'),_row('Parcelle','North Wheat'),const Divider(),_row('Anomalies détectées','${record.alerts}',bold:true)])),const Spacer(),_primary('Retour à l’accueil',(){history.insert(0,record);Navigator.popUntil(context,(r)=>r.isFirst);})])));}
Widget _row(String a,String b,{bool bold=false})=>Padding(padding:const EdgeInsets.symmetric(vertical:9),child:Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Text(a,style:const TextStyle(color:muted)),Text(b,style:TextStyle(fontWeight:bold?FontWeight.w900:FontWeight.w700,color:ink))]));}

class HistoryScreen extends StatelessWidget{final List<FlightRecord> history;const HistoryScreen({super.key,required this.history});@override Widget build(BuildContext context)=>Scaffold(backgroundColor:cream,appBar:AppBar(title:const Text('My flights',style:TextStyle(fontWeight:FontWeight.w900)),backgroundColor:Colors.transparent),body:history.isEmpty?const Center(child:Text('Aucun vol enregistré.')):ListView.builder(padding:const EdgeInsets.all(18),itemCount:history.length,itemBuilder:(c,i){final f=history[i];return Card(margin:const EdgeInsets.only(bottom:12),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(20)),child:ListTile(contentPadding:const EdgeInsets.all(16),leading:Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:mint,borderRadius:BorderRadius.circular(15)),child:const Icon(Icons.flight,color:forest)),title:Text(f.drone,style:const TextStyle(fontWeight:FontWeight.w800)),subtitle:Text(DateFormat('dd MMM yyyy • HH:mm','fr_FR').format(f.date)),trailing:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text('${f.alerts} alertes',style:const TextStyle(color:red,fontWeight:FontWeight.w800)),Text('${f.distance} m',style:const TextStyle(color:muted,fontSize:12))]))));});}

Widget _top(String title,{required int step,bool back=false})=>Padding(padding:const EdgeInsets.fromLTRB(18,10,18,14),child:Row(children:[IconButton(onPressed:()=>Navigator.pop(context),icon:Icon(back?Icons.arrow_back:Icons.close)),Expanded(child:Column(children:[Text(title,style:const TextStyle(fontSize:19,fontWeight:FontWeight.w900,color:ink)),const SizedBox(height:8),Row(mainAxisAlignment:MainAxisAlignment.center,children:List.generate(4,(i)=>Container(margin:const EdgeInsets.symmetric(horizontal:3),width:i==step-1?24:8,height:6,decoration:BoxDecoration(color:i==step-1?forest:const Color(0xFFD2D7D0),borderRadius:BorderRadius.circular(5)))))])),const SizedBox(width:48)]));
Widget _primary(String label,VoidCallback? onTap)=>SizedBox(width:double.infinity,height:58,child:ElevatedButton(onPressed:onTap,style:ElevatedButton.styleFrom(backgroundColor:forest,disabledBackgroundColor:forest.withOpacity(.45),foregroundColor:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(18))),child:Row(mainAxisAlignment:MainAxisAlignment.center,children:[Text(label,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:16)),const SizedBox(width:8),const Icon(Icons.arrow_forward_rounded,size:20)])));

class FarmPainter extends CustomPainter{final bool scan,drone;FarmPainter({this.scan=false,this.drone=false});@override void paint(Canvas c,Size s){final p=Paint();p.color=const Color(0xFFB8D28C);c.drawRect(Offset.zero& s,p);p.color=const Color(0xFFE3C98D);c.drawRect(Rect.fromLTWH(s.width*.16,s.height*.12,s.width*.65,s.height*.76),p);for(int i=0;i<8;i++){p.color=i.isEven?const Color(0xFFD6B968):const Color(0xFFC8A958);c.drawRect(Rect.fromLTWH(s.width*.18+i*s.width*.075,s.height*.14,s.width*.035,s.height*.70),p);}p.color=const Color(0xFF78B9C8);c.drawOval(Rect.fromLTWH(s.width*.73,s.height*.54,s.width*.18,s.height*.16),p);p.color=const Color(0xFF8CB56B);for(int i=0;i<9;i++){c.drawCircle(Offset(s.width*(.06+(i%3)*.08),s.height*(.15+(i%4)*.19)),12,p);}if(scan){p.color=cyan.withOpacity(.3);c.drawRect(Rect.fromLTWH(s.width*.20,s.height*.24,s.width*.50,s.height*.08),p);for(final a in [Offset(s.width*.44,s.height*.30),Offset(s.width*.64,s.height*.25),Offset(s.width*.52,s.height*.40)]){p.color=Colors.white;p.style=PaintingStyle.stroke;p.strokeWidth=3;c.drawCircle(a,14,p);p.style=PaintingStyle.fill;}}if(drone){p.color=yellow;c.drawCircle(Offset(s.width*.11,s.height*.17),16,p);p.color=Colors.black87;c.drawRect(Rect.fromCenter(center:Offset(s.width*.11,s.height*.17),width:32,height:8),p);p.color=yellow;c.drawCircle(Offset(s.width*.11,s.height*.17),8,p);}}@override bool shouldRepaint(covariant FarmPainter old)=>old.scan!=scan||old.drone!=drone;}
