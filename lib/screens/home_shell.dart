import 'dart:ui' show lerpDouble;
import 'package:flutter/material.dart';
import '../state/driver_app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/glceer_logo.dart';
import '../widgets/online_status_pill.dart';
import 'accepted_tab.dart';
import 'account_tab.dart';
import 'activity_tab.dart';
import 'order_detail_screen.dart';
import 'received_tab.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.controller});

  final DriverAppController controller;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0.0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final next = _scrollController.offset.clamp(0.0, 80.0);
    if ((next - _scrollOffset).abs() >= 0.5) {
      setState(() => _scrollOffset = next);
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _resetScroll() {
    if (_scrollOffset != 0) {
      setState(() => _scrollOffset = 0);
    }
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final detailOrder = c.detailOrder;
    final inDetail = detailOrder != null;
    final showHomeTabs = c.isHomeTab && !inDetail;

    final h0 = inDetail ? 118.0 : 74.0;
    final h1 = inDetail ? 60.0 : 56.0;
    final pr = !showHomeTabs ? (_scrollOffset / (h0 - h1)).clamp(0.0, 1.0) : 0.0;
    final headerHeight = lerpDouble(h0, h1, pr)!;
    final titleText = inDetail
        ? 'Order Details'
        : (c.tab == AppTab.past ? 'Activity' : 'My Account');

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Column(
        children: [
          // FIXED / COLLAPSING TOP HEADER
          Container(
            decoration: BoxDecoration(
              color: AppColors.paper,
              border: const Border(
                bottom: BorderSide(color: AppColors.line),
              ),
              boxShadow: !showHomeTabs && pr > 0
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.16 * pr),
                        offset: const Offset(0, 6),
                        blurRadius: 8,
                        spreadRadius: -6,
                      ),
                    ]
                  : null,
            ),
            child: SafeArea(
              bottom: false,
              child: showHomeTabs
                  ? _HomeHeader(
                      tab: c.tab,
                      receivedCount: c.receivedOrders.length,
                      isOnline: c.driver.isOnline,
                      onToggleOnline: c.toggleOnlineStatus,
                      onSelectReceived: () {
                        c.setTab(AppTab.received);
                        _resetScroll();
                      },
                      onSelectAccepted: () {
                        c.setTab(AppTab.accepted);
                        _resetScroll();
                      },
                    )
                  : SizedBox(
                      height: headerHeight,
                      child: Stack(
                        children: [
                          if (inDetail)
                            Positioned(
                              left: 12,
                              top: lerpDouble(12, 8, pr)!,
                              child: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: Colors.white
                                      .withValues(alpha: 1.0 - pr),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black
                                          .withValues(alpha: 0.2 * (1.0 - pr)),
                                      offset: const Offset(0, 6),
                                      blurRadius: 14,
                                    ),
                                  ],
                                ),
                                child: IconButton(
                                  onPressed: () {
                                    c.closeOrderDetail();
                                    _resetScroll();
                                  },
                                  icon: const Icon(
                                    Icons.arrow_back,
                                    color: AppColors.ink,
                                    size: 22,
                                  ),
                                ),
                              ),
                            ),
                          Positioned(
                            left: inDetail
                                ? 20 +
                                    42 * (pr / 0.35).clamp(0.0, 1.0)
                                : 20,
                            top: inDetail
                                ? lerpDouble(64, 17, pr)!
                                : lerpDouble(18, 13, pr)!,
                            right: 12,
                            child: Text(
                              titleText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: inDetail
                                    ? lerpDouble(30, 20, pr)!
                                    : lerpDouble(30, 22, pr)!,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.4,
                                height: 1.25,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),

          // MAIN CONTENT AREA + FLOATING TOAST
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: inDetail
                      ? OrderDetailScreen(
                          controller: c,
                          order: detailOrder,
                          scrollController: _scrollController,
                        )
                      : switch (c.tab) {
                          AppTab.received => ReceivedTab(controller: c),
                          AppTab.accepted => AcceptedTab(controller: c),
                          AppTab.past => ActivityTab(
                              controller: c,
                              scrollController: _scrollController,
                            ),
                          AppTab.account => AccountTab(
                              controller: c,
                              scrollController: _scrollController,
                            ),
                        },
                ),
                if (c.hasToast)
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 16,
                    child: IgnorePointer(
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.ink,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x4D000000),
                                offset: Offset(0, 10),
                                blurRadius: 24,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppColors.statusGreenBright,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  c.toastMessage,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.paper,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // FIXED BOTTOM NAVIGATION BAR
          Container(
            decoration: const BoxDecoration(
              color: AppColors.paper,
              border: Border(top: BorderSide(color: AppColors.line)),
              boxShadow: [
                BoxShadow(
                  color: Color(0x12000000),
                  offset: Offset(0, -6),
                  blurRadius: 18,
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 74,
                child: Row(
                  children: [
                    _BottomNavButton(
                      label: 'Home',
                      active: c.isHomeTab,
                      badgeCount: c.receivedOrders.length,
                      outlinedIcon: Icons.home_outlined,
                      filledIcon: Icons.home,
                      onTap: () {
                        c.goHome();
                        _resetScroll();
                      },
                    ),
                    _BottomNavButton(
                      label: 'Activity',
                      active: c.tab == AppTab.past,
                      outlinedIcon: Icons.description_outlined,
                      filledIcon: Icons.description,
                      onTap: () {
                        c.setTab(AppTab.past);
                        _resetScroll();
                      },
                    ),
                    _BottomNavButton(
                      label: 'My Account',
                      active: c.tab == AppTab.account,
                      outlinedIcon: Icons.person_outline,
                      filledIcon: Icons.person,
                      onTap: () {
                        c.setTab(AppTab.account);
                        _resetScroll();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.tab,
    required this.receivedCount,
    required this.isOnline,
    required this.onToggleOnline,
    required this.onSelectReceived,
    required this.onSelectAccepted,
  });

  final AppTab tab;
  final int receivedCount;
  final bool isOnline;
  final VoidCallback onToggleOnline;
  final VoidCallback onSelectReceived;
  final VoidCallback onSelectAccepted;

  @override
  Widget build(BuildContext context) {
    final onRec = tab == AppTab.received;
    final onAcc = tab == AppTab.accepted;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: Row(
            children: [
              const Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: GlceerLogoLockup(
                    width: 185,
                    height: 23,
                    color: AppColors.ink,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              OnlineStatusPill(
                isOnline: isOnline,
                onTap: onToggleOnline,
                horizontalPadding: 12,
                verticalPadding: 6,
                fontSize: 12.5,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _HeaderTabButton(
                    label: 'Received',
                    assetPath: 'assets/images/tab_received.png',
                    active: onRec,
                    badgeCount: receivedCount > 0 ? receivedCount : null,
                    onTap: onSelectReceived,
                  ),
                  const SizedBox(width: 28),
                  _HeaderTabButton(
                    label: 'Accepted',
                    assetPath: 'assets/images/tab_accepted.png',
                    active: onAcc,
                    onTap: onSelectAccepted,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HeaderTabButton extends StatelessWidget {
  const _HeaderTabButton({
    required this.label,
    required this.assetPath,
    required this.active,
    required this.onTap,
    this.badgeCount,
  });

  final String label;
  final String assetPath;
  final bool active;
  final VoidCallback onTap;
  final int? badgeCount;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.fromLTRB(10, 4, 10, 8),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: active ? AppColors.ink : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              assetPath,
              width: 26,
              height: 26,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 17,
                fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                color: active ? AppColors.ink : AppColors.bodyMuted,
              ),
            ),
            if (badgeCount != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: AppColors.ink,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$badgeCount',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.paper,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BottomNavButton extends StatelessWidget {
  const _BottomNavButton({
    required this.label,
    required this.active,
    required this.outlinedIcon,
    required this.filledIcon,
    required this.onTap,
    this.badgeCount = 0,
  });

  final String label;
  final bool active;
  final IconData outlinedIcon;
  final IconData filledIcon;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.ink : AppColors.muted;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 64,
              height: 34,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Icon(
                    active ? filledIcon : outlinedIcon,
                    size: 26,
                    color: color,
                  ),
                  if (badgeCount > 0)
                    Positioned(
                      top: -4,
                      right: 12,
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 18),
                        height: 18,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: AppColors.statusGreen,
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(
                            color: AppColors.paper,
                            width: 2,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '$badgeCount',
                          style: const TextStyle(
                            color: AppColors.paper,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            height: 1.0,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
