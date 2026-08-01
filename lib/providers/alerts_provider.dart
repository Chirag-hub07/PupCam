import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../models.dart';
import '../models/firebase_alert_event.dart';

class AlertsProvider extends ChangeNotifier {
  final DatabaseReference _dbRef =
      FirebaseDatabase.instance.ref('aerofleet/events');
  StreamSubscription<DatabaseEvent>? _subscription;

  List<AlertItem> _all = [];
  bool _isLoading = true;
  Object? _error;

  AlertTab _tab = AlertTab.all;
  String _query = '';
  AlertItem? _detail;

  bool get isLoading => _isLoading;
  Object? get error => _error;
  AlertTab get tab => _tab;
  String get query => _query;
  AlertItem? get detail => _detail;
  int get unread => _all.where((a) => !a.isRead).length;
  List<AlertItem> get all => _all;

  // Local state to preserve read/deleted status during the session
  final Set<String> _readIds = {};
  final Set<String> _deletedIds = {};

  AlertsProvider() {
    _listenToEvents();
  }

  void _listenToEvents() {
    _isLoading = true;
    notifyListeners();

    _subscription = _dbRef.onValue.listen((event) {
      _isLoading = false;
      _error = null;

      final List<AlertItem> newAlerts = [];
      if (event.snapshot.value != null && event.snapshot.value is Map) {
        final Map<dynamic, dynamic> data =
            event.snapshot.value as Map<dynamic, dynamic>;

        data.forEach((key, value) {
          if (value is Map && !_deletedIds.contains(key.toString())) {
            try {
              final firebaseEvent =
                  FirebaseAlertEvent.fromMap(key.toString(), value);
              final alertItem = _mapFirebaseToAlertItem(firebaseEvent);
              if (alertItem != null) {
                newAlerts.add(alertItem);
              }
            } catch (e) {
              debugPrint('Error parsing alert $key: $e');
            }
          }
        });
      }

      // Sort newest first
      newAlerts.sort((a, b) => b.id.compareTo(a.id));

      _all = newAlerts;
      notifyListeners();
    }, onError: (err) {
      _isLoading = false;
      _error = err;
      notifyListeners();
    });
  }

  AlertItem? _mapFirebaseToAlertItem(FirebaseAlertEvent e) {
    if (e.timestamp == null) return null;

    final localTimestamp = e.timestamp!.toLocal();
    final timeStr = DateFormat('h:mm a').format(localTimestamp);
    final dateStr = _formatDate(localTimestamp);

    String title = "Unknown Alert";
    String desc = "AI detected an event";
    AlertSeverity severity = AlertSeverity.info;
    List<String> analysis = [];

    switch (e.eventType) {
      case 'phone_detected':
        title = "Phone Detected";
        desc = "Driver phone usage detected by AI";
        severity = AlertSeverity.warning;
        analysis = [
          "Phone detected",
          "Detected phones: ${e.phoneCount}",
          "Confidence: ${(e.phoneConfidence * 100).toStringAsFixed(0)}%",
        ];
        break;
      case 'eye_closed':
        title = "Driver Drowsy";
        desc = "Driver's eyes were detected closed";
        severity = AlertSeverity.warning;
        analysis = [
          "Eyes closed detected",
          "Persons detected: ${e.personCount}",
        ];
        break;
      case 'yawning':
        title = "Driver Drowsy";
        desc = "Driver yawning detected by AI";
        severity = AlertSeverity.warning;
        analysis = [
          "Yawning detected",
          "Persons detected: ${e.personCount}",
        ];
        break;
      case 'driver_left_seat':
        title = "Driver Left Seat";
        desc = "No driver was detected in the seat";
        severity = AlertSeverity.warning;
        analysis = [
          "Seat occupancy dropped to zero",
          "Persons detected: ${e.personCount}",
        ];
        break;
    }

    return AlertItem(
      id: e.id,
      title: title,
      description: desc,
      time: timeStr,
      date: dateStr,
      severity: severity,
      aiAnalysis: analysis,
      isRead: _readIds.contains(e.id),
      videoSeed: 1,
      snapshotSeed: 1,
      speed: e.speed,
    );
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final aDate = DateTime(dt.year, dt.month, dt.day);

    if (aDate == today) return "Today";
    if (aDate == yesterday) return "Yesterday";
    return DateFormat('MMM d').format(dt);
  }

  int get todayAlertCount => _all.where((a) => a.date == "Today").length;

  int get todaySafetyScore {
    if (_isLoading) return 100;
    int score = 100;
    final todayAlerts = _all.where((a) => a.date == "Today");

    for (var a in todayAlerts) {
      if (a.title == "Phone Usage Detected") {
        score -= 8;
      } else if (a.title == "Driver Drowsiness Detected") {
        score -= 12;
      } else if (a.title == "Yawning Detected") {
        score -= 5;
      }
    }
    return score.clamp(0, 100);
  }

  String get safetyLabel {
    final s = todaySafetyScore;
    if (s >= 90) return "Excellent driving";
    if (s >= 75) return "Good driving";
    if (s >= 60) return "Needs attention";
    if (s >= 40) return "Risky driving";
    return "High risk";
  }

  List<AlertItem> get filtered => _all.where((a) {
        bool mt;
        switch (_tab) {
          case AlertTab.critical:
            mt = a.severity == AlertSeverity.critical;
            break;
          case AlertTab.warning:
            mt = a.severity == AlertSeverity.warning;
            break;
          case AlertTab.ai:
            mt = a.severity == AlertSeverity.ai ||
                a.severity == AlertSeverity.critical ||
                a.severity == AlertSeverity.warning;
            break;
          default:
            mt = true;
        }
        final q = _query.toLowerCase();
        final mq = _query.isEmpty ||
            a.title.toLowerCase().contains(q) ||
            a.description.toLowerCase().contains(q) ||
            a.time.toLowerCase().contains(q);
        return mt && mq;
      }).toList();

  int countOf(AlertTab t) {
    if (t == AlertTab.all) return _all.length;
    if (t == AlertTab.critical) {
      return _all.where((a) => a.severity == AlertSeverity.critical).length;
    }
    if (t == AlertTab.warning) {
      return _all.where((a) => a.severity == AlertSeverity.warning).length;
    }
    if (t == AlertTab.ai) return _all.length;
    return 0;
  }

  AlertItem getById(String id) => _all.firstWhere((a) => a.id == id);

  void setTab(AlertTab t) {
    _tab = t;
    notifyListeners();
  }

  void setQuery(String q) {
    _query = q;
    notifyListeners();
  }

  void markRead(String id) {
    _readIds.add(id);
    try {
      _all.firstWhere((a) => a.id == id).isRead = true;
    } catch (_) {}
    notifyListeners();
  }

  void markAllRead() {
    for (var a in _all) {
      a.isRead = true;
      _readIds.add(a.id);
    }
    notifyListeners();
  }

  void delete(String id) {
    _deletedIds.add(id);
    _all.removeWhere((a) => a.id == id);
    notifyListeners();
  }

  void clearAll() {
    for (var a in _all) {
      _deletedIds.add(a.id);
    }
    _all.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  void openDetail(AlertItem a) {
    _detail = a;
    notifyListeners();
  }

  void closeDetail() {
    _detail = null;
    notifyListeners();
  }
}
