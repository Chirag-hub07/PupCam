import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../theme.dart';
import '../models.dart';
import '../providers/alerts_provider.dart';

// ─── Alerts Screen (list) ──────────────────────────────────────────────────────
class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  void _showFilter(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx,
      backgroundColor: C.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => const _FilterSheet(),
    );
  }

  void _confirmClearAll(BuildContext ctx) {
    showDialog(
        context: ctx,
        builder: (_) => AlertDialog(
              backgroundColor: C.surface,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              title: Text('Clear All Alerts?',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700, color: Colors.white)),
              content: Text('All alerts will be permanently removed.',
                  style: GoogleFonts.poppins(color: C.textSec, fontSize: 13)),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text('Cancel',
                        style: GoogleFonts.poppins(color: C.textSec))),
                TextButton(
                    onPressed: () {
                      ctx.read<AlertsProvider>().clearAll();
                      Navigator.pop(ctx);
                    },
                    child: Text('Clear All',
                        style: GoogleFonts.poppins(
                            color: C.red, fontWeight: FontWeight.w600))),
              ],
            ));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AlertsProvider>();
    final tabs = [
      {'tab': AlertTab.all, 'label': 'All', 'color': C.primary},
      {'tab': AlertTab.critical, 'label': '🚨 Critical', 'color': C.red},
      {'tab': AlertTab.warning, 'label': '⚠️ Warning', 'color': C.amber},
      {'tab': AlertTab.ai, 'label': '🧠 AI', 'color': C.blue},
    ];

    // group filtered alerts by date, preserving order of first appearance
    final grouped = <String, List<AlertItem>>{};
    for (final a in p.filtered) {
      grouped.putIfAbsent(a.date, () => []).add(a);
    }

    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
          child: Column(children: [
        // Header
        Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(children: [
              Text('🔔 Alerts',
                  style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white)),
              if (p.unread > 0) ...[
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                      color: C.red, borderRadius: BorderRadius.circular(10)),
                  child: Text('${p.unread}',
                      style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: Colors.white,
                          fontWeight: FontWeight.w700)),
                ),
              ],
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
                hintText: 'Search alerts by type, time, or description...',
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
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Row(
              children: tabs.map((t) {
            final type = t['tab'] as AlertTab;
            final tColor = t['color'] as Color;
            final active = p.tab == type;
            return GestureDetector(
              onTap: () => p.setTab(type),
              child: Container(
                margin: const EdgeInsets.only(right: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: active
                      ? tColor.withOpacity(0.15)
                      : Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: active
                          ? tColor.withOpacity(0.5)
                          : Colors.white.withOpacity(0.08)),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(t['label'] as String,
                      style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color:
                              active ? tColor : Colors.white.withOpacity(0.4))),
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                        color: active
                            ? tColor.withOpacity(0.2)
                            : Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(20)),
                    child: Text('${p.countOf(type)}',
                        style: GoogleFonts.poppins(
                            fontSize: 9,
                            color: active
                                ? tColor
                                : Colors.white.withOpacity(0.3))),
                  ),
                ]),
              ),
            );
          }).toList()),
        ),

        // Scrollable body
        Expanded(child: _buildBody(context, p, grouped)),
      ])),
    );
  }

  Widget _buildBody(BuildContext context, AlertsProvider p,
      Map<String, List<AlertItem>> grouped) {
    if (p.isLoading) {
      return const Center(child: CircularProgressIndicator(color: C.primary));
    }

    if (p.error != null) {
      return Center(
          child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Text('Error loading alerts: ${p.error}',
            style: GoogleFonts.poppins(color: C.red, fontSize: 13),
            textAlign: TextAlign.center),
      ));
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        // Summary banner — only on All tab
        if (p.tab == AlertTab.all && p.filtered.isNotEmpty)
          _SummaryBanner(alerts: p.filtered),
        if (p.tab == AlertTab.all && p.filtered.isNotEmpty)
          const SizedBox(height: 14),

        // Quick actions
        if (p.filtered.isNotEmpty) ...[
          Row(children: [
            Expanded(
                child: _quickActionBtn(Icons.done_all_rounded, 'Mark All Read',
                    C.primary, p.markAllRead)),
            const SizedBox(width: 8),
            Expanded(
                child: _quickActionBtn(
                    Icons.description_rounded,
                    'Export Alerts',
                    C.blue,
                    () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Exporting alerts...'))))),
            const SizedBox(width: 8),
            _quickActionBtn(Icons.delete_rounded, 'Clear All', C.red,
                () => _confirmClearAll(context),
                compact: true),
          ]),
          const SizedBox(height: 14),
        ],

        // Grouped alerts
        if (grouped.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 50),
            child: Center(
                child: Column(children: [
              Icon(Icons.notifications_off_rounded,
                  color: Colors.white.withOpacity(0.15), size: 40),
              const SizedBox(height: 12),
              Text(
                  p.query.isNotEmpty
                      ? 'No alerts match your search'
                      : 'No alerts recorded yet',
                  style: GoogleFonts.poppins(
                      fontSize: 13, color: Colors.white.withOpacity(0.3)),
                  textAlign: TextAlign.center),
            ])),
          )
        else
          for (final entry in grouped.entries) ...[
            // Date header
            Row(children: [
              Text(entry.key,
                  style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withOpacity(0.4))),
              const SizedBox(width: 10),
              Expanded(
                  child: Container(
                      height: 1, color: Colors.white.withOpacity(0.06))),
              const SizedBox(width: 10),
              Text(
                  '${entry.value.length} alert${entry.value.length != 1 ? 's' : ''}',
                  style: GoogleFonts.poppins(
                      fontSize: 10, color: Colors.white.withOpacity(0.25))),
            ]),
            const SizedBox(height: 10),
            for (final a in entry.value)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _AlertCard(
                    alert: a,
                    onSelect: () {
                      p.markRead(a.id);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => _AlertDetailPage(alertId: a.id)));
                    }),
              ),
            const SizedBox(height: 6),
          ],
      ],
    );
  }
}

Widget _quickActionBtn(
        IconData icon, String label, Color color, VoidCallback onTap,
        {bool compact = false}) =>
    GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            EdgeInsets.symmetric(horizontal: compact ? 14 : 8, vertical: 11),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: color),
              if (!compact) ...[
                const SizedBox(width: 6),
                Flexible(
                    child: Text(label,
                        style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: color),
                        overflow: TextOverflow.ellipsis)),
              ],
            ]),
      ),
    );

// ─── Summary Banner ─────────────────────────────────────────────────────────────
class _SummaryBanner extends StatelessWidget {
  final List<AlertItem> alerts;
  const _SummaryBanner({required this.alerts});
  @override
  Widget build(BuildContext context) {
    final critical =
        alerts.where((a) => a.severity == AlertSeverity.critical).length;
    final warning =
        alerts.where((a) => a.severity == AlertSeverity.warning).length;
    final ai = alerts.where((a) => a.severity == AlertSeverity.ai).length;
    final unread = alerts.where((a) => !a.isRead).length;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: const Color(0xD8161B16),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: C.primary.withOpacity(0.18))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.notifications_rounded, color: C.primary, size: 16),
          const SizedBox(width: 8),
          Text("TODAY'S ALERT SUMMARY",
              style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: C.primary,
                  letterSpacing: 0.6)),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _bannerStat('$critical', 'Critical', C.red)),
          Expanded(child: _bannerStat('$warning', 'Warnings', C.amber)),
          Expanded(child: _bannerStat('$ai', 'AI Alerts', C.blue)),
          Expanded(
              child: _bannerStat('$unread', 'Unread', const Color(0xFFFFC107))),
        ]),
      ]),
    );
  }
}

Widget _bannerStat(String value, String label, Color color) =>
    Column(children: [
      Text(value,
          style: GoogleFonts.poppins(
              fontSize: 17, fontWeight: FontWeight.w700, color: color)),
      const SizedBox(height: 2),
      Text(label,
          style: GoogleFonts.poppins(
              fontSize: 9, color: Colors.white.withOpacity(0.35))),
    ]);

// ─── Alert Card ─────────────────────────────────────────────────────────────────
class _AlertCard extends StatelessWidget {
  final AlertItem alert;
  final VoidCallback onSelect;
  const _AlertCard({required this.alert, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final s = kSeverityInfo[alert.severity]!;
    return Dismissible(
      key: Key('alert_${alert.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
            color: C.red.withOpacity(0.15),
            borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.delete_rounded, color: C.red),
      ),
      onDismissed: (_) => context.read<AlertsProvider>().delete(alert.id),
      child: GestureDetector(
        onTap: onSelect,
        child: Stack(children: [
          Container(
            decoration: BoxDecoration(
              color: const Color(0xD8161B16),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: alert.isRead
                      ? C.primary.withOpacity(0.12)
                      : s.color.withOpacity(0.3)),
            ),
            padding: const EdgeInsets.fromLTRB(18, 14, 14, 14),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                    color: s.color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: s.color.withOpacity(0.3))),
                alignment: Alignment.center,
                child: Text(s.icon, style: const TextStyle(fontSize: 19)),
              ),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Row(children: [
                      Expanded(
                          child: Text(alert.title,
                              style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: alert.isRead
                                      ? Colors.white.withOpacity(0.7)
                                      : Colors.white),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis)),
                      if (!alert.isRead)
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () =>
                              context.read<AlertsProvider>().markRead(alert.id),
                          child: Padding(
                            padding: const EdgeInsets.only(
                                left: 4, right: 4, top: 4, bottom: 4),
                            child: Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: s.color,
                                    boxShadow: [
                                      BoxShadow(
                                          color: s.color.withOpacity(0.6),
                                          blurRadius: 4)
                                    ])),
                          ),
                        ),
                      Text(alert.time,
                          style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: Colors.white.withOpacity(0.35))),
                    ]),
                    const SizedBox(height: 4),
                    Text(alert.description,
                        style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: Colors.white.withOpacity(0.45),
                            height: 1.3),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 8),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                                color: s.color.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(20)),
                            child: Text(s.label,
                                style: GoogleFonts.poppins(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w500,
                                    color: s.color)),
                          ),
                          Row(mainAxisSize: MainAxisSize.min, children: [
                            Text('View Details',
                                style: GoogleFonts.poppins(
                                    fontSize: 10, color: s.color)),
                            Icon(Icons.chevron_right_rounded,
                                size: 13, color: s.color),
                          ]),
                        ]),
                  ])),
            ]),
          ),
          if (!alert.isRead)
            Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: Container(
                    width: 3,
                    decoration: BoxDecoration(
                        color: s.color,
                        borderRadius: const BorderRadius.horizontal(
                            left: Radius.circular(16))))),
        ]),
      ),
    );
  }
}

// ─── Snapshot Painter ───────────────────────────────────────────────────────────
class _SnapshotPainter extends CustomPainter {
  final int seed;
  final Color accent;
  final String icon;
  final String timeLabel;
  _SnapshotPainter(
      {required this.seed,
      required this.accent,
      required this.icon,
      required this.timeLabel});

  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawRect(Rect.fromLTWH(0, 0, s.width, s.height),
        Paint()..color = const Color(0xFF0A120A));
    final vanX = s.width * (50 + (seed % 3 - 1) * 10) / 100;
    final road = Path()
      ..moveTo(s.width * (70 + seed * 5) / 360, s.height)
      ..lineTo(vanX - s.width * 0.04, s.height * 85 / 180)
      ..lineTo(vanX + s.width * 0.04, s.height * 85 / 180)
      ..lineTo(s.width * (290 - seed * 4) / 360, s.height)
      ..close();
    canvas.drawPath(road, Paint()..color = const Color(0xFF151F14));
    // trees
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(s.width * 0.078, s.height * 0.4),
            width: s.width * 0.1,
            height: s.height * 0.24),
        Paint()..color = const Color(0xFF1A2E14).withOpacity(0.8));
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(s.width * 0.922, s.height * 0.4),
            width: s.width * 0.1,
            height: s.height * 0.24),
        Paint()..color = const Color(0xFF1A2E14).withOpacity(0.8));
    // flash overlay
    canvas.drawRect(Rect.fromLTWH(0, 0, s.width, s.height),
        Paint()..color = accent.withOpacity(0.07));
    // icon circle
    canvas.drawCircle(Offset(s.width / 2, s.height * 0.5), s.width * 0.078,
        Paint()..color = Colors.black.withOpacity(0.55));
    final tp = TextPainter(
        text: TextSpan(text: icon, style: TextStyle(fontSize: s.width * 0.06)),
        textDirection: TextDirection.ltr)
      ..layout();
    tp.paint(canvas,
        Offset(s.width / 2 - tp.width / 2, s.height * 0.5 - tp.height / 2));
    // HUD corners
    final hud = Paint()
      ..color = accent.withOpacity(0.55)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    for (final c in [
      Offset(0, 0),
      Offset(s.width, 0),
      Offset(0, s.height),
      Offset(s.width, s.height)
    ]) {
      final dx = c.dx == 0 ? 1.0 : -1.0;
      final dy = c.dy == 0 ? 1.0 : -1.0;
      canvas.drawLine(c, Offset(c.dx, c.dy + s.height * 0.07 * dy), hud);
      canvas.drawLine(c, Offset(c.dx + s.width * 0.033 * dx, c.dy), hud);
    }
    // timestamp chip
    final chipRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
            s.width * 0.022, s.height * 0.9, s.width * 0.22, s.height * 0.067),
        Radius.circular(s.height * 0.017));
    canvas.drawRRect(chipRect, Paint()..color = Colors.black.withOpacity(0.5));
    final tsp = TextPainter(
        text: TextSpan(
            text: 'PupCam · $timeLabel',
            style: TextStyle(
                color: accent.withOpacity(0.85), fontSize: s.height * 0.039)),
        textDirection: TextDirection.ltr)
      ..layout(maxWidth: s.width * 0.2);
    tsp.paint(canvas, Offset(s.width * 0.033, s.height * 0.912));
  }

  @override
  bool shouldRepaint(_SnapshotPainter old) =>
      old.seed != seed || old.accent != accent;
}

class _AlertVideoPainter extends CustomPainter {
  final int seed;
  final Color accent;
  _AlertVideoPainter({required this.seed, required this.accent});
  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawRect(Rect.fromLTWH(0, 0, s.width, s.height),
        Paint()..color = const Color(0xFF0A1208));
    final road = Path()
      ..moveTo(s.width * (40 + seed * 5) / 200, s.height)
      ..lineTo(s.width * (90 + seed * 2) / 200, s.height * 48 / 112)
      ..lineTo(s.width * (110 - seed) / 200, s.height * 48 / 112)
      ..lineTo(s.width * (160 - seed * 4) / 200, s.height)
      ..close();
    canvas.drawPath(road, Paint()..color = const Color(0xFF141A12));
    canvas.drawRect(Rect.fromLTWH(0, 0, s.width, s.height),
        Paint()..color = accent.withOpacity(0.05));
    canvas.drawCircle(Offset(s.width / 2, s.height * 0.5), s.width * 0.09,
        Paint()..color = Colors.black.withOpacity(0.5));
    final tri = Path()
      ..moveTo(s.width * 0.47, s.height * 0.42)
      ..lineTo(s.width * 0.47, s.height * 0.58)
      ..lineTo(s.width * 0.56, s.height * 0.5)
      ..close();
    canvas.drawPath(tri, Paint()..color = Colors.white.withOpacity(0.9));
  }

  @override
  bool shouldRepaint(_AlertVideoPainter old) => old.seed != seed;
}

// ─── Alert Detail Page ──────────────────────────────────────────────────────────
class _AlertDetailPage extends StatelessWidget {
  final String alertId; // Changed to String
  const _AlertDetailPage({required this.alertId});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AlertsProvider>();
    final a = p.getById(alertId);
    final s = kSeverityInfo[a.severity]!;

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
                    Text('${s.icon} ${a.title}',
                        style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    Text('${a.date} · ${a.time}',
                        style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: Colors.white.withOpacity(0.4))),
                  ])),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                    color: s.color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: s.color.withOpacity(0.3))),
                child: Text(s.label,
                    style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: s.color)),
              ),
            ]),
            const SizedBox(height: 16),

            // Event Information
            _card(
                borderColor: s.color.withOpacity(0.3),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('📋 EVENT INFORMATION',
                          style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: s.color,
                              letterSpacing: 0.6)),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(child: _infoCol('Type', s.label, s.color)),
                        Expanded(child: _infoCol('Time', a.time, Colors.white)),
                        Expanded(
                            child: _infoCol('Severity',
                                '${s.badgeDot} ${s.badgeLabel}', Colors.white)),
                      ]),
                      const SizedBox(height: 12),
                      Container(
                          padding: const EdgeInsets.only(top: 12),
                          decoration: BoxDecoration(
                              border: Border(
                                  top: BorderSide(
                                      color: Colors.white.withOpacity(0.06)))),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Description',
                                    style: GoogleFonts.poppins(
                                        fontSize: 10,
                                        color: Colors.white.withOpacity(0.4))),
                                const SizedBox(height: 4),
                                Text(a.description,
                                    style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        color: Colors.white,
                                        height: 1.4)),
                              ])),
                    ])),
            const SizedBox(height: 14),

            // Snapshot
            _card(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  _label('📸 EVENT SNAPSHOT'),
                  const SizedBox(height: 10),
                  AspectRatio(
                      aspectRatio: 16 / 8,
                      child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: CustomPaint(
                              painter: _SnapshotPainter(
                                  seed: a.snapshotSeed,
                                  accent: s.color,
                                  icon: s.icon,
                                  timeLabel: a.time),
                              size: Size.infinite))),
                ])),
            const SizedBox(height: 14),

            // Related Video
            _card(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  _label('🎥 RELATED VIDEO'),
                  const SizedBox(height: 10),
                  AspectRatio(
                      aspectRatio: 16 / 9,
                      child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: CustomPaint(
                              painter: _AlertVideoPainter(
                                  seed: a.videoSeed, accent: s.color),
                              size: Size.infinite))),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(
                        child: _videoBtn(
                            Icons.play_arrow_rounded, 'Play', s.color, true)),
                    const SizedBox(width: 8),
                    Expanded(
                        child: _videoBtn(Icons.download_rounded, 'Download',
                            s.color, false)),
                    const SizedBox(width: 8),
                    Expanded(
                        child: _videoBtn(
                            Icons.share_rounded, 'Share', s.color, false)),
                  ]),
                ])),
            const SizedBox(height: 14),

            // AI Analysis
            if (a.aiAnalysis.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: C.blue.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: C.blue.withOpacity(0.2))),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        const Icon(Icons.psychology_rounded,
                            color: C.blue, size: 16),
                        const SizedBox(width: 8),
                        Text('AI ANALYSIS',
                            style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: C.blue,
                                letterSpacing: 0.6)),
                      ]),
                      const SizedBox(height: 10),
                      for (final line in a.aiAnalysis)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Container(
                                        width: 5,
                                        height: 5,
                                        decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: C.blue))),
                                const SizedBox(width: 8),
                                Expanded(
                                    child: Text(line,
                                        style: GoogleFonts.poppins(
                                            fontSize: 13,
                                            color: Colors.white,
                                            height: 1.35))),
                              ]),
                        ),
                    ]),
              ),
            if (a.aiAnalysis.isNotEmpty) const SizedBox(height: 14),

            // Quick actions
            Row(children: [
              Expanded(
                  child: _quickBottomBtn(
                      context, Icons.done_all_rounded, 'Mark Read', C.primary,
                      () {
                context.read<AlertsProvider>().markRead(a.id);
              })),
              const SizedBox(width: 8),
              Expanded(
                  child: _quickBottomBtn(
                      context, Icons.description_rounded, 'Export', C.blue, () {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Exporting alert...')));
              })),
              const SizedBox(width: 8),
              Expanded(
                  child: _quickBottomBtn(
                      context, Icons.delete_rounded, 'Delete', C.red, () {
                context.read<AlertsProvider>().delete(a.id);
                Navigator.pop(context);
              })),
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

Widget _card({required Widget child, Color? borderColor}) => Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: const Color(0xD8161B16),
          borderRadius: BorderRadius.circular(16),
          border:
              Border.all(color: borderColor ?? C.primary.withOpacity(0.18))),
      child: child,
    );

Widget _infoCol(String label, String value, Color color) =>
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label,
          style: GoogleFonts.poppins(
              fontSize: 10, color: Colors.white.withOpacity(0.4))),
      const SizedBox(height: 3),
      Text(value,
          style: GoogleFonts.poppins(
              fontSize: 12, fontWeight: FontWeight.w600, color: color),
          maxLines: 1,
          overflow: TextOverflow.ellipsis),
    ]);

Widget _videoBtn(IconData icon, String label, Color accent, bool primary) =>
    Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(
        color:
            primary ? accent.withOpacity(0.15) : Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: primary
                ? accent.withOpacity(0.35)
                : Colors.white.withOpacity(0.1)),
      ),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon,
            size: 15, color: primary ? accent : Colors.white.withOpacity(0.5)),
        const SizedBox(width: 6),
        Text(label,
            style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: primary ? accent : Colors.white.withOpacity(0.5))),
      ]),
    );

Widget _quickBottomBtn(BuildContext context, IconData icon, String label,
        Color color, VoidCallback onTap) =>
    GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.28))),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(height: 4),
          Text(label,
              style: GoogleFonts.poppins(
                  fontSize: 10, fontWeight: FontWeight.w600, color: color)),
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
    'Unread Only'
  ];
  final Set<String> _active = {'Today'};

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          Text('Filter Alerts',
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
