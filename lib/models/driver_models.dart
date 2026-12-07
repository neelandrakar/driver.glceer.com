enum OrderStage { received, accepted, delivered, returned }

class DriverProfile {
  const DriverProfile({
    required this.id,
    required this.employeeId,
    required this.name,
    required this.mobile,
    this.username,
    this.email,
    this.vehicleNumber,
    this.isOnline = true,
    this.isVerified = true,
    this.isActive = true,
    this.zoneId,
    this.areaHead,
    this.serviceRadiusKm,
    this.supportPhone = '+9118001204455',
  });

  final int id;
  final String employeeId;
  final String? username;
  final String name;
  final String mobile;
  final String? email;
  final String? vehicleNumber;
  final bool isOnline;
  final bool isVerified;
  final bool isActive;
  final int? zoneId;
  final int? areaHead;
  final int? serviceRadiusKm;
  final String supportPhone;

  String get initial =>
      name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'D';

  String get supportPhoneDisplay {
    final raw = supportPhone.trim();
    if (raw.startsWith('+91') && raw.length == 13) {
      return '${raw.substring(3, 7)} ${raw.substring(7, 10)} ${raw.substring(10)}';
    }
    return raw;
  }

  DriverProfile copyWith({
    bool? isOnline,
    String? name,
    String? mobile,
    String? employeeId,
    String? username,
    int? serviceRadiusKm,
    String? supportPhone,
  }) {
    return DriverProfile(
      id: id,
      employeeId: employeeId ?? this.employeeId,
      username: username ?? this.username,
      name: name ?? this.name,
      mobile: mobile ?? this.mobile,
      email: email,
      vehicleNumber: vehicleNumber,
      isOnline: isOnline ?? this.isOnline,
      isVerified: isVerified,
      isActive: isActive,
      zoneId: zoneId,
      areaHead: areaHead,
      serviceRadiusKm: serviceRadiusKm ?? this.serviceRadiusKm,
      supportPhone: supportPhone ?? this.supportPhone,
    );
  }

  factory DriverProfile.fromApiJson(Map<String, dynamic> json) {
    final rawId = json['id'] is int
        ? json['id'] as int
        : int.tryParse('${json['id'] ?? 0}') ?? 0;
    final rawMobile = '${json['mobile'] ?? ''}';
    final formattedMobile = _formatIndianPhone(rawMobile);
    final rawUsername = (json['username'] ?? '').toString().trim();
    final rawEmpId = (json['employee_id'] ?? '').toString().trim();
    final empId = rawUsername.isNotEmpty
        ? rawUsername
        : (rawEmpId.isNotEmpty ? rawEmpId : 'EMP-${10000 + rawId}');
    final support = (json['support_phone'] ?? '').toString().trim();
    return DriverProfile(
      id: rawId,
      employeeId: empId,
      username: rawUsername.isNotEmpty ? rawUsername : null,
      name: (json['name'] ?? 'Driver').toString(),
      mobile: formattedMobile,
      email: json['email']?.toString(),
      vehicleNumber: json['vehicle_number']?.toString(),
      isOnline: json['is_online'] == 1 || json['is_online'] == true,
      isVerified: json['is_verified'] == 1 || json['is_verified'] == true,
      isActive: json['is_active'] == null
          ? true
          : (json['is_active'] == 1 || json['is_active'] == true),
      zoneId: (json['zone_id'] as num?)?.toInt(),
      areaHead: (json['area_head'] as num?)?.toInt(),
      serviceRadiusKm: (json['service_radius_km'] as num?)?.toInt(),
      supportPhone: support.isNotEmpty ? support : '+9118001204455',
    );
  }
}

class DeliveryOrder {
  const DeliveryOrder({
    required this.id,
    required this.stage,
    required this.qty,
    required this.newJarRequired,
    required this.customerName,
    required this.phone,
    required this.addressLine1,
    required this.addressLine2,
    required this.landmark,
    required this.dateLabel,
    this.brand = 'Aquafina',
    this.productName = 'Aquafina Drinking Water',
    this.capacityLiter = 20,
    this.newJarQty = 0,
    this.acceptedAtLabel,
    this.deliveredAtLabel,
    this.amount,
    this.paymentMethod,
    this.paymentStatus,
    this.maskedPhoneOverride,
    this.lat,
    this.lng,
    this.acceptWindowExpiresAt,
  });

  final String id;
  final OrderStage stage;
  final int qty;
  final bool newJarRequired;
  final int newJarQty;
  final String brand;
  final String productName;
  final int capacityLiter;
  final String customerName;
  final String phone;
  final String addressLine1;
  final String addressLine2;
  final String landmark;
  final String dateLabel;
  final String? acceptedAtLabel;
  final String? deliveredAtLabel;
  final double? amount;
  final String? paymentMethod;
  final String? paymentStatus;
  final String? maskedPhoneOverride;
  final double? lat;
  final double? lng;
  final DateTime? acceptWindowExpiresAt;

  String get displayId => id.startsWith('#') ? id.substring(1) : id;
  String get apiId => id.replaceFirst(RegExp(r'^#?GLC', caseSensitive: false), '');
  String get capFull => '$capacityLiter Liter';
  String get capShort => '$capacityLiter L';
  String get jarCard => qty > 1 ? 'Jars' : 'Jar';
  String get jarWord => qty > 1 ? 'JARS' : 'JAR';
  String get qtyLabel => '$qty $jarCard';
  String get newJarText =>
      newJarRequired ? 'New Jar Required' : 'New Jar Not Required';
  String get yesNo => newJarRequired ? 'Yes' : 'No';

  String get telUri => 'tel:${phone.replaceAll(RegExp(r'\s+'), '')}';

  Uri get googleMapsUri {
    if (lat != null && lng != null) {
      return Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
      );
    }
    final query = Uri.encodeComponent('$addressLine1 $addressLine2'.trim());
    return Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
  }

  String get maskedPhone {
    if (maskedPhoneOverride != null && maskedPhoneOverride!.trim().isNotEmpty) {
      return maskedPhoneOverride!;
    }
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    final last10 = digits.length >= 10
        ? digits.substring(digits.length - 10)
        : digits.padLeft(10, '0');
    return '+91 ${last10.substring(0, 5)} ****${last10.substring(8)}';
  }

  DeliveryOrder copyWith({
    OrderStage? stage,
    String? dateLabel,
    String? acceptedAtLabel,
    String? deliveredAtLabel,
    int? qty,
    bool? newJarRequired,
    int? newJarQty,
    String? brand,
    String? productName,
    int? capacityLiter,
    String? customerName,
    String? phone,
    String? addressLine1,
    String? addressLine2,
    String? landmark,
    double? lat,
    double? lng,
  }) {
    return DeliveryOrder(
      id: id,
      stage: stage ?? this.stage,
      qty: qty ?? this.qty,
      newJarRequired: newJarRequired ?? this.newJarRequired,
      newJarQty: newJarQty ?? this.newJarQty,
      brand: brand ?? this.brand,
      productName: productName ?? this.productName,
      capacityLiter: capacityLiter ?? this.capacityLiter,
      customerName: customerName ?? this.customerName,
      phone: phone ?? this.phone,
      addressLine1: addressLine1 ?? this.addressLine1,
      addressLine2: addressLine2 ?? this.addressLine2,
      landmark: landmark ?? this.landmark,
      dateLabel: dateLabel ?? this.dateLabel,
      acceptedAtLabel: acceptedAtLabel ?? this.acceptedAtLabel,
      deliveredAtLabel: deliveredAtLabel ?? this.deliveredAtLabel,
      amount: amount,
      paymentMethod: paymentMethod,
      paymentStatus: paymentStatus,
      maskedPhoneOverride: maskedPhoneOverride,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      acceptWindowExpiresAt: acceptWindowExpiresAt,
    );
  }

  factory DeliveryOrder.fromApiJson(
    Map<String, dynamic> json, {
    OrderStage? forcedStage,
  }) {
    final rawStatus = '${json['status'] ?? ''}'.toLowerCase();
    final stage = forcedStage ??
        switch (rawStatus) {
          'pending_accept' => OrderStage.received,
          'in_progress' || 'active' => OrderStage.accepted,
          'delivered' => OrderStage.delivered,
          'returned' => OrderStage.returned,
          _ => OrderStage.received,
        };

    final items = (json['items'] as List?)
            ?.whereType<Map<String, dynamic>>()
            .toList() ??
        [];
    final firstItem = items.isNotEmpty ? items.first : null;

    final totalQty = items.isNotEmpty
        ? items.fold<int>(
            0,
            (sum, item) => sum + ((item['qty'] as num?)?.toInt() ?? 1),
          )
        : ((json['qty'] as num?)?.toInt() ?? 1);

    final parsedNewJarQty = (json['newJarQty'] as num?)?.toInt() ??
        items.fold<int>(
          0,
          (sum, item) => sum + ((item['empty_jar_qty'] as num?)?.toInt() ?? 0),
        );

    final rawAddress = (json['address'] ?? '').toString().trim();
    final city = (json['city'] ?? '').toString().trim();
    final state = (json['state'] ?? '').toString().trim();
    final pincode = (json['pincode'] ?? '').toString().trim();
    final line2Parts = [city, state].where((s) => s.isNotEmpty).join(', ');
    final line2 = pincode.isNotEmpty && line2Parts.isNotEmpty
        ? '$line2Parts - $pincode'
        : line2Parts;

    final createdAt = _parseDate(json['createdAt'] ?? json['time']);
    final acceptedAt = _parseDate(json['acceptedAt']);
    final deliveredAt = _parseDate(json['deliveredAt'] ?? json['time']);

    final orderCode = (json['orderCode'] ?? '').toString().trim();
    final rawId = (json['id'] ?? '').toString().trim();
    final resolvedId = orderCode.isNotEmpty ? orderCode : rawId;

    return DeliveryOrder(
      id: resolvedId,
      stage: stage,
      qty: totalQty > 0 ? totalQty : 1,
      newJarRequired: json['newJar'] == true ||
          json['newJar'] == 1 ||
          json['new_jar'] == 1 ||
          json['new_jar'] == true ||
          json['new_jar_required'] == 1 ||
          json['new_jar_required'] == true ||
          parsedNewJarQty > 0,
      newJarQty: parsedNewJarQty,
      brand: (firstItem?['brand'] ?? json['brand'] ?? 'Aquafina').toString(),
      productName: (firstItem?['productName'] ??
              json['productName'] ??
              'Aquafina Drinking Water')
          .toString(),
      capacityLiter: ((firstItem?['capacityLiter'] ?? json['capacityLiter']) as num?)
              ?.toInt() ??
          20,
      customerName:
          (json['receiverName'] ?? json['customerName'] ?? 'Customer')
              .toString(),
      phone: _formatIndianPhone(
        (json['receiverMobile'] ?? json['phone'] ?? '').toString(),
      ),
      addressLine1:
          rawAddress.isNotEmpty ? rawAddress : 'Delivery address unavailable',
      addressLine2: line2,
      landmark: (json['landmark'] ?? 'Near main gate').toString(),
      dateLabel: _formatDateLabel(createdAt),
      acceptedAtLabel: acceptedAt != null
          ? _formatTimeLabel(acceptedAt)
          : (createdAt != null ? _formatTimeLabel(createdAt) : null),
      deliveredAtLabel:
          deliveredAt != null ? _formatTimeLabel(deliveredAt) : null,
      amount: double.tryParse('${json['amount'] ?? ''}'),
      paymentMethod: json['paymentMethod']?.toString(),
      paymentStatus: json['paymentStatus']?.toString(),
      maskedPhoneOverride: json['maskedPhone']?.toString(),
      lat: double.tryParse('${json['lat'] ?? ''}'),
      lng: double.tryParse('${json['lng'] ?? ''}'),
      acceptWindowExpiresAt: _parseDate(json['acceptWindowExpiresAt']),
    );
  }
}

class DashboardStats {
  const DashboardStats({
    required this.todayDelivered,
    required this.pendingOrders,
    this.returnedToday = 0,
    required this.todayEarning,
    required this.isOnline,
  });

  final int todayDelivered;
  final int pendingOrders;
  final int returnedToday;
  final double todayEarning;
  final bool isOnline;

  factory DashboardStats.fromApiJson(Map<String, dynamic> json) {
    final deliveredRaw = json['delivered_count'] ?? json['todayDelivered'];
    final pendingRaw = json['pending_count'] ?? json['pendingOrders'];
    final returnedRaw = json['returned_count'] ?? json['returnedToday'];
    return DashboardStats(
      todayDelivered: (deliveredRaw as num?)?.toInt() ?? 0,
      pendingOrders: (pendingRaw as num?)?.toInt() ?? 0,
      returnedToday: (returnedRaw as num?)?.toInt() ?? 0,
      todayEarning: double.tryParse('${json['todayEarning'] ?? 0}') ?? 0,
      isOnline: json['isOnline'] == 1 || json['isOnline'] == true,
    );
  }
}

class ReturnReasonOption {
  const ReturnReasonOption({
    required this.code,
    required this.title,
    required this.desc,
  });

  final String code;
  final String title;
  final String desc;

  factory ReturnReasonOption.fromApiJson(Map<String, dynamic> json) {
    return ReturnReasonOption(
      code: (json['code'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      desc: (json['desc'] ?? '').toString(),
    );
  }
}

class RefundBreakdown {
  const RefundBreakdown({
    required this.totalAmount,
    required this.deductionPercent,
    required this.restockingFee,
    required this.refundableAmount,
    required this.paymentMethod,
  });

  final double totalAmount;
  final double deductionPercent;
  final double restockingFee;
  final double refundableAmount;
  final String paymentMethod;

  factory RefundBreakdown.fromApiJson(Map<String, dynamic> json) {
    return RefundBreakdown(
      totalAmount:
          double.tryParse('${json['amountPaid'] ?? json['totalAmount'] ?? 0}') ??
              0,
      deductionPercent:
          double.tryParse('${json['deductionPercent'] ?? 0}') ?? 0,
      restockingFee: double.tryParse(
            '${json['deductionAmount'] ?? json['restockingFee'] ?? 0}',
          ) ??
          0,
      refundableAmount: double.tryParse(
            '${json['customerRefund'] ?? json['refundableAmount'] ?? 0}',
          ) ??
          0,
      paymentMethod: (json['paymentMethod'] ?? 'COD').toString(),
    );
  }
}

class CoverageArea {
  const CoverageArea({
    this.zoneId,
    this.zoneName,
    this.isAreaHead = false,
    this.blueStoreName,
    this.blueStoreLat,
    this.blueStoreLng,
    this.centerLat,
    this.centerLng,
    required this.serviceRadiusKm,
  });

  final int? zoneId;
  final String? zoneName;
  final bool isAreaHead;
  final String? blueStoreName;
  final double? blueStoreLat;
  final double? blueStoreLng;
  final double? centerLat;
  final double? centerLng;
  final int serviceRadiusKm;

  factory CoverageArea.fromApiJson(Map<String, dynamic> json) {
    final blueStore = json['blueStore'] as Map<String, dynamic>?;
    final currentLocation = json['currentLocation'] as Map<String, dynamic>?;
    final zoneIdRaw = json['zoneId'] ?? json['zone_id'];
    final zoneNameRaw = json['zoneName'] ?? json['zone_name'];
    return CoverageArea(
      zoneId: (zoneIdRaw as num?)?.toInt(),
      zoneName: zoneNameRaw?.toString(),
      isAreaHead: json['areaHead'] == true || json['area_head'] == 1,
      blueStoreName: blueStore?['name']?.toString(),
      blueStoreLat: double.tryParse('${blueStore?['lat'] ?? ''}'),
      blueStoreLng: double.tryParse('${blueStore?['lng'] ?? ''}'),
      centerLat:
          double.tryParse('${currentLocation?['lat'] ?? json['center_lat'] ?? ''}'),
      centerLng:
          double.tryParse('${currentLocation?['lng'] ?? json['center_lng'] ?? ''}'),
      serviceRadiusKm:
          ((json['service_radius_km'] ?? json['serviceRadiusKm']) as num?)
                  ?.toInt() ??
              5,
    );
  }
}

class AreaStats {
  const AreaStats({
    this.ordersInRange = 0,
    this.avgDistanceKm = 0,
    this.farthestDeliveryKm = 0,
    required this.activeOrdersInArea,
    required this.completedToday,
    required this.serviceRadiusKm,
  });

  final int ordersInRange;
  final double avgDistanceKm;
  final double farthestDeliveryKm;
  final int activeOrdersInArea;
  final int completedToday;
  final int serviceRadiusKm;

  factory AreaStats.fromApiJson(Map<String, dynamic> json) {
    final inRangeRaw = json['ordersInRange'] ?? json['completedToday'] ?? 0;
    return AreaStats(
      ordersInRange: (inRangeRaw as num?)?.toInt() ?? 0,
      avgDistanceKm: double.tryParse('${json['avgDistanceKm'] ?? 0}') ?? 0,
      farthestDeliveryKm:
          double.tryParse('${json['farthestDeliveryKm'] ?? 0}') ?? 0,
      activeOrdersInArea: (json['activeOrdersInArea'] as num?)?.toInt() ?? 0,
      completedToday:
          ((json['completedToday'] ?? json['ordersInRange']) as num?)?.toInt() ??
              0,
      serviceRadiusKm: (json['serviceRadiusKm'] as num?)?.toInt() ?? 5,
    );
  }
}

DateTime? _parseDate(dynamic value) {
  if (value == null) return null;
  return DateTime.tryParse(value.toString())?.toLocal();
}

String _formatIndianPhone(String raw) {
  final cleaned = raw.replaceAll(RegExp(r'\s+'), '');
  if (cleaned.isEmpty) return '+91 00000 00000';
  final digits = cleaned.replaceAll(RegExp(r'\D'), '');
  if (digits.length >= 10) {
    final last10 = digits.substring(digits.length - 10);
    return '+91 ${last10.substring(0, 5)} ${last10.substring(5)}';
  }
  return cleaned;
}

String _formatDateLabel(DateTime? dt) {
  if (dt == null) return 'Today';
  const weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${weekdays[dt.weekday - 1]}, ${dt.day} ${months[dt.month - 1]} ${dt.year}';
}

String _formatTimeLabel(DateTime dt) {
  final h12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
  final mm = dt.minute.toString().padLeft(2, '0');
  final ap = dt.hour >= 12 ? 'PM' : 'AM';
  return '$h12:$mm $ap';
}
