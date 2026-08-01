import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../theme.dart';
import '../models.dart';
import '../providers/trips_provider.dart';
import 'home_screen.dart' show SafetyRing;

// ─── Score helpers ─────────────────────────────────────────────────────────────
Color _scoreColor(int s) => s >= 90
    ? C.primary
    : s >= 80
        ? C.amber
        : C.red;
Map<String, String> _scoreLabel(int s) => s >= 90
    ? {'text': 'Safe', 'icon': '🟢'}
    : s >= 75
        ? {'text': 'Average', 'icon': '🟡'}
        : {'text': 'Risky', 'icon': '🔴'};

// ─── Trips Screen (list) ───────────────────────────────────────────────────────
class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key});

  void _showFilter(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx,
      backgroundColor: C.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => const _FilterSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TripsProvider>();
    final tabDefs = [
      {'tab': TripTab.today, 'label': 'Today'},
      {'tab': TripTab.week, 'label': 'Week'},
      {'tab': TripTab.month, 'label': 'Month'},
    ];
    final tabMap = {
      TripTab.today: 'Today',
      TripTab.week: 'This Week',
      TripTab.month: 'This Month'
    };

    final trips = p.filtered;
    final totalKm = trips.fold<double>(0, (sum, t) => sum + t.distanceKm);
    final totalMin = trips.fold<int>(0, (sum, t) => sum + t.durationMin);
    final avgScore = trips.isEmpty
        ? 0
        : (trips.fold<int>(0, (sum, t) => sum + t.safetyScore) / trips.length)
            .round();
    final hours = totalMin ~/ 60, mins = totalMin % 60;

    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
          child: Column(children: [
        // Header
        Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(children: [
              Text('📍 Trips',
                  style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white)),
              const Spacer(),
              InkWell(
                onTap: () => _showFilter(context),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                      color: C.fillGreen,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: C.border)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.tune_rounded, color: C.primary, size: 16),
                    const SizedBox(width: 6),
                    Text('Filter',
                        style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: C.primary)),
                  ]),
                ),
              ),
            ])),

        // Search
        Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              onChanged: p.setQuery,
              style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search by name, date, or destination...',
                prefixIcon: const Icon(Icons.search_rounded,
                    color: C.textMute, size: 18),
                suffixIcon: p.query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear,
                            size: 18, color: C.textMute),
                        onPressed: () => p.setQuery(''))
                    : null,
              ),
            )),

        // Tabs
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Row(
              children: tabDefs.map((t) {
            final type = t['tab'] as TripTab;
            final active = p.tab == type;
            return Expanded(
                child: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => p.setTab(type),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: active ? C.primary.withOpacity(0.18) : C.fillWhite,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: active ? C.primary.withOpacity(0.45) : C.border),
                  ),
                  child: Text(t['label'] as String,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: active ? C.primary : C.textSec)),
                ),
              ),
            ));
          }).toList()),
        ),

        // Scrollable body
        Expanded(
            child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            // Summary card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      C.primary.withOpacity(0.12),
                      C.primary.withOpacity(0.04)
                    ]),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: C.primary.withOpacity(0.25)),
              ),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const Icon(Icons.directions_car_rounded,
                          color: C.primary, size: 16),
                      const SizedBox(width: 8),
                      Text('${tabMap[p.tab]!.toUpperCase()} SUMMARY',
                          style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: C.primary,
                              letterSpacing: 0.6)),
                    ]),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(
                          child: _summaryStat(
                              '${totalKm.toStringAsFixed(0)} km',
                              'Distance',
                              C.primary)),
                      Expanded(
                          child: _summaryStat(
                              hours > 0 ? '${hours}h ${mins}m' : '${mins}m',
                              'Drive Time',
                              C.blue)),
                      Expanded(
                          child: _summaryStat(
                              '${trips.length}', 'Trips', C.amber)),
                      Expanded(
                          child: _summaryStat(trips.isEmpty ? '—' : '$avgScore',
                              'Avg Safety', _scoreColor(avgScore))),
                    ]),
                  ]),
            ),
            const SizedBox(height: 14),

            // Trip cards
            if (trips.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Center(
                    child: Column(children: [
                  const Icon(Icons.calendar_today_rounded,
                      color: C.textMute, size: 40),
                  const SizedBox(height: 12),
                  Text(
                      p.query.isNotEmpty
                          ? 'No trips match your search'
                          : 'No trips recorded for this period',
                      style:
                          GoogleFonts.poppins(fontSize: 13, color: C.textMute),
                      textAlign: TextAlign.center),
                ])),
              )
            else
              for (final t in trips)
                _TripCard(
                    trip: t,
                    onSelect: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => _TripDetailPage(tripId: t.id)));
                    }),
          ],
        )),
      ])),
    );
  }
}

Widget _summaryStat(String value, String label, Color color) =>
    Column(children: [
      Text(value,
          style: GoogleFonts.poppins(
              fontSize: 15, fontWeight: FontWeight.w700, color: color)),
      const SizedBox(height: 2),
      Text(label,
          style: GoogleFonts.poppins(
              fontSize: 9, color: Colors.white.withOpacity(0.35))),
    ]);

// ─── Trip Card ────────────────────────────────────────────────────────────────
class _TripCard extends StatelessWidget {
  final Trip trip;
  final VoidCallback onSelect;
  const _TripCard({required this.trip, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final p = context.read<TripsProvider>();
    final color = _scoreColor(trip.safetyScore);
    final sl = _scoreLabel(trip.safetyScore);
    return GestureDetector(
      onTap: onSelect,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: const Color(0xD8161B16), // rgba(22,27,22,0.85)
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: C.primary.withOpacity(0.15)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Accent bar
          Container(
              height: 3,
              width: double.infinity,
              decoration: BoxDecoration(
                  gradient:
                      LinearGradient(colors: [color, color.withOpacity(0.4)]))),

          Padding(
            padding: const EdgeInsets.all(14),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Top row
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                      color: C.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: C.primary.withOpacity(0.2))),
                  alignment: Alignment.center,
                  child: Text(trip.emoji, style: const TextStyle(fontSize: 19)),
                ),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(trip.name,
                          style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.white)),
                      const SizedBox(height: 2),
                      Text('${trip.startTime} → ${trip.endTime}',
                          style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: Colors.white.withOpacity(0.4))),
                    ])),
                GestureDetector(
                  onTap: () => p.toggleFavorite(trip.id),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                        trip.favorite
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        size: 18,
                        color: trip.favorite
                            ? C.goldLight
                            : Colors.white.withOpacity(0.2)),
                  ),
                ),
                const SizedBox(width: 2),
                Icon(Icons.chevron_right_rounded,
                    size: 18, color: Colors.white.withOpacity(0.25)),
              ]),
              const SizedBox(height: 12),

              // Stats row
              Row(children: [
                _statChip(Icons.trending_up_rounded,
                    '${trip.distanceKm.toStringAsFixed(0)} km', C.primary),
                const SizedBox(width: 16),
                _statChip(Icons.access_time_rounded, '${trip.durationMin} min',
                    C.blue),
                const SizedBox(width: 16),
                _statChip(Icons.navigation_rounded,
                    '${trip.avgSpeed.toStringAsFixed(0)} km/h', C.amber),
              ]),
              const SizedBox(height: 10),

              // Safety row
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Row(children: [
                  Icon(Icons.shield_rounded, size: 14, color: color),
                  const SizedBox(width: 6),
                  Text('Safety ${trip.safetyScore}/100',
                      style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: color)),
                ]),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: color.withOpacity(0.3))),
                  child: Text('${sl['icon']} ${sl['text']}',
                      style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: color)),
                ),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

Widget _statChip(IconData icon, String value, Color color) =>
    Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 13, color: color),
      const SizedBox(width: 5),
      Text(value,
          style: GoogleFonts.poppins(
              fontSize: 11, fontWeight: FontWeight.w500, color: Colors.white)),
    ]);

// ─── Route Map Painter ──────────────────────────────────────────────────────────
class _RouteMapPainter extends CustomPainter {
  final int seed;
  final double distanceKm;
  _RouteMapPainter({required this.seed, required this.distanceKm});

  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawRect(Rect.fromLTWH(0, 0, s.width, s.height),
        Paint()..color = const Color(0xFF0D1510));
    final grid = Paint()
      ..color = const Color(0xFF1A2E1A)
      ..strokeWidth = s.height * 0.05;
    for (final f in [0.19, 0.38, 0.57, 0.76]) {
      canvas.drawLine(
          Offset(0, s.height * f), Offset(s.width, s.height * f), grid);
    }
    final vGrid = Paint()
      ..color = const Color(0xFF1A2E1A)
      ..strokeWidth = s.width * 0.014;
    for (final f in [0.125, 0.25, 0.375, 0.5, 0.625, 0.75, 0.875]) {
      canvas.drawLine(
          Offset(s.width * f, 0), Offset(s.width * f, s.height), vGrid);
    }

    final start = Offset(s.width * 40 / 360, s.height * 130 / 157);
    final end = Offset(s.width * 320 / 360, s.height * 30 / 157);
    final mid1 = Offset(
        s.width * (60 + seed * 18) / 360, s.height * (90 - seed * 8) / 157);
    final mid2 = Offset(
        s.width * (170 + seed * 12) / 360, s.height * (70 + seed * 10) / 157);

    final route = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(mid1.dx, mid1.dy, mid2.dx, mid2.dy, end.dx, end.dy);
    canvas.drawPath(
        route,
        Paint()
          ..color = C.primary.withOpacity(0.12)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8
          ..strokeCap = StrokeCap.round);
    canvas.drawPath(
        route,
        Paint()
          ..color = C.primary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1));

    canvas.drawCircle(start, s.width * 0.019, Paint()..color = C.primary);
    canvas.drawCircle(start, s.width * 0.0097, Paint()..color = Colors.white);
    canvas.drawCircle(end, s.width * 0.019, Paint()..color = C.red);
    canvas.drawCircle(end, s.width * 0.0097, Paint()..color = Colors.white);

    // Distance label
    final labelCenter = Offset(s.width * 180 / 360, s.height * 77 / 157);
    final rrect = RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: labelCenter,
            width: s.width * 60 / 360,
            height: s.height * 18 / 157),
        Radius.circular(s.height * 0.04));
    canvas.drawRRect(rrect, Paint()..color = C.primary.withOpacity(0.2));
    final tp = TextPainter(
        text: TextSpan(
            text: '${distanceKm.toStringAsFixed(0)} km',
            style: TextStyle(
                color: C.primary,
                fontSize: s.height * 0.06,
                fontWeight: FontWeight.w600)),
        textDirection: TextDirection.ltr)
      ..layout();
    tp.paint(canvas,
        Offset(labelCenter.dx - tp.width / 2, labelCenter.dy - tp.height / 2));

    // HUD corners
    final hud = Paint()
      ..color = C.primary.withOpacity(0.4)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    for (final corner in [
      Offset(0, 0),
      Offset(s.width, 0),
      Offset(0, s.height),
      Offset(s.width, s.height)
    ]) {
      final dx = corner.dx == 0 ? 1.0 : -1.0;
      final dy = corner.dy == 0 ? 1.0 : -1.0;
      canvas.drawLine(
          corner, Offset(corner.dx, corner.dy + s.height * 0.06 * dy), hud);
      canvas.drawLine(
          corner, Offset(corner.dx + s.width * 0.025 * dx, corner.dy), hud);
    }
  }

  @override
  bool shouldRepaint(_RouteMapPainter old) =>
      old.seed != seed || old.distanceKm != distanceKm;
}

// ─── Video Thumb Painter ─────────────────────────────────────────────────────────
class _VideoThumbPainter extends CustomPainter {
  final int seed;
  _VideoThumbPainter(this.seed);
  static const _accents = [
    Color(0xFF4CAF50),
    Color(0xFF29B6F6),
    Color(0xFFFFC107),
    Color(0xFFEF5350),
    Color(0xFFAB47BC),
    Color(0xFFFF7043),
    Color(0xFF26C6DA)
  ];

  @override
  void paint(Canvas canvas, Size s) {
    final acc = _accents[seed % _accents.length];
    canvas.drawRect(Rect.fromLTWH(0, 0, s.width, s.height),
        Paint()..color = const Color(0xFF0A1208));
    final road = Path()
      ..moveTo(s.width * (30 + seed * 4) / 120, s.height)
      ..lineTo(s.width * (52 + seed * 2) / 120, s.height * 36 / 67)
      ..lineTo(s.width * (68 - seed) / 120, s.height * 36 / 67)
      ..lineTo(s.width * (90 - seed * 3) / 120, s.height)
      ..close();
    canvas.drawPath(road, Paint()..color = const Color(0xFF141A12));
    canvas.drawCircle(Offset(s.width / 2, s.height * 0.49), s.width * 0.09,
        Paint()..color = Colors.black.withOpacity(0.4));
    final tri = Path()
      ..moveTo(s.width * 0.467, s.height * 0.40)
      ..lineTo(s.width * 0.467, s.height * 0.58)
      ..lineTo(s.width * 0.567, s.height * 0.49)
      ..close();
    canvas.drawPath(tri, Paint()..color = Colors.white.withOpacity(0.85));
  }

  @override
  bool shouldRepaint(_VideoThumbPainter old) => old.seed != seed;
}

// ─── Trip Detail Page ───────────────────────────────────────────────────────────
class _TripDetailPage extends StatelessWidget {
  final int tripId;
  const _TripDetailPage({required this.tripId});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TripsProvider>();
    final trip = p.getById(tripId);
    final color = _scoreColor(trip.safetyScore);
    final sl = _scoreLabel(trip.safetyScore);

    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
          child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
              children: [
            // Header
            Row(children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(12),
                        border:
                            Border.all(color: Colors.white.withOpacity(0.1))),
                    child: const Icon(Icons.chevron_left_rounded,
                        color: Colors.white, size: 22)),
              ),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text('${trip.emoji} ${trip.name}',
                        style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    Text('${trip.date} · ${trip.startTime} → ${trip.endTime}',
                        style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: Colors.white.withOpacity(0.4))),
                  ])),
              GestureDetector(
                onTap: () =>
                    context.read<TripsProvider>().toggleFavorite(trip.id),
                child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                        color: trip.favorite
                            ? C.goldLight.withOpacity(0.12)
                            : Colors.white.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: trip.favorite
                                ? C.goldLight.withOpacity(0.3)
                                : Colors.white.withOpacity(0.1))),
                    child: Icon(
                        trip.favorite
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        size: 18,
                        color: trip.favorite
                            ? C.goldLight
                            : Colors.white.withOpacity(0.3))),
              ),
            ]),
            const SizedBox(height: 16),

            // Route Map
            AspectRatio(
                aspectRatio: 16 / 7,
                child: Stack(children: [
                  ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: CustomPaint(
                          painter: _RouteMapPainter(
                              seed: trip.id, distanceKm: trip.distanceKm),
                          size: Size.infinite)),
                  Positioned(
                      bottom: 8,
                      left: 12,
                      child: Text(trip.startTime,
                          style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: Colors.white.withOpacity(0.4)))),
                  Positioned(
                      top: 8,
                      right: 12,
                      child: Text(trip.endTime,
                          style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: Colors.white.withOpacity(0.4)))),
                ])),
            const SizedBox(height: 14),

            // Trip Statistics
            _card(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  _label('📊 TRIP STATISTICS'),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(
                        child: _statTile(
                            Icons.trending_up_rounded,
                            'Distance',
                            '${trip.distanceKm.toStringAsFixed(0)} km',
                            C.primary)),
                    const SizedBox(width: 10),
                    Expanded(
                        child: _statTile(Icons.access_time_rounded, 'Duration',
                            '${trip.durationMin} min', C.blue)),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(
                        child: _statTile(
                            Icons.navigation_rounded,
                            'Avg Speed',
                            '${trip.avgSpeed.toStringAsFixed(0)} km/h',
                            C.amber)),
                    const SizedBox(width: 10),
                    Expanded(
                        child: _statTile(
                            Icons.bolt_rounded,
                            'Max Speed',
                            '${trip.maxSpeed.toStringAsFixed(0)} km/h',
                            C.orange)),
                  ]),
                ])),
            const SizedBox(height: 14),

            // Safety + AI Insights
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                  flex: 2,
                  child: _card(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Align(
                        alignment: Alignment.centerLeft,
                        child: _label('🛡️ SAFETY')),
                    const SizedBox(height: 10),
                    SafetyRing(score: trip.safetyScore, size: 76),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                          color: color.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: color.withOpacity(0.35))),
                      child: Text('${sl['icon']} ${sl['text']}',
                          style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: color)),
                    ),
                  ]))),
              const SizedBox(width: 10),
              Expanded(
                  flex: 3,
                  child: _card(
                      child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        _label('🤖 AI INSIGHTS'),
                        const SizedBox(height: 10),
                        for (final ins in [
                          {
                            'icon': Icons.phone_iphone_rounded,
                            'l': 'Phone Usage',
                            'v': '${trip.phoneUsage} times',
                            'bad': trip.phoneUsage > 0
                          },
                          {
                            'icon': Icons.warning_amber_rounded,
                            'l': 'Hard Braking',
                            'v': '${trip.harshBraking} events',
                            'bad': trip.harshBraking > 1
                          },
                          {
                            'icon': Icons.bolt_rounded,
                            'l': 'Overspeed',
                            'v': '${trip.overspeedEvents} events',
                            'bad': trip.overspeedEvents > 0
                          },
                          {
                            'icon': Icons.visibility_rounded,
                            'l': 'Drowsiness',
                            'v': trip.drowsiness,
                            'bad': trip.drowsiness != 'None'
                          },
                        ])
                          Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(children: [
                                      Icon(ins['icon'] as IconData,
                                          size: 13,
                                          color: Colors.white.withOpacity(0.4)),
                                      const SizedBox(width: 6),
                                      Text(ins['l'] as String,
                                          style: GoogleFonts.poppins(
                                              fontSize: 10,
                                              color: Colors.white
                                                  .withOpacity(0.5))),
                                    ]),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 7, vertical: 2),
                                      decoration: BoxDecoration(
                                          color: (ins['bad'] as bool)
                                              ? C.red.withOpacity(0.12)
                                              : C.primary.withOpacity(0.12),
                                          borderRadius:
                                              BorderRadius.circular(20)),
                                      child: Text(ins['v'] as String,
                                          style: GoogleFonts.poppins(
                                              fontSize: 9,
                                              fontWeight: FontWeight.w600,
                                              color: (ins['bad'] as bool)
                                                  ? C.red
                                                  : C.primary)),
                                    ),
                                  ])),
                      ]))),
            ]),
            const SizedBox(height: 14),

            // Event Timeline
            _card(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  _label('📅 EVENT TIMELINE'),
                  const SizedBox(height: 14),
                  Stack(children: [
                    Positioned(
                        left: 17,
                        top: 4,
                        bottom: 4,
                        child: Container(
                            width: 1, color: C.primary.withOpacity(0.2))),
                    Column(children: [
                      for (final e in trip.events)
                        Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                      width: 34,
                                      height: 34,
                                      decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: e.color.withOpacity(0.08),
                                          border: Border.all(
                                              color:
                                                  e.color.withOpacity(0.35))),
                                      alignment: Alignment.center,
                                      child: Text(e.icon,
                                          style:
                                              const TextStyle(fontSize: 14))),
                                  const SizedBox(width: 12),
                                  Expanded(
                                      child: Padding(
                                          padding:
                                              const EdgeInsets.only(top: 4),
                                          child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(e.label,
                                                    style: GoogleFonts.poppins(
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: Colors.white)),
                                                Text(e.time,
                                                    style: GoogleFonts.poppins(
                                                        fontSize: 11,
                                                        color: Colors.white
                                                            .withOpacity(0.4))),
                                              ]))),
                                ])),
                    ]),
                  ]),
                ])),
            const SizedBox(height: 14),

            // Associated videos
            _card(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  _label('🎥 ASSOCIATED VIDEOS'),
                  const SizedBox(height: 10),
                  SizedBox(
                      height: 90,
                      child:
                          ListView(scrollDirection: Axis.horizontal, children: [
                        for (final v in trip.videos)
                          Container(
                            width: 120,
                            margin: const EdgeInsets.only(right: 10),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: C.primary.withOpacity(0.15)),
                                color: const Color(0xFF0D150D)),
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AspectRatio(
                                      aspectRatio: 16 / 9,
                                      child: Stack(children: [
                                        CustomPaint(
                                            painter: _VideoThumbPainter(v.seed),
                                            size: Size.infinite),
                                        Positioned(
                                            top: 4,
                                            right: 4,
                                            child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 4,
                                                        vertical: 1),
                                                decoration: BoxDecoration(
                                                    color: Colors.black
                                                        .withOpacity(0.6),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            4)),
                                                child: Text(v.duration,
                                                    style: GoogleFonts.poppins(
                                                        fontSize: 8,
                                                        color: Colors.white
                                                            .withOpacity(
                                                                0.7))))),
                                      ])),
                                  Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 5),
                                      child: Text(v.label,
                                          style: GoogleFonts.poppins(
                                              fontSize: 9,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.white))),
                                ]),
                          ),
                      ])),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(
                        child: _videoActionBtn(
                            Icons.play_arrow_rounded, 'Play All', true)),
                    const SizedBox(width: 8),
                    Expanded(
                        child: _videoActionBtn(
                            Icons.download_rounded, 'Download', false)),
                    const SizedBox(width: 8),
                    Expanded(
                        child: _videoActionBtn(
                            Icons.share_rounded, 'Share', false)),
                  ]),
                ])),
            const SizedBox(height: 14),

            // Export row
            Row(children: [
              Expanded(
                  child: _exportBtn(
                      context, Icons.description_rounded, 'Export PDF')),
              const SizedBox(width: 12),
              Expanded(
                  child:
                      _exportBtn(context, Icons.share_rounded, 'Share Trip')),
            ]),
          ])),
    );
  }
}

Widget _label(String text) => Text(text,
    style: GoogleFonts.poppins(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: C.primary,
        letterSpacing: 0.6));

Widget _card({required Widget child}) => Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: const Color(0xD8161B16),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: C.primary.withOpacity(0.18))),
      child: child,
    );

Widget _statTile(IconData icon, String label, String value, Color color) =>
    Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.13))),
      child: Row(children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 10),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value,
              style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
          Text(label,
              style: GoogleFonts.poppins(
                  fontSize: 10, color: Colors.white.withOpacity(0.4))),
        ])),
      ]),
    );

Widget _videoActionBtn(IconData icon, String label, bool primary) => Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(
        color: primary
            ? C.primary.withOpacity(0.15)
            : Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: primary
                ? C.primary.withOpacity(0.35)
                : Colors.white.withOpacity(0.1)),
      ),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon,
            size: 15,
            color: primary ? C.primary : Colors.white.withOpacity(0.5)),
        const SizedBox(width: 6),
        Text(label,
            style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: primary ? C.primary : Colors.white.withOpacity(0.5))),
      ]),
    );

Widget _exportBtn(BuildContext context, IconData icon, String label) =>
    GestureDetector(
      onTap: () => ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$label...'))),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
            color: C.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: C.primary.withOpacity(0.25))),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 16, color: C.primary),
          const SizedBox(width: 8),
          Text(label,
              style: GoogleFonts.poppins(
                  fontSize: 12, fontWeight: FontWeight.w600, color: C.primary)),
        ]),
      ),
    );

// ─── Filter Sheet ──────────────────────────────────────────────────────────────
class _FilterSheet extends StatefulWidget {
  const _FilterSheet();
  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  final List<String> _options = const [
    'Today',
    'Yesterday',
    'This Week',
    'This Month',
    'Custom Date'
  ];
  final Set<String> _active = {'Today', 'This Week'};

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          Text('Filter Trips',
              style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white)),
          const Spacer(),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    shape: BoxShape.circle),
                child: const Icon(Icons.close_rounded,
                    color: Colors.white, size: 16)),
          ),
        ]),
        const SizedBox(height: 20),
        for (final o in _options)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GestureDetector(
              onTap: () => setState(() =>
                  _active.contains(o) ? _active.remove(o) : _active.add(o)),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: _active.contains(o)
                      ? C.primary.withOpacity(0.12)
                      : Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: _active.contains(o)
                          ? C.primary.withOpacity(0.4)
                          : Colors.white.withOpacity(0.08)),
                ),
                child: Row(children: [
                  Expanded(
                      child: Text(o,
                          style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Colors.white))),
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                        color: _active.contains(o)
                            ? C.primary
                            : Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6)),
                    child: _active.contains(o)
                        ? const Icon(Icons.check, size: 14, color: Colors.white)
                        : null,
                  ),
                ]),
              ),
            ),
          ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [C.primary, C.priDark]),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                    color: C.primary.withOpacity(0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 4))
              ],
            ),
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14)),
              child: Text('Apply Filters',
                  style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white)),
            ),
          ),
        ),
      ]),
    );
  }
}
