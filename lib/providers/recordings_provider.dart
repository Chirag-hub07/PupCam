import 'package:flutter/foundation.dart';
import '../models.dart';

class RecordingsProvider extends ChangeNotifier {
  final List<Recording> _recs = seedRecordings();
  RecordingType _tab = RecordingType.normal;
  String _query = '';

  RecordingType get tab => _tab;
  String get query => _query;

  int countOf(RecordingType t) => _recs.where((r) => r.type == t).length;

  List<Recording> get filtered => _recs.where((r) {
        final matchTab = r.type == _tab;
        final matchQ = _query.isEmpty ||
            r.title.toLowerCase().contains(_query.toLowerCase()) ||
            r.time.toLowerCase().contains(_query.toLowerCase());
        return matchTab && matchQ;
      }).toList();

  void setTab(RecordingType t) {
    _tab = t;
    notifyListeners();
  }

  void setQuery(String q) {
    _query = q;
    notifyListeners();
  }

  void delete(int id) {
    _recs.removeWhere((r) => r.id == id);
    notifyListeners();
  }

  void toggleLock(int id) {
    _recs.firstWhere((r) => r.id == id).isLocked ^= true;
    notifyListeners();
  }

  void saveClip(int id) {
    final r = _recs.firstWhere((r) => r.id == id);
    r.isSaved = true;
    notifyListeners();
  }
}
