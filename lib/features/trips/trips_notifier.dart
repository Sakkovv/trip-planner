import 'package:flutter/foundation.dart';
import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';

class TripsNotifier extends ChangeNotifier {
  TripsNotifier(this._repo);

  final TripRepository _repo;
  List<Trip> _items = const [];
  bool _isLoading = false;
  ApiException? _error;

  List<Trip> get items => _items;
  bool get isLoading => _isLoading;
  ApiException? get error => _error;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _items = await _repo.getAll();
    } on ApiException catch (e) {
      _error = e;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Trip> saveTrip(Trip trip) async {
    final saved = trip.id.isEmpty
        ? await _repo.create(trip)
        : await _repo.update(trip);
    await load();
    return saved;
  }

  Future<void> deleteTrip(String id) async {
    await _repo.delete(id);
    await load();
  }
}
