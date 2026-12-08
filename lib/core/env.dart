abstract final class Env {
  static const host = String.fromEnvironment(
    'API_HOST',
    defaultValue: 'www.themealdb.com',
  );
  static const tripsHost = String.fromEnvironment(
    'TRIPS_HOST',
    defaultValue: '6b18045d130972d84bdcea8c.mockapi.io',
  );
  static const useFakes = bool.fromEnvironment('USE_FAKES');
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
}
