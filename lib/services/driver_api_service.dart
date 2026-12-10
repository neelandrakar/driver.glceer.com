import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/driver_models.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class DriverApiService {
  DriverApiService({
    String? baseUrl,
    http.Client? client,
  })  : _baseUrl = _normalizeBaseUrl(baseUrl ?? defaultBaseUrl),
        _client = client ?? http.Client();

  static const String defaultBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api1.glceer.com/api/v1/driver',
  );

  String _baseUrl;
  String? _token;
  final http.Client _client;

  String get baseUrl => _baseUrl;
  String? get token => _token;

  void updateConfig({String? baseUrl, String? token}) {
    if (baseUrl != null && baseUrl.trim().isNotEmpty) {
      _baseUrl = _normalizeBaseUrl(baseUrl);
    }
    _token = token;
  }

  static String _normalizeBaseUrl(String raw) {
    final trimmed = raw.trim();
    return trimmed.endsWith('/')
        ? trimmed.substring(0, trimmed.length - 1)
        : trimmed;
  }

  Map<String, String> _headers({bool authenticated = true}) {
    final map = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (authenticated && _token != null && _token!.isNotEmpty) {
      map['Authorization'] = 'Bearer $_token';
    }
    return map;
  }

  Uri _uri(String path, [Map<String, String>? query]) {
    final full = '$_baseUrl$path';
    return Uri.parse(full).replace(queryParameters: query);
  }

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
    bool authenticated = true,
  }) async {
    final uri = _uri(path, query);
    final headers = _headers(authenticated: authenticated);
    late http.Response response;

    switch (method) {
      case 'GET':
        response = await _client
            .get(uri, headers: headers)
            .timeout(const Duration(seconds: 15));
      case 'POST':
        response = await _client
            .post(
              uri,
              headers: headers,
              body: body == null ? null : jsonEncode(body),
            )
            .timeout(const Duration(seconds: 15));
      case 'PUT':
        response = await _client
            .put(
              uri,
              headers: headers,
              body: body == null ? null : jsonEncode(body),
            )
            .timeout(const Duration(seconds: 15));
      default:
        throw ApiException('Unsupported HTTP method: $method');
    }

    Map<String, dynamic> decoded = {};
    if (response.body.isNotEmpty) {
      final raw = jsonDecode(response.body);
      if (raw is Map<String, dynamic>) {
        decoded = raw;
      }
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        decoded['success'] == false) {
      throw ApiException(
        (decoded['message'] ?? 'Request failed (${response.statusCode})')
            .toString(),
        statusCode: response.statusCode,
      );
    }

    return decoded;
  }

  // =========================
  // AUTH
  // =========================

  Future<({int driverId, String username})> registerDriver({
    required String username,
    required String password,
    required String name,
    required String mobile,
    required String vehicleNumber,
    required int zoneId,
    String? email,
  }) async {
    final json = await _request(
      'POST',
      '/register',
      body: {
        'username': username.trim(),
        'password': password,
        'name': name.trim(),
        'mobile': mobile.trim(),
        'vehicle_number': vehicleNumber.trim(),
        'zone_id': zoneId,
        if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
      },
      authenticated: false,
    );
    final data = (json['data'] as Map<String, dynamic>?) ?? {};
    return (
      driverId: (data['driver_id'] as num?)?.toInt() ?? 0,
      username: (data['username'] ?? username).toString(),
    );
  }

  Future<({String token, DriverProfile driver})> loginWithCredentials({
    required String username,
    required String password,
  }) async {
    final json = await _request(
      'POST',
      '/login',
      body: {'username': username.trim(), 'password': password},
      authenticated: false,
    );
    final token = (json['token'] ?? '').toString();
    if (token.isEmpty) {
      throw const ApiException('Authentication token missing in response');
    }
    _token = token;
    final driverMap =
        (json['driver'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    return (token: token, driver: DriverProfile.fromApiJson(driverMap));
  }

  Future<void> logout() async {
    await _request('POST', '/logout');
    _token = null;
  }

  /// Saves this phone's Firebase push token for "new order" notifications.
  Future<void> saveFcmToken(String fcmToken) async {
    await _request('POST', '/fcm-token', body: {'fcm_token': fcmToken});
  }

  // =========================
  // PROFILE / STATUS / LOCATION / DASHBOARD
  // =========================

  Future<DriverProfile> fetchProfile() async {
    final json = await _request('GET', '/profile');
    final driverMap =
        (json['driver'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    return DriverProfile.fromApiJson(driverMap);
  }

  Future<bool> toggleOnline({bool? isOnline}) async {
    final json = await _request(
      'POST',
      '/toggle-online',
      body: isOnline == null ? null : {'is_online': isOnline ? 1 : 0},
    );
    return json['is_online'] == 1 || json['is_online'] == true;
  }

  Future<void> updateLocation(
    double lat,
    double lng, {
    double? accuracy,
    double? speed,
    double? heading,
  }) async {
    await _request(
      'POST',
      '/update-location',
      body: {
        'lat': lat,
        'lng': lng,
        'accuracy': ?accuracy,
        'speed': ?speed,
        'heading': ?heading,
      },
    );
  }

  Future<DashboardStats> fetchDashboardStats() async {
    final json = await _request('GET', '/dashboard-stats');
    final data = (json['data'] as Map<String, dynamic>?) ?? {};
    return DashboardStats.fromApiJson(data);
  }

  // =========================
  // ORDERS / ACCEPT / REJECT / DETAIL / DELIVERY
  // =========================

  Future<List<DeliveryOrder>> fetchOrders({String status = 'all'}) async {
    final json = await _request(
      'GET',
      '/orders',
      query: {'status': status},
    );
    final data = (json['data'] as Map<String, dynamic>?) ?? {};
    final list = (data['orders'] as List?) ?? [];
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => DeliveryOrder.fromApiJson(e))
        .toList();
  }

  Future<DeliveryOrder?> acceptOrder(String orderId) async {
    final json = await _request('POST', '/orders/$orderId/accept');
    final data = (json['data'] as Map<String, dynamic>?) ?? {};
    final orderMap = data['order'];
    if (orderMap is Map<String, dynamic>) {
      return DeliveryOrder.fromApiJson(orderMap, forcedStage: OrderStage.accepted);
    }
    return null;
  }

  Future<void> rejectOrder(String orderId, {String? reason}) async {
    await _request(
      'POST',
      '/orders/$orderId/reject',
      body: reason != null && reason.trim().isNotEmpty
          ? {'reason': reason.trim()}
          : null,
    );
  }

  Future<DeliveryOrder> fetchOrderDetail(String orderId) async {
    final json = await _request('GET', '/orders/$orderId');
    final data = (json['data'] as Map<String, dynamic>?) ?? {};
    return DeliveryOrder.fromApiJson(data);
  }

  Future<({String? maskedPhone, DateTime? expiresAt})> sendDeliveryOtp(
    String orderId,
  ) async {
    final json = await _request('POST', '/orders/$orderId/send-delivery-otp');
    final data = (json['data'] as Map<String, dynamic>?) ?? {};
    return (
      maskedPhone: data['maskedPhone']?.toString(),
      expiresAt: DateTime.tryParse('${data['expiresAt'] ?? ''}')?.toLocal(),
    );
  }

  Future<void> verifyDeliveryOtp(String orderId, String otp) async {
    await _request(
      'POST',
      '/orders/$orderId/verify-delivery-otp',
      body: {'otp': otp},
    );
  }

  Future<DeliveryOrder?> markDelivered(String orderId, {String? otp}) async {
    final json = await _request(
      'POST',
      '/orders/$orderId/mark-delivered',
      body: otp != null && otp.trim().isNotEmpty ? {'otp': otp.trim()} : null,
    );
    final data = (json['data'] as Map<String, dynamic>?) ?? {};
    final orderMap = data['order'];
    if (orderMap is Map<String, dynamic>) {
      return DeliveryOrder.fromApiJson(
        orderMap,
        forcedStage: OrderStage.delivered,
      );
    }
    return null;
  }

  Future<List<DeliveryOrder>> fetchOrderHistory({
    String filter = 'delivered',
    int page = 1,
    int limit = 20,
  }) async {
    final json = await _request(
      'GET',
      '/orders/history',
      query: {
        'filter': filter,
        'page': '$page',
        'limit': '$limit',
      },
    );
    final data = (json['data'] as Map<String, dynamic>?) ?? {};
    final list = (data['orders'] as List?) ?? [];
    final forcedStage = switch (filter) {
      'delivered' => OrderStage.delivered,
      'returned' => OrderStage.returned,
      _ => null,
    };
    return list
        .whereType<Map<String, dynamic>>()
        .map(
          (e) => DeliveryOrder.fromApiJson(
            e,
            forcedStage: forcedStage,
          ),
        )
        .toList();
  }

  // =========================
  // RETURN FLOW
  // =========================

  Future<List<ReturnReasonOption>> fetchReturnReasons(String orderId) async {
    final json = await _request('GET', '/orders/$orderId/return-reasons');
    final data = (json['data'] as Map<String, dynamic>?) ?? {};
    final list = (data['reasons'] as List?) ?? [];
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => ReturnReasonOption.fromApiJson(e))
        .toList();
  }

  Future<RefundBreakdown> fetchRefundBreakdown(String orderId) async {
    final json = await _request('GET', '/orders/$orderId/refund-breakdown');
    final data = (json['data'] as Map<String, dynamic>?) ?? {};
    return RefundBreakdown.fromApiJson(data);
  }

  Future<void> returnOrder(
    String orderId, {
    required String reasonCode,
    String? reasonText,
  }) async {
    await _request(
      'POST',
      '/orders/$orderId/return',
      body: {
        'reason_code': reasonCode,
        if (reasonText != null && reasonText.trim().isNotEmpty)
          'reason_text': reasonText.trim(),
      },
    );
  }

  // =========================
  // COVERAGE & AREA STATS
  // =========================

  Future<CoverageArea> fetchCoverageArea() async {
    final json = await _request('GET', '/coverage-area');
    final data = (json['data'] as Map<String, dynamic>?) ?? {};
    return CoverageArea.fromApiJson(data);
  }

  Future<int> updateCoverageArea(int serviceRadiusKm) async {
    final json = await _request(
      'PUT',
      '/coverage-area',
      body: {'service_radius_km': serviceRadiusKm},
    );
    final data = (json['data'] as Map<String, dynamic>?) ?? {};
    return (data['service_radius_km'] as num?)?.toInt() ?? serviceRadiusKm;
  }

  Future<AreaStats> fetchAreaStats() async {
    final json = await _request('GET', '/area-stats');
    final data = (json['data'] as Map<String, dynamic>?) ?? {};
    return AreaStats.fromApiJson(data);
  }
}
