import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:glceer_driver/main.dart';
import 'package:glceer_driver/models/driver_models.dart';
import 'package:geolocator/geolocator.dart' show Position;
import 'package:glceer_driver/services/driver_api_service.dart';
import 'package:glceer_driver/services/location_service.dart';
import 'package:glceer_driver/state/driver_app_controller.dart';


/// Fixed GPS position for tests (no real location plugin in widget tests).
class FakeLocationService extends LocationService {
  static final _position = Position(
    latitude: 22.5809,
    longitude: 88.4813,
    timestamp: DateTime(2026, 12, 11),
    accuracy: 5,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );

  @override
  Future<LocationResult> currentPosition({
    Duration timeout = const Duration(seconds: 15),
  }) async =>
      LocationResult.ok(_position);

  @override
  Future<Position?> quietPosition() async => _position;
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'Full live API driver flow: login, browse, accept, OTP deliver, toggle online, logout',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final calledPaths = <String>[];
    var isOnline = 1;
    var stage = 'pending_accept';

    final order1 = {
      'id': 2847,
      'orderCode': 'GLC2847',
      'amount': 240,
      'newJar': true,
      'newJarQty': 1,
      'qty': 1,
      'brand': 'Aquafina',
      'productName': 'Aquafina Drinking Water',
      'capacityLiter': 20,
      'items': [
        {
          'productId': 4,
          'productName': 'Aquafina Drinking Water',
          'brand': 'Aquafina',
          'containerType': 'Jar',
          'capacityLiter': 20,
          'qty': 1,
          'empty_jar_qty': 1,
          'price': 40,
          'empty_jar_charge': 200,
        }
      ],
      'customerName': 'Amit Sharma',
      'receiverName': 'Amit Sharma',
      'receiverMobile': '+919876543210',
      'maskedPhone': '+91 98765 ****10',
      'address': 'B-42, Sector 18',
      'city': 'Noida',
      'state': 'UP',
      'pincode': '201301',
      'landmark': 'Near Metro',
      'createdAt': '2026-12-04T10:00:00.000Z',
    };

    final order2 = {
      'id': 2848,
      'orderCode': 'GLC2848',
      'status': 'pending_accept',
      'amount': 80,
      'newJar': false,
      'newJarQty': 0,
      'qty': 2,
      'brand': 'Aquafina',
      'productName': 'Aquafina Drinking Water',
      'capacityLiter': 20,
      'items': [
        {
          'productId': 4,
          'productName': 'Aquafina Drinking Water',
          'brand': 'Aquafina',
          'containerType': 'Jar',
          'capacityLiter': 20,
          'qty': 2,
          'empty_jar_qty': 0,
          'price': 40,
          'empty_jar_charge': 0,
        }
      ],
      'customerName': 'Neha Verma',
      'receiverName': 'Neha Verma',
      'receiverMobile': '+919811112222',
      'maskedPhone': '+91 98111 ****22',
      'address': 'D-12, Sector 62',
      'city': 'Noida',
      'state': 'UP',
      'pincode': '201309',
      'landmark': 'Main Gate',
      'createdAt': '2026-12-04T10:10:00.000Z',
    };

    final mockClient = MockClient((req) async {
      final path = req.url.path;
      final statusQuery = req.url.queryParameters['status'];
      final filterQuery = req.url.queryParameters['filter'];
      calledPaths.add('${req.method} $path${req.url.hasQuery ? '?${req.url.query}' : ''}');

      if (req.method == 'POST' && path.endsWith('/login')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Login successful',
            'token': 'jwt-token-123',
            'driver': {
              'id': 4,
              'username': 'rahul123',
              'name': 'Rahul Kumar',
              'mobile': '+919876500001',
              'is_active': 1,
              'is_online': isOnline,
              'is_verified': 1,
              'support_phone': '+9118001204455',
            },
          }),
          200,
        );
      }

      if (req.method == 'GET' && path.endsWith('/profile')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'driver': {
              'id': 4,
              'username': 'rahul123',
              'name': 'Rahul Kumar',
              'mobile': '+919876500001',
              'is_active': 1,
              'is_online': isOnline,
              'is_verified': 1,
              'support_phone': '+9118001204455',
            },
          }),
          200,
        );
      }

      if (req.method == 'GET' && path.endsWith('/orders/history')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'orders': stage == 'delivered' &&
                      (filterQuery == 'all' || filterQuery == 'delivered')
                  ? [
                      {...order1, 'status': 'delivered', 'deliveredAt': '2026-12-04T10:30:00.000Z'}
                    ]
                  : [],
              'page': 1,
              'totalPages': 1,
            },
          }),
          200,
        );
      }

      if (req.method == 'GET' && path.endsWith('/orders')) {
        if (statusQuery == 'pending_accept') {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'orders': [
                  if (stage == 'pending_accept') {...order1, 'status': 'pending_accept'},
                  order2,
                ],
              },
            }),
            200,
          );
        }
        if (statusQuery == 'in_progress') {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'orders': stage == 'in_progress'
                    ? [{...order1, 'status': 'in_progress', 'acceptedAt': '2026-12-04T10:15:00.000Z'}]
                    : [],
              },
            }),
            200,
          );
        }
      }

      if (req.method == 'POST' && path.endsWith('/orders/2847/accept')) {
        stage = 'in_progress';
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Order accepted',
            'data': {'order_id': 2847},
          }),
          200,
        );
      }

      if (req.method == 'GET' && path.endsWith('/orders/2847')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {...order1, 'status': stage},
          }),
          200,
        );
      }

      if (req.method == 'POST' && path.endsWith('/orders/2847/send-delivery-otp')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {'maskedPhone': '+91 98765 ****10'},
          }),
          200,
        );
      }

      if (req.method == 'POST' && path.endsWith('/orders/2847/verify-delivery-otp')) {
        return http.Response(jsonEncode({'success': true}), 200);
      }

      if (req.method == 'POST' && path.endsWith('/orders/2847/mark-delivered')) {
        stage = 'delivered';
        return http.Response(
          jsonEncode({'success': true, 'message': 'Order marked as delivered'}),
          200,
        );
      }

      if (req.method == 'POST' && path.endsWith('/update-location')) {
        return http.Response(
          jsonEncode({'success': true, 'message': 'Location updated successfully'}),
          200,
        );
      }

      if (req.method == 'POST' && path.endsWith('/toggle-online')) {
        isOnline = isOnline == 1 ? 0 : 1;
        return http.Response(
          jsonEncode({'success': true, 'is_online': isOnline}),
          200,
        );
      }

      if (req.method == 'GET' && path.endsWith('/dashboard-stats')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'delivered_count': stage == 'delivered' ? 1 : 0,
              'pending_count': stage == 'in_progress' ? 1 : 0,
              'returned_count': 0,
            },
          }),
          200,
        );
      }

      if (req.method == 'GET' && path.endsWith('/coverage-area')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'zoneId': 1,
              'zoneName': 'Noida Sector 18',
              'areaHead': false,
              'blueStore': {
                'id': 2,
                'name': 'Blue Store Sector 18',
                'lat': 28.57,
                'lng': 77.32,
              },
            },
          }),
          200,
        );
      }

      if (req.method == 'GET' && path.endsWith('/area-stats')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'ordersInRange': 3,
              'avgDistanceKm': 2.5,
              'farthestDeliveryKm': 4.2,
            },
          }),
          200,
        );
      }

      if (req.method == 'POST' && path.endsWith('/logout')) {
        return http.Response(
          jsonEncode({'success': true, 'message': 'Logged out successfully'}),
          200,
        );
      }

      return http.Response(
        jsonEncode({'success': false, 'message': 'Unhandled $path'}),
        404,
      );
    });

    final controller = DriverAppController(
      apiService: DriverApiService(client: mockClient),
      locationService: FakeLocationService(),
      enablePolling: false,
    );
    await tester.pumpWidget(GlceerDriverApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 50));

    expect(
      find.text('Every drop. Every door. Always on time.'),
      findsOneWidget,
    );

    // Enter username & password and log in
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'rahul123');
    await tester.enterText(fields.at(1), 'Driver@123');
    await tester.tap(find.text('Log in'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Received tab shows GLC2847 (1 of 2) and Home header online toggle pill
    expect(find.text('Received'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('1 Jar'), findsOneWidget);
    expect(find.text('New Jar Required'), findsOneWidget);
    expect(find.textContaining('1 of 2'), findsOneWidget);

    // Toggle online right from Home header pill (Active -> Offline -> Active)
    await tester.tap(find.text('Active'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Offline'), findsOneWidget);
    await tester.tap(find.text('Offline'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Active'), findsOneWidget);

    // Browse next order GLC2848 (2 of 2)
    await tester.tap(find.byTooltip('Next order'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('2 of 2'), findsOneWidget);
    expect(find.text('2 Jars'), findsOneWidget);
    expect(find.text('New Jar Not Required'), findsOneWidget);

    // Browse back to GLC2847 and accept
    await tester.tap(find.byTooltip('Previous order'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byTooltip('Accept order'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(controller.receivedOrders.length, 1);
    expect(controller.acceptedOrders.length, 1);

    // Accepted tab -> Order Details -> Mark Delivered OTP
    await tester.tap(find.text('Accepted'));
    await tester.pump();
    expect(find.text('#GLC2847'), findsOneWidget);

    await tester.tap(find.text('See Details').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Order Details'), findsOneWidget);

    await tester.ensureVisible(find.text('Mark Delivered'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark Delivered'));
    await tester.pumpAndSettle();

    for (final digit in ['1', '2', '3', '4', '5', '6']) {
      await tester.tap(find.text(digit).last);
      await tester.pump();
    }
    await tester.tap(find.text('Confirm Delivery').last);
    await tester.pumpAndSettle();

    expect(controller.acceptedOrders, isEmpty);
    expect(controller.deliveredOrders.length, 1);

    // Activity tab shows delivered GLC2847
    await tester.tap(find.text('Activity'));
    await tester.pump();
    expect(find.text('#GLC2847'), findsOneWidget);

    // Account tab shows dashboard stats, coverage area, username rahul123, toggle online, logout
    await tester.tap(find.text('My Account'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text("TODAY'S SUMMARY"), findsOneWidget);
    expect(find.text('SERVICE ZONE & AREA'), findsOneWidget);
    expect(find.text('Noida Sector 18'), findsOneWidget);
    expect(find.text('Blue Store Sector 18'), findsOneWidget);
    expect(find.text('2.5 km'), findsOneWidget);
    expect(find.text('4.2 km'), findsOneWidget);
    expect(find.text('rahul123'), findsOneWidget);

    await tester.tap(find.text('Active').first);
    await tester.pumpAndSettle();
    expect(find.text('Offline'), findsOneWidget);

    await tester.ensureVisible(find.text('Logout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(find.text('Log in'), findsOneWidget);

    expect(calledPaths, contains('POST /api/v1/driver/login'));
    expect(calledPaths, contains('GET /api/v1/driver/profile'));
    expect(calledPaths, contains('GET /api/v1/driver/dashboard-stats'));
    expect(calledPaths, contains('GET /api/v1/driver/coverage-area'));
    expect(calledPaths, contains('GET /api/v1/driver/area-stats'));
    expect(calledPaths, contains('POST /api/v1/driver/toggle-online'));
    expect(calledPaths, contains('POST /api/v1/driver/orders/2847/accept'));
    expect(calledPaths, contains('POST /api/v1/driver/orders/2847/send-delivery-otp'));
    expect(calledPaths, contains('POST /api/v1/driver/orders/2847/verify-delivery-otp'));
    expect(calledPaths, contains('POST /api/v1/driver/orders/2847/mark-delivered'));
    expect(calledPaths, contains('POST /api/v1/driver/logout'));

    controller.dispose();
  });

  test('DriverApiService exercises register, location, dashboard, return, and area APIs',
      () async {
    final endpoints = <String>[];
    final client = MockClient((req) async {
      endpoints.add('${req.method} ${req.url.path}');
      if (req.method == 'POST' && req.url.path.endsWith('/register')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {'driver_id': 9, 'username': 'rahul123'},
          }),
          200,
        );
      }
      if (req.method == 'POST' && req.url.path.endsWith('/update-location')) {
        return http.Response(jsonEncode({'success': true}), 200);
      }
      if (req.method == 'GET' && req.url.path.endsWith('/dashboard-stats')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'todayDelivered': 4,
              'pendingOrders': 1,
              'todayEarning': 960,
              'isOnline': 1,
            },
          }),
          200,
        );
      }
      if (req.method == 'POST' && req.url.path.endsWith('/reject')) {
        return http.Response(jsonEncode({'success': true}), 200);
      }
      if (req.method == 'GET' && req.url.path.endsWith('/return-reasons')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'reasons': [
                {'code': 'customer_refused', 'title': 'Customer refused', 'desc': 'Declined'},
              ],
            },
          }),
          200,
        );
      }
      if (req.method == 'GET' && req.url.path.endsWith('/refund-breakdown')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'totalAmount': 240,
              'restockingFee': 0,
              'refundableAmount': 240,
              'paymentMethod': 'COD',
            },
          }),
          200,
        );
      }
      if (req.method == 'POST' && req.url.path.endsWith('/return')) {
        return http.Response(jsonEncode({'success': true}), 200);
      }
      if (req.method == 'GET' && req.url.path.endsWith('/coverage-area')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {'zone_id': 1, 'zone_name': 'Noida', 'service_radius_km': 6},
          }),
          200,
        );
      }
      if (req.method == 'PUT' && req.url.path.endsWith('/coverage-area')) {
        return http.Response(
          jsonEncode({'success': true, 'data': {'service_radius_km': 10}}),
          200,
        );
      }
      if (req.method == 'GET' && req.url.path.endsWith('/area-stats')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {'activeOrdersInArea': 2, 'completedToday': 5, 'serviceRadiusKm': 10},
          }),
          200,
        );
      }
      return http.Response(jsonEncode({'success': false}), 404);
    });

    final api = DriverApiService(client: client);
    api.updateConfig(token: 'jwt');

    final reg = await api.registerDriver(
      username: 'rahul123',
      password: 'Driver@123',
      name: 'Rahul Kumar',
      mobile: '9876500001',
      vehicleNumber: 'UP16AB1234',
      zoneId: 1,
    );
    expect(reg.driverId, 9);

    await api.updateLocation(28.57, 77.32, accuracy: 5.0);
    final stats = await api.fetchDashboardStats();
    expect(stats.todayDelivered, 4);

    await api.rejectOrder('2848', reason: 'Too far');
    final reasons = await api.fetchReturnReasons('2847');
    expect(reasons.first.code, 'customer_refused');

    final refund = await api.fetchRefundBreakdown('2847');
    expect(refund.refundableAmount, 240);

    await api.returnOrder('2847', reasonCode: 'customer_refused');
    final area = await api.fetchCoverageArea();
    expect(area.serviceRadiusKm, 6);

    final radius = await api.updateCoverageArea(10);
    expect(radius, 10);

    final areaStats = await api.fetchAreaStats();
    expect(areaStats.completedToday, 5);

    final backendBreakdown = RefundBreakdown.fromApiJson({
      'amountPaid': 240,
      'deductionPercent': 10,
      'deductionAmount': 24,
      'customerRefund': 216,
      'paymentMethod': 'ONLINE',
    });
    expect(backendBreakdown.totalAmount, 240);
    expect(backendBreakdown.restockingFee, 24);
    expect(backendBreakdown.refundableAmount, 216);
    expect(backendBreakdown.deductionPercent, 10);

    final backendStats = DashboardStats.fromApiJson({
      'delivered_count': 7,
      'pending_count': 2,
      'returned_count': 1,
    });
    expect(backendStats.todayDelivered, 7);
    expect(backendStats.pendingOrders, 2);
    expect(backendStats.returnedToday, 1);

    final backendCoverage = CoverageArea.fromApiJson({
      'zoneId': 3,
      'zoneName': 'South Delhi',
      'areaHead': true,
      'blueStore': {'id': 9, 'name': 'Store GK1', 'lat': 28.55, 'lng': 77.24},
      'currentLocation': {'lat': 28.56, 'lng': 77.25},
    });
    expect(backendCoverage.zoneId, 3);
    expect(backendCoverage.zoneName, 'South Delhi');
    expect(backendCoverage.isAreaHead, isTrue);
    expect(backendCoverage.blueStoreName, 'Store GK1');

    final backendAreaStats = AreaStats.fromApiJson({
      'ordersInRange': 12,
      'avgDistanceKm': 1.8,
      'farthestDeliveryKm': 5.4,
    });
    expect(backendAreaStats.ordersInRange, 12);
    expect(backendAreaStats.avgDistanceKm, 1.8);
    expect(backendAreaStats.farthestDeliveryKm, 5.4);

    expect(endpoints, hasLength(10));
  });

  testWidgets(
      'Decline order from sheet and return accepted order via ReturnOrderSheet',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final calledPaths = <String>[];
    var rejected2847 = false;
    var stage2848 = 'pending_accept';

    Map<String, dynamic> buildOrder({
      required int id,
      required String code,
      required String status,
      String? deliveredAt,
    }) =>
        {
          'id': id,
          'orderCode': code,
          'status': status,
          'amount': 240,
          'newJar': true,
          'newJarQty': 1,
          'qty': 1,
          'brand': 'Aquafina',
          'productName': 'Aquafina Drinking Water',
          'capacityLiter': 20,
          'customerName': 'Amit Sharma',
          'receiverName': 'Amit Sharma',
          'receiverMobile': '+919876543210',
          'address': 'B-42, Sector 18',
          'city': 'Noida',
          'state': 'UP',
          'pincode': '201301',
          'landmark': 'Near Metro',
          'createdAt': '2026-12-04T10:00:00.000Z',
          if (status == 'in_progress' || status == 'returned')
            'acceptedAt': '2026-12-04T10:05:00.000Z',
          'deliveredAt': ?deliveredAt,
        };

    final mockClient = MockClient((req) async {
      final path = req.url.path;
      final statusQuery = req.url.queryParameters['status'];
      calledPaths.add('${req.method} $path');

      if (req.method == 'POST' && path.endsWith('/login')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'token': 'jwt-token-456',
            'driver': {
              'id': 4,
              'username': 'rahul123',
              'name': 'Rahul Kumar',
              'mobile': '+919876500001',
              'is_active': 1,
              'is_online': 1,
              'is_verified': 1,
            },
          }),
          200,
        );
      }

      if (req.method == 'GET' && path.endsWith('/profile')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'driver': {
              'id': 4,
              'username': 'rahul123',
              'name': 'Rahul Kumar',
              'mobile': '+919876500001',
              'is_active': 1,
              'is_online': 1,
              'is_verified': 1,
            },
          }),
          200,
        );
      }

      if (req.method == 'GET' && path.endsWith('/orders/history')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'orders': stage2848 == 'returned'
                  ? [
                      buildOrder(
                        id: 2848,
                        code: 'GLC2848',
                        status: 'returned',
                        deliveredAt: '2026-12-04T10:25:00.000Z',
                      ),
                    ]
                  : [],
            },
          }),
          200,
        );
      }

      if (req.method == 'GET' && path.endsWith('/orders')) {
        if (statusQuery == 'pending_accept') {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'orders': [
                  if (!rejected2847)
                    buildOrder(id: 2847, code: 'GLC2847', status: 'pending_accept'),
                  if (stage2848 == 'pending_accept')
                    buildOrder(id: 2848, code: 'GLC2848', status: 'pending_accept'),
                ],
              },
            }),
            200,
          );
        }
        if (statusQuery == 'in_progress') {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'orders': stage2848 == 'in_progress'
                    ? [buildOrder(id: 2848, code: 'GLC2848', status: 'in_progress')]
                    : [],
              },
            }),
            200,
          );
        }
      }

      if (req.method == 'POST' && path.endsWith('/orders/2847/reject')) {
        rejected2847 = true;
        return http.Response(jsonEncode({'success': true}), 200);
      }

      if (req.method == 'POST' && path.endsWith('/orders/2848/accept')) {
        stage2848 = 'in_progress';
        return http.Response(jsonEncode({'success': true}), 200);
      }

      if (req.method == 'GET' && path.endsWith('/orders/2848/return-reasons')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'reasons': [
                {
                  'code': 'person_not_found',
                  'title': 'Person not found',
                  'desc': 'Receiver unavailable',
                },
                {
                  'code': 'customer_refused',
                  'title': 'Customer refused',
                  'desc': 'Customer declined the delivery',
                },
              ],
            },
          }),
          200,
        );
      }

      if (req.method == 'GET' && path.endsWith('/orders/2848/refund-breakdown')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'amountPaid': 240,
              'deductionPercent': 10,
              'deductionAmount': 24,
              'customerRefund': 216,
              'paymentMethod': 'ONLINE',
            },
          }),
          200,
        );
      }

      if (req.method == 'POST' && path.endsWith('/orders/2848/return')) {
        stage2848 = 'returned';
        return http.Response(jsonEncode({'success': true}), 200);
      }

      if (req.method == 'POST' && path.endsWith('/logout')) {
        return http.Response(jsonEncode({'success': true}), 200);
      }

      return http.Response(jsonEncode({'success': false}), 404);
    });

    final controller = DriverAppController(
      apiService: DriverApiService(client: mockClient),
      locationService: FakeLocationService(),
      enablePolling: false,
    );
    await tester.pumpWidget(GlceerDriverApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 50));

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'rahul123');
    await tester.enterText(fields.at(1), 'Driver@123');
    await tester.tap(find.text('Log in'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(controller.receivedOrders.length, 2);

    // Open OrderDetailSheet via upward arrow button and decline order 2847.
    await tester.tap(find.byIcon(Icons.arrow_upward_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Decline'), findsOneWidget);

    await tester.tap(find.text('Decline'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(controller.receivedOrders.length, 1);
    expect(controller.receivedOrders.first.id, 'GLC2848');

    // Accept remaining order 2848 and open its details.
    await tester.tap(find.byTooltip('Accept order'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(controller.acceptedOrders.length, 1);

    await tester.tap(find.text('Accepted'));
    await tester.pump();
    await tester.tap(find.text('See Details').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Scroll to Return button and open ReturnOrderSheet.
    await tester.ensureVisible(find.text('Unable to Deliver / Return'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unable to Deliver / Return'));
    await tester.pumpAndSettle();

    expect(find.text('Return #GLC2848'), findsOneWidget);
    expect(find.text('Customer refused'), findsOneWidget);
    await tester.tap(find.text('Customer refused'));
    await tester.pump();
    await tester.tap(find.text('Confirm Return'));
    await tester.pumpAndSettle();

    expect(controller.acceptedOrders, isEmpty);
    expect(controller.deliveredOrders.length, 1);
    expect(controller.deliveredOrders.first.stage, OrderStage.returned);

    // Verify Returned badge on Activity tab and read-only view.
    await tester.tap(find.text('Activity'));
    await tester.pump();
    expect(find.textContaining('Returned '), findsOneWidget);

    await tester.tap(find.text('#GLC2848'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('RETURNED'), findsOneWidget);
    await tester.ensureVisible(find.text('Order Returned · View only'));
    await tester.pump();
    expect(find.text('Order Returned · View only'), findsOneWidget);

    expect(calledPaths, contains('POST /api/v1/driver/orders/2847/reject'));
    expect(
      calledPaths,
      contains('GET /api/v1/driver/orders/2848/return-reasons'),
    );
    expect(
      calledPaths,
      contains('GET /api/v1/driver/orders/2848/refund-breakdown'),
    );
    expect(calledPaths, contains('POST /api/v1/driver/orders/2848/return'));

    controller.dispose();
  });
}
