import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';

class HttpTripRepository implements TripRepository {
  HttpTripRepository(this._api);

  final ApiClient _api;
  static const _basePath = '/api/v1/trips';

  @override
  Future<List<Trip>> getAll() async {
    final data = await _api.get(_basePath);
    if (data is! List) {
      throw const BadResponseException('Trips: expected JSON array');
    }
    return data.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const BadResponseException('Trip item: expected JSON object');
      }
      return Trip.fromJson(item);
    }).toList();
  }

  @override
  Future<Trip> getById(String id) async {
    final data = await _api.get('$_basePath/$id');
    if (data is! Map<String, dynamic>) {
      throw const BadResponseException('Trip: expected JSON object');
    }
    return Trip.fromJson(data);
  }

  @override
  Future<Trip> create(Trip trip) async {
    final payload = trip.toJson()..remove('id');
    final data = await _api.post(_basePath, body: payload);
    if (data is! Map<String, dynamic>) {
      throw const BadResponseException('Trip create: expected JSON object');
    }
    return Trip.fromJson(data);
  }

  @override
  Future<Trip> update(Trip trip) async {
    final data = await _api.put('$_basePath/${trip.id}', body: trip.toJson());
    if (data is! Map<String, dynamic>) {
      throw const BadResponseException('Trip update: expected JSON object');
    }
    return Trip.fromJson(data);
  }

  @override
  Future<void> delete(String id) => _api.delete('$_basePath/$id');
}
