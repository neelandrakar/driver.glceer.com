import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/driver_models.dart';
import '../state/driver_app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/confirm_delivery_sheet.dart';
import '../widgets/glceer_logo.dart';
import '../widgets/return_order_sheet.dart';

class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({
    super.key,
    required this.controller,
    required this.order,
    required this.scrollController,
  });

  final DriverAppController controller;
  final DeliveryOrder order;
  final ScrollController scrollController;

  bool get isDelivered => order.stage == OrderStage.delivered;
  bool get isReturned => order.stage == OrderStage.returned;
  bool get isReadOnly => isDelivered || isReturned;

  Future<void> _callCustomer() async {
    if (isReadOnly) return;
    await launchUrl(Uri.parse(order.telUri));
  }

  Future<void> _openMap() async {
    if (isReadOnly) return;
    await launchUrl(
      order.googleMapsUri,
      mode: LaunchMode.externalApplication,
    );
  }

  Future<void> _openOtpSheet(BuildContext context) async {
    unawaitedIfNeeded(controller.prepareDeliveryOtp(order.id));
    await ConfirmDeliverySheet.show(
      context,
      order: order,
      onConfirm: (otp) => controller.confirmDelivery(
        orderId: order.id,
        otp: otp,
      ),
    );
  }

  Future<void> _openReturnSheet(BuildContext context) async {
    await ReturnOrderSheet.show(
      context,
      controller: controller,
      order: order,
    );
  }

  @override
  Widget build(BuildContext context) {
    final muted = isReadOnly
        ? const Color(0xFFE2E2E2)
        : AppColors.detailDarkMuted;
    final divider = AppColors.paper.withValues(alpha: isReadOnly ? 0.28 : 0.20);
    final textPrimary = isReadOnly ? const Color(0xFF7A7A7A) : AppColors.ink;
    final textSecondary =
        isReadOnly ? const Color(0xFF8C8C8C) : AppColors.bodyMuted;
    final btnBg = isReadOnly ? const Color(0xFFC9C9C9) : AppColors.ink;
    final mapBarBg = isReadOnly ? const Color(0xFF8C8C8C) : AppColors.ink;
    final statusLabel = isReturned
        ? 'RETURNED'
        : (isDelivered ? 'DELIVERED' : 'ACCEPTED');
    final statusTime = (isReadOnly
            ? (order.deliveredAtLabel ?? order.acceptedAtLabel)
            : order.acceptedAtLabel) ??
        '--';

    return SingleChildScrollView(
      controller: scrollController,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // HERO CARD
          Container(
            decoration: BoxDecoration(
              color: isReadOnly
                  ? AppColors.deliveredCardBg
                  : AppColors.detailDarkBg,
              gradient: isReadOnly
                  ? null
                  : const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF02112B), Color(0xFF000714)],
                    ),
              borderRadius: BorderRadius.circular(AppRadii.card),
              border: isReadOnly
                  ? null
                  : Border.all(
                      color: const Color(0x385A96FF),
                    ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isReadOnly ? 0.10 : 0.25),
                  offset: Offset(0, isReadOnly ? 10 : 14),
                  blurRadius: isReadOnly ? 22 : 30,
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                if (!isReadOnly)
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: const Alignment(-0.7, -1.0),
                          radius: 1.0,
                          colors: [
                            const Color(0xFF0A2A5C),
                            const Color(0x000A2A5C),
                          ],
                        ),
                      ),
                    ),
                  ),
                if (!isReadOnly)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: IgnorePointer(
                      child: Image.asset(
                        'assets/images/dcard_arc.png',
                        fit: BoxFit.fitWidth,
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 20, 22, 48),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '#${order.displayId}',
                            style: TextStyle(
                              fontSize: 14,
                              color: muted,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Container(
                                padding:
                                    const EdgeInsets.fromLTRB(12, 6, 14, 6),
                                decoration: BoxDecoration(
                                  color: isReadOnly
                                      ? AppColors.paper.withValues(alpha: 0.2)
                                      : (order.newJarRequired
                                          ? AppColors.statusGreenBright
                                              .withValues(alpha: 0.14)
                                          : AppColors.paper
                                              .withValues(alpha: 0.07)),
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.pill),
                                  border: Border.all(
                                    color: isReadOnly
                                        ? Colors.transparent
                                        : (order.newJarRequired
                                            ? AppColors.statusGreenBright
                                            : AppColors.paper
                                                .withValues(alpha: 0.3)),
                                    width: 1.5,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    NewJarStatusDot(
                                      active: order.newJarRequired,
                                      size: 10,
                                      activeColor: isReadOnly
                                          ? AppColors.paper
                                          : AppColors.statusGreenBright,
                                      inactiveBorderColor: isReadOnly
                                          ? AppColors.paper
                                          : AppColors.captionLight,
                                      pulse: false,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      order.newJarText,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                        color: isReadOnly
                                            ? AppColors.paper
                                            : (order.newJarRequired
                                                ? AppColors.statusGreenBright
                                                : AppColors.captionLight),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 26),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                '${order.capacityLiter}',
                                style: const TextStyle(
                                  fontSize: 60,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -2,
                                  height: 1.0,
                                  color: AppColors.paper,
                                ),
                              ),
                              const SizedBox(width: 7),
                              const Text(
                                'Liter',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.paper,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 16),
                          Container(width: 1, height: 46, color: divider),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              order.productName,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w400,
                                height: 1.3,
                                color: AppColors.paper,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 34),
                      Container(
                        padding: const EdgeInsets.only(top: 18),
                        decoration: BoxDecoration(
                          border: Border(top: BorderSide(color: divider)),
                        ),
                        child: IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 6),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'QUANTITY',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          color: muted,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 1.4,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${order.qty} ${order.jarWord}',
                                        style: const TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -0.5,
                                          height: 1.15,
                                          color: AppColors.paper,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Container(width: 1, color: divider),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 22),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        statusLabel,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          color: muted,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 1.4,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        statusTime,
                                        style: const TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.w700,
                                          height: 1.25,
                                          color: AppColors.paper,
                                        ),
                                      ),
                                      if (isReadOnly) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          'Accepted ${order.acceptedAtLabel ?? '--'}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: muted,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // CUSTOMER CARD
          Container(
            decoration: BoxDecoration(
              color: AppColors.paper,
              borderRadius: BorderRadius.circular(AppRadii.panel),
            ),
            padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CUSTOMER',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        order.customerName,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        order.phone,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.2,
                          color: textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: isReadOnly ? null : _callCustomer,
                  borderRadius: BorderRadius.circular(26),
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: btnBg,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.phone_outlined,
                      color: AppColors.paper,
                      size: 24,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // DELIVERY ADDRESS + MAP CARD
          Container(
            decoration: BoxDecoration(
              color: AppColors.paper,
              borderRadius: BorderRadius.circular(AppRadii.panel),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'DELIVERY ADDRESS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: AppColors.canvas,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.location_on_outlined,
                        color: AppColors.subtitleMuted,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.addressLine1,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              height: 1.35,
                              color: textPrimary,
                            ),
                          ),
                          if (order.addressLine2.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              order.addressLine2,
                              style: TextStyle(
                                fontSize: 14,
                                height: 1.4,
                                color: textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.canvas,
                    borderRadius: BorderRadius.circular(AppRadii.button),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: btnBg,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.flag_outlined,
                          size: 18,
                          color: AppColors.paper,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'NEAREST LANDMARK',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.1,
                                color: AppColors.muted,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              order.landmark,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                height: 1.3,
                                color: textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.button),
                  child: InkWell(
                    onTap: isReadOnly ? null : _openMap,
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.line),
                        borderRadius: BorderRadius.circular(AppRadii.button),
                      ),
                      child: Column(
                        children: [
                          SizedBox(
                            height: 96,
                            width: double.infinity,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                CustomPaint(
                                  size: const Size(double.infinity, 96),
                                  painter: _MapPreviewPainter(),
                                ),
                                Transform.translate(
                                  offset: const Offset(0, -10),
                                  child: Icon(
                                    Icons.location_pin,
                                    size: 38,
                                    color: isReadOnly
                                        ? const Color(0xFF8C8C8C)
                                        : AppColors.ink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            height: 46,
                            color: mapBarBg,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.near_me_outlined,
                                  size: 18,
                                  color: AppColors.paper,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  isReturned
                                      ? 'Delivery location'
                                      : (isDelivered
                                          ? 'Delivered location'
                                          : 'Open in Google Maps'),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.paper,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          if (!isReadOnly) ...[
            SizedBox(
              height: 58,
              child: ElevatedButton(
                onPressed: () => _openOtpSheet(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.ink,
                  foregroundColor: AppColors.paper,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.button),
                  ),
                ),
                child: const Text(
                  'Mark Delivered',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () => _openReturnSheet(context),
                icon: const Icon(
                  Icons.assignment_return_outlined,
                  size: 20,
                  color: AppColors.dangerRed,
                ),
                label: const Text(
                  'Unable to Deliver / Return',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.dangerRed,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(
                    color: Color(0xFFF3B4B2),
                    width: 1.5,
                  ),
                  backgroundColor: AppColors.paper,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.button),
                  ),
                ),
              ),
            ),
          ] else
            Container(
              height: 58,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F0F0),
                borderRadius: BorderRadius.circular(AppRadii.button),
                border: Border.all(color: const Color(0xFFD4D4D4), width: 1.5),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isReturned
                        ? Icons.assignment_return_outlined
                        : Icons.check,
                    size: 20,
                    color: const Color(0xFF8A8A8A),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        isReturned
                            ? 'Order Returned · View only'
                            : 'Order Delivered · View only',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void unawaitedIfNeeded(Future<void> future) {}
}

class _MapPreviewPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFFEDEDED);
    canvas.drawRect(Offset.zero & size, bg);

    final sx = size.width / 320.0;
    final sy = size.height / 96.0;

    final roadPaint = Paint()
      ..color = AppColors.paper
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    roadPaint.strokeWidth = 10;
    canvas.drawPath(
      Path()
        ..moveTo(0, 70 * sy)
        ..lineTo(120 * sx, 58 * sy)
        ..lineTo(210 * sx, 66 * sy)
        ..lineTo(320 * sx, 40 * sy),
      roadPaint,
    );

    roadPaint.strokeWidth = 7;
    canvas.drawLine(Offset(90 * sx, 0), Offset(110 * sx, 96 * sy), roadPaint);
    canvas.drawLine(Offset(230 * sx, 0), Offset(215 * sx, 96 * sy), roadPaint);

    roadPaint.strokeWidth = 4;
    canvas.drawLine(
      Offset(0, 28 * sy),
      Offset(320 * sx, 20 * sy),
      roadPaint,
    );

    final blockPaint = Paint()..color = const Color(0xFFDADADA);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(120 * sx, 70 * sy, 70 * sx, 20 * sy),
        const Radius.circular(4),
      ),
      blockPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(240 * sx, 30 * sy, 60 * sx, 22 * sy),
        const Radius.circular(4),
      ),
      blockPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
