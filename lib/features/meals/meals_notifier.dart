import 'package:flutter/foundation.dart';
import '../../core/api/api_exception.dart';
import 'meal.dart';
import 'meal_repository.dart';

class MealsNotifier extends ChangeNotifier {
  MealsNotifier(this._repo);

  final MealRepository _repo;
  List<Meal> _items = const [];
  bool _isLoading = false;
  ApiException? _error;
  bool _isFromCache = false;
  DateTime? _cachedAt;
  String _query = '';
  int _requestSeq = 0;
  bool _disposed = false;

  List<Meal> get items => _items;
  bool get isLoading => _isLoading;
  ApiException? get error => _error;
  bool get isFromCache => _isFromCache;
  DateTime? get cachedAt => _cachedAt;
  String get query => _query;

  Future<void> load([String? newQuery]) async {
    if (newQuery != null) _query = newQuery;
    final seq = ++_requestSeq;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _repo.searchMeals(_query);
      if (_disposed || seq != _requestSeq) return;
      _items = result.items;
      _isFromCache = result.isFromCache;
      _cachedAt = result.cachedAt;
    } on ApiException catch (e) {
      if (_disposed || seq != _requestSeq) return;
      _error = e;
      _items = const [];
      _isFromCache = false;
    } finally {
      if (!_disposed && seq == _requestSeq) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
