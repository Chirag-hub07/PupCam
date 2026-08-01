import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../theme.dart';
import '../models.dart';
import '../providers/recordings_provider.dart';

class RecordingsScreen extends StatelessWidget {
  const RecordingsScreen({super.key});

  void _playClip(BuildContext ctx, Recording r) {
    showModalBottomSheet(
      context: ctx,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _MiniPlayerSheet(recording: r),
    );
  }

  void _showFilter(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx,
      backgroundColor: C.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => const _FilterSheet(),
    );
  }

  void _moreOptions(BuildContext ctx, Recording r) {
    final p = ctx.read<RecordingsProvider>();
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
              margin: const EdgeInsets.only(bottom: 18),
              decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2))),
          Text(r.title,
              style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white)),
          const SizedBox(height: 16),
          for (final item in [
            {'icon': Icons.videocam_rounded, 'label': 'Rename'},
            {
              'icon': r.isLocked ? Icons.lock_open_rounded : Icons.lock_rounded,
              'label': r.isLocked ? 'Unlock Clip' : 'Lock Clip'
            },
            {'icon': Icons.file_download_rounded, 'label': 'Export Video'},
          ])
            ListTile(
              leading:
                  Icon(item['icon'] as IconData, color: C.primary, size: 20),
              title: Text(item['label'] as String,
                  style:
                      GoogleFonts.poppins(fontSize: 13, color: Colors.white)),
              contentPadding: EdgeInsets.zero,
              onTap: () {
                Navigator.pop(ctx);
                if ((item['label'] as String) == 'Lock Clip' ||
                    (item['label'] as String) == 'Unlock Clip') {
                  p.toggleLock(r.id);
                }
                ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                    content: Text('${item['label']} — ${r.title}'),
                    duration: const Duration(seconds: 2)));
              },
            ),
          const Divider(color: C.border),
          ListTile(
            leading: const Icon(Icons.delete_rounded, color: C.red, size: 20),
            title: Text('Delete',
                style: GoogleFonts.poppins(fontSize: 13, color: C.red)),
            contentPadding: EdgeInsets.zero,
            onTap: () {
              Navigator.pop(ctx);
              p.delete(r.id);
            },
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<RecordingsProvider>();
    final tabs = [
      {
        'type': RecordingType.normal,
        'label': 'Normal',
        'icon': Icons.movie_rounded
      },
      {
        'type': RecordingType.emergency,
        'label': 'Emergency',
        'icon': Icons.warning_amber_rounded
      },
      {
        'type': RecordingType.saved,
        'label': 'Saved',
        'icon': Icons.star_rounded
      },
    ];

    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
          child: Stack(children: [
        Column(children: [
          // Header
          Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Row(children: [
                Text('📹 Recordings',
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
                      const Icon(Icons.tune_rounded,
                          color: C.primary, size: 16),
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
                  hintText: 'Search clips by name, time, or event...',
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
                children: tabs.map((t) {
              final type = t['type'] as RecordingType;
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
                          color:
                              active ? C.primary.withOpacity(0.45) : C.border),
                    ),
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(t['icon'] as IconData,
                              size: 14, color: active ? C.primary : C.textMute),
                          const SizedBox(width: 5),
                          Text(t['label'] as String,
                              style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: active ? C.primary : C.textSec)),
                          const SizedBox(width: 5),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: active
                                  ? C.primary.withOpacity(0.25)
                                  : Colors.white.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text('${p.countOf(type)}',
                                style: GoogleFonts.poppins(
                                    fontSize: 9,
                                    color: active ? C.primary : C.textMute)),
                          ),
                        ]),
                  ),
                ),
              ));
            }).toList()),
          ),

          // List
          Expanded(
            child: p.filtered.isEmpty
                ? Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.videocam_off_rounded,
                        color: C.textMute, size: 48),
                    const SizedBox(height: 12),
                    Text(
                        p.query.isNotEmpty
                            ? 'No clips match your search'
                            : 'No clips in this category',
                        style: GoogleFonts.poppins(
                            fontSize: 14, color: C.textMute)),
                  ]))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                    itemCount: p.filtered.length,
                    itemBuilder: (ctx, i) {
                      final r = p.filtered[i];
                      final b = kBadgeInfo[r.badgeType]!;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xD8161B16), // rgba(22,27,22,0.85)
                          borderRadius: BorderRadius.circular(16),
                          border:
                              Border.all(color: C.primary.withOpacity(0.15)),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Thumbnail with badge overlay
                              GestureDetector(
                                onTap: () => _playClip(context, r),
                                child: AspectRatio(
                                  aspectRatio: 16 / 9,
                                  child: Stack(children: [
                                    Container(color: const Color(0xFF0D1A10)),
                                    CustomPaint(
                                        painter: _ClipThumbPainter(
                                            seed: r.id, accent: b.color),
                                        size: Size.infinite),
                                    Positioned(
                                      top: 8,
                                      left: 8,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 6, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: b.color.withOpacity(0.15),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          border: Border.all(
                                              color: b.color.withOpacity(0.4)),
                                        ),
                                        child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(b.icon,
                                                  style: const TextStyle(
                                                      fontSize: 9)),
                                              const SizedBox(width: 3),
                                              Text(b.label,
                                                  style: GoogleFonts.poppins(
                                                      fontSize: 8,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: b.color)),
                                            ]),
                                      ),
                                    ),
                                    Center(
                                        child: Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                          color: Colors.black.withOpacity(0.45),
                                          shape: BoxShape.circle),
                                      child: const Icon(
                                          Icons.play_arrow_rounded,
                                          color: Colors.white,
                                          size: 20),
                                    )),
                                  ]),
                                ),
                              ),

                              // Info
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(14, 10, 14, 10),
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(children: [
                                        Expanded(
                                            child: Text(r.title,
                                                style: GoogleFonts.poppins(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w600,
                                                    color: Colors.white),
                                                maxLines: 1,
                                                overflow:
                                                    TextOverflow.ellipsis)),
                                        if (r.isLocked)
                                          const Padding(
                                              padding: EdgeInsets.only(left: 6),
                                              child: Icon(Icons.lock_rounded,
                                                  color: C.amber, size: 14)),
                                      ]),
                                      const SizedBox(height: 6),
                                      Wrap(
                                          spacing: 6,
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          children: [
                                            Text('${r.date} · ${r.time}',
                                                style: GoogleFonts.poppins(
                                                    fontSize: 11,
                                                    color: C.textMute)),
                                            Text('•',
                                                style: GoogleFonts.poppins(
                                                    fontSize: 11,
                                                    color: C.textMute
                                                        .withOpacity(0.6))),
                                            Text(r.duration,
                                                style: GoogleFonts.poppins(
                                                    fontSize: 11,
                                                    color: C.textMute)),
                                            Text('•',
                                                style: GoogleFonts.poppins(
                                                    fontSize: 11,
                                                    color: C.textMute
                                                        .withOpacity(0.6))),
                                            Text(r.resolution,
                                                style: GoogleFonts.poppins(
                                                    fontSize: 11,
                                                    color: C.textMute)),
                                          ]),
                                      const SizedBox(height: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                            color:
                                                Colors.white.withOpacity(0.06),
                                            borderRadius:
                                                BorderRadius.circular(20)),
                                        child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.sd_card_rounded,
                                                  size: 11, color: C.textMute),
                                              const SizedBox(width: 4),
                                              Text(r.size,
                                                  style: GoogleFonts.poppins(
                                                      fontSize: 10,
                                                      color: C.textMute)),
                                            ]),
                                      ),
                                    ]),
                              ),

                              // Action row
                              Container(
                                decoration: BoxDecoration(
                                    border: Border(
                                        top: BorderSide(
                                            color:
                                                C.primary.withOpacity(0.1)))),
                                child: Row(children: [
                                  Expanded(
                                      child: _actionBtn(
                                          Icons.play_arrow_rounded,
                                          'Play',
                                          C.primary,
                                          () => _playClip(context, r))),
                                  Container(
                                      width: 1,
                                      height: 20,
                                      color: C.primary.withOpacity(0.12)),
                                  Expanded(
                                      child: r.isLocked
                                          ? _actionBtn(Icons.lock_rounded,
                                              'Locked', C.amber, null)
                                          : _actionBtn(
                                              Icons.download_rounded,
                                              'Download',
                                              Colors.white.withOpacity(0.5),
                                              () => ScaffoldMessenger.of(
                                                      context)
                                                  .showSnackBar(SnackBar(
                                                      content: Text(
                                                          'Downloading: ${r.title}'))))),
                                  Container(
                                      width: 1,
                                      height: 20,
                                      color: C.primary.withOpacity(0.12)),
                                  Expanded(
                                      child: _actionBtn(
                                          Icons.share_rounded,
                                          'Share',
                                          Colors.white.withOpacity(0.5),
                                          () => ScaffoldMessenger.of(context)
                                              .showSnackBar(SnackBar(
                                                  content: Text(
                                                      'Sharing: ${r.title}'))))),
                                  Container(
                                      width: 1,
                                      height: 20,
                                      color: C.primary.withOpacity(0.12)),
                                  IconButton(
                                    icon: Icon(Icons.more_vert_rounded,
                                        color: Colors.white.withOpacity(0.4),
                                        size: 20),
                                    onPressed: () => _moreOptions(context, r),
                                  ),
                                ]),
                              ),
                            ]),
                      );
                    },
                  ),
          ),
        ]),

        // FAB
        Positioned(
          right: 16,
          bottom: 16,
          child: GestureDetector(
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Exporting all clips to Downloads...'))),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [C.primary, C.priDark]),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                      color: C.primary.withOpacity(0.45),
                      blurRadius: 20,
                      offset: const Offset(0, 4))
                ],
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.download_rounded,
                    color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Text('Export All',
                    style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white)),
              ]),
            ),
          ),
        ),
      ])),
    );
  }
}

Widget _actionBtn(
    IconData icon, String label, Color color, VoidCallback? onTap) {
  return InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 5),
        Text(label,
            style: GoogleFonts.poppins(
                fontSize: 11, fontWeight: FontWeight.w600, color: color)),
      ]),
    ),
  );
}

// ─── Clip Thumbnail Painter ────────────────────────────────────────────────────
class _ClipThumbPainter extends CustomPainter {
  final int seed;
  final Color accent;
  _ClipThumbPainter({required this.seed, required this.accent});

  @override
  void paint(Canvas canvas, Size s) {
    final vanX = s.width / 2 + (seed % 3 - 1) * (s.width * 0.06);
    final road = Path()
      ..moveTo(s.width * 0.23 + seed * 2, s.height)
      ..lineTo(vanX - s.width * 0.05, s.height * 0.5)
      ..lineTo(vanX + s.width * 0.05, s.height * 0.5)
      ..lineTo(s.width * 0.77 - seed, s.height)
      ..close();
    canvas.drawPath(road, Paint()..color = const Color(0xFF1A1A1A));
    // center dashed line
    final dash = Paint()
      ..color = Colors.white.withOpacity(0.2)
      ..strokeWidth = 1.5;
    for (double y = s.height; y > s.height * 0.5; y -= 14) {
      canvas.drawLine(Offset(vanX, y), Offset(vanX, y - 7), dash);
    }
    // trees
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(s.width * 0.09, s.height * 0.42),
            width: s.width * 0.1,
            height: s.height * 0.35),
        Paint()..color = const Color(0xFF1A2E14).withOpacity(0.8));
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(s.width * 0.91, s.height * 0.42),
            width: s.width * 0.1,
            height: s.height * 0.35),
        Paint()..color = const Color(0xFF1A2E14).withOpacity(0.8));
    // horizon glow
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(vanX, s.height * 0.5),
            width: s.width * 0.45,
            height: s.height * 0.05),
        Paint()..color = accent.withOpacity(0.06));
    // HUD corners
    final hud = Paint()
      ..color = accent.withOpacity(0.5)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    for (final corner in [
      const Offset(0, 0),
      Offset(s.width, 0),
      Offset(0, s.height),
      Offset(s.width, s.height)
    ]) {
      final dx = corner.dx == 0 ? 1.0 : -1.0;
      final dy = corner.dy == 0 ? 1.0 : -1.0;
      canvas.drawLine(corner, Offset(corner.dx, corner.dy + 10 * dy), hud);
      canvas.drawLine(corner, Offset(corner.dx + 10 * dx, corner.dy), hud);
    }
  }

  @override
  bool shouldRepaint(_ClipThumbPainter old) =>
      old.seed != seed || old.accent != accent;
}

// ─── Mini Player Sheet ─────────────────────────────────────────────────────────
class _MiniPlayerSheet extends StatefulWidget {
  final Recording recording;
  const _MiniPlayerSheet({required this.recording});
  @override
  State<_MiniPlayerSheet> createState() => _MiniPlayerSheetState();
}

class _MiniPlayerSheetState extends State<_MiniPlayerSheet> {
  bool _playing = false;
  double _progress = 22;

  @override
  Widget build(BuildContext context) {
    final r = widget.recording;
    final b = kBadgeInfo[r.badgeType]!;
    return Container(
      decoration: BoxDecoration(
        color: C.bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: C.primary.withOpacity(0.2)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        // Video area
        Stack(children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
              child: CustomPaint(
                  painter: _ClipThumbPainter(seed: r.id, accent: b.color),
                  size: Size.infinite),
            ),
          ),
          Positioned(
              top: 12,
              right: 12,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        shape: BoxShape.circle),
                    child: const Icon(Icons.close_rounded,
                        color: Colors.white, size: 16)),
              )),
        ]),

        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r.title,
                style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white)),
            const SizedBox(height: 2),
            Text('${r.date} · ${r.time} · ${r.duration}',
                style: GoogleFonts.poppins(fontSize: 11, color: C.textMute)),
            const SizedBox(height: 16),

            // Progress bar
            SliderTheme(
              data: SliderThemeData(
                trackHeight: 4,
                activeTrackColor: C.primary,
                inactiveTrackColor: Colors.white.withOpacity(0.12),
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                thumbColor: C.primary,
                overlayShape: SliderComponentShape.noOverlay,
              ),
              child: Slider(
                  value: _progress,
                  min: 0,
                  max: 100,
                  onChanged: (v) => setState(() => _progress = v)),
            ),
            const SizedBox(height: 8),

            // Playback buttons
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.replay_10_rounded,
                  color: Colors.white.withOpacity(0.5), size: 24),
              const SizedBox(width: 28),
              GestureDetector(
                onTap: () => setState(() => _playing = !_playing),
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: C.primary,
                      boxShadow: [
                        BoxShadow(
                            color: C.primary.withOpacity(0.4), blurRadius: 16)
                      ]),
                  child: Icon(
                      _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 26),
                ),
              ),
              const SizedBox(width: 28),
              Icon(Icons.forward_10_rounded,
                  color: Colors.white.withOpacity(0.5), size: 24),
            ]),
            const SizedBox(height: 20),

            // Telemetry
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: C.primary.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: C.primary.withOpacity(0.15))),
              child: Row(children: [
                for (final t in [
                  {
                    'icon': Icons.access_time_rounded,
                    'l': 'Duration',
                    'v': r.duration
                  },
                ])
                  Expanded(
                      child: Column(children: [
                    Icon(t['icon'] as IconData, color: C.primary, size: 16),
                    const SizedBox(height: 4),
                    Text(t['v'] as String,
                        style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.white)),
                    Text(t['l'] as String,
                        style: GoogleFonts.poppins(
                            fontSize: 9, color: C.textMute)),
                  ])),
              ]),
            ),
            const SizedBox(height: 16),

            // Action row
            Row(children: [
              Expanded(
                  child: OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.download_rounded,
                    size: 16, color: C.primary),
                label: Text('Download',
                    style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: C.primary)),
                style: OutlinedButton.styleFrom(
                  backgroundColor: C.primary.withOpacity(0.12),
                  side: BorderSide(color: C.primary.withOpacity(0.3)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              )),
              const SizedBox(width: 12),
              Expanded(
                  child: OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.share_rounded,
                    size: 16, color: Colors.white),
                label: Text('Share',
                    style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white)),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.05),
                  side: BorderSide(color: Colors.white.withOpacity(0.1)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              )),
            ]),
            const SizedBox(height: 20),
          ]),
        ),
      ]),
    );
  }
}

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
    'Custom Date'
  ];
  final Set<String> _active = {'Today', 'Yesterday'};

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          Text('Filter Recordings',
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
                      borderRadius: BorderRadius.circular(6),
                    ),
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
