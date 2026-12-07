import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/driver_models.dart';
import '../state/driver_app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/glceer_logo.dart';
import '../widgets/order_detail_sheet.dart';

class ReceivedTab extends StatefulWidget {
  const ReceivedTab({super.key, required this.controller});

  final DriverAppController controller;

  @override
  State<ReceivedTab> createState() => _ReceivedTabState();
}

class _ReceivedTabState extends State<ReceivedTab>
    with SingleTickerProviderStateMixin {
  Offset _dragOffset = Offset.zero;
  bool _animatingOut = false;
  late final AnimationController _nudgeCtrl;

  @override
  void initState() {
    super.initState();
    _nudgeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _nudgeCtrl.dispose();
    super.dispose();
  }

  Future<void> _animateBrowse(int dir) async {
    final orders = widget.controller.receivedOrders;
    if (orders.length < 2 || _animatingOut) return;
    setState(() {
      _animatingOut = true;
      _dragOffset = Offset(-dir * 80.0, 0);
    });
    await Future<void>.delayed(const Duration(milliseconds: 180));
    if (!mounted) return;
    widget.controller.browseReceived(dir);
    setState(() {
      _dragOffset = Offset(dir * 48.0, 0);
    });
    await Future<void>.delayed(const Duration(milliseconds: 24));
    if (!mounted) return;
    setState(() {
      _dragOffset = Offset.zero;
      _animatingOut = false;
    });
  }

  Future<void> _animateAccept() async {
    if (widget.controller.currentReceivedOrder == null || _animatingOut) return;
    setState(() {
      _animatingOut = true;
      _dragOffset = const Offset(0, -140);
    });
    await Future<void>.delayed(AppMotion.acceptFly);
    if (!mounted) return;
    await widget.controller.acceptCurrentOrder();
    if (!mounted) return;
    setState(() {
      _dragOffset = Offset.zero;
      _animatingOut = false;
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_animatingOut) return;
    setState(() {
      _dragOffset += details.delta;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (_animatingOut) return;
    final dx = _dragOffset.dx;
    final dy = _dragOffset.dy;
    if (dy < -60 && dy.abs() > dx.abs()) {
      _animateAccept();
    } else if (dx < -50) {
      _animateBrowse(1);
    } else if (dx > 50) {
      _animateBrowse(-1);
    } else {
      setState(() => _dragOffset = Offset.zero);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final orders = c.receivedOrders;
    final cur = c.currentReceivedOrder;

    if (cur == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: const BoxDecoration(
                  color: AppColors.ink,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  color: AppColors.paper,
                  size: 40,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'All caught up',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              const SizedBox(
                width: 240,
                child: Text(
                  'No new orders waiting. New requests will appear here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: AppColors.muted),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 44,
                child: OutlinedButton(
                  onPressed: c.isDemoMode ? c.resetDemoOrders : c.refreshAllOrders,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.ink,
                    backgroundColor: AppColors.paper,
                    side: const BorderSide(color: AppColors.ink, width: 1.5),
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.secondaryButton),
                    ),
                  ),
                  child: Text(
                    c.isDemoMode ? 'Reset demo orders' : 'Refresh orders',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final stackCount = math.min(orders.length - 1, 2);
    final stackPad = stackCount * 14.0;
    final cardOpacity = _animatingOut
        ? 0.0
        : (1.0 - (_dragOffset.distance / 280.0)).clamp(0.45, 1.0);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        children: [
          Expanded(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 490),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  if (orders.length > 2)
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      bottom: stackPad,
                      child: Transform(
                        alignment: Alignment.bottomCenter,
                        transform: Matrix4.translationValues(0, 28, 0)
                          ..scaledByDouble(0.88, 0.88, 1.0, 1.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.cardStack2,
                            borderRadius: BorderRadius.circular(AppRadii.card),
                          ),
                        ),
                      ),
                    ),
                  if (orders.length > 1)
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      bottom: stackPad,
                      child: Transform(
                        alignment: Alignment.bottomCenter,
                        transform: Matrix4.translationValues(0, 14, 0)
                          ..scaledByDouble(0.94, 0.94, 1.0, 1.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.cardStack1,
                            borderRadius: BorderRadius.circular(AppRadii.card),
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    bottom: stackPad,
                    child: GestureDetector(
                      onPanUpdate: _onPanUpdate,
                      onPanEnd: _onPanEnd,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 150),
                        opacity: cardOpacity,
                        child: AnimatedContainer(
                          duration: _dragOffset == Offset.zero || _animatingOut
                              ? AppMotion.cardSwipe
                              : Duration.zero,
                          curve: Curves.ease,
                          transform: Matrix4.translationValues(
                            _dragOffset.dx,
                            _dragOffset.dy,
                            0,
                          )..rotateZ((_dragOffset.dx / 16.0) * math.pi / 180.0),
                          child: _OrderHeroDeckCard(
                            order: cur,
                            nudgeAnimation: _nudgeCtrl,
                            onOpenDetails: () {
                              OrderDetailSheet.show(
                                context,
                                order: cur,
                                onAccept: _animateAccept,
                                onReject: c.rejectCurrentOrder,
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _CircleDeckAction(
                  size: 56,
                  background: AppColors.line,
                  foreground: AppColors.ink,
                  tooltip: 'Previous order',
                  onTap: () => _animateBrowse(-1),
                  child: const Icon(Icons.chevron_left, size: 28),
                ),
                const SizedBox(width: 26),
                _CircleDeckAction(
                  size: 80,
                  background: AppColors.statusGreen,
                  foreground: AppColors.paper,
                  tooltip: 'Accept order',
                  shadow: const BoxShadow(
                    color: Color(0x5915803D),
                    offset: Offset(0, 8),
                    blurRadius: 18,
                  ),
                  onTap: _animateAccept,
                  child: const Icon(Icons.check, size: 40),
                ),
                const SizedBox(width: 26),
                _CircleDeckAction(
                  size: 56,
                  background: AppColors.line,
                  foreground: AppColors.ink,
                  tooltip: 'Next order',
                  onTap: () => _animateBrowse(1),
                  child: const Icon(Icons.chevron_right, size: 28),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              '${c.receivedIdx + 1} of ${orders.length} · swipe ← → to browse, ↑ to accept',
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderHeroDeckCard extends StatelessWidget {
  const _OrderHeroDeckCard({
    required this.order,
    required this.nudgeAnimation,
    required this.onOpenDetails,
  });

  final DeliveryOrder order;
  final Animation<double> nudgeAnimation;
  final VoidCallback onOpenDetails;

  @override
  Widget build(BuildContext context) {
    final jarColor = order.newJarRequired
        ? AppColors.statusGreenBright
        : AppColors.captionLight;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(AppRadii.card),
        boxShadow: const [
          BoxShadow(
            color: Color(0x47000000),
            offset: Offset(0, 14),
            blurRadius: 30,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final u = math.min(
            constraints.maxWidth / 389.0,
            constraints.maxHeight / 489.0,
          );
          return Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/images/ocard_bg.jpg',
                fit: BoxFit.cover,
                alignment: Alignment.bottomRight,
              ),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadii.card),
                  border: Border.all(
                    color: AppColors.paper.withValues(alpha: 0.08),
                  ),
                ),
              ),
              Positioned(
                left: u * 30,
                top: u * 29,
                child: GlceerLogoLockup(
                  width: u * 196,
                  height: u * 23.5,
                  color: const Color(0xFF9A9A9A),
                ),
              ),
              Positioned(
                right: u * 25,
                top: u * 25,
                child: NewJarStatusDot(
                  active: order.newJarRequired,
                  size: math.max(12, u * 16),
                ),
              ),
              Positioned(
                left: u * 35,
                top: u * 116,
                child: Text(
                  order.capShort,
                  style: TextStyle(
                    fontSize: u * 76,
                    fontWeight: FontWeight.w600,
                    letterSpacing: u * -2.5,
                    height: 1.0,
                    color: AppColors.paper,
                  ),
                ),
              ),
              Positioned(
                left: u * 36,
                top: u * 200,
                right: u * 24,
                child: Text(
                  order.productName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: u * 20,
                    fontWeight: FontWeight.w300,
                    height: 1.2,
                    color: const Color(0xFFBDBDBD),
                  ),
                ),
              ),
              Positioned(
                left: u * 36,
                top: u * 249,
                child: Container(
                  width: u * 57,
                  height: math.max(2, u * 3),
                  decoration: BoxDecoration(
                    color: jarColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Positioned(
                left: u * 40,
                top: u * 312,
                child: WaterJarIcon(
                  width: u * 40,
                  height: u * 50,
                  color: AppColors.paper,
                ),
              ),
              Positioned(
                left: u * 107,
                top: u * 313,
                child: Container(
                  width: math.max(1, u * 0.9),
                  height: u * 48,
                  color: AppColors.paper.withValues(alpha: 0.35),
                ),
              ),
              Positioned(
                left: u * 130.5,
                top: u * 308.5,
                child: Text(
                  '${order.qty} ${order.jarCard}',
                  style: TextStyle(
                    fontSize: u * 32.7,
                    fontWeight: FontWeight.w700,
                    height: 1.0,
                    letterSpacing: u * -0.3,
                    color: AppColors.paper,
                  ),
                ),
              ),
              Positioned(
                left: u * 130.5,
                top: u * 349,
                child: Text(
                  'Quantity',
                  style: TextStyle(
                    fontSize: u * 14,
                    height: 1.0,
                    color: const Color(0xFFA8A8A8),
                    letterSpacing: u * 0.2,
                  ),
                ),
              ),
              Positioned(
                left: u * 36,
                bottom: u * 61,
                child: Container(
                  height: u * 38,
                  padding: EdgeInsets.symmetric(horizontal: u * 19),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: order.newJarRequired
                        ? AppColors.statusGreenBright.withValues(alpha: 0.1)
                        : AppColors.paper.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    border: Border.all(
                      color: order.newJarRequired
                          ? AppColors.statusGreenBright
                          : AppColors.paper.withValues(alpha: 0.3),
                      width: math.max(1.2, u * 1.6),
                    ),
                    boxShadow: order.newJarRequired
                        ? [
                            BoxShadow(
                              color: AppColors.statusGreenBright
                                  .withValues(alpha: 0.22),
                              blurRadius: 10,
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    order.newJarText,
                    style: TextStyle(
                      fontSize: u * 16.3,
                      fontWeight: FontWeight.w600,
                      color: jarColor,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: u * 24,
                bottom: u * 24,
                child: AnimatedBuilder(
                  animation: nudgeAnimation,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, -4.0 * nudgeAnimation.value),
                      child: child,
                    );
                  },
                  child: Material(
                    color: const Color(0xFF444444),
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: onOpenDetails,
                      customBorder: const CircleBorder(),
                      child: SizedBox(
                        width: u * 56,
                        height: u * 56,
                        child: Icon(
                          Icons.arrow_upward_rounded,
                          color: AppColors.paper,
                          size: u * 24,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CircleDeckAction extends StatelessWidget {
  const _CircleDeckAction({
    required this.size,
    required this.background,
    required this.foreground,
    required this.tooltip,
    required this.onTap,
    required this.child,
    this.shadow,
  });

  final double size;
  final Color background;
  final Color foreground;
  final String tooltip;
  final VoidCallback onTap;
  final Widget child;
  final BoxShadow? shadow;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: shadow != null ? [shadow!] : null,
        ),
        child: Material(
          color: background,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: IconTheme(
              data: IconThemeData(color: foreground),
              child: Center(child: child),
            ),
          ),
        ),
      ),
    );
  }
}
