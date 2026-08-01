import 'package:flutter/material.dart';

// ─── Recording ───────────────────────────────────────────────────────────────
enum RecordingType { normal, emergency, saved }

enum RecordingBadge { normal, drowsiness, overspeed, collision, parking, saved }

class BadgeInfo {
  final String label;
  final String icon;
  final Color color;
  const BadgeInfo(this.label, this.icon, this.color);
}

const Map<RecordingBadge, BadgeInfo> kBadgeInfo = {
  RecordingBadge.normal: BadgeInfo('Normal', '🟢', Color(0xFF4CAF50)),
  RecordingBadge.drowsiness: BadgeInfo('Drowsiness', '😴', Color(0xFFFFC107)),
  RecordingBadge.overspeed: BadgeInfo('Overspeed', '⚠️', Color(0xFFFF9800)),
  RecordingBadge.collision: BadgeInfo('Collision', '🚨', Color(0xFFEF5350)),
  RecordingBadge.parking: BadgeInfo('Parking Impact', '🚗', Color(0xFF29B6F6)),
  RecordingBadge.saved: BadgeInfo('Saved', '⭐', Color(0xFFFFD700)),
};

class Recording {
  final int id;
  final String title;
  final String date;
  final String time;
  final String duration;
  final String resolution;
  final String size;
  final String speed;
  final String gps;
  final RecordingType type;
  final RecordingBadge badgeType;
  bool isLocked;
  bool isSaved;

  Recording({
    required this.id,
    required this.title,
    required this.date,
    required this.time,
    required this.duration,
    required this.resolution,
    required this.size,
    required this.speed,
    required this.gps,
    required this.type,
    required this.badgeType,
    this.isLocked = false,
    this.isSaved = false,
  });

  String get badge => kBadgeInfo[badgeType]!.label;
}

List<Recording> seedRecordings() => [
      Recording(
          id: 1,
          title: 'Clip_2026_06_20_1035',
          date: 'Today',
          time: '10:35 AM',
          duration: '3 min',
          resolution: '1080p',
          size: '420 MB',
          speed: '62 km/h',
          gps: '3.1478° N, 101.6953° E',
          type: RecordingType.normal,
          badgeType: RecordingBadge.normal),
      Recording(
          id: 2,
          title: 'Clip_2026_06_20_0842',
          date: 'Today',
          time: '8:42 AM',
          duration: '5 min',
          resolution: '1080p',
          size: '680 MB',
          speed: '55 km/h',
          gps: '3.1512° N, 101.7021° E',
          type: RecordingType.normal,
          badgeType: RecordingBadge.drowsiness),
      Recording(
          id: 3,
          title: 'Clip_2026_06_20_0710',
          date: 'Today',
          time: '7:10 AM',
          duration: '2 min',
          resolution: '1080p',
          size: '260 MB',
          speed: '98 km/h',
          gps: '3.1388° N, 101.6802° E',
          type: RecordingType.normal,
          badgeType: RecordingBadge.overspeed),
      Recording(
          id: 4,
          title: 'Emergency_2026_06_20_0815',
          date: 'Today',
          time: '8:15 AM',
          duration: '1 min',
          resolution: '1080p',
          size: '140 MB',
          speed: '45 km/h',
          gps: '3.1499° N, 101.6977° E',
          type: RecordingType.emergency,
          badgeType: RecordingBadge.collision,
          isLocked: true),
      Recording(
          id: 5,
          title: 'Parking_2026_06_19_2145',
          date: 'Yesterday',
          time: '9:45 PM',
          duration: '30 sec',
          resolution: '1080p',
          size: '65 MB',
          speed: '0 km/h',
          gps: '3.1402° N, 101.6888° E',
          type: RecordingType.emergency,
          badgeType: RecordingBadge.parking,
          isLocked: true),
      Recording(
          id: 6,
          title: 'Saved_Clip_2026_06_19_1530',
          date: 'Yesterday',
          time: '3:30 PM',
          duration: '1 min',
          resolution: '1080p',
          size: '130 MB',
          speed: '38 km/h',
          gps: '3.1455° N, 101.6920° E',
          type: RecordingType.saved,
          badgeType: RecordingBadge.saved,
          isSaved: true),
      Recording(
          id: 7,
          title: 'Saved_Scenic_2026_06_18',
          date: 'Jun 18',
          time: '6:12 PM',
          duration: '2 min',
          resolution: '1080p',
          size: '270 MB',
          speed: '52 km/h',
          gps: '3.1377° N, 101.6841° E',
          type: RecordingType.saved,
          badgeType: RecordingBadge.saved,
          isSaved: true),
    ];

// ─── Trip ────────────────────────────────────────────────────────────────────
enum TripTab { today, week, month }

class TripEvent {
  final String time;
  final String label;
  final String icon;
  final Color color;
  const TripEvent(this.time, this.label, this.icon, this.color);
}

class TripVideo {
  final String label;
  final String duration;
  final int seed;
  const TripVideo(this.label, this.duration, this.seed);
}

class Trip {
  final int id;
  final String name;
  final String emoji;
  final String date;
  final String startTime;
  final String endTime;
  final double distanceKm;
  final String duration;
  final int durationMin;
  final int safetyScore;
  final double avgSpeed;
  final double maxSpeed;
  final int alertCount;
  final String from;
  final String to;
  final List<TripTab> tabs;
  bool favorite;
  final int phoneUsage;
  final int harshBraking;
  final int overspeedEvents;
  final String drowsiness;
  final List<TripEvent> events;
  final List<TripVideo> videos;

  Trip({
    required this.id,
    required this.name,
    required this.emoji,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.distanceKm,
    required this.duration,
    required this.durationMin,
    required this.safetyScore,
    required this.avgSpeed,
    required this.maxSpeed,
    required this.alertCount,
    required this.from,
    required this.to,
    required this.tabs,
    this.favorite = false,
    this.phoneUsage = 0,
    this.harshBraking = 0,
    this.overspeedEvents = 0,
    this.drowsiness = 'None',
    this.events = const [],
    this.videos = const [],
  });
}

List<Trip> seedTrips() => [
      Trip(
          id: 1,
          name: 'Office Trip',
          emoji: '🏢',
          date: 'Today',
          startTime: '9:10 AM',
          endTime: '9:45 AM',
          distanceKm: 14,
          duration: '35 min',
          durationMin: 35,
          safetyScore: 95,
          avgSpeed: 42,
          maxSpeed: 61,
          alertCount: 1,
          from: 'Home, Sector 21',
          to: 'Office, Connaught Place',
          tabs: [TripTab.today, TripTab.week, TripTab.month],
          favorite: true,
          phoneUsage: 0,
          harshBraking: 1,
          overspeedEvents: 0,
          drowsiness: 'None',
          events: [
            const TripEvent('9:15 AM', 'Hard Brake', '⚠️', Color(0xFFFF9800)),
            const TripEvent('9:25 AM', 'Clip Saved', '📹', Color(0xFF4CAF50)),
            const TripEvent(
                '9:45 AM', 'Destination Reached', '📍', Color(0xFF29B6F6))
          ],
          videos: [
            const TripVideo('Front Camera', '35 min', 1),
            const TripVideo('Cabin Camera', '35 min', 3)
          ]),
      Trip(
          id: 2,
          name: 'Grocery Trip',
          emoji: '🛒',
          date: 'Today',
          startTime: '12:30 PM',
          endTime: '1:10 PM',
          distanceKm: 8,
          duration: '40 min',
          durationMin: 40,
          safetyScore: 88,
          avgSpeed: 28,
          maxSpeed: 55,
          alertCount: 1,
          from: 'Office, Connaught Place',
          to: 'D-Mart, Rajouri Garden',
          tabs: [TripTab.today, TripTab.week, TripTab.month],
          favorite: false,
          phoneUsage: 1,
          harshBraking: 0,
          overspeedEvents: 1,
          drowsiness: 'None',
          events: [
            const TripEvent(
                '12:42 PM', 'Phone Detected', '📱', Color(0xFFEF5350)),
            const TripEvent('12:55 PM', 'Overspeed', '⚠️', Color(0xFFFF9800)),
            const TripEvent(
                '1:10 PM', 'Destination Reached', '📍', Color(0xFF29B6F6))
          ],
          videos: [const TripVideo('Front Camera', '40 min', 2)]),
      Trip(
          id: 3,
          name: 'Home Trip',
          emoji: '🏠',
          date: 'Today',
          startTime: '6:15 PM',
          endTime: '6:50 PM',
          distanceKm: 16,
          duration: '35 min',
          durationMin: 35,
          safetyScore: 90,
          avgSpeed: 38,
          maxSpeed: 68,
          alertCount: 2,
          from: 'Office, Connaught Place',
          to: 'Home, Sector 21',
          tabs: [TripTab.today, TripTab.week, TripTab.month],
          favorite: false,
          phoneUsage: 0,
          harshBraking: 0,
          overspeedEvents: 2,
          drowsiness: 'Mild',
          events: [
            const TripEvent(
                '6:22 PM', 'Drowsiness Detected', '😴', Color(0xFFFFC107)),
            const TripEvent('6:38 PM', 'Overspeed x2', '⚠️', Color(0xFFFF9800)),
            const TripEvent(
                '6:50 PM', 'Destination Reached', '📍', Color(0xFF29B6F6))
          ],
          videos: [
            const TripVideo('Front Camera', '35 min', 4),
            const TripVideo('Cabin Camera', '35 min', 6)
          ]),
      Trip(
          id: 4,
          name: 'Night Drive',
          emoji: '🌙',
          date: 'Today',
          startTime: '9:30 PM',
          endTime: '10:05 PM',
          distanceKm: 22,
          duration: '35 min',
          durationMin: 35,
          safetyScore: 74,
          avgSpeed: 52,
          maxSpeed: 82,
          alertCount: 3,
          from: 'Home, Sector 21',
          to: 'India Gate, New Delhi',
          tabs: [TripTab.today, TripTab.week, TripTab.month],
          favorite: false,
          phoneUsage: 2,
          harshBraking: 3,
          overspeedEvents: 4,
          drowsiness: 'Moderate',
          events: [
            const TripEvent(
                '9:38 PM', 'Drowsiness Alert', '😴', Color(0xFFFFC107)),
            const TripEvent(
                '9:44 PM', 'Phone Detected', '📱', Color(0xFFEF5350)),
            const TripEvent('9:51 PM', 'Hard Brake', '⚠️', Color(0xFFFF9800)),
            const TripEvent(
                '10:05 PM', 'Destination Reached', '📍', Color(0xFF29B6F6))
          ],
          videos: [const TripVideo('Front Camera', '35 min', 5)]),
      Trip(
          id: 5,
          name: 'Weekend Drive',
          emoji: '🌄',
          date: 'Jun 20',
          startTime: '8:00 AM',
          endTime: '9:15 AM',
          distanceKm: 48,
          duration: '1h 15m',
          durationMin: 75,
          safetyScore: 82,
          avgSpeed: 62,
          maxSpeed: 95,
          alertCount: 2,
          from: 'Home, Sector 21',
          to: 'IGI Airport T3',
          tabs: [TripTab.week, TripTab.month],
          favorite: true,
          phoneUsage: 0,
          harshBraking: 2,
          overspeedEvents: 3,
          drowsiness: 'None',
          events: [
            const TripEvent('8:18 AM', 'Overspeed', '⚠️', Color(0xFFFF9800)),
            const TripEvent('8:40 AM', 'Hard Brake', '⚠️', Color(0xFFFF9800)),
            const TripEvent(
                '9:15 AM', 'Destination Reached', '📍', Color(0xFF29B6F6))
          ],
          videos: [const TripVideo('Front Camera', '75 min', 7)]),
    ];

// ─── Alert ───────────────────────────────────────────────────────────────────
enum AlertSeverity { critical, warning, ai, info }

enum AlertTab { all, critical, warning, ai }

class SeverityInfo {
  final Color color;
  final String icon;
  final String label;
  final String badgeDot;
  final String badgeLabel;
  const SeverityInfo(
      this.color, this.icon, this.label, this.badgeDot, this.badgeLabel);
}

const Map<AlertSeverity, SeverityInfo> kSeverityInfo = {
  AlertSeverity.critical:
      SeverityInfo(Color(0xFFEF5350), '🚨', 'Critical', '🔴', 'High'),
  AlertSeverity.warning:
      SeverityInfo(Color(0xFFFF9800), '⚠️', 'Warning', '🟡', 'Medium'),
  AlertSeverity.ai:
      SeverityInfo(Color(0xFF29B6F6), '🧠', 'AI Alert', '🟡', 'Medium'),
  AlertSeverity.info:
      SeverityInfo(Color(0xFF4CAF50), 'ℹ️', 'Info', '🟢', 'Low'),
};

class AlertItem {
  final String id;
  final String title;
  final String description;
  final String time;
  final String date;
  final AlertSeverity severity;
  final int videoSeed;
  final int snapshotSeed;
  final String? speed;
  final List<String> aiAnalysis;
  final String? eventType;
  bool isRead;

  AlertItem({
    required this.id,
    required this.title,
    required this.description,
    required this.time,
    required this.date,
    required this.severity,
    this.videoSeed = 1,
    this.snapshotSeed = 1,
    this.speed,
    this.aiAnalysis = const [],
    this.eventType,
    this.isRead = false,
  });

  String get icon => kSeverityInfo[severity]!.icon;
}

List<AlertItem> seedAlerts() => [
      AlertItem(
          id: '1',
          title: 'Collision Detected',
          description:
              'Emergency clip auto-saved. Impact detected at front bumper.',
          time: '10:15 AM',
          date: 'Today',
          severity: AlertSeverity.critical,
          speed: '42 km/h',
          videoSeed: 4,
          snapshotSeed: 1,
          aiAnalysis: [
            'Sudden deceleration of 8.2g detected',
            'Front collision zone triggered',
            'Emergency clip locked and saved',
            'Airbag sensor spike recorded'
          ]),
      AlertItem(
          id: '2',
          title: 'Drowsiness Alert',
          description: 'Driver appeared sleepy. Eyes closed for 3.2 seconds.',
          time: '9:48 AM',
          date: 'Today',
          severity: AlertSeverity.ai,
          speed: '55 km/h',
          videoSeed: 2,
          snapshotSeed: 2,
          aiAnalysis: [
            'Eyes closed for 3.2 seconds',
            'Head tilt detected (18°)',
            'Blink rate dropped below threshold',
            'Rest break recommended'
          ]),
      AlertItem(
          id: '3',
          title: 'Overspeed Warning',
          description: 'Speed exceeded 80 km/h in a 60 km/h zone.',
          time: '8:32 AM',
          date: 'Today',
          severity: AlertSeverity.warning,
          speed: '84 km/h',
          videoSeed: 3,
          snapshotSeed: 3,
          isRead: true,
          aiAnalysis: [
            'Speed limit: 60 km/h',
            'Recorded speed: 84 km/h',
            'Duration over limit: 12 seconds',
            'Zone: Federal Highway'
          ]),
      AlertItem(
          id: '4',
          title: 'Phone Usage Detected',
          description: 'Driver picked up phone while driving.',
          time: '7:55 AM',
          date: 'Today',
          severity: AlertSeverity.ai,
          speed: '38 km/h',
          videoSeed: 5,
          snapshotSeed: 4,
          isRead: true,
          aiAnalysis: [
            'Phone held for 8 seconds',
            'Gaze deviation detected',
            'Lane drift warning suppressed',
            'Event clip saved'
          ]),
      AlertItem(
          id: '5',
          title: 'Clip Saved',
          description: 'Manual clip saved by voice command.',
          time: '7:45 AM',
          date: 'Today',
          severity: AlertSeverity.info,
          speed: '30 km/h',
          videoSeed: 1,
          snapshotSeed: 5,
          isRead: true,
          aiAnalysis: [
            'Voice trigger: "Pup, save clip"',
            'Clip duration: 60 seconds',
            'Resolution: 1080p',
            'Storage used: 130 MB'
          ]),
      AlertItem(
          id: '6',
          title: 'Harsh Braking',
          description: 'Sudden brake applied, deceleration 4.1g.',
          time: '6:50 PM',
          date: 'Yesterday',
          severity: AlertSeverity.warning,
          speed: '62 km/h',
          videoSeed: 6,
          snapshotSeed: 6,
          isRead: true,
          aiAnalysis: [
            'Deceleration: 4.1g',
            'Near-miss object detected',
            'ABS activated for 1.2 sec',
            'Clip auto-saved'
          ]),
      AlertItem(
          id: '7',
          title: 'Parking Impact',
          description: 'Minor impact detected while vehicle was parked.',
          time: '9:22 PM',
          date: 'Yesterday',
          severity: AlertSeverity.critical,
          speed: '0 km/h',
          videoSeed: 7,
          snapshotSeed: 7,
          aiAnalysis: [
            'Impact force: 2.8g lateral',
            'Vehicle stationary at time of impact',
            'Parking clip saved (30 sec)',
            'GPS stamped for insurance'
          ]),
    ];
