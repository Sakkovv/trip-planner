import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';

class FakeTripRepository implements TripRepository {
  FakeTripRepository({this.shouldFail = false})
      : _items = [
          Trip(
            id: '1',
            countryName: 'Italy (Arrabiata Tour)',
            countryCode: 'IT',
            startDate: DateTime(2026, 12, 15),
            endDate: DateTime(2026, 12, 20),
            budget: 1450.0,
            notes: 'Try authentic penne arrabiata in Rome',
            rating: 5,
            status: 'planned',
          ),
          Trip(
            id: '2',
            countryName: 'United Kingdom',
            countryCode: 'GB',
            startDate: DateTime(2027, 1, 10),
            endDate: DateTime(2027, 1, 15),
            budget: 1800.0,
            notes: 'London food markets and pubs',
            rating: 4,
            status: 'booked',
          ),
        ];

  bool shouldFail;
  final List<Trip> _items;
  int _nextId = 3;

  @override
  Future<List<Trip>> getAll() async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    if (shouldFail) throw const NoConnectionException();
    return List.unmodifiable(_items);
  }

  @override
  Future<Trip> getById(String id) async {
    if (shouldFail) throw const NoConnectionException();
    final idx = _items.indexWhere((t) => t.id == id);
    if (idx == -1) throw const NotFoundException();
    return _items[idx];
  }

  @override
  Future<Trip> create(Trip trip) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    if (shouldFail) throw const NoConnectionException();
    final created = trip.copyWith(id: '${_nextId++}');
    _items.add(created);
    return created;
  }

  @override
  Future<Trip> update(Trip trip) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    if (shouldFail) throw const NoConnectionException();
    final idx = _items.indexWhere((t) => t.id == trip.id);
    if (idx == -1) throw const NotFoundException();
    _items[idx] = trip;
    return trip;
  }

  @override
  Future<void> delete(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    if (shouldFail) throw const NoConnectionException();
    final idx = _items.indexWhere((t) => t.id == id);
    if (idx == -1) throw const NotFoundException();
    _items.removeAt(idx);
  }
}