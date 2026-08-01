import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import '../models/live_state.dart';

class LiveStateProvider extends ChangeNotifier {
  final DatabaseReference _dbRef =
      FirebaseDatabase.instance.ref('aerofleet/live');
  final DatabaseReference _eventsRef =
      FirebaseDatabase.instance.ref('aerofleet/events');
  StreamSubscription<DatabaseEvent>? _subscription;
  Timer? _safetyScoreTimer;

  LiveState? _state;
  Object? _error;
  bool _loading = true;
  int _safetyScore = 100;

  bool? _previousPhoneDetected;
  bool? _previousEyeClosed;
  int? _previousPersonCount;

  LiveState? get state => _state;
  Object? get error => _error;
  bool get isLoading => _loading;
  int get safetyScore => _safetyScore;

  bool get isStale {
    if (_state?.timestamp == null) return true;
    final diff = DateTime.now().difference(_state!.timestamp!);
    return diff.inSeconds > 10;
  }

  LiveStateProvider() {
    _init();
    _startSafetyScoreTimer();
  }

  void _init() {
    _loading = true;
    notifyListeners();

    _subscription = _dbRef.onValue.listen(
      (event) {
        _loading = false;
        _error = null;

        if (event.snapshot.value != null && event.snapshot.value is Map) {
          final data = event.snapshot.value as Map<dynamic, dynamic>;
          final nextState = LiveState.fromMap(data);

          _handleLiveTransitions(
            nextState,
            previousPhoneDetected: _previousPhoneDetected,
            previousEyeClosed: _previousEyeClosed,
            previousPersonCount: _previousPersonCount,
          );

          _state = nextState;
          _previousPhoneDetected = nextState.phoneDetected;
          _previousEyeClosed = nextState.eyeClosed;
          _previousPersonCount = nextState.personCount;

          debugPrint(
              '[FIREBASE LIVE] Received update: person_count=${_state?.personCount}, phone_detected=${_state?.phoneDetected}');
        } else {
          _state = null;
        }

        notifyListeners();
      },
      onError: (err) {
        _loading = false;
        _error = err;
        debugPrint('[FIREBASE LIVE] Error: $err');
        notifyListeners();
      },
    );
  }

  void _startSafetyScoreTimer() {
    _safetyScoreTimer?.cancel();
    _safetyScoreTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (_state == null) return;

      final nextScore = _state!.phoneDetected
          ? (_safetyScore - 1).clamp(0, 100)
          : (_safetyScore + 1).clamp(0, 100);

      if (_safetyScore != nextScore) {
        _safetyScore = nextScore;
        notifyListeners();
      }
    });
  }

  void _handleLiveTransitions(
    LiveState nextState, {
    required bool? previousPhoneDetected,
    required bool? previousEyeClosed,
    required int? previousPersonCount,
  }) {
    if (previousPhoneDetected == false && nextState.phoneDetected) {
      _writeAlertEvent(
        eventType: 'phone_detected',
        title: 'Phone Detected',
        severity: 'warning',
        value: true,
        personCount: nextState.personCount,
        phoneConfidence: nextState.phoneConfidence,
        phoneDetected: true,
      );
    }

    if (previousEyeClosed == false && nextState.eyeClosed) {
      _writeAlertEvent(
        eventType: 'eye_closed',
        title: 'Driver Drowsy',
        severity: 'warning',
        value: true,
        personCount: nextState.personCount,
        phoneConfidence: nextState.phoneConfidence,
        phoneDetected: nextState.phoneDetected,
      );
    }

    if (previousPersonCount == 1 && nextState.personCount == 0) {
      _writeAlertEvent(
        eventType: 'driver_left_seat',
        title: 'Driver Left Seat',
        severity: 'warning',
        value: true,
        personCount: nextState.personCount,
        phoneConfidence: nextState.phoneConfidence,
        phoneDetected: nextState.phoneDetected,
      );
    }
  }

  Future<void> _writeAlertEvent({
    required String eventType,
    required String title,
    required String severity,
    required bool value,
    required int personCount,
    required double phoneConfidence,
    required bool phoneDetected,
  }) async {
    try {
      await _eventsRef.push().set({
        'event_type': eventType,
        'title': title,
        'severity': severity,
        'value': value,
        'person_count': personCount,
        'phone_detected': phoneDetected,
        'phone_confidence': phoneConfidence,
        'timestamp': DateTime.now().toUtc().toIso8601String(),
        'server_timestamp': ServerValue.timestamp,
      });
    } catch (err) {
      debugPrint('[FIREBASE EVENTS] Error writing $eventType: $err');
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _safetyScoreTimer?.cancel();
    super.dispose();
  }
}
