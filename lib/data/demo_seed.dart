import '../models/driver_models.dart';

class DemoSeed {
  const DemoSeed._();

  static const DriverProfile driver = DriverProfile(
    id: 10042,
    employeeId: 'EMP-10042',
    name: 'Rahul Kumar',
    mobile: '+91 98765 00001',
    isOnline: true,
    isVerified: true,
  );

  static List<DeliveryOrder> received() {
    const d = 'Wednesday, 11 Nov 2026 | 11:55 AM';
    return const [
      DeliveryOrder(
        id: 'GLC2847',
        stage: OrderStage.received,
        qty: 1,
        newJarRequired: true,
        customerName: 'Priya Sharma',
        phone: '+91 98765 43210',
        addressLine1: 'B-204, Lotus Tower, Sector 18,',
        addressLine2: 'Noida, Uttar Pradesh - 201301',
        landmark: 'Near Lotus Plaza, Sector 18 Metro',
        dateLabel: d,
      ),
      DeliveryOrder(
        id: 'GLC2851',
        stage: OrderStage.received,
        qty: 2,
        newJarRequired: false,
        customerName: 'Rahul Verma',
        phone: '+91 91234 56780',
        addressLine1: 'A-12, Green Park Society, Sector 62,',
        addressLine2: 'Noida, Uttar Pradesh - 201309',
        landmark: 'Opp. Green Park Community Hall',
        dateLabel: d,
      ),
      DeliveryOrder(
        id: 'GLC2853',
        stage: OrderStage.received,
        qty: 1,
        newJarRequired: true,
        customerName: 'Anita Singh',
        phone: '+91 99887 76655',
        addressLine1: 'Flat 7C, Orchid Heights, Sector 75,',
        addressLine2: 'Noida, Uttar Pradesh - 201307',
        landmark: 'Near Orchid Mall, Sector 75',
        dateLabel: d,
      ),
      DeliveryOrder(
        id: 'GLC2856',
        stage: OrderStage.received,
        qty: 3,
        newJarRequired: false,
        customerName: 'Karan Mehta',
        phone: '+91 90909 12121',
        addressLine1: 'H-45, Sector 50,',
        addressLine2: 'Noida, Uttar Pradesh - 201301',
        landmark: 'Behind Sector 50 Market',
        dateLabel: d,
      ),
    ];
  }

  static List<DeliveryOrder> accepted() {
    const d = 'Wednesday, 11 Nov 2026';
    return const [
      DeliveryOrder(
        id: 'GLC2840',
        stage: OrderStage.accepted,
        qty: 1,
        newJarRequired: true,
        customerName: 'Deepak Nair',
        phone: '+91 98765 43210',
        addressLine1: 'C-301, Lotus Residency, Sector 62,',
        addressLine2: 'Noida, Uttar Pradesh - 201301',
        landmark: 'Near Sector 62 Metro Station',
        dateLabel: d,
        acceptedAtLabel: '9:05 AM',
      ),
      DeliveryOrder(
        id: 'GLC2842',
        stage: OrderStage.accepted,
        qty: 2,
        newJarRequired: false,
        customerName: 'Sneha Kapoor',
        phone: '+91 98111 22334',
        addressLine1: 'D-18, Maple Heights, Sector 44,',
        addressLine2: 'Noida, Uttar Pradesh - 201303',
        landmark: 'Opp. Sector 44 Market',
        dateLabel: d,
        acceptedAtLabel: '9:20 AM',
      ),
      DeliveryOrder(
        id: 'GLC2844',
        stage: OrderStage.accepted,
        qty: 1,
        newJarRequired: true,
        customerName: 'Amit Joshi',
        phone: '+91 97000 11223',
        addressLine1: 'E-9, Palm Court Apartments, Sector 15,',
        addressLine2: 'Noida, Uttar Pradesh - 201301',
        landmark: 'Near City Centre Metro Station',
        dateLabel: d,
        acceptedAtLabel: '9:42 AM',
      ),
    ];
  }

  static List<DeliveryOrder> delivered() {
    const d = 'Tuesday, 10 Nov 2026';
    return const [
      DeliveryOrder(
        id: 'GLC2831',
        stage: OrderStage.delivered,
        qty: 1,
        newJarRequired: false,
        customerName: 'Meera Iyer',
        phone: '+91 98100 55667',
        addressLine1: 'F-22, Sunrise Enclave, Sector 50,',
        addressLine2: 'Noida, Uttar Pradesh - 201301',
        landmark: 'Near Sector 51 Metro Station',
        dateLabel: d,
        acceptedAtLabel: '4:10 PM',
        deliveredAtLabel: '4:38 PM',
      ),
      DeliveryOrder(
        id: 'GLC2828',
        stage: OrderStage.delivered,
        qty: 2,
        newJarRequired: true,
        customerName: 'Vikram Rao',
        phone: '+91 98990 33221',
        addressLine1: 'B-7, Silver Oak Society, Sector 137,',
        addressLine2: 'Noida, Uttar Pradesh - 201305',
        landmark: 'Near Expressway Metro Station',
        dateLabel: d,
        acceptedAtLabel: '2:25 PM',
        deliveredAtLabel: '2:55 PM',
      ),
      DeliveryOrder(
        id: 'GLC2824',
        stage: OrderStage.delivered,
        qty: 1,
        newJarRequired: false,
        customerName: 'Pooja Bansal',
        phone: '+91 97110 88990',
        addressLine1: 'Tower 3, Flat 1204, Green View, Sector 74,',
        addressLine2: 'Noida, Uttar Pradesh - 201301',
        landmark: 'Opp. Green View Club House',
        dateLabel: d,
        acceptedAtLabel: '11:05 AM',
        deliveredAtLabel: '11:32 AM',
      ),
    ];
  }

  static const DashboardStats dashboardStats = DashboardStats(
    todayDelivered: 6,
    pendingOrders: 2,
    returnedToday: 0,
    todayEarning: 1440,
    isOnline: true,
  );

  static const CoverageArea coverageArea = CoverageArea(
    zoneId: 1,
    zoneName: 'Noida Sector 18',
    isAreaHead: false,
    blueStoreName: 'GLCEER Blue Store · Sector 18',
    serviceRadiusKm: 6,
  );

  static const AreaStats areaStats = AreaStats(
    ordersInRange: 6,
    avgDistanceKm: 2.4,
    farthestDeliveryKm: 4.8,
    activeOrdersInArea: 2,
    completedToday: 6,
    serviceRadiusKm: 6,
  );
}
