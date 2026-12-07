import 'package:flutter/material.dart';
import '../models/driver_models.dart';
import '../state/driver_app_controller.dart';
import '../theme/app_theme.dart';

class ActivityTab extends StatelessWidget {
  const ActivityTab({
    super.key,
    required this.controller,
    required this.scrollController,
  });

  final DriverAppController controller;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final orders = controller.deliveredOrders;

    return Container(
      color: AppColors.paper,
      child: orders.isEmpty
          ? RefreshIndicator(
              color: AppColors.ink,
              onRefresh: controller.refreshAllOrders,
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  controller: scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 60,
                        ),
                        child: Text(
                          'Delivered or returned orders will be listed here.',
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
                controller: scrollController,
                padding: EdgeInsets.zero,
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  final p = orders[index];
                  return InkWell(
                    onTap: () => controller.openOrderDetail(p.id),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: AppColors.line),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '#${p.displayId}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.subtitleMuted,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: p.stage == OrderStage.returned
                                                ? const Color(0xFF8C2F2B)
                                                : AppColors.ink,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            p.stage == OrderStage.returned
                                                ? 'Returned ${p.deliveredAtLabel ?? p.acceptedAtLabel ?? '--'}'
                                                : 'Delivered ${p.deliveredAtLabel ?? '--'}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.paper,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  p.productName,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${p.qtyLabel} · ${p.customerName}',
                                  style: const TextStyle(fontSize: 14),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  p.dateLabel,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Icon(
                            Icons.chevron_right,
                            size: 22,
                            color: AppColors.muted,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
