import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../theme.dart';
import '../providers/auth_provider.dart';

// ─── Animated Road Background ─────────────────────────────────────────────────
class _RoadPainter extends CustomPainter {
  final double t;
  _RoadPainter(this.t);

  @override
  void paint(Canvas canvas, Size s) {
    final bg = Paint()..color = const Color(0xFF0D1A0F);
    canvas.drawRect(Rect.fromLTWH(0, 0, s.width, s.height), bg);

    // Road
    final road = Paint()..color = const Color(0xFF141E14);
    final rw = s.width * 0.55;
    canvas.drawRect(Rect.fromLTWH((s.width - rw) / 2, 0, rw, s.height), road);

    // Lane dashes (scroll downward)
    final dash = Paint()
      ..color = const Color(0xFF4CAF50).withOpacity(0.18)
      ..strokeWidth = 3;
    const dh = 40.0;
    const gap = 28.0;
    final offset = (t * (dh + gap)) % (dh + gap);
    for (double y = -dh + offset; y < s.height + dh; y += dh + gap) {
      canvas.drawLine(
          Offset(s.width / 2, y), Offset(s.width / 2, y + dh), dash);
    }

    // Edge glow
    final glow = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          const Color(0xFF4CAF50).withOpacity(0.0),
          const Color(0xFF4CAF50).withOpacity(0.06),
          const Color(0xFF4CAF50).withOpacity(0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, s.width, s.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, s.width, s.height), glow);

    // Scan line sweep
    final scanY = (t * s.height * 0.4) % s.height;
    final scan = Paint()
      ..color = const Color(0xFF4CAF50).withOpacity(0.04)
      ..strokeWidth = 60
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
    canvas.drawLine(Offset(0, scanY), Offset(s.width, scanY), scan);

    // Dot grid (subtle, matches Figma background texture)
    final dot = Paint()..color = const Color(0xFF4CAF50).withOpacity(0.07);
    const spacing = 30.0;
    for (double y = 15; y < s.height; y += spacing) {
      for (double x = 15; x < s.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), 0.8, dot);
      }
    }

    // Moving car silhouettes (left-to-right and right-to-left streaks)
    void car(double xOffset, double laneY) {
      final bodyRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(xOffset, laneY, 52, 20), const Radius.circular(5));
      canvas.drawRRect(
          bodyRect, Paint()..color = const Color(0xFF4CAF50).withOpacity(0.12));
      final cabinRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(xOffset + 8, laneY - 7, 34, 14),
          const Radius.circular(3));
      canvas.drawRRect(cabinRect,
          Paint()..color = const Color(0xFF4CAF50).withOpacity(0.09));
    }

    final carX1 = (t * (s.width + 200) * 1.4) % (s.width + 200) - 200;
    final carX2 =
        s.width - ((t * (s.width + 200) * 0.9) % (s.width + 200) - 200);
    car(carX1, s.height * 0.78);
    car(carX2, s.height * 0.68);

    // Vignette
    final vignette = Paint()
      ..shader = RadialGradient(
        colors: [Colors.transparent, const Color(0xFF050705).withOpacity(0.65)],
        radius: 0.85,
      ).createShader(Rect.fromLTWH(0, 0, s.width, s.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, s.width, s.height), vignette);
  }

  @override
  bool shouldRepaint(_RoadPainter old) => old.t != t;
}

// ─── Pup Face Painter ─────────────────────────────────────────────────────────
class _PupPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final cx = s.width / 2;
    final cy = s.height / 2;
    final sc = s.width / 100;

    void ellipse(double x, double y, double rx, double ry, Color color) {
      canvas.drawOval(
        Rect.fromCenter(
            center: Offset(x * sc, y * sc),
            width: rx * 2 * sc,
            height: ry * 2 * sc),
        Paint()..color = color,
      );
    }

    // Ears
    ellipse(24, 36, 15, 21, const Color(0xFF8B6018));
    ellipse(24, 38, 8, 14, const Color(0xFFBF8A30));
    ellipse(76, 36, 15, 21, const Color(0xFF8B6018));
    ellipse(76, 38, 8, 14, const Color(0xFFBF8A30));

    // Head
    canvas.drawCircle(
        Offset(cx, 56 * sc), 34 * sc, Paint()..color = const Color(0xFFC8943C));

    // Muzzle
    ellipse(50, 68, 16, 11, const Color(0xFFE0B060));

    // Eye whites
    canvas.drawCircle(
        Offset(36 * sc, 50 * sc), 9.5 * sc, Paint()..color = Colors.white);
    canvas.drawCircle(
        Offset(64 * sc, 50 * sc), 9.5 * sc, Paint()..color = Colors.white);

    // Pupils
    canvas.drawCircle(Offset(36 * sc, 50 * sc), 5 * sc,
        Paint()..color = const Color(0xFF1A1A1A));
    canvas.drawCircle(Offset(64 * sc, 50 * sc), 5 * sc,
        Paint()..color = const Color(0xFF1A1A1A));

    // Eye shine
    canvas.drawCircle(Offset(37.5 * sc, 48.5 * sc), 1.6 * sc,
        Paint()..color = Colors.white.withOpacity(0.9));
    canvas.drawCircle(Offset(65.5 * sc, 48.5 * sc), 1.6 * sc,
        Paint()..color = Colors.white.withOpacity(0.9));

    // Nose
    ellipse(50, 63, 7, 4.5, const Color(0xFF2E1A0E));

    // Mouth
    final mouth = Path()
      ..moveTo(43 * sc, 68 * sc)
      ..quadraticBezierTo(50 * sc, 75 * sc, 57 * sc, 68 * sc);
    canvas.drawPath(
        mouth,
        Paint()
          ..color = const Color(0xFF2E1A0E)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8 * sc
          ..strokeCap = StrokeCap.round);

    // Blush
    canvas.drawCircle(Offset(27 * sc, 60 * sc), 6 * sc,
        Paint()..color = const Color(0xFFE87070).withOpacity(0.35));
    canvas.drawCircle(Offset(73 * sc, 60 * sc), 6 * sc,
        Paint()..color = const Color(0xFFE87070).withOpacity(0.35));

    // CAM badge
    final badgeRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(37 * sc, 82 * sc, 26 * sc, 13 * sc),
        Radius.circular(3.5 * sc));
    canvas.drawRRect(badgeRect, Paint()..color = C.primary);
    canvas.drawRRect(
        badgeRect,
        Paint()
          ..color = Colors.transparent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8 * sc
          ..color = const Color(0xFF81C784));
    final tp = TextPainter(
      text: TextSpan(
          text: 'CAM',
          style: GoogleFonts.poppins(
              fontSize: 6.5 * sc,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: 0.5)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(cx - tp.width / 2, 85.5 * sc));
  }

  @override
  bool shouldRepaint(_) => false;
}

// ─── Login Screen ─────────────────────────────────────────────────────────────
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _anim;
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _showPass = false;

  @override
  void initState() {
    super.initState();
    _anim =
        AnimationController(vsync: this, duration: const Duration(seconds: 8))
          ..repeat();
  }

  @override
  void dispose() {
    _anim.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _login() {
    FocusScope.of(context).unfocus();
    context.read<AuthProvider>().login(_emailCtrl.text, _passCtrl.text);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: AnimatedBuilder(
        animation: _anim,
        builder: (_, __) => Stack(children: [
          // Animated background
          CustomPaint(
              painter: _RoadPainter(_anim.value),
              child: const SizedBox.expand()),

          // Content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
                child: Column(children: [
                  // ── Logo
                  SizedBox(
                    width: 90,
                    height: 90,
                    child: CustomPaint(painter: _PupPainter()),
                  ),
                  const SizedBox(height: 14),
                  Text('AeroFleet PupCam',
                      style: GoogleFonts.poppins(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: -0.3)),
                  const SizedBox(height: 4),
                  Text('Smart Dashcam Companion',
                      style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: C.primary,
                          fontWeight: FontWeight.w500)),
                  const SizedBox(height: 28),

                  // ── Glass card
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                      child: Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: const Color(0xD2161B16), // rgba(22,27,22,0.82)
                          borderRadius: BorderRadius.circular(20),
                          border:
                              Border.all(color: C.primary.withOpacity(0.18)),
                          boxShadow: [
                            BoxShadow(
                                color: C.primary.withOpacity(0.08),
                                blurRadius: 40),
                            BoxShadow(
                                color: Colors.black.withOpacity(0.5),
                                blurRadius: 48,
                                offset: const Offset(0, 24)),
                          ],
                        ),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Email
                              Text('Email / Phone Number',
                                  style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: C.textSec,
                                      fontWeight: FontWeight.w500)),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _emailCtrl,
                                keyboardType: TextInputType.emailAddress,
                                style: GoogleFonts.poppins(
                                    fontSize: 13, color: Colors.white),
                                decoration: InputDecoration(
                                  hintText: 'Enter email or phone number',
                                  filled: true,
                                  fillColor: const Color(
                                      0xB30D0F0D), // rgba(13,15,13,0.7)
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(
                                        color: C.primary.withOpacity(0.2)),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(
                                        color: C.primary.withOpacity(0.2)),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(
                                        color: C.primary.withOpacity(0.6)),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),

                              // Password
                              Text('Password',
                                  style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: C.textSec,
                                      fontWeight: FontWeight.w500)),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _passCtrl,
                                obscureText: !_showPass,
                                style: GoogleFonts.poppins(
                                    fontSize: 13, color: Colors.white),
                                decoration: InputDecoration(
                                  hintText: 'Enter your password',
                                  filled: true,
                                  fillColor: const Color(
                                      0xB30D0F0D), // rgba(13,15,13,0.7)
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(
                                        color: C.primary.withOpacity(0.2)),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(
                                        color: C.primary.withOpacity(0.2)),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(
                                        color: C.primary.withOpacity(0.6)),
                                  ),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                        _showPass
                                            ? Icons.visibility_off_rounded
                                            : Icons.visibility_rounded,
                                        size: 18,
                                        color: C.textMute),
                                    onPressed: () =>
                                        setState(() => _showPass = !_showPass),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),

                              // Forgot password
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () => ScaffoldMessenger.of(context)
                                      .showSnackBar(const SnackBar(
                                          content: Text(
                                              'Password reset link sent!'))),
                                  child: Text('Forgot Password?',
                                      style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          color: C.primary,
                                          fontWeight: FontWeight.w500)),
                                ),
                              ),

                              // Error
                              if (auth.error != null) ...[
                                const SizedBox(height: 4),
                                Text(auth.error!,
                                    style: GoogleFonts.poppins(
                                        fontSize: 12, color: C.red)),
                                const SizedBox(height: 4),
                              ],

                              // Login button
                              const SizedBox(height: 6),
                              SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [C.primary, C.priDark]),
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: [
                                      BoxShadow(
                                          color: C.primary.withOpacity(0.35),
                                          blurRadius: 18,
                                          offset: const Offset(0, 4))
                                    ],
                                  ),
                                  child: TextButton(
                                    onPressed: auth.isLoading ? null : _login,
                                    child: auth.isLoading
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2))
                                        : Text('LOGIN',
                                            style: GoogleFonts.poppins(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.white,
                                                letterSpacing: 1)),
                                  ),
                                ),
                              ),

                              // Divider
                              const SizedBox(height: 18),
                              Row(children: [
                                Expanded(
                                    child: Divider(
                                        color: C.primary.withOpacity(0.18))),
                                Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12),
                                    child: Text('OR',
                                        style: GoogleFonts.poppins(
                                            fontSize: 11, color: C.textMute))),
                                Expanded(
                                    child: Divider(
                                        color: C.primary.withOpacity(0.18))),
                              ]),
                              const SizedBox(height: 18),

                              // Google button
                              SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: [
                                      BoxShadow(
                                          color: Colors.black.withOpacity(0.25),
                                          blurRadius: 10,
                                          offset: const Offset(0, 2))
                                    ],
                                  ),
                                  child: TextButton.icon(
                                    onPressed: auth.isLoading
                                        ? null
                                        : () => context
                                            .read<AuthProvider>()
                                            .loginWithGoogle(),
                                    icon: _GoogleIcon(),
                                    label: Text('Continue with Google',
                                        style: GoogleFonts.poppins(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF1F2937))),
                                    style: TextButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8)),
                                    ),
                                  ),
                                ),
                              ),

                              // Sign up
                              const SizedBox(height: 18),
                              Center(
                                  child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                    Text("Don't have an account? ",
                                        style: GoogleFonts.poppins(
                                            fontSize: 12, color: C.textSec)),
                                    GestureDetector(
                                      onTap: () => ScaffoldMessenger.of(context)
                                          .showSnackBar(const SnackBar(
                                              content: Text(
                                                  'Sign up coming soon!'))),
                                      child: Text('Sign Up',
                                          style: GoogleFonts.poppins(
                                              fontSize: 12,
                                              color: C.goldLight,
                                              fontWeight: FontWeight.w600)),
                                    ),
                                  ])),
                            ]),
                      ),
                    ),
                  ),

                  // Footer
                  const SizedBox(height: 22),
                  Text('Drive Safe · Stay Protected · Look Good',
                      style: GoogleFonts.poppins(
                          fontSize: 10, color: C.textMute, letterSpacing: 0.4)),
                ]),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _GoogleIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const SizedBox(
        width: 20, height: 20, child: CustomPaint(painter: _GooglePainter()));
  }
}

class _GooglePainter extends CustomPainter {
  const _GooglePainter();
  @override
  void paint(Canvas canvas, Size s) {
    final scale = s.width / 24;
    canvas.scale(scale, scale);

    final blue = Paint()..color = const Color(0xFF4285F4);
    final green = Paint()..color = const Color(0xFF34A853);
    final yellow = Paint()..color = const Color(0xFFFBBC05);
    final red = Paint()..color = const Color(0xFFEA4335);

    canvas.drawPath(
      Path()
        ..moveTo(22.56, 12.25)
        ..cubicTo(22.56, 11.47, 22.49, 10.72, 22.36, 10.0)
        ..lineTo(12, 10.0)
        ..lineTo(12, 14.26)
        ..lineTo(17.92, 14.26)
        ..cubicTo(17.66, 15.63, 16.88, 16.79, 15.71, 17.57)
        ..lineTo(15.71, 20.34)
        ..lineTo(19.28, 20.34)
        ..cubicTo(21.36, 18.42, 22.56, 15.6, 22.56, 12.25)
        ..close(),
      blue,
    );
    canvas.drawPath(
      Path()
        ..moveTo(12, 23.0)
        ..cubicTo(14.97, 23.0, 17.46, 22.02, 19.28, 20.34)
        ..lineTo(15.71, 17.57)
        ..cubicTo(14.73, 18.23, 13.48, 18.63, 12, 18.63)
        ..cubicTo(9.14, 18.63, 6.71, 16.7, 5.84, 14.1)
        ..lineTo(2.18, 14.1)
        ..lineTo(2.18, 16.94)
        ..cubicTo(3.99, 20.53, 7.7, 23.0, 12, 23.0)
        ..close(),
      green,
    );
    canvas.drawPath(
      Path()
        ..moveTo(5.84, 14.09)
        ..cubicTo(5.62, 13.43, 5.49, 12.73, 5.49, 12.0)
        ..cubicTo(5.49, 11.27, 5.62, 10.57, 5.84, 9.91)
        ..lineTo(5.84, 7.07)
        ..lineTo(2.18, 7.07)
        ..cubicTo(1.43, 8.55, 1.0, 10.22, 1.0, 12.0)
        ..cubicTo(1.0, 13.78, 1.43, 15.45, 2.18, 16.93)
        ..lineTo(5.03, 14.71)
        ..lineTo(5.84, 14.09)
        ..close(),
      yellow,
    );
    canvas.drawPath(
      Path()
        ..moveTo(12, 5.38)
        ..cubicTo(13.62, 5.38, 15.06, 5.94, 16.21, 7.02)
        ..lineTo(19.36, 3.87)
        ..cubicTo(17.45, 2.09, 14.97, 1.0, 12, 1.0)
        ..cubicTo(7.7, 1.0, 3.99, 3.47, 2.18, 7.07)
        ..lineTo(5.84, 9.91)
        ..cubicTo(6.71, 7.31, 9.14, 5.38, 12, 5.38)
        ..close(),
      red,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}
