import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme.dart';
import '../providers/alerts_provider.dart';
import 'home_screen.dart';
import 'recordings_screen.dart';
import 'trips_screen.dart';
import 'alerts_screen.dart';
import 'profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _idx = 0;

  static const _labels = ['Home', 'Recordings', 'Trips', 'Alerts', 'Profile'];
  static const _icons = [
    Icons.home_rounded,
    Icons.videocam_rounded,
    Icons.route_rounded,
    Icons.notifications_rounded,
    Icons.person_rounded,
  ];

  final _screens = const [
    HomeScreen(),
    RecordingsScreen(),
    TripsScreen(),
    AlertsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final unread = context.watch<AlertsProvider>().unread;
    return Scaffold(
      body: IndexedStack(index: _idx, children: _screens),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0E1510),
          border: Border(top: BorderSide(color: C.border, width: 1)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 62,
            child: Row(
              children: List.generate(_labels.length, (i) {
                final active = _idx == i;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _idx = i),
                    behavior: HitTestBehavior.opaque,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Stack(children: [
                          Icon(
                            _icons[i],
                            size: 22,
                            color: active ? C.primary : const Color(0x4DFFFFFF),
                          ),
                          if (i == 3 && unread > 0)
                            Positioned(
                              right: 0,
                              top: 0,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: C.red,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ]),
                        const SizedBox(height: 3),
                        Text(_labels[i],
                            style: TextStyle(
                              fontSize: 9,
                              fontFamily: 'Poppins',
                              color:
                                  active ? C.primary : const Color(0x4DFFFFFF),
                              fontWeight:
                                  active ? FontWeight.w600 : FontWeight.w400,
                            )),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
