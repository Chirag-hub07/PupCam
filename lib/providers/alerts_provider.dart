import 'package:flutter/foundation.dart';
import '../models.dart';

class AlertsProvider extends ChangeNotifier {
  final List<AlertItem> _all = seedAlerts();
  AlertTab  _tab    = AlertTab.all;
  String    _query  = '';
  AlertItem? _detail;

  AlertTab   get tab    => _tab;
  String     get query  => _query;
  AlertItem? get detail => _detail;
  int        get unread => _all.where((a) => !a.isRead).length;

  List<AlertItem> get filtered => _all.where((a) {
    bool mt;
    switch (_tab) {
      case AlertTab.critical: mt = a.severity == AlertSeverity.critical; break;
      case AlertTab.warning:  mt = a.severity == AlertSeverity.warning;  break;
      case AlertTab.ai:       mt = a.severity == AlertSeverity.ai;       break;
      default:                mt = true;
    }
    final q = _query.toLowerCase();
    final mq = _query.isEmpty
        || a.title.toLowerCase().contains(q)
        || a.description.toLowerCase().contains(q)
        || a.time.toLowerCase().contains(q);
    return mt && mq;
  }).toList();

  int countOf(AlertTab t) {
    if (t == AlertTab.all) return _all.length;
    final sev = t == AlertTab.critical ? AlertSeverity.critical : t == AlertTab.warning ? AlertSeverity.warning : AlertSeverity.ai;
    return _all.where((a) => a.severity == sev).length;
  }

  AlertItem getById(int id) => _all.firstWhere((a) => a.id == id);

  void setTab(AlertTab t)     { _tab=t;    notifyListeners(); }
  void setQuery(String q)     { _query=q;  notifyListeners(); }
  void markRead(int id)       { _all.firstWhere((a)=>a.id==id).isRead=true; notifyListeners(); }
  void markAllRead()          { for (var a in _all) a.isRead=true; notifyListeners(); }
  void delete(int id)         { _all.removeWhere((a)=>a.id==id); notifyListeners(); }
  void clearRead()            { _all.removeWhere((a)=>a.isRead); notifyListeners(); }
  void clearAll()             { _all.clear(); notifyListeners(); }
  void openDetail(AlertItem a){ _detail=a; notifyListeners(); }
  void closeDetail()          { _detail=null; notifyListeners(); }
}