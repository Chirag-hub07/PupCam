import 'package:flutter/foundation.dart';

class ProfileProvider extends ChangeNotifier {
  String name = 'Chirag Virdi';
  String email = 'chirag@pupcam.app';
  String phone = '+91 98765 43210';
  String resolution = '1080p Full HD';
  String clipDuration = '3 min per clip';
  bool audioRecording = true;
  String overspeedLimit = 'Above 80 km/h';
  bool drowsinessAlerts = true;
  bool voiceCommands = true;
  bool ledEffects = true;
  String theme = 'Dark Green';
  String language = 'English';
  bool appLock = true;
  bool phoneUsageAlerts = true;
  bool overspeedAlertsOn = true;
  bool pushNotifications = true;
  bool autoDeleteOldClips = false;
  int usedStorageGb = 18;
  static const int totalStorageGb = 32;

  void set(String field, dynamic val) {
    switch (field) {
      case 'name':
        name = val;
        break;
      case 'email':
        email = val;
        break;
      case 'phone':
        phone = val;
        break;
      case 'resolution':
        resolution = val;
        break;
      case 'clipDuration':
        clipDuration = val;
        break;
      case 'audioRecording':
        audioRecording = val;
        break;
      case 'overspeedLimit':
        overspeedLimit = val;
        break;
      case 'drowsinessAlerts':
        drowsinessAlerts = val;
        break;
      case 'voiceCommands':
        voiceCommands = val;
        break;
      case 'ledEffects':
        ledEffects = val;
        break;
      case 'theme':
        theme = val;
        break;
      case 'language':
        language = val;
        break;
      case 'appLock':
        appLock = val;
        break;
      case 'phoneUsageAlerts':
        phoneUsageAlerts = val;
        break;
      case 'overspeedAlertsOn':
        overspeedAlertsOn = val;
        break;
      case 'pushNotifications':
        pushNotifications = val;
        break;
      case 'autoDeleteOldClips':
        autoDeleteOldClips = val;
        break;
    }
    notifyListeners();
  }

  void formatStorage() {
    usedStorageGb = 0;
    notifyListeners();
  }
}
