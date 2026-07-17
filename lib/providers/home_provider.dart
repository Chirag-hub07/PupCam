import 'dart:async';
import 'package:flutter/foundation.dart';

enum PupMood { happy, sleepy, angry, alert }

class HomeProvider extends ChangeNotifier {
  PupMood _mood = PupMood.happy;
  bool    _muted = false;
  Timer?  _timer;

  static const moodData = {
    PupMood.happy:  {'label':'Happy & Attentive','desc':'Ready for the ride!',  'hex':'4CAF50'},
    PupMood.sleepy: {'label':'Sleepy',           'desc':'Boss, take a break!',  'hex':'FFC107'},
    PupMood.angry:  {'label':'Alert!',           'desc':'Slow down, boss!',     'hex':'EF5350'},
    PupMood.alert:  {'label':'Watching',         'desc':'Eyes on the road.',    'hex':'29B6F6'},
  };

  PupMood get mood  => _mood;
  bool    get muted => _muted;

  HomeProvider() {
    _timer = Timer.periodic(const Duration(seconds: 8), (_) {
      final list = PupMood.values;
      _mood = list[(list.indexOf(_mood) + 1) % list.length];
      notifyListeners();
    });
  }

  void toggleMute()  { _muted = !_muted; notifyListeners(); }
  void saveClip()    { /* TODO: call hardware API */ }
  void takeSnapshot(){ /* TODO: call hardware API */ }
  void findCar()     { /* TODO: send BLE ping     */ }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }
}