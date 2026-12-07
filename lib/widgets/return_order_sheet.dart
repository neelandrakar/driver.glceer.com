import 'package:flutter/material.dart';
import '../models/driver_models.dart';
import '../state/driver_app_controller.dart';
import '../theme/app_theme.dart';

class ReturnOrderSheet extends StatefulWidget {
  const ReturnOrderSheet({
    super.key,
    required this.controller,
    required this.order,
  });

  final DriverAppController controller;
  final DeliveryOrder order;

  static Future<void> show(
    BuildContext context, {
    required DriverAppController controller,
    required DeliveryOrder order,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.ink.withValues(alpha: 0.86),
      builder: (_) => ReturnOrderSheet(controller: controller, order: order),
    );
  }

  @override
  State<ReturnOrderSheet> createState() => _ReturnOrderSheetState();
}

class _ReturnOrderSheetState extends State<ReturnOrderSheet> {
  static const _fallbackReasons = [
    ReturnReasonOption(
      code: 'person_not_found',
      title: 'Person not found',
      desc: 'Receiver unavailable at the location',
    ),
    ReturnReasonOption(
      code: 'customer_refused',
      title: 'Customer refused',
      desc: 'Customer declined the delivery',
    ),
    ReturnReasonOption(
      code: 'wrong_address',
      title: 'Wrong address',
      desc: 'Address does not match / unreachable location',
    ),
    ReturnReasonOption(
      code: 'payment_issue',
      title: 'Payment issue',
      desc: 'Customer unable to pay on delivery',
    ),
    ReturnReasonOption(
      code: 'other',
      title: 'Other',
      desc: 'Any other reason',
    ),
  ];

  List<ReturnReasonOption> _reasons = _fallbackReasons;
  RefundBreakdown? _refund;
  String? _selectedCode;
  bool _loading = true;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _loadMetadata();
  }

  Future<void> _loadMetadata() async {
    if (widget.controller.isDemoMode) {
      setState(() {
        _reasons = _fallbackReasons;
        _selectedCode = _fallbackReasons.first.code;
        _loading = false;
      });
      return;
    }

    try {
      final results = await Future.wait([
        widget.controller.fetchReturnReasons(widget.order.id),
        widget.controller.fetchRefundBreakdown(widget.order.id),
      ]);
      if (!mounted) return;
      final loadedReasons = results[0] as List<ReturnReasonOption>;
      final loadedRefund = results[1] as RefundBreakdown;
      setState(() {
        _reasons = loadedReasons.isNotEmpty ? loadedReasons : _fallbackReasons;
        _selectedCode = _reasons.first.code;
        _refund = loadedRefund;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _reasons = _fallbackReasons;
        _selectedCode = _fallbackReasons.first.code;
        _loading = false;
      });
    }
  }

  Future<void> _submit() async {
    final code = _selectedCode;
    if (code == null || _submitting) return;
    setState(() => _submitting = true);
    final ok = await widget.controller.returnOrder(
      orderId: widget.order.id,
      reasonCode: code,
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (ok) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.of(context).size.height * 0.88;
    return Container(
      constraints: BoxConstraints(maxHeight: maxH),
      decoration: const BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Color(0x40000000),
            offset: Offset(0, -10),
            blurRadius: 30,
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 26,
            alignment: Alignment.center,
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: const Color(0xFFD4D4D4),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Return #${widget.order.displayId}',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Select the reason why this order could not be delivered.',
            style: TextStyle(fontSize: 13.5, color: AppColors.bodyMuted),
          ),
          const SizedBox(height: 14),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.ink),
              ),
            )
          else
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_refund != null) ...[
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.canvas,
                          borderRadius: BorderRadius.circular(AppRadii.button),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Order ₹${_refund!.totalAmount.toStringAsFixed(0)} · Deduction ${_refund!.deductionPercent.toStringAsFixed(0)}%',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.bodyMuted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Refund ₹${_refund!.refundableAmount.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    for (final reason in _reasons) ...[
                      InkWell(
                        onTap: () => setState(() => _selectedCode = reason.code),
                        borderRadius: BorderRadius.circular(AppRadii.button),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: _selectedCode == reason.code
                                ? AppColors.dangerRedSoft
                                : AppColors.canvas,
                            borderRadius: BorderRadius.circular(AppRadii.button),
                            border: Border.all(
                              color: _selectedCode == reason.code
                                  ? AppColors.dangerRed
                                  : Colors.transparent,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _selectedCode == reason.code
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_off,
                                color: _selectedCode == reason.code
                                    ? AppColors.dangerRed
                                    : AppColors.muted,
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      reason.title,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    if (reason.desc.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        reason.desc,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: AppColors.bodyMuted,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),
          SizedBox(
            height: 54,
            child: ElevatedButton(
              onPressed: (_loading || _submitting || _selectedCode == null)
                  ? null
                  : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.dangerRed,
                foregroundColor: AppColors.paper,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.button),
                ),
              ),
              child: _submitting
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.paper,
                      ),
                    )
                  : const Text(
                      'Confirm Return',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
