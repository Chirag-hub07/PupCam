import 'dart:async';
import 'dart:math' as math;
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../theme.dart';
import '../providers/auth_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/alerts_provider.dart';
import 'edit_profile_screen.dart';

// ─── Reusable widgets ─────────────────────────────────────────────────────────

class _Ring extends StatelessWidget {
  final int score;
  final double size;
  const _Ring({required this.score, this.size = 64});
  @override
  Widget build(BuildContext context) {
    // Synchronized thresholds with Home Screen: 90/75
    final col = score >= 90
        ? C.primary
        : score >= 75
            ? C.amber
            : C.red;
    return SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _RingPainter(score, col),
          child: Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('$score',
                style: GoogleFonts.poppins(
                    fontSize: size * .22,
                    fontWeight: FontWeight.w700,
                    color: Colors.white)),
            Text('/100',
                style: GoogleFonts.poppins(fontSize: size * .11, color: col)),
          ])),
        ));
  }
}

class _RingPainter extends CustomPainter {
  final int s;
  final Color c;
  _RingPainter(this.s, this.c);
  @override
  void paint(Canvas cv, Size sz) {
    final ctr = Offset(sz.width / 2, sz.height / 2);
    final r = sz.width / 2 - 5;
    cv.drawCircle(
        ctr,
        r,
        Paint()
          ..color = Colors.white.withOpacity(0.08)
          ..strokeWidth = 5
          ..style = PaintingStyle.stroke);
    cv.drawArc(
        Rect.fromCircle(center: ctr, radius: r),
        -math.pi / 2,
        2 * math.pi * s / 100,
        false,
        Paint()
          ..color = c
          ..strokeWidth = 5
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(_RingPainter o) => o.s != s;
}

class _Toggle extends StatelessWidget {
  final bool on;
  final ValueChanged<bool> onChange;
  const _Toggle({required this.on, required this.onChange});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () => onChange(!on),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 44,
          height: 24,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: on ? C.primary : Colors.white.withOpacity(0.12),
            boxShadow: on
                ? [BoxShadow(color: C.primary.withOpacity(0.4), blurRadius: 8)]
                : [],
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 200),
            alignment: on ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 18,
              height: 18,
              margin: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                  color: Colors.white, shape: BoxShape.circle),
            ),
          ),
        ),
      );
}

Widget _sectionCard(
        {required String emoji,
        required String title,
        required List<Widget> children}) =>
    Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      decoration: BoxDecoration(
          color: C.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: C.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Row(children: [
              Text(emoji, style: const TextStyle(fontSize: 15)),
              const SizedBox(width: 8),
              Text(title,
                  style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: C.primary,
                      letterSpacing: .06)),
            ])),
        ...children,
        const SizedBox(height: 4),
      ]),
    );

Widget _settingsRow(
        {required IconData icon,
        required String label,
        String? sub,
        bool danger = false,
        required VoidCallback onTap}) =>
    InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Row(children: [
            Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: danger ? C.fillRed : C.fillGreen,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: danger ? C.borderRed : C.border),
                ),
                child: Icon(icon, size: 17, color: danger ? C.red : C.primary)),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(label,
                      style: GoogleFonts.poppins(
                          fontSize: 13, color: danger ? C.red : Colors.white)),
                  if (sub != null)
                    Text(sub,
                        style: GoogleFonts.poppins(
                            fontSize: 10, color: C.textMute),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                ])),
            Icon(Icons.chevron_right_rounded,
                size: 18, color: danger ? C.red.withOpacity(0.4) : C.textMute),
          ])),
    );

Widget _toggleRow(
        {required IconData icon,
        required String label,
        String? sub,
        required bool on,
        required ValueChanged<bool> onChange}) =>
    Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        child: Row(children: [
          Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                  color: C.fillGreen,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: C.border)),
              child: Icon(icon, size: 17, color: C.primary)),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(label,
                    style:
                        GoogleFonts.poppins(fontSize: 13, color: Colors.white)),
                if (sub != null)
                  Text(sub,
                      style:
                          GoogleFonts.poppins(fontSize: 10, color: C.textMute)),
              ])),
          _Toggle(on: on, onChange: onChange),
        ]));

// ─── Sheets ───────────────────────────────────────────────────────────────────

void _showPicker(BuildContext ctx, String title, List<String> options,
    String current, ValueChanged<String> onPick) {
  showModalBottomSheet(
    context: ctx,
    backgroundColor: C.surface,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2))),
          Text(title,
              style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
          const SizedBox(height: 16),
          ...options.map((o) {
            final active = o == current;
            return GestureDetector(
              onTap: () {
                onPick(o);
                Navigator.pop(ctx);
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: active ? C.fillGreen : C.fillWhite,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: active ? C.primary : C.border),
                ),
                child: Row(children: [
                  Text(o,
                      style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: active ? C.primary : Colors.white,
                          fontWeight:
                              active ? FontWeight.w600 : FontWeight.w400)),
                  const Spacer(),
                  if (active)
                    const Icon(Icons.check_rounded, color: C.primary, size: 18),
                ]),
              ),
            );
          }),
        ])),
  );
}

void _showInfoSheet(BuildContext ctx, String title, List<String> lines) {
  showModalBottomSheet(
    context: ctx,
    backgroundColor: C.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2))),
          Text(title,
              style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
          const SizedBox(height: 14),
          ...lines.map((l) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(l,
                  style: GoogleFonts.poppins(
                      fontSize: 12, color: C.textSec, height: 1.6)))),
          const SizedBox(height: 10),
          SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                    backgroundColor: C.primary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(vertical: 14)),
                child: Text('Got it',
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700, color: Colors.white)),
              )),
        ])),
  );
}

void _showChangePassword(BuildContext ctx) {
  final curCtrl = TextEditingController(),
      newCtrl = TextEditingController(),
      conCtrl = TextEditingController();
  bool show = false;
  String? err;
  showModalBottomSheet(
    context: ctx,
    backgroundColor: C.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => StatefulBuilder(
        builder: (c2, ss) => Padding(
              padding: EdgeInsets.fromLTRB(
                  20, 16, 20, MediaQuery.of(c2).viewInsets.bottom + 32),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                    width: 36,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2))),
                Text('Change Password',
                    style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white)),
                const SizedBox(height: 16),
                for (final e in [
                  {'label': 'Current Password', 'ctrl': curCtrl},
                  {'label': 'New Password', 'ctrl': newCtrl},
                  {'label': 'Confirm New Password', 'ctrl': conCtrl},
                ])
                  Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(e['label'] as String,
                                style: GoogleFonts.poppins(
                                    fontSize: 11, color: C.textSec)),
                            const SizedBox(height: 5),
                            TextField(
                                controller: e['ctrl'] as TextEditingController,
                                obscureText: !show,
                                style: GoogleFonts.poppins(
                                    fontSize: 13, color: Colors.white),
                                decoration: InputDecoration(
                                  suffixIcon: IconButton(
                                      icon: Icon(
                                          show
                                              ? Icons.visibility_off_rounded
                                              : Icons.visibility_rounded,
                                          size: 18,
                                          color: C.textMute),
                                      onPressed: () => ss(() => show = !show)),
                                )),
                          ])),
                if (err != null)
                  Text(err!,
                      style: GoogleFonts.poppins(fontSize: 11, color: C.red)),
                const SizedBox(height: 8),
                SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: C.primary,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          padding: const EdgeInsets.symmetric(vertical: 14)),
                      onPressed: () {
                        if (curCtrl.text.isEmpty ||
                            newCtrl.text.isEmpty ||
                            conCtrl.text.isEmpty) {
                          ss(() => err = 'Fill in all fields.');
                          return;
                        }
                        if (newCtrl.text.length < 6) {
                          ss(() => err = 'Min 6 characters.');
                          return;
                        }
                        if (newCtrl.text != conCtrl.text) {
                          ss(() => err = 'Passwords do not match.');
                          return;
                        }
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(content: Text('Password updated!')));
                      },
                      child: Text('Update Password',
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                              color: Colors.white)),
                    )),
              ]),
            )),
  );
}

void _showEditProfile(BuildContext ctx, {
  required String initialName,
  required String initialVehicleName,
  required String initialVehicleNumber,
}) {
  Navigator.of(ctx).push(
    MaterialPageRoute(
      builder: (_) => EditProfileScreen(
        initialName: initialName,
        initialVehicleName: initialVehicleName,
        initialVehicleNumber: initialVehicleNumber,
      ),
    ),
  );
}

void _showFeedback(BuildContext ctx, String title, String hint, String toast) {
  final ctrl = TextEditingController();
  showModalBottomSheet(
    context: ctx,
    backgroundColor: C.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => Padding(
      padding: EdgeInsets.fromLTRB(
          20, 16, 20, MediaQuery.of(ctx).viewInsets.bottom + 32),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: 36,
            height: 4,
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
                color: Colors.white24, borderRadius: BorderRadius.circular(2))),
        Text(title,
            style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colors.white)),
        const SizedBox(height: 14),
        TextField(
            controller: ctrl,
            maxLines: 5,
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
            decoration:
                InputDecoration(hintText: hint, alignLabelWithHint: true)),
        const SizedBox(height: 14),
        SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: C.primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(vertical: 14)),
              onPressed: () {
                if (ctrl.text.trim().isEmpty) return;
                Navigator.pop(ctx);
                ScaffoldMessenger.of(ctx)
                    .showSnackBar(SnackBar(content: Text(toast)));
              },
              child: Text('Submit',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700, color: Colors.white)),
            )),
      ]),
    ),
  );
}

void _showRateApp(BuildContext ctx) {
  int stars = 0;
  showModalBottomSheet(
    context: ctx,
    backgroundColor: C.surface,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => StatefulBuilder(
        builder: (c2, ss) => Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                    width: 36,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2))),
                Text('Rate PupCam',
                    style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white)),
                const SizedBox(height: 8),
                Text("How's your experience?",
                    style: GoogleFonts.poppins(fontSize: 12, color: C.textSec)),
                const SizedBox(height: 18),
                Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                        5,
                        (i) => GestureDetector(
                              onTap: () => ss(() => stars = i + 1),
                              child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 6),
                                  child: Icon(Icons.star_rounded,
                                      size: 40,
                                      color: i < stars
                                          ? C.goldLight
                                          : Colors.white.withOpacity(0.15))),
                            ))),
                const SizedBox(height: 20),
                SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor:
                              stars > 0 ? C.primary : Colors.white12,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          padding: const EdgeInsets.symmetric(vertical: 14)),
                      onPressed: stars == 0
                          ? null
                          : () {
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                                  content: Text(
                                      'Thanks for $stars star${stars > 1 ? "s" : ""}!')));
                            },
                      child: Text('Submit Rating',
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                              color: Colors.white)),
                    )),
              ]),
            )),
  );
}

void _showVehicleDetails(BuildContext ctx) {
  showModalBottomSheet(
    context: ctx,
    backgroundColor: C.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2))),
          Text('Vehicle Details',
              style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
          const SizedBox(height: 14),
          Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  color: C.fillGreen,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: C.border)),
              child: Row(children: [
                const Icon(Icons.directions_car_rounded,
                    color: C.primary, size: 24),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Honda City',
                      style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white)),
                  Text('DL01AB1234',
                      style:
                          GoogleFonts.poppins(fontSize: 11, color: C.textSec)),
                ]),
              ])),
          const SizedBox(height: 14),
          for (final r in [
            ['Camera Model', 'PupCam HD Mini'],
            ['Firmware', 'v1.0.3'],
            ['Storage', '18 / 32 GB'],
            ['Connected Since', 'Mar 12, 2026'],
            ['Last Sync', 'Just now'],
          ])
            Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(children: [
                  Text(r[0],
                      style:
                          GoogleFonts.poppins(fontSize: 12, color: C.textSec)),
                  const Spacer(),
                  Text(r[1],
                      style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white)),
                ])),
          const SizedBox(height: 8),
          SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon:
                    const Icon(Icons.link_off_rounded, color: C.red, size: 18),
                label: Text('Disconnect PupCam',
                    style: GoogleFonts.poppins(
                        color: C.red, fontWeight: FontWeight.w600)),
                style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: C.borderRed),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(vertical: 13)),
                onPressed: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(content: Text('PupCam disconnected.')));
                },
              )),
        ])),
  );
}

void _showDetailedStats(BuildContext ctx) {
  const weekly = [28.0, 41, 19, 35, 52, 12, 32];
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final maxV = weekly.reduce((a, b) => a > b ? a : b);
  showModalBottomSheet(
    context: ctx,
    backgroundColor: C.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => DraggableScrollableSheet(
      initialChildSize: .7,
      maxChildSize: .95,
      minChildSize: .5,
      expand: false,
      builder: (_, sc) => ListView(
          controller: sc,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
          children: [
            Center(
                child: Container(
                    width: 36,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2)))),
            Text('Detailed Statistics',
                style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white),
                textAlign: TextAlign.center),
            const SizedBox(height: 20),
            // Bar chart
            SizedBox(
                height: 110,
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(
                        7,
                        (i) => Expanded(
                                child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                  Container(
                                    height: (weekly[i] / maxV) * 80,
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 3),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [C.primary, C.priDark]),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(days[i],
                                      style: GoogleFonts.poppins(
                                          fontSize: 9, color: C.textMute)),
                                ]))))),
            const SizedBox(height: 20),
            for (final r in [
              ['Total Drive Time', '324 hours'],
              ['Average Speed', '42 km/h'],
              ['Maximum Speed', '118 km/h'],
              ['Avg Safety Score', '93 / 100'],
              ['Total Alerts', '12'],
              ['Harsh Braking Events', '4'],
              ['Longest Trip', '212 km'],
              ['Est. Fuel Saved', '38 L'],
            ])
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: C.border))),
                child: Row(children: [
                  Text(r[0],
                      style:
                          GoogleFonts.poppins(fontSize: 12, color: C.textSec)),
                  const Spacer(),
                  Text(r[1],
                      style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white)),
                ]),
              ),
          ]),
    ),
  );
}

// ─── Profile Screen ───────────────────────────────────────────────────────────
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  DatabaseReference? _profileRef;
  StreamSubscription<DatabaseEvent>? _profileSub;
  Map<String, dynamic> _profile = {};
  bool _isLoading = true;
  bool _hasLoadedOnce = false;
  String? _currentUid;

  @override
  void initState() {
    super.initState();
    _attachProfileListener();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final uid = fb.FirebaseAuth.instance.currentUser?.uid;
    if (_currentUid != uid) {
      _attachProfileListener();
    }
  }

  @override
  void dispose() {
    _profileSub?.cancel();
    super.dispose();
  }

  void _attachProfileListener() {
    final uid = fb.FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      _currentUid = null;
      _profileRef = null;
      _profileSub?.cancel();
      _profileSub = null;
      if (_isLoading || !_hasLoadedOnce) {
        _isLoading = false;
        _hasLoadedOnce = true;
        if (mounted) setState(() {});
      }
      return;
    }

    if (_currentUid == uid && _profileSub != null) {
      return;
    }

    _currentUid = uid;
    _profileSub?.cancel();
    _profileRef = FirebaseDatabase.instance.ref('aerofleet/users/$uid');
    _profileSub = _profileRef!.onValue.listen((event) {
      final raw = event.snapshot.value;
      final nextProfile = raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};

      final hasChanged = !_sameProfile(_profile, nextProfile);
      if (!hasChanged && _hasLoadedOnce) {
        return;
      }

      _profile = nextProfile;
      if (!_hasLoadedOnce) {
        _hasLoadedOnce = true;
        _isLoading = false;
      }

      if (mounted) {
        setState(() {});
      }
    }, onError: (_) {
      if (!_hasLoadedOnce) {
        _hasLoadedOnce = true;
        _isLoading = false;
      }
      if (mounted) {
        setState(() {});
      }
    });
  }

  bool _sameProfile(Map<String, dynamic> a, Map<String, dynamic> b) {
    if (a.length != b.length) {
      return false;
    }
    for (final entry in a.entries) {
      if (!b.containsKey(entry.key) || b[entry.key] != entry.value) {
        return false;
      }
    }
    return true;
  }

  void _confirmLogout(BuildContext ctx) {
    showDialog(
        context: ctx,
        builder: (_) => AlertDialog(
              backgroundColor: C.surface,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              title: Text('Logout?',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700, color: Colors.white)),
              content: Text('Are you sure you want to logout from PupCam?',
                  style: GoogleFonts.poppins(color: C.textSec, fontSize: 13)),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text('Cancel',
                        style: GoogleFonts.poppins(color: C.textSec))),
                TextButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      ctx.read<AuthProvider>().logout();
                    },
                    child: Text('Logout',
                        style: GoogleFonts.poppins(
                            color: C.red, fontWeight: FontWeight.w700))),
              ],
            ));
  }

  void _confirmFormat(BuildContext ctx) {
    showDialog(
        context: ctx,
        builder: (_) => AlertDialog(
              backgroundColor: C.surface,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              title: Text('Format SD Card?',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700, color: Colors.white)),
              content: Text(
                  'This will permanently delete ALL recordings. This cannot be undone.',
                  style: GoogleFonts.poppins(color: C.textSec, fontSize: 13)),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text('Cancel',
                        style: GoogleFonts.poppins(color: C.textSec))),
                TextButton(
                    onPressed: () {
                      ctx.read<ProfileProvider>().formatStorage();
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
                          content: Text('SD card formatted. 32 GB free.')));
                    },
                    child: Text('Format',
                        style: GoogleFonts.poppins(
                            color: C.red, fontWeight: FontWeight.w700))),
              ],
            ));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ProfileProvider>();
    final user = fb.FirebaseAuth.instance.currentUser;
    final uid = user?.uid ?? '';

    final used = p.usedStorageGb;
    final total = ProfileProvider.totalStorageGb;
    final pct = used / total;
    final storageColor = pct > .8
        ? C.red
        : pct > .6
            ? C.amber
            : C.primary;

    final achievements = [
      {
        'e': '🚗',
        'name': 'First Ride',
        'desc': 'First trip completed',
        'done': true,
      },
      {
        'e': '🥈',
        'name': 'Safe Driver',
        'desc': 'Score above 90',
        'done': true,
      },
      {'e': '🏆', 'name': 'Road Master', 'desc': '100+ trips', 'done': true},
      {'e': '🌙', 'name': 'Night Owl', 'desc': '20 night trips', 'done': false},
      {
        'e': '⭐',
        'name': 'Zero Alerts',
        'desc': '30 days no alerts',
        'done': false,
      },
      {
        'e': '🔥',
        'name': 'Road Warrior',
        'desc': '5000+ km driven',
        'done': true,
      },
    ];

    final dbName = (_profile['name'] ?? '').toString().trim();
    final dbEmail = (_profile['email'] ?? '').toString().trim();
    final dbVehicleName = (_profile['vehicleName'] ?? '').toString().trim();
    final dbVehicleNumber = (_profile['vehicleNumber'] ?? '').toString().trim();

    final googleDisplayName = user?.displayName?.trim();
    final googleEmail = user?.email?.trim();

    final displayName = user?.providerData.any(
                (provider) => provider.providerId == 'google.com') == true
            ? (googleDisplayName?.isNotEmpty == true
                ? googleDisplayName!
                : (dbName.isNotEmpty ? dbName : 'Driver'))
            : (dbName.isNotEmpty
                ? dbName
                : (user?.displayName?.trim().isNotEmpty == true
                    ? user!.displayName!
                    : 'Driver'));

    final displayEmail = user?.providerData.any(
                (provider) => provider.providerId == 'google.com') == true
            ? (googleEmail?.isNotEmpty == true
                ? googleEmail!
                : (dbEmail.isNotEmpty ? dbEmail : 'No email available'))
            : (dbEmail.isNotEmpty
                ? dbEmail
                : (user?.email?.trim().isNotEmpty == true
                    ? user!.email!
                    : 'No email available'));

    final safetyScore = () {
      final value = _profile['safetyScore'];
      if (value is int) return value;
      if (value is num) return value.toInt();
      final parsed = int.tryParse(value?.toString() ?? '');
      return parsed ?? 100;
    }();

    final vehicleName = dbVehicleName.isNotEmpty ? dbVehicleName : 'Not Added';
    final vehicleNumber = dbVehicleNumber.isNotEmpty ? dbVehicleNumber : 'Not Added';
    final initials = displayName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();

    if (_isLoading && uid.isNotEmpty) {
      return Scaffold(
        backgroundColor: C.bg,
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: C.primary),
              SizedBox(height: 14),
              Text('Loading profile...', style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
      );
    }

    if (uid.isEmpty) {
      return Scaffold(
        backgroundColor: C.bg,
        body: const Center(
          child: Text('Please sign in to view your profile.', style: TextStyle(color: Colors.white)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
        child: ListView(
          children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [C.primary.withOpacity(0.08), Colors.transparent],
                    ),
                  ),
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Container(
                            width: 88,
                            height: 88,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFF2E7D32), C.primary],
                              ),
                              border: Border.all(
                                color: C.primary.withOpacity(0.4),
                                width: 3,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: C.primary.withOpacity(0.25),
                                  blurRadius: 24,
                                )
                              ],
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              initials.isNotEmpty ? initials : 'D',
                              style: GoogleFonts.poppins(
                                fontSize: 34,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _showEditProfile(
                              context,
                              initialName: displayName,
                              initialVehicleName: vehicleName,
                              initialVehicleNumber: vehicleNumber,
                            ),
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: C.primary,
                                shape: BoxShape.circle,
                                border: Border.all(color: C.bg, width: 2),
                              ),
                              child: const Icon(
                                Icons.camera_alt_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        displayName,
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        displayEmail,
                        style: GoogleFonts.poppins(fontSize: 12, color: C.textSec),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                        decoration: BoxDecoration(
                          color: C.goldLight.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: C.goldLight.withOpacity(0.3)),
                        ),
                        child: Text(
                          '🏆 ${safetyScore >= 90 ? 'Safe Driver' : 'Driver'}',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: C.goldLight,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.edit_rounded, size: 16, color: C.primary),
                        label: Text(
                          'Edit Profile',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: C.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: C.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => _showEditProfile(
                          context,
                          initialName: displayName,
                          initialVehicleName: vehicleName,
                          initialVehicleNumber: vehicleNumber,
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Quick stats
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: C.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: C.border),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            _Ring(score: safetyScore.clamp(0, 100), size: 64),
                            const SizedBox(height: 6),
                            Text(
                              safetyScore >= 90
                                  ? 'Excellent'
                                  : (safetyScore >= 75 ? 'Good' : 'Watch'),
                              style: GoogleFonts.poppins(
                                fontSize: 9,
                                color: C.textMute,
                              ),
                            )
                          ],
                        ),
                      ),
                      Container(width: 1, height: 60, color: C.border),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.directions_car_rounded,
                                color: C.blue, size: 24),
                            const SizedBox(height: 4),
                            Text(
                              '146',
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'Total Trips',
                              style: GoogleFonts.poppins(fontSize: 9, color: C.textMute),
                            ),
                          ],
                        ),
                      ),
                      Container(width: 1, height: 60, color: C.border),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.location_on_rounded,
                                color: C.primary, size: 24),
                            const SizedBox(height: 4),
                            Text(
                              '5,210',
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'km driven',
                              style: GoogleFonts.poppins(fontSize: 9, color: C.textMute),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Vehicle
                GestureDetector(
                  onTap: () => _showVehicleDetails(context),
                  child: _sectionCard(
                    emoji: '🚗',
                    title: 'MY VEHICLE',
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                        child: Row(
                          children: [
                            Container(
                              width: 56,
                              height: 40,
                              decoration: BoxDecoration(
                                color: C.fillGreen,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: C.border),
                              ),
                              child: const Icon(Icons.directions_car_rounded,
                                  color: C.primary, size: 24),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    vehicleName,
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Text(
                                    vehicleNumber,
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: C.textSec,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Container(
                                        width: 7,
                                        height: 7,
                                        margin: const EdgeInsets.only(right: 5),
                                        decoration: const BoxDecoration(
                                          color: C.primary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      Text(
                                        'PupCam Connected',
                                        style: GoogleFonts.poppins(
                                          fontSize: 10,
                                          color: C.primary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded,
                                color: C.textMute, size: 20),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Driving stats
                _sectionCard(
                  emoji: '📊',
                  title: 'DRIVING STATISTICS',
                  children: [
                    for (final r in [
                      [Icons.access_time_rounded, 'Total Drive Time', '324 hours', C.blue],
                      [Icons.trending_up_rounded, 'Average Speed', '42 km/h', C.primary],
                      [Icons.bolt_rounded, 'Maximum Speed', '118 km/h', C.orange],
                      [Icons.shield_rounded, 'Avg Safety Score', '93/100', C.primary],
                      [Icons.notifications_rounded, 'Total Alerts', '12', C.amber],
                    ])
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                        child: Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: (r[3] as Color).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: (r[3] as Color).withOpacity(0.2),
                                ),
                              ),
                              child: Icon(r[0] as IconData, size: 16, color: r[3] as Color),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              r[1] as String,
                              style: GoogleFonts.poppins(fontSize: 12, color: C.textSec),
                            ),
                            const Spacer(),
                            Text(
                              r[2] as String,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                      child: GestureDetector(
                        onTap: () => _showDetailedStats(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: C.fillGreen,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: C.border),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.bar_chart_rounded,
                                  color: C.primary, size: 18),
                              const SizedBox(width: 8),
                              Text(
                                'View Detailed Statistics',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: C.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.chevron_right_rounded,
                                  color: C.primary, size: 16),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                // ── Achievements
                _sectionCard(
                  emoji: '🏆',
                  title: 'ACHIEVEMENTS',
                  children: [
                    SizedBox(
                      height: 140,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        children: achievements
                            .map(
                              (a) => Container(
                                width: 96,
                                margin: const EdgeInsets.only(right: 10),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: (a['done'] as bool) ? C.fillGreen : C.fillWhite,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: (a['done'] as bool)
                                        ? C.border
                                        : Colors.white.withOpacity(0.06),
                                  ),
                                ),
                                child: Opacity(
                                  opacity: (a['done'] as bool) ? 1 : .4,
                                  child: Column(
                                    children: [
                                      Text(a['e'] as String,
                                          style: const TextStyle(fontSize: 26)),
                                      const SizedBox(height: 5),
                                      Text(
                                        a['name'] as String,
                                        style: GoogleFonts.poppins(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        a['desc'] as String,
                                        style: GoogleFonts.poppins(
                                          fontSize: 8,
                                          color: C.textMute,
                                        ),
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                      ),
                                      if (a['done'] as bool) ...[
                                        const SizedBox(height: 4),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: C.fillGreen,
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(color: C.border),
                                          ),
                                          child: Text(
                                            'Earned',
                                            style: GoogleFonts.poppins(
                                              fontSize: 7,
                                              color: C.primary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ],
                ),

                // ── Camera & Recording settings
                _sectionCard(
                  emoji: '📹',
                  title: 'CAMERA & RECORDING',
                  children: [
                    _settingsRow(
                      icon: Icons.videocam_rounded,
                      label: 'Resolution',
                      sub: p.resolution,
                      onTap: () => _showPicker(
                        context,
                        'Resolution',
                        ['720p HD', '1080p Full HD', '4K Ultra HD'],
                        p.resolution,
                        (v) => p.set('resolution', v),
                      ),
                    ),
                    _settingsRow(
                      icon: Icons.timer_rounded,
                      label: 'Recording Duration',
                      sub: p.clipDuration,
                      onTap: () => _showPicker(
                        context,
                        'Recording Duration',
                        ['1 min per clip', '3 min per clip', '5 min per clip', '10 min per clip'],
                        p.clipDuration,
                        (v) => p.set('clipDuration', v),
                      ),
                    ),
                    _toggleRow(
                      icon: Icons.mic_rounded,
                      label: 'Audio Recording',
                      sub: p.audioRecording ? 'Enabled' : 'Disabled',
                      on: p.audioRecording,
                      onChange: (v) => p.set('audioRecording', v),
                    ),
                  ],
                ),

                // ── Alerts settings
                _sectionCard(
                  emoji: '🔔',
                  title: 'ALERTS & NOTIFICATIONS',
                  children: [
                    _settingsRow(
                      icon: Icons.speed_rounded,
                      label: 'Overspeed Alert',
                      sub: p.overspeedLimit,
                      onTap: () => _showPicker(
                        context,
                        'Overspeed Threshold',
                        ['Above 60 km/h', 'Above 80 km/h', 'Above 100 km/h', 'Above 120 km/h'],
                        p.overspeedLimit,
                        (v) => p.set('overspeedLimit', v),
                      ),
                    ),
                    _toggleRow(
                      icon: Icons.warning_amber_rounded,
                      label: 'Drowsiness Alerts',
                      sub: p.drowsinessAlerts ? 'Real-time' : 'Off',
                      on: p.drowsinessAlerts,
                      onChange: (v) => p.set('drowsinessAlerts', v),
                    ),
                  ],
                ),

                // ── Voice & Interaction
                _sectionCard(
                  emoji: '🎤',
                  title: 'VOICE & INTERACTION',
                  children: [
                    _toggleRow(
                      icon: Icons.mic_rounded,
                      label: 'Voice Commands',
                      sub: p.voiceCommands ? '"Pup, save clip"' : 'Disabled',
                      on: p.voiceCommands,
                      onChange: (v) => p.set('voiceCommands', v),
                    ),
                    _toggleRow(
                      icon: Icons.lightbulb_rounded,
                      label: 'LED Effects',
                      sub: p.ledEffects ? 'Enabled' : 'Disabled',
                      on: p.ledEffects,
                      onChange: (v) => p.set('ledEffects', v),
                    ),
                  ],
                ),

                // ── Appearance
                _sectionCard(
                  emoji: '🎨',
                  title: 'APPEARANCE',
                  children: [
                    _settingsRow(
                      icon: Icons.palette_rounded,
                      label: 'Theme',
                      sub: p.theme,
                      onTap: () => _showPicker(
                        context,
                        'Theme',
                        ['Dark Green', 'Midnight Blue', 'Charcoal Gold'],
                        p.theme,
                        (v) => p.set('theme', v),
                      ),
                    ),
                    _settingsRow(
                      icon: Icons.language_rounded,
                      label: 'Language',
                      sub: p.language,
                      onTap: () => _showPicker(
                        context,
                        'Language',
                        ['English', 'Hindi', 'Spanish'],
                        p.language,
                        (v) => p.set('language', v),
                      ),
                    ),
                  ],
                ),

                // ── Privacy & Security
                _sectionCard(
                  emoji: '🔒',
                  title: 'PRIVACY & SECURITY',
                  children: [
                    _toggleRow(
                      icon: Icons.lock_rounded,
                      label: 'App Lock',
                      sub: p.appLock ? 'Fingerprint enabled' : 'Disabled',
                      on: p.appLock,
                      onChange: (v) => p.set('appLock', v),
                    ),
                    _settingsRow(
                      icon: Icons.vpn_key_rounded,
                      label: 'Change Password',
                      sub: '••••••••',
                      onTap: () => _showChangePassword(context),
                    ),
                  ],
                ),

                // ── Notification Preferences
                _sectionCard(
                  emoji: '🔔',
                  title: 'NOTIFICATION PREFERENCES',
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                      child: Column(
                        children: [
                          for (final n in [
                            {
                              'label': 'Drowsiness Alerts',
                              'sub': 'Alert when eyes close',
                              'field': 'drowsinessAlerts',
                              'val': p.drowsinessAlerts,
                            },
                            {
                              'label': 'Phone Usage Alerts',
                              'sub': 'Detect phone in hand',
                              'field': 'phoneUsageAlerts',
                              'val': p.phoneUsageAlerts,
                            },
                            {
                              'label': 'Overspeed Alerts',
                              'sub': 'Above 80 km/h',
                              'field': 'overspeedAlertsOn',
                              'val': p.overspeedAlertsOn,
                            },
                            {
                              'label': 'Push Notifications',
                              'sub': 'All app alerts',
                              'field': 'pushNotifications',
                              'val': p.pushNotifications,
                            },
                          ])
                            Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          n['label'] as String,
                                          style: GoogleFonts.poppins(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          n['sub'] as String,
                                          style: GoogleFonts.poppins(
                                            fontSize: 10,
                                            color: C.textMute,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  _Toggle(
                                    on: n['val'] as bool,
                                    onChange: (v) => p.set(n['field'] as String, v),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),

                // ── Storage
                _sectionCard(
                  emoji: '💾',
                  title: 'STORAGE',
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                '$used GB used',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '$total GB total',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: C.textMute,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: pct,
                              minHeight: 10,
                              backgroundColor: Colors.white.withOpacity(0.08),
                              valueColor: AlwaysStoppedAnimation(storageColor),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${total - used} GB free',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: C.textMute,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: const BoxDecoration(
                              border: Border(bottom: BorderSide(color: C.border)),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Auto Delete Old Clips',
                                        style: GoogleFonts.poppins(
                                          fontSize: 13,
                                          color: Colors.white,
                                        ),
                                      ),
                                      Text(
                                        'Delete clips older than 30 days',
                                        style: GoogleFonts.poppins(
                                          fontSize: 10,
                                          color: C.textMute,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                _Toggle(
                                  on: p.autoDeleteOldClips,
                                  onChange: (v) => p.set('autoDeleteOldClips', v),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Exporting clips to Downloads...'),
                                    ),
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 11),
                                    decoration: BoxDecoration(
                                      color: C.fillGreen,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: C.border),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.download_rounded,
                                            color: C.primary, size: 17),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Export',
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            color: C.primary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => _confirmFormat(context),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 11),
                                    decoration: BoxDecoration(
                                      color: C.fillRed,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: C.borderRed),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.delete_forever_rounded,
                                            color: C.red, size: 17),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Format SD',
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            color: C.red,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // ── Help & Support
                _sectionCard(
                  emoji: '❓',
                  title: 'HELP & SUPPORT',
                  children: [
                    _settingsRow(
                      icon: Icons.help_outline_rounded,
                      label: 'FAQ',
                      onTap: () => _showInfoSheet(context, 'FAQ', [
                        'Q: How do I save a clip?\nSay "Pup, save clip" or tap Save Clip on the Home screen.',
                        'Q: Why is my safety score dropping?\nHarsh braking, overspeeding, and sharp turns lower your score.',
                        'Q: Can I export recordings?\nYes — use Export in the Storage section above.',
                      ]),
                    ),
                    _settingsRow(
                      icon: Icons.menu_book_rounded,
                      label: 'User Guide',
                      onTap: () => _showInfoSheet(context, 'User Guide', [
                        '1. Mount your PupCam behind the rearview mirror.',
                        '2. Enable GPS & Wi-Fi for live tracking and clip sync.',
                        '3. Customize alerts and recording quality in Settings.',
                        '4. Review trips and recordings from the bottom nav.',
                      ]),
                    ),
                    _settingsRow(
                      icon: Icons.headset_mic_rounded,
                      label: 'Contact Support',
                      onTap: () => _showInfoSheet(context, 'Contact Support', [
                        'Email: support@pupcam.app',
                        'Phone: +91 1800 123 4567  (9am–9pm IST)',
                        'Average response time: under 4 hours.',
                      ]),
                    ),
                    _settingsRow(
                      icon: Icons.bug_report_rounded,
                      label: 'Report a Bug',
                      onTap: () => _showFeedback(
                        context,
                        'Report a Bug',
                        'Describe what went wrong...',
                        'Bug report submitted!',
                      ),
                    ),
                    _settingsRow(
                      icon: Icons.star_rounded,
                      label: 'Feedback',
                      onTap: () => _showFeedback(
                        context,
                        'Send Feedback',
                        'Tell us what you think...',
                        'Feedback submitted, thank you!',
                      ),
                    ),
                    _settingsRow(
                      icon: Icons.star_border_rounded,
                      label: 'Rate App',
                      onTap: () => _showRateApp(context),
                    ),
                  ],
                ),

                // ── About
                _sectionCard(
                  emoji: 'ℹ️',
                  title: 'ABOUT',
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                      child: Column(
                        children: [
                          for (final r in [
                            ['App Version', 'PupCam v1.0'],
                            ['Firmware', '1.0.3'],
                          ])
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  Text(
                                    r[0],
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: C.textSec,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    r[1],
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          const SizedBox(height: 6),
                          Row(
                            children: ['Terms & Conditions', 'Privacy Policy', 'Licenses']
                                .map(
                                  (lbl) => Expanded(
                                    child: GestureDetector(
                                      onTap: () => _showInfoSheet(
                                        context,
                                        lbl,
                                        ['Content for $lbl will appear here.'],
                                      ),
                                      child: Text(
                                        lbl,
                                        style: GoogleFonts.poppins(
                                          fontSize: 10,
                                          color: C.primary,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // ── Logout
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: GestureDetector(
                    onTap: () => _confirmLogout(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: C.fillRed,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: C.borderRed),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.logout_rounded, color: C.red, size: 20),
                          const SizedBox(width: 10),
                          Text(
                            '🚪 Logout',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: C.red,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Text(
                      'PupCam · Drive Safe, Stay Protected',
                      style: GoogleFonts.poppins(fontSize: 10, color: C.textMute),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
  }
}
