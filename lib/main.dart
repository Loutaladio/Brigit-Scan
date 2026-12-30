import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

const forest = Color(0xFF2F6B4F);
const mint = Color(0xFFE3F0E6);
const cream = Color(0xFFF6F4EC);
const yellow = Color(0xFFF2B01E);
const sky = Color(0xFF8FD0F0);
const cyan = Color(0xFF3CCFCF);
const red = Color(0xFFD64545);
const orange = Color(0xFFF0A03A);
const violet = Color(0xFF8B6FD6);
const ink = Color(0xFF1F2A24);
const muted = Color(0xFF5F6B65);
const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabasePublishableKey = String.fromEnvironment('SUPABASE_ANON_KEY');
const supabaseConfigured = supabaseUrl != '' && supabasePublishableKey != '';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr_FR');
  if (supabaseConfigured) {
    await Supabase.initialize(url: supabaseUrl, publishableKey: supabasePublishableKey);
  }
  runApp(const BrigiScanApp());
}

class Drone {
  final String name;
  final String label;
  final String description;
  final int endurance;
  final int speed;
  final int camera;
  final int rotors;

  const Drone({
    required this.name,
    required this.label,
    required this.description,
    required this.endurance,
    required this.speed,
    required this.camera,
    required this.rotors,
  });
}

const drones = <Drone>[
  Drone(name: 'Sparrow S4', label: 'Léger', description: 'Agile et précis pour les petites parcelles.', endurance: 28, speed: 42, camera: 24, rotors: 4),
  Drone(name: 'Kestrel H6', label: 'Polyvalent', description: 'Six rotors et une caméra multispectrale', endurance: 38, speed: 64, camera: 48, rotors: 6),
  Drone(name: 'Condor X8', label: 'Grandes fermes', description: 'Cartographie toute la ferme en un seul vol', endurance: 45, speed: 50, camera: 61, rotors: 8),
];

class FlightRecord {
  final String drone;
  final DateTime date;
  final int distance;
  final int battery;
  final int pest;
  final int unhealthy;
  final int other;

  FlightRecord({required this.drone, required this.date, required this.distance, required this.battery, required this.pest, required this.unhealthy, required this.other});
  int get alerts => pest + unhealthy + other;
}

class BrigiScanApp extends StatefulWidget {
  const BrigiScanApp({super.key});
  @override State<BrigiScanApp> createState() => _BrigiScanAppState();
}

class _BrigiScanAppState extends State<BrigiScanApp> {
  bool logged = false;
  bool dark = false;
  final history = <FlightRecord>[];

  @override
  void initState() {
    super.initState();
    if (supabaseConfigured) {
      logged = Supabase.instance.client.auth.currentSession != null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Brigi+ Scan',
      theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: forest), textTheme: GoogleFonts.plusJakartaSansTextTheme()),
      darkTheme: ThemeData.dark(useMaterial3: true),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: logged
          ? HomeScreen(history: history, dark: dark, onTheme: () => setState(() => dark = !dark), onLogout: () async { if (supabaseConfigured) await Supabase.instance.client.auth.signOut(); if (mounted) setState(() => logged = false); })
          : SplashScreen(onFinished: () => setState(() => logged = true)),
    );
  }
}

class SplashScreen extends StatefulWidget {
  final VoidCallback onFinished;
  const SplashScreen({super.key, required this.onFinished});
  @override State<SplashScreen> createState() => _SplashState();
}

class _SplashState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..forward();
    Timer(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      final birthday = const bool.fromEnvironment('FORCE_BIRTHDAY', defaultValue: false) || (DateTime.now().month == 12 && DateTime.now().day == 30);
      Navigator.push(context, MaterialPageRoute(builder: (_) => birthday ? BirthdayScreen(onDone: _finish) : AuthScreen(onDone: _finish)));
    });
  }

  @override
  void dispose() { controller.dispose(); super.dispose(); }

  void _finish() {
    widget.onFinished();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: forest,
      body: Center(
        child: ScaleTransition(
          scale: CurvedAnimation(parent: controller, curve: Curves.elasticOut),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 92, height: 92, decoration: BoxDecoration(color: yellow, borderRadius: BorderRadius.circular(28)), child: const Icon(Icons.flight_takeoff_rounded, size: 52, color: forest)),
            const SizedBox(height: 20),
            const Text('Brigi+ Scan', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            const Text('Agriculture de précision, simplifiée.', style: TextStyle(color: Colors.white70)),
          ]),
        ),
      ),
    );
  }
}

class BirthdayScreen extends StatefulWidget {
  final VoidCallback onDone;
  const BirthdayScreen({super.key, required this.onDone});
  @override State<BirthdayScreen> createState() => _BirthdayState();
}

class _BirthdayState extends State<BirthdayScreen> with SingleTickerProviderStateMixin {
  late final AnimationController controller;
  @override void initState() { super.initState(); controller = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat(); }
  @override void dispose() { controller.dispose(); super.dispose(); }

  void _finish() {
    widget.onDone();
    if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final year = DateTime.now().year;
    return Scaffold(
      body: Stack(children: [
        Container(decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [mint, sky, Color(0xFFB9E7D1)]))),
        ...List.generate(18, (i) => AnimatedBuilder(animation: controller, builder: (_, __) {
          final x = (i * 47.0) % MediaQuery.sizeOf(context).width;
          final y = MediaQuery.sizeOf(context).height - ((controller.value * MediaQuery.sizeOf(context).height + i * 38) % MediaQuery.sizeOf(context).height);
          return Positioned(left: x, top: y, child: Icon(i % 3 == 0 ? Icons.circle : Icons.auto_awesome, color: [yellow, forest, Colors.white][i % 3], size: 12));
        })),
        Positioned(top: 44, right: 16, child: TextButton(onPressed: _finish, child: const Text('Skip', style: TextStyle(color: forest, fontWeight: FontWeight.w800)))),
        Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.flight, color: yellow, size: 72),
          const SizedBox(height: 22),
          const Text('Joyeux anniversaire !', textAlign: TextAlign.center, style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: forest)),
          const SizedBox(height: 16),
          const Text('Monsieur Gaëtan MVIBUNDULU', textAlign: TextAlign.center, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: forest)),
          const SizedBox(height: 18),
          Text('30 décembre $year', style: const TextStyle(fontWeight: FontWeight.w700, color: forest)),
          const SizedBox(height: 10),
          const Text('Toute l’équipe Brigi+ Scan vous souhaite une merveilleuse journée.', textAlign: TextAlign.center, style: TextStyle(color: forest)),
          const SizedBox(height: 34),
          PrimaryButton(label: 'Continuer', onPressed: _finish),
        ]))),
      ]),
    );
  }
}

class AuthScreen extends StatefulWidget {
  final VoidCallback onDone;
  const AuthScreen({super.key, required this.onDone});
  @override State<AuthScreen> createState() => _AuthState();
}

class _AuthState extends State<AuthScreen> {
  final email = TextEditingController(text: 'etudiant@brigi.scan');
  final password = TextEditingController(text: 'password123');
  bool signup = false;
  bool busy = false;

  Future<void> _submit() async {
    final address = email.text.trim();
    final secret = password.text;
    if (address.isEmpty || !address.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saisissez une adresse e-mail valide.')));
      return;
    }
    if (secret.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Le mot de passe doit contenir au moins 8 caractères.')));
      return;
    }
    if (!supabaseConfigured) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Supabase n’est pas configuré. Relancez avec les deux paramètres --dart-define.')));
      return;
    }
    setState(() => busy = true);
    try {
      final auth = Supabase.instance.client.auth;
      if (signup) {
        final response = await auth.signUp(email: address, password: secret, data: {'display_name': address.split('@').first});
        if (response.session == null) {
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Compte créé. Vérifiez votre e-mail avant de vous connecter.')));
        } else {
          _finish();
        }
      } else {
        await auth.signInWithPassword(email: address, password: secret);
        _finish();
      }
    } on AuthException catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Connexion impossible. Vérifiez Supabase et votre réseau.')));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void _finish() {
    widget.onDone();
    if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(backgroundColor: cream, body: SafeArea(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(26), child: Column(children: [
      Container(width: 70, height: 70, decoration: BoxDecoration(color: mint, borderRadius: BorderRadius.circular(22)), child: const Icon(Icons.radar_rounded, color: forest, size: 38)),
      const SizedBox(height: 24),
      Text(signup ? 'Créer votre compte' : 'Bienvenue sur Brigi+ Scan', textAlign: TextAlign.center, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: ink)),
      const SizedBox(height: 8),
      const Text('Simulez, analysez, progressez.', style: TextStyle(color: muted)),
      const SizedBox(height: 28),
      _field('Adresse e-mail', email, Icons.mail_outline),
      _field('Mot de passe', password, Icons.lock_outline, obscure: true),
      const SizedBox(height: 10),
      PrimaryButton(label: busy ? 'Connexion…' : (signup ? 'Créer le compte' : 'Se connecter'), onPressed: busy ? null : _submit),
      const SizedBox(height: 12),
      TextButton(onPressed: () => setState(() => signup = !signup), child: Text(signup ? 'J’ai déjà un compte' : 'Créer un compte')),
    ])))));
  }

  Widget _field(String label, TextEditingController controller, IconData icon, {bool obscure = false}) {
    return Padding(padding: const EdgeInsets.only(bottom: 14), child: TextField(controller: controller, obscureText: obscure, decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon), filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none))));
  }
}

class HomeScreen extends StatelessWidget {
  final List<FlightRecord> history;
  final bool dark;
  final VoidCallback onTheme;
  final VoidCallback onLogout;
  const HomeScreen({super.key, required this.history, required this.dark, required this.onTheme, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: SafeArea(child: ListView(padding: const EdgeInsets.all(22), children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Bonjour, pilote', style: TextStyle(color: muted)), SizedBox(height: 4), Text('Prêt à décoller ?', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900))]),
        Row(children: [IconButton(onPressed: onTheme, icon: Icon(dark ? Icons.light_mode : Icons.dark_mode)), IconButton(onPressed: onLogout, tooltip: 'Se déconnecter', icon: const Icon(Icons.logout)), const CircleAvatar(backgroundColor: mint, child: Icon(Icons.person, color: forest))]),
      ]),
      const SizedBox(height: 24),
      Container(height: 180, padding: const EdgeInsets.all(22), decoration: BoxDecoration(gradient: const LinearGradient(colors: [forest, Color(0xFF4E8D6B)]), borderRadius: BorderRadius.circular(28)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('CENTRE DE MISSION', style: TextStyle(color: yellow, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
        const SizedBox(height: 10),
        const Text('Surveillez vos cultures\nen toute confiance.', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800)),
        const Spacer(),
        FilledButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DroneSelection(history: history))), icon: const Icon(Icons.add), label: const Text('Nouveau vol'), style: FilledButton.styleFrom(backgroundColor: yellow, foregroundColor: ink)),
      ])),
      const SizedBox(height: 24),
      Row(children: [_stat(context, Icons.flight_takeoff, 'Vols', '${history.length}'), const SizedBox(width: 10), _stat(context, Icons.warning_amber, 'Alertes', '${history.fold<int>(0, (total, f) => total + f.alerts)}'), const SizedBox(width: 10), _stat(context, Icons.cloud_done, 'Synchronisation', 'OK')]),
      const SizedBox(height: 24),
      Card(child: ListTile(leading: const Icon(Icons.history, color: forest), title: const Text('Mes vols', style: TextStyle(fontWeight: FontWeight.w800)), subtitle: const Text('Consultez vos rapports et vos scans'), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => HistoryScreen(history: history))))),
    ])));
  }

  Widget _stat(BuildContext context, IconData icon, String label, String value) {
    return Expanded(child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(18)), child: Column(children: [Icon(icon, color: forest), const SizedBox(height: 6), Text(value, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)), Text(label, style: const TextStyle(fontSize: 11, color: muted))])));
  }
}

class DroneSelection extends StatefulWidget {
  final List<FlightRecord> history;
  const DroneSelection({super.key, required this.history});
  @override State<DroneSelection> createState() => _DroneSelectionState();
}

class _DroneSelectionState extends State<DroneSelection> {
  int selected = 1;

  String _droneAsset(Drone drone) {
    if (drone.name == 'Sparrow S4') return 'assets/images/drone_sparrow.png';
    if (drone.name == 'Condor X8') return 'assets/images/drone_condor.png';
    return 'assets/images/drone_kestrel.png';
  }


  @override
  Widget build(BuildContext context) {
    final drone = drones[selected];
    final cards = <Widget>[];
    for (var i = 0; i < drones.length; i++) {
      final item = drones[i];
      cards.add(Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: selected == i ? forest : Colors.transparent, width: 2)),
        child: ListTile(
          onTap: () => setState(() => selected = i),
          leading: const Icon(Icons.flight, color: forest),
          title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w800)),
          subtitle: Text(item.label),
          trailing: Icon(selected == i ? Icons.radio_button_checked : Icons.radio_button_off, color: selected == i ? forest : muted),
        ),
      ));
    }

    return Scaffold(
      backgroundColor: cream,
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'Choisir votre drone', step: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                children: [
                  Container(height: 210, decoration: BoxDecoration(color: const Color(0xFFE8E2D0), borderRadius: BorderRadius.circular(28)), child: ClipRRect(borderRadius: BorderRadius.circular(28), child: Image.asset(_droneAsset(drone), fit: BoxFit.contain))),
                  const SizedBox(height: 16),
                  Text(drone.name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: ink)),
                  Text(drone.description, textAlign: TextAlign.center, style: const TextStyle(color: muted)),
                  const SizedBox(height: 12),
                  Wrap(alignment: WrapAlignment.center, spacing: 6, children: [Chip(label: Text('${drone.endurance} min')), Chip(label: Text('${drone.speed} km/h')), Chip(label: Text('${drone.camera} MP'))]),
                  const SizedBox(height: 20),
                  ...cards,
                ],
              ),
            ),
            Padding(padding: const EdgeInsets.fromLTRB(22, 8, 22, 18), child: PrimaryButton(label: 'Continuer', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PreflightScreen(drone: drone, history: widget.history))))),
          ],
        ),
      ),
    );
  }
}

class PreflightScreen extends StatefulWidget {
  final Drone drone;
  final List<FlightRecord> history;
  const PreflightScreen({super.key, required this.drone, required this.history});
  @override State<PreflightScreen> createState() => _PreflightState();
}

class _PreflightState extends State<PreflightScreen> {
  int done = 0;
  @override void initState() { super.initState(); Timer.periodic(const Duration(milliseconds: 700), (timer) { if (!mounted || done >= 3) { timer.cancel(); return; } setState(() => done++); }); }
  @override Widget build(BuildContext context) => Scaffold(backgroundColor: cream, body: SafeArea(child: Column(children: [
    ScreenHeader(title: 'Vérification avant décollage', step: 2),
    Expanded(child: ListView(padding: const EdgeInsets.all(22), children: [
      Container(height: 170, decoration: BoxDecoration(color: const Color(0xFFD9D9CD), borderRadius: BorderRadius.circular(26)), child: const Center(child: Icon(Icons.flight, color: yellow, size: 70))),
      const SizedBox(height: 20),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [_check('Batterie', '64% • 29 min estimées', done > 0), _check('Hélices', done > 1 ? '${widget.drone.rotors} rotors en rotation normale' : 'Test des hélices', done > 1), _check('GPS', done > 2 ? 'GPS verrouillé • 18 satellites' : 'Recherche en cours…', done > 2)]))),
    ])),
    Padding(padding: const EdgeInsets.fromLTRB(22, 8, 22, 18), child: PrimaryButton(label: done >= 3 ? 'Décollage' : 'Vérification…', onPressed: done >= 3 ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => FlightScreen(drone: widget.drone, history: widget.history))) : null)),
  ])));

  Widget _check(String title, String subtitle, bool complete) => ListTile(leading: Icon(complete ? Icons.check_circle : Icons.sync, color: complete ? forest : yellow), title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)), subtitle: Text(subtitle));
}

class FlightScreen extends StatefulWidget {
  final Drone drone;
  final List<FlightRecord> history;
  const FlightScreen({super.key, required this.drone, required this.history});
  @override State<FlightScreen> createState() => _FlightState();
}

class _FlightState extends State<FlightScreen> {
  Timer? timer;
  double progress = 0;
  String phase = 'Décollage';
  String view = 'Suivi';
  int battery = 64;
  int height = 0;
  int speed = 0;
  int pest = 0;
  int unhealthy = 0;
  int other = 0;
  bool saved = false;
  String? syncError;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted) return;
      setState(() {
        progress += 0.8;
        if (phase == 'Décollage') { height = (18 * progress / 100).round(); speed = (9 * progress / 100).round(); if (progress >= 100) { phase = 'Exploration de la ferme'; progress = 0; } }
        else if (phase == 'Exploration de la ferme') { height = 12 + (progress / 18).round(); speed = 12 + (progress / 4).round(); if (progress >= 100) { phase = 'Scan des cultures'; progress = 0; } }
        else { height = 12; speed = 17; if (progress > 30) pest = 1; if (progress > 60) unhealthy = 1; if (progress > 85) other = 1; if (progress >= 100) { timer?.cancel(); _land(); } }
        if (battery > 10 && phase != 'Scan des cultures') battery--;
      });
    });
  }

  Future<void> _land() async {
    if (!mounted || saved) return;
    saved = true;
    final finishedAt = DateTime.now();
    final record = FlightRecord(drone: widget.drone.name, date: finishedAt, distance: 1240, battery: battery, pest: pest, unhealthy: unhealthy, other: other);
    widget.history.insert(0, record);
    if (supabaseConfigured && Supabase.instance.client.auth.currentUser != null) {
      try {
        final flightId = const Uuid().v4();
        final userId = Supabase.instance.client.auth.currentUser!.id;
        await Supabase.instance.client.from('flights').insert({
          'id': flightId,
          'user_id': userId,
          'started_at': finishedAt.subtract(const Duration(minutes: 1, seconds: 24)).toIso8601String(),
          'ended_at': finishedAt.toIso8601String(),
          'duration_s': 84,
          'distance_m': record.distance,
          'battery_start': 64,
          'battery_end': record.battery,
          'status': 'completed',
        });
        final detections = <Map<String, dynamic>>[];
        if (pest > 0) detections.add({'flight_id': flightId, 'type': 'pest', 'field_name': 'Blé Nord', 'position': {'x': .42, 'y': .36}});
        if (unhealthy > 0) detections.add({'flight_id': flightId, 'type': 'unhealthy', 'field_name': 'Blé Nord', 'position': {'x': .61, 'y': .52}});
        if (other > 0) detections.add({'flight_id': flightId, 'type': 'other', 'field_name': 'Blé Nord', 'position': {'x': .72, 'y': .68}});
        if (detections.isNotEmpty) await Supabase.instance.client.from('detections').insert(detections);
      } catch (error) {
        syncError = error.toString();
        debugPrint('Synchronisation Supabase impossible: $error');
      }
    }
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ReportScreen(drone: widget.drone, history: widget.history, pest: pest, unhealthy: unhealthy, other: other, syncError: syncError)));
  }
  @override void dispose() { timer?.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: SafeArea(child: Stack(children: [
      Positioned.fill(child: CustomPaint(painter: FarmPainter(scan: phase == 'Scan des cultures'))),
      Positioned.fill(child: Opacity(opacity: .34, child: Image.asset('assets/images/farm_aerial_scan.jpg', fit: BoxFit.cover))),
      Positioned.fill(child: CustomPaint(painter: DronePainter(progress: progress, phase: phase))),
      if (view == 'Caméra') const Positioned.fill(child: CameraOverlay()),
      Positioned(top: 16, left: 16, right: 16, child: Column(children: [_statusCard(), const SizedBox(height: 10), _viewSelector()])),
      Positioned(right: 14, top: 180, child: Column(children: [roundIcon(Icons.add), const SizedBox(height: 8), roundIcon(Icons.remove)])),
      Positioned(left: 14, right: 14, bottom: 14, child: _dashboard()),
    ])));
  }

  Widget _statusCard() => Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white.withValues(alpha: .94), borderRadius: BorderRadius.circular(20)), child: Column(children: [Row(children: [const Icon(Icons.circle, color: forest, size: 11), const SizedBox(width: 8), Expanded(child: Text('$phase · ${phase == 'Décollage' ? 'Montée à $height m' : phase == 'Exploration de la ferme' ? 'Survol de la ferme' : 'Blé Nord · ${progress.round()}%'}', style: const TextStyle(fontWeight: FontWeight.w800))), Text('${progress.round()}%')]), const SizedBox(height: 8), LinearProgressIndicator(value: progress / 100, color: forest, backgroundColor: mint)]));
  Widget _viewSelector() {
    final buttons = <Widget>[];
    for (final name in ['Suivi', 'Caméra', 'Carte']) {
      buttons.add(Expanded(child: GestureDetector(
        onTap: () => setState(() => view = name),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(color: view == name ? forest : Colors.white70, borderRadius: BorderRadius.circular(12)),
          child: Text(name, textAlign: TextAlign.center, style: TextStyle(color: view == name ? Colors.white : ink, fontWeight: FontWeight.w700)),
        ),
      )));
    }
    return Row(children: buttons);
  }
  Widget roundIcon(IconData icon) => Container(decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: IconButton(onPressed: () {}, icon: Icon(icon, color: forest)));
  Widget _dashboard() => Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white.withValues(alpha: .95), borderRadius: BorderRadius.circular(24)), child: Column(children: [Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [_metric('$battery%', 'Batterie'), _metric('${height}m', 'Altitude'), _metric('$speed', 'km/h'), _metric('18', 'GPS')]), const SizedBox(height: 8), Text('Alertes détectées : ${pest + unhealthy + other}', style: const TextStyle(fontWeight: FontWeight.w800, color: red)), const SizedBox(height: 8), if (phase == 'Scan des cultures') Row(mainAxisAlignment: MainAxisAlignment.center, children: [_badge(red, pest), _badge(orange, unhealthy), _badge(violet, other)]), const SizedBox(height: 10), Row(children: [Expanded(child: OutlinedButton(onPressed: phase == 'Décollage' ? null : () {}, child: const Text('Piloter moi-même'))), const SizedBox(width: 8), Expanded(child: FilledButton(onPressed: phase == 'Décollage' ? null : _land, style: FilledButton.styleFrom(backgroundColor: const Color(0xFFF8D9D9), foregroundColor: red), child: const Text('Atterrir maintenant')))])]));
  Widget _metric(String value, String label) => Column(children: [Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)), Text(label, style: const TextStyle(color: muted, fontSize: 10))]);
  Widget _badge(Color color, int value) => Container(margin: const EdgeInsets.symmetric(horizontal: 4), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5), decoration: BoxDecoration(color: color.withValues(alpha: .15), borderRadius: BorderRadius.circular(18)), child: Text('$value', style: TextStyle(color: color, fontWeight: FontWeight.w900)));
}

class CameraOverlay extends StatelessWidget {
  const CameraOverlay({super.key});
  @override Widget build(BuildContext context) => IgnorePointer(child: Container(margin: const EdgeInsets.all(38), decoration: BoxDecoration(border: Border.all(color: Colors.white54, width: 2)), child: const Center(child: Text('ENREG 00:19   1.0×   INCLINAISON −32°\nTHERMIQUE + MULTISPECTRAL', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontFamily: 'monospace')))));
}

class DronePainter extends CustomPainter {
  final double progress;
  final String phase;
  const DronePainter({required this.progress, required this.phase});

  @override
  void paint(Canvas canvas, Size size) {
    final t = (progress / 100).clamp(0.0, 1.0);
    final phaseIndex = phase == 'Décollage' ? 0 : phase == 'Exploration de la ferme' ? 1 : 2;
    final direction = phaseIndex.isEven ? t : 1 - t;
    final x = size.width * (.22 + direction * .56);
    final y = size.height * (.24 + .10 * math.sin(t * math.pi * 2) + phaseIndex * .12);
    final center = Offset(x, y);

    final glow = Paint()..color = cyan.withValues(alpha: .16);
    canvas.drawCircle(center, 42, glow);
    if (phase == 'Scan des cultures') {
      final beam = Paint()..color = cyan.withValues(alpha: .22);
      canvas.drawRect(Rect.fromCenter(center: Offset(x, y + 96), width: 78, height: 185), beam);
      final scanLine = Paint()..color = Colors.white.withValues(alpha: .8)..strokeWidth = 2;
      canvas.drawLine(Offset(x - 40, y + 55), Offset(x + 40, y + 55), scanLine);
    }

    final arm = Paint()..color = const Color(0xFF25352E)..strokeWidth = 5..strokeCap = StrokeCap.round;
    final body = Paint()..color = const Color(0xFFE8F1EA);
    final accent = Paint()..color = yellow;
    final rotor = Paint()..color = Colors.white.withValues(alpha: .85)..style = PaintingStyle.stroke..strokeWidth = 2;
    final rotors = [
      center.translate(-29, -18),
      center.translate(29, -18),
      center.translate(-29, 18),
      center.translate(29, 18),
    ];
    canvas.drawLine(rotors[0], rotors[3], arm);
    canvas.drawLine(rotors[1], rotors[2], arm);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: center, width: 38, height: 22), const Radius.circular(8)), body);
    canvas.drawCircle(center.translate(0, 2), 5, accent);
    for (final rotorCenter in rotors) {
      canvas.drawCircle(rotorCenter, 10, rotor);
      canvas.drawLine(rotorCenter.translate(-8, 0), rotorCenter.translate(8, 0), rotor);
      canvas.drawLine(rotorCenter.translate(0, -8), rotorCenter.translate(0, 8), rotor);
    }
  }

  @override
  bool shouldRepaint(covariant DronePainter oldDelegate) => oldDelegate.progress != progress || oldDelegate.phase != phase;
}

class ReportScreen extends StatelessWidget {
  final Drone drone;
  final List<FlightRecord> history;
  final int pest;
  final int unhealthy;
  final int other;
  final String? syncError;
  const ReportScreen({super.key, required this.drone, required this.history, required this.pest, required this.unhealthy, required this.other, this.syncError});

  @override
  Widget build(BuildContext context) {
    final record = FlightRecord(drone: drone.name, date: DateTime.now(), distance: 1240, battery: 48, pest: pest, unhealthy: unhealthy, other: other);
    return Scaffold(
      backgroundColor: cream,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
            const Text('Vol terminé', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: ink)),
            const Text('Votre mission a été enregistrée.', style: TextStyle(color: muted)),
            if (syncError != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text('Synchronisation en attente : $syncError', style: const TextStyle(color: red, fontSize: 12))),
            const SizedBox(height: 22),
            Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(children: [_row('Drone', drone.name), _row('Durée', '01:24'), _row('Distance', '1.24 km'), _row('Batterie restante', '48%'), _row('Parcelle', 'Blé Nord'), _row('Anomalies', '${record.alerts}')]))),
            const Spacer(),
            PrimaryButton(label: 'Retour à l’accueil', onPressed: () { Navigator.popUntil(context, (route) => route.isFirst); }),
          ]),
        ),
      ),
    );
  }

  Widget _row(String left, String right) => Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(left, style: const TextStyle(color: muted)), Text(right, style: const TextStyle(fontWeight: FontWeight.w800, color: ink))]));
}

class HistoryScreen extends StatelessWidget {
  final List<FlightRecord> history;
  const HistoryScreen({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) return Scaffold(backgroundColor: cream, appBar: AppBar(title: const Text('Mes vols')), body: const Center(child: Text('Aucun vol enregistré.')));
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(title: const Text('Mes vols')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: history.length,
        itemBuilder: (_, index) {
          final item = history[index];
          return Card(child: ListTile(leading: const Icon(Icons.flight, color: forest), title: Text(item.drone, style: const TextStyle(fontWeight: FontWeight.w800)), subtitle: Text(DateFormat('dd MMM yyyy • HH:mm', 'fr_FR').format(item.date)), trailing: Text('${item.alerts} alertes', style: const TextStyle(color: red, fontWeight: FontWeight.w700))));
        },
      ),
    );
  }
}

class ScreenHeader extends StatelessWidget {
  final String title;
  final int step;
  const ScreenHeader({super.key, required this.title, required this.step});

  @override
  Widget build(BuildContext context) {
    final dots = <Widget>[];
    for (var i = 0; i < 4; i++) {
      dots.add(Container(width: i == step - 1 ? 24 : 8, height: 6, margin: const EdgeInsets.symmetric(horizontal: 3), decoration: BoxDecoration(color: i == step - 1 ? forest : Colors.black12, borderRadius: BorderRadius.circular(5))));
    }
    return Padding(padding: const EdgeInsets.fromLTRB(16, 10, 16, 14), child: Row(children: [IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)), Expanded(child: Column(children: [Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: ink)), const SizedBox(height: 7), Row(mainAxisAlignment: MainAxisAlignment.center, children: dots)])), const SizedBox(width: 48)]));
  }
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  const PrimaryButton({super.key, required this.label, required this.onPressed});
  @override Widget build(BuildContext context) => SizedBox(width: double.infinity, height: 56, child: ElevatedButton(onPressed: onPressed, style: ElevatedButton.styleFrom(backgroundColor: forest, foregroundColor: Colors.white, disabledBackgroundColor: forest.withValues(alpha: .45), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))), child: Text(label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))));
}

class FarmPainter extends CustomPainter {
  final bool scan;
  const FarmPainter({this.scan = false});
  @override void paint(Canvas canvas, Size size) { final paint = Paint()..color = const Color(0xFFB8D28C); canvas.drawRect(Offset.zero & size, paint); paint.color = const Color(0xFFE3C98D); canvas.drawRect(Rect.fromLTWH(size.width * .16, size.height * .12, size.width * .65, size.height * .76), paint); for (var i = 0; i < 8; i++) { paint.color = i.isEven ? const Color(0xFFD6B968) : const Color(0xFFC8A958); canvas.drawRect(Rect.fromLTWH(size.width * (.18 + i * .075), size.height * .14, size.width * .035, size.height * .7), paint); } paint.color = const Color(0xFF78B9C8); canvas.drawOval(Rect.fromLTWH(size.width * .73, size.height * .54, size.width * .18, size.height * .16), paint); if (scan) { paint.color = cyan.withValues(alpha: .35); canvas.drawRect(Rect.fromLTWH(size.width * .2, size.height * .25, size.width * .5, size.height * .08), paint); paint.color = Colors.white; paint.style = PaintingStyle.stroke; paint.strokeWidth = 3; canvas.drawCircle(Offset(size.width * .45, size.height * .3), 15, paint); paint.style = PaintingStyle.fill; } }
  @override bool shouldRepaint(covariant FarmPainter oldDelegate) => oldDelegate.scan != scan;
}
