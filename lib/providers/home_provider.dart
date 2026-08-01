import 'package:flutter/foundation.dart';

enum PupMood { happy, alert, sleepy, angry, tired, distracted, offline, noDriver }

class HomeProvider extends ChangeNotifier {
  bool _muted = false;
  PupMood _mood = PupMood.happy;

  static const moodData = {
    PupMood.happy: {
      'label': 'Happy & Attentive',
      'desc': 'Looking good, Boss!',
      'hex': '4CAF50'
    },
    PupMood.alert: {
      'label': 'Alert',
      'desc': 'Road focus is strong',
      'hex': '4CAF50'
    },
    PupMood.sleepy: {
      'label': 'Sleepy',
      'desc': 'Boss, take a break!',
      'hex': 'FFC107'
    },
    PupMood.angry: {
      'label': 'Stressed',
      'desc': 'Keep your cool and focus',
      'hex': 'EF5350'
    },
    PupMood.tired: {
      'label': 'Tired',
      'desc': 'Boss, you look tired!',
      'hex': 'FFC107'
    },
    PupMood.distracted: {
      'label': 'Distracted',
      'desc': 'Boss, keep your eyes on the road!',
      'hex': 'EF5350'
    },
    PupMood.offline: {
      'label': 'Offline',
      'desc': 'Waiting for driver data',
      'hex': '9E9E9E'
    },
    PupMood.noDriver: {
      'label': 'Waiting for Driver',
      'desc': 'No driver detected',
      'hex': '9E9E9E'
    },
  };

  PupMood get mood => _mood;
  bool get muted => _muted;

  void toggleMute() {
    _muted = !_muted;
    notifyListeners();
  }

  void saveClip() {/* TODO: call hardware API */}
  void takeSnapshot() {/* TODO: call hardware API */}
  void findCar() {/* TODO: call hardware API */}
}
