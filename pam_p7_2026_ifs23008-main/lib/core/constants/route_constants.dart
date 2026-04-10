// lib/core/constants/route_constants.dart

class RouteConstants {
  RouteConstants._();

  static const String home = '/';
  static const String plants = '/plants';
  static const String plantsAdd = '/plants/add';

  /// UUID sebagai path parameter
  static String plantsDetail(String id) => '/plants/$id';
  static String plantsEdit(String id) => '/plants/$id/edit';

  static const String farms = '/farms';
  static const String farmsAdd = '/farms/add';

  static String farmsDetail(String id) => '/farms/$id';
  static String farmsEdit(String id) => '/farms/$id/edit';

  static const String profile = '/profile';
}
