import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/demo_seed.dart';
import '../models/driver_models.dart';
import '../services/driver_api_service.dart';
import '../services/location_service.dart';
import '../services/push_notification_service.dart';
import 'package:geolocator/geolocator.dart' show Position;

enum AppTab { received, accepted, past, account }

class DriverAppController extends ChangeNotifier {
  DriverAppController({
    DriverApiService? apiService,
    LocationService? locationService,
    this.enablePolling = true,
  })  : _api = apiService ?? DriverApiService(),
        _location = locationService ?? LocationService();

  static const _kTokenKey = 'glceer_driver_jwt';
  static const _kBaseUrlKey = 'glceer_driver_api_url';
  static const _kDemoLoggedInKey = 'glceer_driver_demo_logged_in';

  final DriverApiService _api;
  final LocationService _location;
  final bool enablePolling;

  // GPS: sent when going online, when the app comes back to the screen, every
  // 5 minutes while online with the app open, and on deliver/return. Nothing
  // is sent in the background.
  static const _locationRefreshInterval = Duration(minutes: 5);
  Timer? _locationTimer;
  bool _togglingOnline = false;

  bool _initialized = false;
  bool _loggedIn = false;
  bool _demoMode = false;
  bool _busy = false;
  bool _pollingInFlight = false;
  String? _loginError;

  Timer? _pollTimer;

  AppTab _tab = AppTab.received;
  int _receivedIdx = 0;
  String? _detailOrderId;

  DriverProfile _driver = DemoSeed.driver;
  List<DeliveryOrder> _received = const [];
  List<DeliveryOrder> _accepted = const [];
  List<DeliveryOrder> _delivered = const [];
  DashboardStats? _dashboardStats;
  CoverageArea? _coverageArea;
  AreaStats? _areaStats;

  String _toastMessage = '';
  Timer? _toastTimer;

  bool get initialized => _initialized;
  bool get loggedIn => _loggedIn;
  bool get isDemoMode => _demoMode;
  bool get busy => _busy;
  String? get loginError => _loginError;
  String get apiBaseUrl => _api.baseUrl;

  AppTab get tab => _tab;
  bool get isHomeTab => _tab == AppTab.received || _tab == AppTab.accepted;
  int get receivedIdx =>
      _received.isEmpty ? 0 : _receivedIdx.clamp(0, _received.length - 1);
  String? get detailOrderId => _detailOrderId;

  DriverProfile get driver => _driver;
  List<DeliveryOrder> get receivedOrders => List.unmodifiable(_received);
  List<DeliveryOrder> get acceptedOrders => List.unmodifiable(_accepted);
  List<DeliveryOrder> get deliveredOrders => List.unmodifiable(_delivered);
  DashboardStats? get dashboardStats => _dashboardStats;
  CoverageArea? get coverageArea => _coverageArea;
  AreaStats? get areaStats => _areaStats;

  DeliveryOrder? get currentReceivedOrder =>
      _received.isEmpty ? null : _received[receivedIdx];

  DeliveryOrder? get detailOrder {
    if (_detailOrderId == null) return null;
    for (final o in _accepted) {
      if (o.id == _detailOrderId) return o;
    }
    for (final o in _delivered) {
      if (o.id == _detailOrderId) return o;
    }
    for (final o in _received) {
      if (o.id == _detailOrderId) return o;
    }
    return null;
  }

  String get toastMessage => _toastMessage;
  bool get hasToast => _toastMessage.isNotEmpty;

  PushNotificationService? _push;

  /// Set from main() when Firebase started; null in tests and demo builds.
  void attachPush(PushNotificationService? push) {
    _push = push;
  }

  /// Sends this phone's push token to the backend so the driver gets
  /// "new order" notifications. Never blocks or fails login.
  Future<void> _registerPushToken() async {
    final push = _push;
    if (push == null || _demoMode || !_loggedIn) return;
    await push.start(
      onToken: (token) async {
        if (!_loggedIn || _demoMode) return;
        try {
          await _api.saveFcmToken(token);
        } catch (_) {}
      },
      onNewOrder: (orderId) {
        if (!_loggedIn || _demoMode) return;
        showToast(orderId == null ? 'New order' : 'New order #GLC$orderId');
        unawaited(_pollOrdersSilently());
      },
      onOpened: (orderId) {
        if (!_loggedIn || _demoMode) return;
        _tab = AppTab.received;
        _detailOrderId = null;
        notifyListeners();
        unawaited(_pollOrdersSilently());
      },
    );
    final token = await push.requestPermissionAndGetToken();
    if (token == null || !_loggedIn) return;
    try {
      await _api.saveFcmToken(token);
    } catch (_) {}
  }

  Future<void> _sendLocation(Position p) async {
    await _api.updateLocation(
      p.latitude,
      p.longitude,
      accuracy: p.accuracy,
      speed: p.speed,
      heading: p.heading,
    );
  }

  /// Sends the position without prompting; does nothing if offline, in demo
  /// mode, or location permission isn't granted yet.
  Future<void> _refreshLocationQuietly() async {
    if (!_loggedIn || _demoMode || !_driver.isOnline) return;
    final position = await _location.quietPosition();
    if (position == null || !_loggedIn) return;
    try {
      await _sendLocation(position);
    } catch (_) {}
  }

  void _startLocationTimer() {
    _locationTimer?.cancel();
    // enablePolling=false (tests) turns off all background timers.
    if (!enablePolling || !_loggedIn || _demoMode || !_driver.isOnline) return;
    _locationTimer = Timer.periodic(
      _locationRefreshInterval,
      (_) => unawaited(_refreshLocationQuietly()),
    );
  }

  void _stopLocationTimer() {
    _locationTimer?.cancel();
    _locationTimer = null;
  }

  /// Location upkeep after login / app start, once the profile is loaded.
  void _resumeLocationIfOnline() {
    if (!_driver.isOnline) return;
    unawaited(_refreshLocationQuietly());
    _startLocationTimer();
  }

  /// App came back to the screen (e.g. from a new-order notification).
  void onAppResumed() {
    if (!_loggedIn || _demoMode) return;
    _resumeLocationIfOnline();
    unawaited(_pollOrdersSilently());
  }

  /// App went to the background: no GPS while it's not on screen.
  void onAppPaused() {
    _stopLocationTimer();
  }

  /// Best-effort position for deliver/return records; never blocks the action.
  Future<void> _recordLocationForOrderAction() async {
    final position = await _location.quietPosition();
    if (position == null) return;
    try {
      await _sendLocation(position);
    } catch (_) {}
  }

  Future<void> init() async {
    if (_initialized) return;
    final prefs = await SharedPreferences.getInstance();
    final savedUrl = prefs.getString(_kBaseUrlKey);
    final savedToken = prefs.getString(_kTokenKey);
    final savedDemo = prefs.getBool(_kDemoLoggedInKey) ?? false;

    if (savedUrl != null && savedUrl.isNotEmpty) {
      _api.updateConfig(baseUrl: savedUrl);
    }

    if (savedToken != null && savedToken.isNotEmpty) {
      _api.updateConfig(token: savedToken);
      _demoMode = false;
      _loggedIn = true;
      await refreshAllOrders();
      if (_loggedIn) {
        unawaited(refreshDashboardAndArea(silent: true));
        _startPolling();
        unawaited(_registerPushToken());
        _resumeLocationIfOnline();
      }
    } else if (savedDemo) {
      _demoMode = true;
      _loggedIn = true;
      _driver = DemoSeed.driver;
      _received = DemoSeed.received();
      _accepted = DemoSeed.accepted();
      _delivered = DemoSeed.delivered();
      _dashboardStats = DemoSeed.dashboardStats;
      _coverageArea = DemoSeed.coverageArea;
      _areaStats = DemoSeed.areaStats;
    }

    _initialized = true;
    notifyListeners();
  }

  void clearLoginError() {
    if (_loginError != null) {
      _loginError = null;
      notifyListeners();
    }
  }

  Future<void> setApiBaseUrl(String url) async {
    _api.updateConfig(baseUrl: url);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kBaseUrlKey, _api.baseUrl);
    notifyListeners();
  }

  Future<bool> loginWithCredentials({
    required String username,
    required String password,
  }) async {
    final user = username.trim();
    if (user.isEmpty || password.isEmpty) {
      _loginError = 'Enter your username and password.';
      notifyListeners();
      return false;
    }

    _busy = true;
    _loginError = null;
    notifyListeners();

    try {
      final result = await _api.loginWithCredentials(
        username: user,
        password: password,
      );
      _demoMode = false;
      _loggedIn = true;
      _tab = AppTab.received;
      _detailOrderId = null;
      _receivedIdx = 0;
      _driver = result.driver;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kTokenKey, result.token);
      await prefs.setBool(_kDemoLoggedInKey, false);

      await refreshAllOrders();
      _startPolling();
      unawaited(_registerPushToken());
      _resumeLocationIfOnline();
      showToast('Welcome, ${_driver.name}');
      return true;
    } catch (e) {
      _loginError = e.toString();
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> enterDemoMode({String username = 'EMP-10042'}) async {
    _demoMode = true;
    _loggedIn = true;
    _loginError = null;
    _tab = AppTab.received;
    _detailOrderId = null;
    _receivedIdx = 0;
    _driver = DemoSeed.driver.copyWith(employeeId: username, username: username);
    _received = DemoSeed.received();
    _accepted = DemoSeed.accepted();
    _delivered = DemoSeed.delivered();
    _dashboardStats = DemoSeed.dashboardStats;
    _coverageArea = DemoSeed.coverageArea;
    _areaStats = DemoSeed.areaStats;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kTokenKey);
    await prefs.setBool(_kDemoLoggedInKey, true);

    showToast('Welcome, $username');
    notifyListeners();
  }

  Future<void> refreshAllOrders() async {
    if (_demoMode) return;
    _busy = true;
    notifyListeners();
    try {
      final results = await Future.wait([
        _api.fetchProfile(),
        _api.fetchOrders(status: 'pending_accept'),
        _api.fetchOrders(status: 'in_progress'),
        _api.fetchOrderHistory(filter: 'all'),
      ]);
      _driver = results[0] as DriverProfile;
      _received = results[1] as List<DeliveryOrder>;
      _accepted = results[2] as List<DeliveryOrder>;
      _delivered = results[3] as List<DeliveryOrder>;
      _receivedIdx = _received.isEmpty
          ? 0
          : _receivedIdx.clamp(0, _received.length - 1);
      unawaited(refreshDashboardAndArea(silent: true));
    } on ApiException catch (e) {
      if (e.statusCode == 401 || e.statusCode == 403) {
        await logout(callServer: false);
        _loginError = e.message;
      } else {
        showToast(e.message);
      }
    } catch (_) {
      showToast('Unable to reach server');
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> refreshDashboardAndArea({bool silent = false}) async {
    if (_demoMode) {
      _dashboardStats = DemoSeed.dashboardStats;
      _coverageArea = DemoSeed.coverageArea;
      _areaStats = DemoSeed.areaStats;
      notifyListeners();
      return;
    }
    try {
      final results = await Future.wait([
        _api.fetchDashboardStats(),
        _api.fetchCoverageArea(),
        _api.fetchAreaStats(),
      ]);
      _dashboardStats = results[0] as DashboardStats;
      _coverageArea = results[1] as CoverageArea;
      _areaStats = results[2] as AreaStats;
      notifyListeners();
    } catch (e) {
      if (!silent) {
        showToast(e.toString());
      }
    }
  }

  Future<void> updateDriverLocation(
    double lat,
    double lng, {
    double? accuracy,
    double? speed,
    double? heading,
  }) async {
    if (_demoMode) return;
    try {
      await _api.updateLocation(
        lat,
        lng,
        accuracy: accuracy,
        speed: speed,
        heading: heading,
      );
    } catch (_) {}
  }

  Future<bool> updateCoverageRadius(int serviceRadiusKm) async {
    if (_demoMode) return true;
    try {
      final updated = await _api.updateCoverageArea(serviceRadiusKm);
      _driver = _driver.copyWith(serviceRadiusKm: updated);
      if (_coverageArea != null) {
        _coverageArea = CoverageArea(
          zoneId: _coverageArea!.zoneId,
          zoneName: _coverageArea!.zoneName,
          centerLat: _coverageArea!.centerLat,
          centerLng: _coverageArea!.centerLng,
          serviceRadiusKm: updated,
        );
      }
      showToast('Coverage radius updated to $updated km');
      notifyListeners();
      return true;
    } catch (e) {
      showToast(e.toString());
      return false;
    }
  }

  void setTab(AppTab nextTab) {
    _tab = nextTab;
    _detailOrderId = null;
    notifyListeners();
    if (nextTab == AppTab.account && _loggedIn) {
      unawaited(refreshDashboardAndArea(silent: true));
    }
  }

  void goHome() {
    if (_tab == AppTab.past || _tab == AppTab.account) {
      _tab = AppTab.received;
    }
    _detailOrderId = null;
    notifyListeners();
  }

  void browseReceived(int delta) {
    if (_received.length < 2) return;
    _receivedIdx = (_receivedIdx + delta + _received.length) % _received.length;
    notifyListeners();
  }

  Future<void> acceptCurrentOrder() async {
    final order = currentReceivedOrder;
    if (order == null || _busy) return;

    if (!_demoMode) {
      _busy = true;
      notifyListeners();
      try {
        await _api.acceptOrder(order.apiId);
        await refreshAllOrders();
        showToast('Order #${order.displayId} accepted');
      } on ApiException catch (e) {
        showToast(e.message);
        // 409: another driver accepted it first. 403: no longer eligible.
        // Either way the order should leave this driver's list.
        if (e.statusCode == 409 || e.statusCode == 403) {
          await _refreshAfterStaleOrder();
        }
      } catch (e) {
        showToast(e.toString());
      } finally {
        _busy = false;
        notifyListeners();
      }
      return;
    }

    final remaining = _received.where((o) => o.id != order.id).toList();
    final acceptedOrder = order.copyWith(
      stage: OrderStage.accepted,
      dateLabel: 'Wednesday, 11 Nov 2026',
      acceptedAtLabel: _nowStr(),
    );
    _received = remaining;
    _accepted = [acceptedOrder, ..._accepted];
    _receivedIdx = remaining.isEmpty
        ? 0
        : _receivedIdx.clamp(0, remaining.length - 1);
    showToast('Order #${order.displayId} accepted');
    notifyListeners();
  }

  Future<void> _refreshAfterStaleOrder() async {
    try {
      await refreshAllOrders();
    } catch (_) {
      // The next background poll will catch up.
    }
  }

  Future<void> rejectCurrentOrder({String? reason}) async {
    final order = currentReceivedOrder;
    if (order == null || _busy) return;

    if (!_demoMode) {
      _busy = true;
      notifyListeners();
      try {
        await _api.rejectOrder(order.apiId, reason: reason);
        await refreshAllOrders();
        showToast('Order #${order.displayId} declined');
      } on ApiException catch (e) {
        showToast(e.message);
        if (e.statusCode == 409) {
          await _refreshAfterStaleOrder();
        }
      } catch (e) {
        showToast(e.toString());
      } finally {
        _busy = false;
        notifyListeners();
      }
      return;
    }

    final remaining = _received.where((o) => o.id != order.id).toList();
    _received = remaining;
    _receivedIdx = remaining.isEmpty
        ? 0
        : _receivedIdx.clamp(0, remaining.length - 1);
    showToast('Order #${order.displayId} declined');
    notifyListeners();
  }

  Future<void> openOrderDetail(String orderId) async {
    _detailOrderId = orderId;
    notifyListeners();

    if (!_demoMode) {
      try {
        final detailed = await _api.fetchOrderDetail(
          orderId.replaceFirst(RegExp(r'^#?GLC', caseSensitive: false), ''),
        );
        _accepted = _accepted
            .map((o) => o.id == orderId ? detailed.copyWith(stage: o.stage) : o)
            .toList();
        _delivered = _delivered
            .map((o) => o.id == orderId ? detailed.copyWith(stage: o.stage) : o)
            .toList();
        notifyListeners();
      } catch (_) {
        // Keep cached summary if detail refresh fails.
      }
    }
  }

  void closeOrderDetail() {
    _detailOrderId = null;
    notifyListeners();
  }

  Future<void> prepareDeliveryOtp(String orderId) async {
    if (_demoMode) return;
    try {
      final apiId =
          orderId.replaceFirst(RegExp(r'^#?GLC', caseSensitive: false), '');
      await _api.sendDeliveryOtp(apiId);
      showToast('OTP sent to customer');
    } catch (e) {
      showToast(e.toString());
    }
  }

  Future<bool> confirmDelivery({
    required String orderId,
    required String otp,
  }) async {
    if (otp.length < 6) return false;
    final idx = _accepted.indexWhere((o) => o.id == orderId);
    if (idx == -1) return false;
    final order = _accepted[idx];

    if (!_demoMode) {
      _busy = true;
      notifyListeners();
      try {
        await _api.verifyDeliveryOtp(order.apiId, otp);
        await _recordLocationForOrderAction();
        await _api.markDelivered(order.apiId);
        await refreshAllOrders();
        _detailOrderId = null;
        _tab = AppTab.accepted;
        showToast('Order #${order.displayId} delivered');
        return true;
      } catch (e) {
        showToast(e.toString());
        return false;
      } finally {
        _busy = false;
        notifyListeners();
      }
    }

    final remaining = _accepted.where((o) => o.id != orderId).toList();
    final deliveredOrder = order.copyWith(
      stage: OrderStage.delivered,
      deliveredAtLabel: _nowStr(),
    );
    _accepted = remaining;
    _delivered = [deliveredOrder, ..._delivered];
    _detailOrderId = null;
    _tab = AppTab.accepted;
    showToast('Order #${order.displayId} delivered');
    notifyListeners();
    return true;
  }

  Future<List<ReturnReasonOption>> fetchReturnReasons(String orderId) async {
    final apiId =
        orderId.replaceFirst(RegExp(r'^#?GLC', caseSensitive: false), '');
    return _api.fetchReturnReasons(apiId);
  }

  Future<RefundBreakdown> fetchRefundBreakdown(String orderId) async {
    final apiId =
        orderId.replaceFirst(RegExp(r'^#?GLC', caseSensitive: false), '');
    return _api.fetchRefundBreakdown(apiId);
  }

  Future<bool> returnOrder({
    required String orderId,
    required String reasonCode,
    String? reasonText,
  }) async {
    final apiId =
        orderId.replaceFirst(RegExp(r'^#?GLC', caseSensitive: false), '');
    if (_demoMode) {
      _accepted = _accepted.where((o) => o.id != orderId).toList();
      _detailOrderId = null;
      showToast('Order marked as returned');
      notifyListeners();
      return true;
    }
    _busy = true;
    notifyListeners();
    try {
      await _recordLocationForOrderAction();
      await _api.returnOrder(
        apiId,
        reasonCode: reasonCode,
        reasonText: reasonText,
      );
      await refreshAllOrders();
      _detailOrderId = null;
      showToast('Order marked as returned');
      return true;
    } catch (e) {
      showToast(e.toString());
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> toggleOnlineStatus() async {
    if (_demoMode) {
      _driver = _driver.copyWith(isOnline: !_driver.isOnline);
      showToast(_driver.isOnline ? 'Status: Active' : 'Status: Offline');
      notifyListeners();
      return;
    }
    if (_togglingOnline) return;
    final goingOnline = !_driver.isOnline;
    _togglingOnline = true;
    _busy = true;
    notifyListeners();
    try {
      if (goingOnline) {
        // Location is required to go online: without it the driver can't see
        // any orders in their area.
        final result = await _location.currentPosition();
        if (!result.ok) {
          showToast(result.error!);
          return;
        }
        await _sendLocation(result.position!);
      }
      final online = await _api.toggleOnline(isOnline: goingOnline);
      _driver = _driver.copyWith(isOnline: online);
      if (online) {
        _startLocationTimer();
      } else {
        _stopLocationTimer();
      }
      showToast(online ? 'You are now online' : 'You are now offline');
    } catch (e) {
      showToast(e.toString());
    } finally {
      _togglingOnline = false;
      _busy = false;
      notifyListeners();
    }
  }

  void resetDemoOrders() {
    _received = DemoSeed.received();
    _accepted = DemoSeed.accepted();
    _delivered = DemoSeed.delivered();
    _receivedIdx = 0;
    notifyListeners();
  }

  Future<void> logout({bool callServer = true}) async {
    _stopPolling();
    _stopLocationTimer();
    if (!_demoMode && callServer && (_api.token?.isNotEmpty ?? false)) {
      try {
        await _api.logout();
      } catch (_) {
        // Proceed with local session clear even if token is already invalid.
      }
    }
    // The server clears the saved token on logout; also drop it on the phone
    // so the next driver who logs in here gets a fresh one.
    if (!_demoMode) {
      unawaited(_push?.deleteToken());
    }

    _loggedIn = false;
    _demoMode = false;
    _detailOrderId = null;
    _tab = AppTab.received;
    _toastMessage = '';
    _loginError = null;
    _received = const [];
    _accepted = const [];
    _delivered = const [];
    _dashboardStats = null;
    _coverageArea = null;
    _areaStats = null;
    _api.updateConfig(token: null);

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kTokenKey);
    await prefs.setBool(_kDemoLoggedInKey, false);
    notifyListeners();
  }

  void showToast(String msg) {
    _toastMessage = msg;
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(milliseconds: 1900), () {
      _toastMessage = '';
      notifyListeners();
    });
    notifyListeners();
  }

  String _nowStr() {
    final t = DateTime.now();
    final h12 = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final m = t.minute.toString().padLeft(2, '0');
    final ap = t.hour >= 12 ? 'PM' : 'AM';
    return '$h12:$m $ap';
  }

  void _startPolling() {
    if (!enablePolling || _demoMode || !_loggedIn) return;
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(
      // Every eligible driver sees open orders; refresh often so a taken
      // order disappears quickly and new ones show up fast.
      const Duration(seconds: 10),
      (_) => _pollOrdersSilently(),
    );
  }

  void _stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  Future<void> _pollOrdersSilently() async {
    if (!_loggedIn || _demoMode || _busy || _pollingInFlight) return;
    _pollingInFlight = true;
    try {
      final results = await Future.wait([
        _api.fetchOrders(status: 'pending_accept'),
        _api.fetchOrders(status: 'in_progress'),
      ]);
      _received = results[0];
      _accepted = results[1];
      _receivedIdx = _received.isEmpty
          ? 0
          : _receivedIdx.clamp(0, _received.length - 1);
      notifyListeners();
    } on ApiException catch (e) {
      if (e.statusCode == 401 || e.statusCode == 403) {
        await logout(callServer: false);
        _loginError = e.message;
        notifyListeners();
      }
    } catch (_) {
      // Ignore transient network hiccups during background poll.
    } finally {
      _pollingInFlight = false;
    }
  }

  @override
  void dispose() {
    _stopPolling();
    _stopLocationTimer();
    _toastTimer?.cancel();
    super.dispose();
  }
}
