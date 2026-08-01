import 'package:flutter/foundation.dart';
import '../models.dart';

class TripsProvider extends ChangeNotifier {
  final List<Trip> _trips = seedTrips();
  TripTab _tab = TripTab.today;
  String _query = '';
  Trip? _detail;

  TripTab get tab => _tab;
  String get query => _query;
  Trip? get detail => _detail;

  List<Trip> get filtered => _trips.where((t) {
        final matchTab = t.tabs.contains(_tab);
        final q = _query.toLowerCase();
        final matchQ = _query.isEmpty ||
            t.name.toLowerCase().contains(q) ||
            t.date.toLowerCase().contains(q) ||
            t.startTime.toLowerCase().contains(q);
        return matchTab && matchQ;
      }).toList();

  Trip getById(int id) => _trips.firstWhere((t) => t.id == id);

  void setTab(TripTab t) {
    _tab = t;
    notifyListeners();
  }

  void setQuery(String q) {
    _query = q;
    notifyListeners();
  }

  void openDetail(Trip t) {
    _detail = t;
    notifyListeners();
  }

  void closeDetail() {
    _detail = null;
    notifyListeners();
  }

  void toggleFavorite(int id) {
    final t = _trips.firstWhere((t) => t.id == id);
    t.favorite = !t.favorite;
    notifyListeners();
  }
}
