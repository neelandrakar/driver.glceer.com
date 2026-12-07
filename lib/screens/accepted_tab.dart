import 'package:flutter/material.dart';
import '../state/driver_app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/glceer_logo.dart';

class AcceptedTab extends StatelessWidget {
  const AcceptedTab({super.key, required this.controller});

  final DriverAppController controller;

  @override
  Widget build(BuildContext context) {
    final orders = controller.acceptedOrders;

    return GestureDetector(
      onHorizontalDragEnd: (details) {
        final v = details.primaryVelocity ?? 0;
        if (v > 250) {
          controller.setTab(AppTab.received);
        }
      },
      child: Container(
        color: AppColors.paper,
        child: orders.isEmpty
            ? RefreshIndicator(
                color: AppColors.ink,
                onRefresh: controller.refreshAllOrders,
                child: LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 30),
                          child: Text(
                            'No accepted orders yet. Swipe up or tap the green check on a received order.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              )
            : RefreshIndicator(
                color: AppColors.ink,
                onRefresh: controller.refreshAllOrders,
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final o = orders[index];
                    final jarTextColor = o.newJarRequired
                        ? AppColors.statusGreen
                        : AppColors.bodyMuted;
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: AppColors.line),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '#${o.displayId}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.subtitleMuted,
                                ),
                              ),
                              TextButton(
                                onPressed: () =>
                                    controller.openOrderDetail(o.id),
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.ink,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  minimumSize: const Size(0, 36),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'See Details',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SizedBox(width: 2),
                                    Icon(Icons.chevron_right, size: 16),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            o.productName,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                o.qtyLabel,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(width: 7),
                              NewJarStatusDot(
                                active: o.newJarRequired,
                                size: 9,
                                activeColor: AppColors.statusGreen,
                                inactiveBorderColor: AppColors.bodyMuted,
                                pulse: false,
                              ),
                              const SizedBox(width: 7),
                              Flexible(
                                child: Text(
                                  o.newJarText,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: jarTextColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${o.dateLabel} · Accepted ${o.acceptedAtLabel ?? '--'}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
      ),
    );
  }
}
