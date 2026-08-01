import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_mjpeg/flutter_mjpeg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../config/camera_config.dart';
import '../models/live_state.dart';
import '../providers/alerts_provider.dart';
import '../providers/home_provider.dart';
import '../providers/live_state_provider.dart';
import '../theme.dart';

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
      case PupMood.alert:
        headColor = const Color(0xFFC8943C);
        mouthPts = const [Offset(42,63), Offset(50,68), Offset(58,63)]; // alert O-ish
        earTilt = -0.1; blush = true; sleepyLids = false; angryBrow = false;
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
      case PupMood.tired:
        headColor = const Color(0xFFA07030);
        mouthPts = const [Offset(45,66), Offset(50,68), Offset(55,66)];
        earTilt = -0.12; blush = false; sleepyLids = true; angryBrow = false;
        break;
      case PupMood.distracted:
        headColor = const Color(0xFFB84030);
        mouthPts = const [Offset(40,66), Offset(50,64), Offset(60,66)];
        earTilt = 0.08; blush = false; sleepyLids = false; angryBrow = false;
        break;
      case PupMood.offline:
        headColor = const Color(0xFF7D7D7D);
        mouthPts = const [Offset(44,66), Offset(50,66), Offset(56,66)];
        earTilt = 0; blush = false; sleepyLids = true; angryBrow = false;
        break;
      case PupMood.noDriver:
        headColor = const Color(0xFF7D7D7D);
        mouthPts = const [Offset(44,66), Offset(50,66), Offset(56,66)];
        earTilt = 0; blush = false; sleepyLids = true; angryBrow = false;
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

// ─── Camera Preview Card ─────────────────────────────────────────────────────
class _CameraFeed extends StatelessWidget {
  final bool front;
  const _CameraFeed({required this.front});

  @override
  Widget build(BuildContext context) {
    final accent = front ? C.primary : C.blue;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.25)),
      ),
      clipBehavior: Clip.antiAlias,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: const AspectRatio(
          aspectRatio: 16 / 9,
          child: Mjpeg(
            isLive: true,
            stream: CameraConfig.streamUrl,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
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

String _safetyLabel(int score) {
  if (score >= 90) return 'Excellent driving';
  if (score >= 75) return 'Good driving';
  if (score >= 60) return 'Needs attention';
  if (score >= 40) return 'Risky driving';
  return 'High risk';
}

Map<String, dynamic> _driverStatusSummary(LiveState state) {
  if (state.personCount == 0) {
    return {'icon': '😴', 'state': 'Offline', 'reason': 'Waiting for driver data'};
  }
  if (state.phoneDetected) {
    return {'icon': '📵', 'state': 'Distracted', 'reason': 'Using Phone'};
  }
  if (state.eyeClosed) {
    return {'icon': '👁️', 'state': 'Drowsy', 'reason': 'Eyes Closed'};
  }
  if (state.yawning) {
    return {'icon': '😴', 'state': 'Drowsy', 'reason': 'Yawning'};
  }
  return {'icon': '😊', 'state': 'Attentive', 'reason': 'Focused Driving'};
}

// ─── Home Screen ──────────────────────────────────────────────────────────────
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final home = context.watch<HomeProvider>();
    final live = context.watch<LiveStateProvider>();
    final alerts = context.watch<AlertsProvider>();

    final state = live.state ?? LiveState.initial();
    final isOffline = live.state == null || state.personCount == 0;
    final pupMood = isOffline ? PupMood.offline : PupMood.happy;
    final md = HomeProvider.moodData[pupMood]!;
    final hex = md['hex']!;
    final moodColor = Color(int.parse('0xFF$hex'));
    final driverSummary = _driverStatusSummary(state);
    final safetyScore = live.safetyScore;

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
                  painter: _PupMoodPainter(pupMood))),
              const SizedBox(height:6),
              Text(md['label']!, style: GoogleFonts.poppins(fontSize:11,fontWeight:FontWeight.w600,color:moodColor), textAlign: TextAlign.center),
              Text(md['desc']!, style: GoogleFonts.poppins(fontSize:9,color:C.textMute), textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Row(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 6, height: 6, decoration: BoxDecoration(shape: BoxShape.circle, color: isOffline ? Colors.grey : C.primary,
                    boxShadow: [BoxShadow(color: (isOffline ? Colors.grey : C.primary).withValues(alpha: 0.6), blurRadius: 4)])),
                const SizedBox(width: 5),
                Text(isOffline ? 'Offline' : 'Live', style: GoogleFonts.poppins(fontSize: 9, color: C.textMute)),
              ]),
            ])),
            Container(width:1, height:70, color: C.border),
            // Safety ring
            Expanded(child: Column(children: [
              _sectionLabel('🛡️ SAFETY SCORE'),
              SafetyRing(score: safetyScore, size: 64),
              const SizedBox(height:8),
              Text(_safetyLabel(safetyScore), style: GoogleFonts.poppins(fontSize:9,color:Colors.white.withValues(alpha: 0.5))),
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
              Text("📊 DRIVER DETAILS", style: GoogleFonts.poppins(fontSize:11,fontWeight:FontWeight.w600,color:C.primary,letterSpacing:0.6)),
              Row(mainAxisSize: MainAxisSize.min, children: [
                Text('Live', style: GoogleFonts.poppins(fontSize:11,color:Colors.white.withValues(alpha: 0.35))),
                Icon(Icons.chevron_right_rounded, size: 14, color: Colors.white.withValues(alpha: 0.35)),
              ]),
            ]),
            const SizedBox(height:10),
            Row(children: [
              for (final s in [
                {'icon': Icons.visibility_rounded, 'v':'${state.personCount}', 'l':'Objects Detected', 'c': C.primary},
                {'icon': Icons.phone_android_rounded, 'v': state.phoneDetected ? 'Detected' : 'Not Detected', 'l':'Phone', 'c': C.blue},
                {'icon': Icons.percent_rounded, 'v':'${state.phoneConfidence.round()}%', 'l':'Phone Confidence', 'c': C.amber},
                {'icon': Icons.slow_motion_video_rounded, 'v':'${state.fps.round()} FPS', 'l':'FPS', 'c': C.primary},
              ])
                Expanded(child: Column(children: [
                  Icon(s['icon'] as IconData, size: 16, color: s['c'] as Color),
                  const SizedBox(height:5),
                  if (s['l'] == 'Phone')
                    SizedBox(
                      width: 72,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.center,
                        child: Text(
                          s['v'] as String,
                          maxLines: 1,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            height: 1.1,
                          ),
                        ),
                      ),
                    )
                  else
                    Text(s['v'] as String, style: GoogleFonts.poppins(fontSize:13,fontWeight:FontWeight.w700,color:Colors.white), textAlign: TextAlign.center),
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
                {'icon': driverSummary['icon'], 'v': driverSummary['state'], 'l': 'Alertness'},
                {'icon': '📵', 'v': state.phoneDetected ? 'Detected' : 'None', 'l': 'Phone Usage'},
                {'icon': '👁️', 'v': state.eyeClosed || state.yawning ? 'Yes' : 'None', 'l': 'Drowsiness'},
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
            if (alerts.all.isEmpty)
              Text('No recent events', style: GoogleFonts.poppins(fontSize:12,color:Colors.white.withValues(alpha: 0.5)))
            else
              Stack(children: [
                Positioned(left: 15, top: 6, bottom: 6, child: Container(width: 1, color: C.primary.withValues(alpha: 0.2))),
                Column(children: [
                  for (final event in alerts.all.take(3))
                    Padding(padding: const EdgeInsets.only(bottom: 16), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Container(
                        width: 32, height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: C.primary.withValues(alpha: 0.12),
                          border: Border.all(color: C.primary.withValues(alpha: 0.3)),
                        ),
                        alignment: Alignment.center,
                        child: Text(event.icon, style: const TextStyle(fontSize: 14)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(event.title, style: GoogleFonts.poppins(fontSize:13,fontWeight:FontWeight.w500,color:Colors.white)),
                        const SizedBox(height: 2),
                        Text(event.time, style: GoogleFonts.poppins(fontSize:11,color:Colors.white.withValues(alpha: 0.35))),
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