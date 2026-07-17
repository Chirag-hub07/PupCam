import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import '../theme.dart';
import '../providers/auth_provider.dart';
import '../providers/home_provider.dart';

// ─── Safety Ring ──────────────────────────────────────────────────────────────
class SafetyRing extends StatelessWidget {
  final int score;
  final double size;
  const SafetyRing({super.key, required this.score, this.size = 72});

  @override
  Widget build(BuildContext context) {
    final color = score >= 90 ? C.primary : score >= 75 ? C.amber : C.red;
    return SizedBox(
      width: size, height: size,
      child: CustomPaint(
        painter: _RingPainter(score: score, color: color),
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('$score', style: GoogleFonts.poppins(fontSize: size*0.22, fontWeight: FontWeight.w700, color: Colors.white)),
            Text('/100', style: GoogleFonts.poppins(fontSize: size*0.11, color: color)),
          ]),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final int score;
  final Color color;
  _RingPainter({required this.score, required this.color});

  @override
  void paint(Canvas canvas, Size s) {
    final c = Offset(s.width/2, s.height/2);
    final r = s.width/2 - 6;
    const sw = 5.0;
    final track = Paint()..color = Colors.white.withValues(alpha: 0.08)..strokeWidth=sw..style=PaintingStyle.stroke;
    final fill  = Paint()..color = color..strokeWidth=sw..style=PaintingStyle.stroke
      ..strokeCap=StrokeCap.round;
    canvas.drawCircle(c, r, track);
    canvas.drawArc(Rect.fromCircle(center:c,radius:r),
        -math.pi/2, 2*math.pi*score/100, false, fill);
  }
  @override
  bool shouldRepaint(_RingPainter old) => old.score != score;
}

// ─── Pup Mood Painter ─────────────────────────────────────────────────────────
class _PupMoodPainter extends CustomPainter {
  final PupMood mood;
  _PupMoodPainter(this.mood);

  @override
  void paint(Canvas canvas, Size s) {
    final sc = s.width / 100;
    void ellipse(double x, double y, double rx, double ry, Color color) {
      canvas.drawOval(
          Rect.fromCenter(center: Offset(x*sc,y*sc), width: rx*2*sc, height: ry*2*sc),
          Paint()..color=color);
    }

    // Per-mood expression parameters
    late Color headColor;
    late List<Offset> mouthPts; // start, control, end (in 100-unit space)
    late double earTilt; // radians, applied symmetrically (mirrored)
    late bool blush;
    late bool sleepyLids;
    late bool angryBrow;

    switch (mood) {
      case PupMood.happy:
        headColor = const Color(0xFFC8943C);
        mouthPts = const [Offset(41,62), Offset(50,71), Offset(59,62)]; // big smile
        earTilt = 0; blush = true; sleepyLids = false; angryBrow = false;
        break;
      case PupMood.sleepy:
        headColor = const Color(0xFFA07030);
        mouthPts = const [Offset(44,64), Offset(50,66), Offset(56,64)]; // small flat
        earTilt = -0.16; blush = false; sleepyLids = true; angryBrow = false;
        break;
      case PupMood.angry:
        headColor = const Color(0xFFB84030);
        mouthPts = const [Offset(41,67), Offset(50,61), Offset(59,67)]; // frown
        earTilt = 0.18; blush = false; sleepyLids = false; angryBrow = true;
        break;
      case PupMood.alert:
        headColor = const Color(0xFFC8943C);
        mouthPts = const [Offset(42,63), Offset(50,68), Offset(58,63)]; // alert O-ish
        earTilt = -0.1; blush = true; sleepyLids = false; angryBrow = false;
        break;
    }

    // Ears (rotated per mood, mirrored left/right)
    void ear(double x, double y, double tilt) {
      canvas.save();
      canvas.translate(x*sc, y*sc);
      canvas.rotate(tilt);
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 28*sc, height: 40*sc), Paint()..color = const Color(0xFF8B6018));
      canvas.restore();
    }
    ear(24, 36, earTilt);
    ear(76, 36, -earTilt);

    // Head
    canvas.drawCircle(Offset(50*sc,56*sc),32*sc,Paint()..color=headColor);

    // Muzzle
    ellipse(50,67,15,10,const Color(0xFFE0B060));

    // Eye whites
    canvas.drawCircle(Offset(36*sc,50*sc),9*sc,Paint()..color=Colors.white);
    canvas.drawCircle(Offset(64*sc,50*sc),9*sc,Paint()..color=Colors.white);

    // Pupils — always black, never mood-colored
    const eyeColor = Color(0xFF1A1A1A);
    canvas.drawCircle(Offset(36*sc,50*sc),4.5*sc,Paint()..color=eyeColor);
    canvas.drawCircle(Offset(64*sc,50*sc),4.5*sc,Paint()..color=eyeColor);
    canvas.drawCircle(Offset(37.5*sc,48.5*sc),1.5*sc,Paint()..color=Colors.white.withValues(alpha: 0.9));
    canvas.drawCircle(Offset(65.5*sc,48.5*sc),1.5*sc,Paint()..color=Colors.white.withValues(alpha: 0.9));

    // Sleepy eyelids (half-closed) drawn over the top of each eye
    if (sleepyLids) {
      final lid = Paint()..color = headColor;
      canvas.drawArc(Rect.fromCenter(center: Offset(36*sc,50*sc), width: 20*sc, height: 20*sc), math.pi, math.pi, true, lid);
      canvas.drawArc(Rect.fromCenter(center: Offset(64*sc,50*sc), width: 20*sc, height: 20*sc), math.pi, math.pi, true, lid);
    }

    // Angry eyebrows
    if (angryBrow) {
      final brow = Paint()..color = const Color(0xFF1A1A1A)..strokeWidth=1.8*sc..strokeCap=StrokeCap.round;
      canvas.drawLine(Offset(29*sc,40*sc), Offset(41*sc,36*sc), brow);
      canvas.drawLine(Offset(59*sc,36*sc), Offset(71*sc,40*sc), brow);
    }

    // Nose
    ellipse(50,62,6.5,4,const Color(0xFF2E1A0E));

    // Mouth (mood-specific curve)
    final mouth = Path()
      ..moveTo(mouthPts[0].dx*sc, mouthPts[0].dy*sc)
      ..quadraticBezierTo(mouthPts[1].dx*sc, mouthPts[1].dy*sc, mouthPts[2].dx*sc, mouthPts[2].dy*sc);
    canvas.drawPath(mouth,Paint()..color=const Color(0xFF2E1A0E)..style=PaintingStyle.stroke..strokeWidth=1.8*sc..strokeCap=StrokeCap.round);

    // Blush (only for happy/alert moods)
    if (blush) {
      canvas.drawCircle(Offset(27*sc,59*sc),5.5*sc,Paint()..color=const Color(0xFFE87070).withValues(alpha: 0.35));
      canvas.drawCircle(Offset(73*sc,59*sc),5.5*sc,Paint()..color=const Color(0xFFE87070).withValues(alpha: 0.35));
    }
  }
  @override
  bool shouldRepaint(_PupMoodPainter old) => old.mood != mood;
}

class _CameraSection extends StatefulWidget {
  const _CameraSection();
  @override
  State<_CameraSection> createState() => _CameraSectionState();
}

class _CameraSectionState extends State<_CameraSection> {
  bool _front = true;

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      _CameraFeed(front: _front),
      const SizedBox(height: 10),
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xCC0D0F0D),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: C.primary.withValues(alpha: 0.2)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(children: [
          Expanded(child: _camToggleBtn('Front Cam', Icons.videocam_rounded, true)),
          Container(width: 1, height: 36, color: C.primary.withValues(alpha: 0.15)),
          Expanded(child: _camToggleBtn('Cabin Cam', Icons.camera_rounded, false)),
        ]),
      ),
    ]);
  }

  Widget _camToggleBtn(String label, IconData icon, bool isFront) {
    final active = _front == isFront;
    final accent = isFront ? C.primary : C.blue;
    return InkWell(
      onTap: () => setState(() => _front = isFront),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        color: active ? accent.withValues(alpha: 0.09) : Colors.transparent,
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 14, color: active ? accent : Colors.white.withValues(alpha: 0.3)),
          const SizedBox(width: 6),
          Text(label, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: active ? accent : Colors.white.withValues(alpha: 0.38))),
          if (active) ...[
            const SizedBox(width: 6),
            Container(width: 5, height: 5, decoration: BoxDecoration(shape: BoxShape.circle, color: accent)),
          ],
        ]),
      ),
    );
  }
}

// ─── Animated Camera Feed ─────────────────────────────────────────────────────
class _CameraFeed extends StatefulWidget {
  final bool front;
  const _CameraFeed({required this.front});
  @override
  State<_CameraFeed> createState() => _CameraFeedState();
}

class _CameraFeedState extends State<_CameraFeed> with SingleTickerProviderStateMixin {
  VideoPlayerController? _vpc;
  late AnimationController _scan;
  bool _videoReady = false;

  @override
  void initState() {
    super.initState();
    _scan = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
    _initVideo();
  }

  Future<void> _initVideo() async {
    try {
      _vpc = VideoPlayerController.asset('assets/video/sample_drive.mp4');
      await _vpc!.initialize();
      await _vpc!.setLooping(true);
      await _vpc!.setVolume(0);
      await _vpc!.play();
      if (mounted) setState(() => _videoReady = true);
    } catch (_) {
      // Video asset not found — use animated fallback
    }
  }

  @override
  void dispose() { _vpc?.dispose(); _scan.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final accent = widget.front ? C.primary : C.blue;
    return Container(
      height: 160,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF0A1208),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.25)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(children: [
        // Video or fallback
        if (widget.front && _videoReady && _vpc != null)
          SizedBox.expand(child: FittedBox(fit: BoxFit.cover, child: SizedBox(
            width: _vpc!.value.size.width, height: _vpc!.value.size.height,
            child: VideoPlayer(_vpc!),
          )))
        else
          AnimatedBuilder(
            animation: _scan,
            builder: (_, __) => CustomPaint(
                painter: _ScanPainter(_scan.value, front: widget.front), child: const SizedBox.expand()),
          ),
        // REC badge
        Positioned(top:10,left:12,child:Container(
          padding: const EdgeInsets.symmetric(horizontal:8,vertical:4),
          decoration: BoxDecoration(
              color: Colors.black54, borderRadius: BorderRadius.circular(6)),
          child: Row(mainAxisSize:MainAxisSize.min,children:[
            AnimatedBuilder(
                animation: _scan,
                builder: (_,__)=>Container(width:7,height:7,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _scan.value < 0.5 ? C.red : C.red.withValues(alpha: 0.3)),
                )),
            const SizedBox(width:5),
            Text('REC',style:GoogleFonts.poppins(fontSize:10,color:Colors.white,fontWeight:FontWeight.w600,letterSpacing:1)),
          ]),
        )),
        // LIVE badge
        Positioned(top:10,right:12,child:Container(
          padding: const EdgeInsets.symmetric(horizontal:8,vertical:4),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: accent.withValues(alpha: 0.4)),
          ),
          child: Text('LIVE',style:GoogleFonts.poppins(fontSize:10,color:accent,fontWeight:FontWeight.w600,letterSpacing:1)),
        )),
        // Timestamp + cam label
        Positioned(bottom:10,left:12,child:Text(
          '${TimeOfDay.now().format(context)} · ${widget.front ? 'Front Cam' : 'Cabin Cam'}',
          style: GoogleFonts.poppins(fontSize:10,color:Colors.white.withValues(alpha: 0.45)),
        )),
      ]),
    );
  }
}

class _ScanPainter extends CustomPainter {
  final double t;
  final bool front;
  _ScanPainter(this.t, {this.front = true});
  @override
  void paint(Canvas canvas, Size s) {
    final accent = front ? C.primary : C.blue;
    // Background wash differs slightly for cabin view
    canvas.drawRect(Rect.fromLTWH(0,0,s.width,s.height),
        Paint()..color = front ? const Color(0xFF0D150D) : const Color(0xFF0A0F12));
    // Grid lines
    final grid = Paint()..color = accent.withValues(alpha: 0.06)..strokeWidth=1;
    for (double x=0; x<s.width; x+=40) canvas.drawLine(Offset(x,0),Offset(x,s.height),grid);
    for (double y=0; y<s.height; y+=40) canvas.drawLine(Offset(0,y),Offset(s.width,y),grid);
    // Scan line
    final sy = t * s.height;
    final scan = Paint()
      ..shader = LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,
          colors:[accent.withValues(alpha: 0),accent.withValues(alpha: 0.15),accent.withValues(alpha: 0)])
          .createShader(Rect.fromLTWH(0,sy-20,s.width,40));
    canvas.drawRect(Rect.fromLTWH(0,sy-20,s.width,40), scan);
    // Center crosshair
    final ch = Paint()..color = accent.withValues(alpha: 0.25)..strokeWidth=1;
    canvas.drawLine(Offset(s.width/2-15,s.height/2),Offset(s.width/2+15,s.height/2),ch);
    canvas.drawLine(Offset(s.width/2,s.height/2-15),Offset(s.width/2,s.height/2+15),ch);
  }
  @override
  bool shouldRepaint(_ScanPainter old) => old.t != t || old.front != front;
}

// ─── Section Card ─────────────────────────────────────────────────────────────
Widget _card({required Widget child, EdgeInsets? margin}) => Container(
  margin: margin ?? const EdgeInsets.fromLTRB(16,0,16,12),
  padding: const EdgeInsets.all(16),
  decoration: BoxDecoration(
    color: const Color(0xCC161B16), // rgba(22,27,22,0.8)
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: C.primary.withValues(alpha: 0.18)),
  ),
  child: child,
);

Widget _sectionLabel(String text) => Padding(
  padding: const EdgeInsets.only(bottom: 10),
  child: Text(text, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: C.primary, letterSpacing: 0.6)),
);

// ─── Home Screen ──────────────────────────────────────────────────────────────
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final home = context.watch<HomeProvider>();
    final mood = home.mood;
    final md   = HomeProvider.moodData[mood]!;
    final hex  = md['hex']!;
    final moodColor = Color(int.parse('0xFF$hex'));

    final quickActions = [
      {'icon': Icons.bookmark_rounded,      'label': 'Save Clip',  'color': C.primary, 'onTap': home.saveClip},
      {'icon': Icons.camera_alt_rounded,    'label': 'Snapshot',   'color': C.blue,    'onTap': home.takeSnapshot},
      {'icon': Icons.location_on_rounded,   'label': 'Find Car',   'color': C.amber,   'onTap': home.findCar},
      {'icon': home.muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
        'label': home.muted ? 'Unmute' : 'Mute',    'color': Colors.grey, 'onTap': home.toggleMute},
    ];

    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Good Morning' : hour < 17 ? 'Good Afternoon' : 'Good Evening';

    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
        child: ListView(children: [
          // ── Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16,14,16,10),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('🐶 $greeting, Boss', style: GoogleFonts.poppins(fontSize:11,color:C.primary,fontWeight:FontWeight.w500,letterSpacing:0.04)),
                const SizedBox(height:2),
                Text('PupCam is Watching 👀', style: GoogleFonts.poppins(fontSize:18,fontWeight:FontWeight.w700,color:Colors.white)),
              ])),
              Container(
                width:38,height:38,
                decoration: BoxDecoration(
                  color: C.fillGreen, borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: C.border),
                ),
                child: const Icon(Icons.shield_rounded, color: C.primary, size: 18),
              ),
            ]),
          ),

          // ── Status badges
          SizedBox(height:34, child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal:16),
            children: [
              for (final b in [
                {'icon': Icons.videocam_rounded, 'label': 'PupCam', 'color': C.primary},
                {'icon': Icons.satellite_rounded,'label': 'GPS',    'color': C.primary},
                {'icon': Icons.wifi_rounded,     'label': 'Wi-Fi',  'color': C.primary},
                {'icon': Icons.storage_rounded,  'label': '21GB',   'color': C.primary},
              ])
                Container(
                  margin: const EdgeInsets.only(right:8),
                  padding: const EdgeInsets.symmetric(horizontal:10,vertical:6),
                  decoration: BoxDecoration(
                    color: C.fillGreen,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: C.border),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(b['icon'] as IconData, size:12, color: b['color'] as Color),
                    const SizedBox(width:5),
                    Text(b['label'] as String, style: GoogleFonts.poppins(fontSize:10, color: b['color'] as Color)),
                  ]),
                ),
            ],
          )),
          const SizedBox(height: 14),

          // ── Camera feed
          const _CameraSection(),
          const SizedBox(height: 14),

          // ── Pup Mood + Safety Score
          _card(child: Row(children: [
            // Pup mood
            Expanded(child: Column(children: [
              _sectionLabel('🐶 PUP STATUS'),
              SizedBox(width:64,height:64, child: CustomPaint(
                  painter: _PupMoodPainter(mood))),
              const SizedBox(height:6),
              Text(md['label']!, style: GoogleFonts.poppins(fontSize:11,fontWeight:FontWeight.w600,color:moodColor), textAlign: TextAlign.center),
              Text(md['desc']!, style: GoogleFonts.poppins(fontSize:9,color:C.textMute), textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Row(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 6, height: 6, decoration: BoxDecoration(shape: BoxShape.circle, color: C.primary,
                    boxShadow: [BoxShadow(color: C.primary.withValues(alpha: 0.6), blurRadius: 4)])),
                const SizedBox(width: 5),
                Text('GPS Connected', style: GoogleFonts.poppins(fontSize: 9, color: C.textMute)),
              ]),
            ])),
            Container(width:1, height:70, color: C.border),
            // Safety ring
            Expanded(child: Column(children: [
              _sectionLabel('🛡️ SAFETY SCORE'),
              const SafetyRing(score: 93, size: 64),
              const SizedBox(height:8),
              Text('Excellent driving', style: GoogleFonts.poppins(fontSize:9,color:Colors.white.withValues(alpha: 0.5))),
              const SizedBox(height:6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: C.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: C.primary.withValues(alpha: 0.3)),
                ),
                child: Text('Top 8%', style: GoogleFonts.poppins(fontSize:9,fontWeight:FontWeight.w600,color:C.primary)),
              ),
            ])),
          ])),

          // ── Quick actions
          _card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _sectionLabel('⚡ QUICK ACTIONS'),
            Row(children: quickActions.map((a) => Expanded(child: GestureDetector(
              onTap: a['onTap'] as Function(),
              child: Column(children: [
                Container(
                  width:40,height:40,
                  decoration: BoxDecoration(
                    color: (a['color'] as Color).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: (a['color'] as Color).withValues(alpha: 0.25)),
                  ),
                  child: Icon(a['icon'] as IconData, size:18, color: a['color'] as Color),
                ),
                const SizedBox(height:5),
                Text(a['label'] as String, style: GoogleFonts.poppins(fontSize:8.5,color:C.textSec), textAlign:TextAlign.center),
              ]),
            ))).toList()),
          ])),

          // ── Drive stats
          _card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text("📊 TODAY'S DRIVE", style: GoogleFonts.poppins(fontSize:11,fontWeight:FontWeight.w600,color:C.primary,letterSpacing:0.6)),
              Row(mainAxisSize: MainAxisSize.min, children: [
                Text('Details', style: GoogleFonts.poppins(fontSize:11,color:Colors.white.withValues(alpha: 0.35))),
                Icon(Icons.chevron_right_rounded, size: 14, color: Colors.white.withValues(alpha: 0.35)),
              ]),
            ]),
            const SizedBox(height:10),
            Row(children: [
              for (final s in [
                {'icon': Icons.trending_up_rounded, 'v':'32 km',   'l':'Distance', 'c': C.primary},
                {'icon': Icons.access_time_rounded, 'v':'1h 15m',  'l':'Duration', 'c': C.blue},
                {'icon': Icons.warning_amber_rounded,'v':'0',      'l':'Alerts',   'c': C.primary},
                {'icon': Icons.bolt_rounded,         'v':'68 km/h','l':'Max Speed','c': C.amber},
              ])
                Expanded(child: Column(children: [
                  Icon(s['icon'] as IconData, size: 16, color: s['c'] as Color),
                  const SizedBox(height:5),
                  Text(s['v'] as String, style: GoogleFonts.poppins(fontSize:13,fontWeight:FontWeight.w700,color:Colors.white)),
                  const SizedBox(height:2),
                  Text(s['l'] as String, style: GoogleFonts.poppins(fontSize:8,color:Colors.white.withValues(alpha: 0.35))),
                ])),
            ]),
          ])),

          // ── Driver status
          _card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _sectionLabel('🚘 DRIVER STATUS'),
            Row(children: [
              for (final item in [
                {'icon': '😊', 'v':'Attentive', 'l':'Alertness'},
                {'icon': '📵', 'v':'None', 'l':'Phone Usage'},
                {'icon': '👁️', 'v':'None', 'l':'Drowsiness'},
              ])
                Expanded(child: Column(children: [
                  Text(item['icon']!, style: const TextStyle(fontSize: 24)),
                  const SizedBox(height:4),
                  Text(item['v']!, style: GoogleFonts.poppins(fontSize:11,fontWeight:FontWeight.w600,color:C.primary)),
                  Text(item['l']!, style: GoogleFonts.poppins(fontSize:9,color:Colors.white.withValues(alpha: 0.35))),
                ])),
            ]),
          ])),

          // ── Recent events (timeline)
          _card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _sectionLabel('📅 RECENT EVENTS'),
            Stack(children: [
              Positioned(left: 15, top: 6, bottom: 6, child: Container(width: 1, color: C.primary.withValues(alpha: 0.2))),
              Column(children: [
                for (final e in [
                  {'icon': '✅', 'label': 'Smooth departure', 'time': '7:02 AM'},
                  {'icon': '📹', 'label': 'Clip auto-saved', 'time': '8:15 AM'},
                  {'icon': '🚗', 'label': 'Parking recorded', 'time': '9:40 AM'},
                ])
                  Padding(padding: const EdgeInsets.only(bottom: 16), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(
                      width: 32, height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: C.primary.withValues(alpha: 0.12),
                        border: Border.all(color: C.primary.withValues(alpha: 0.3)),
                      ),
                      alignment: Alignment.center,
                      child: Text(e['icon']!, style: const TextStyle(fontSize: 14)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(e['label']!, style: GoogleFonts.poppins(fontSize:13,fontWeight:FontWeight.w500,color:Colors.white)),
                      const SizedBox(height: 2),
                      Text(e['time']!, style: GoogleFonts.poppins(fontSize:11,color:Colors.white.withValues(alpha: 0.35))),
                    ])),
                  ])),
              ]),
            ]),
          ])),

          // ── Smart Tip
          Container(
            margin: const EdgeInsets.fromLTRB(16,0,16,12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: C.amber.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: C.amber.withValues(alpha: 0.2)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('💡 SMART TIP', style: GoogleFonts.poppins(fontSize:11,fontWeight:FontWeight.w600,color:C.amber,letterSpacing:0.6)),
              const SizedBox(height: 10),
              Text('You drove smoothly today — no harsh braking or sharp turns. Keep it up for a perfect 100!',
                  style: GoogleFonts.poppins(fontSize:13,color:Colors.white,height:1.4)),
            ]),
          ),

          const SizedBox(height: 12),
        ]),
      ),
    );
  }
}