import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme.dart';

class HomeScreenUIOnly extends StatelessWidget {
  const HomeScreenUIOnly({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(),
              const SizedBox(height: 18),
              _statusChips(),
              const SizedBox(height: 18),
              _cameraPlaceholderCard(),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(child: _pupStatusCard()),
                  const SizedBox(width: 12),
                  Expanded(child: _safetyScoreCard()),
                ],
              ),
              const SizedBox(height: 16),
              _quickActionsCard(),
              const SizedBox(height: 16),
              _todayDriveCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Good Morning, Boss',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: C.primary,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'PupCam is Watching 👀',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: C.fillGreen,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: C.border),
          ),
          child: const Icon(Icons.shield_rounded, color: C.primary, size: 20),
        ),
      ],
    );
  }

  Widget _statusChips() {
    final items = [
      ('PupCam', Icons.videocam_rounded),
      ('GPS', Icons.location_on_rounded),
      ('Wi‑Fi', Icons.wifi_rounded),
      ('21GB', Icons.storage_rounded),
    ];

    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = items[index];
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: C.fillGreen,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: C.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(item.$2, size: 12, color: C.primary),
                const SizedBox(width: 6),
                Text(
                  item.$1,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: C.primary,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _cameraPlaceholderCard() {
    return Container(
      width: double.infinity,
      height: 210,
      decoration: BoxDecoration(
        color: const Color(0xFF090C09),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: C.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: C.fillGreen,
              shape: BoxShape.circle,
              border: Border.all(color: C.borderHi),
            ),
            child: const Icon(Icons.videocam, color: C.primary, size: 34),
          ),
          const SizedBox(height: 16),
          Text(
            'Camera Feed',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Live stream will appear here',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: C.textSec,
            ),
          ),
        ],
      ),
    );
  }

  Widget _pupStatusCard() {
    return _dashboardCard(
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Pup Status',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: C.fillGreen,
              shape: BoxShape.circle,
              border: Border.all(color: C.borderHi),
            ),
            child: const Icon(Icons.pets_rounded, color: C.primary, size: 28),
          ),
          const SizedBox(height: 12),
          Text(
            '--',
            style: GoogleFonts.poppins(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Waiting for AI status...',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: C.textSec,
            ),
          ),
        ],
      ),
    );
  }

  Widget _safetyScoreCard() {
    return _dashboardCard(
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Safety Score',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: C.fillGreen,
              shape: BoxShape.circle,
              border: Border.all(color: C.borderHi),
            ),
            child: Center(
              child: Text(
                '--',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'No driving data',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: C.textSec,
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickActionsCard() {
    final actions = [
      ('Save Clip', Icons.bookmark_rounded, C.primary),
      ('Snapshot', Icons.camera_alt_rounded, C.blue),
      ('Find Car', Icons.location_on_rounded, C.amber),
      ('Mute', Icons.volume_up_rounded, Colors.grey),
    ];

    return _dashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Actions',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: List.generate(actions.length, (index) {
              final action = actions[index];
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: index < actions.length - 1 ? 10 : 0),
                  child: TextButton(
                    onPressed: () {},
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      backgroundColor: action.$3.withOpacity(0.12),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(action.$2, color: action.$3, size: 20),
                        const SizedBox(height: 8),
                        Text(
                          action.$1,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _todayDriveCard() {
    final stats = [
      ('Distance', '0 km', Icons.trending_up_rounded, C.primary),
      ('Duration', '00:00', Icons.access_time_rounded, C.blue),
      ('Trips', '0', Icons.route_rounded, C.primary),
      ('Average Speed', '0 km/h', Icons.speed_rounded, C.amber),
    ];

    return _dashboardCard(
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Today\'s Drive',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: stats.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.5,
            ),
            itemBuilder: (context, index) {
              final item = stats[index];
              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: C.fillGreen,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: C.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(item.$3, color: item.$4, size: 18),
                    const Spacer(),
                    Text(
                      item.$2,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.$1,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: C.textSec,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _dashboardCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF111911),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: C.border),
      ),
      child: child,
    );
  }
}
