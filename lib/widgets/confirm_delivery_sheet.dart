import 'dart:async';
import 'package:flutter/material.dart';
import '../models/driver_models.dart';
import '../theme/app_theme.dart';

class ConfirmDeliverySheet extends StatefulWidget {
  const ConfirmDeliverySheet({
    super.key,
    required this.order,
    required this.onConfirm,
  });

  final DeliveryOrder order;
  final Future<bool> Function(String otp) onConfirm;

  static Future<bool?> show(
    BuildContext context, {
    required DeliveryOrder order,
    required Future<bool> Function(String otp) onConfirm,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.ink.withValues(alpha: 0.86),
      builder: (_) => ConfirmDeliverySheet(order: order, onConfirm: onConfirm),
    );
  }

  @override
  State<ConfirmDeliverySheet> createState() => _ConfirmDeliverySheetState();
}

class _ConfirmDeliverySheetState extends State<ConfirmDeliverySheet> {
  String _otp = '';
  bool _submitting = false;
  bool _caretVisible = true;
  Timer? _caretTimer;

  @override
  void initState() {
    super.initState();
    _caretTimer = Timer.periodic(const Duration(milliseconds: 550), (_) {
      if (mounted) setState(() => _caretVisible = !_caretVisible);
    });
  }

  @override
  void dispose() {
    _caretTimer?.cancel();
    super.dispose();
  }

  void _pressDigit(String digit) {
    if (_submitting || _otp.length >= 6) return;
    setState(() => _otp += digit);
  }

  void _backspace() {
    if (_submitting || _otp.isEmpty) return;
    setState(() => _otp = _otp.substring(0, _otp.length - 1));
  }

  Future<void> _submit() async {
    if (_otp.length < 6 || _submitting) return;
    setState(() => _submitting = true);
    final ok = await widget.onConfirm(_otp);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.of(context).size.height * 0.92;
    final ready = _otp.length == 6;

    const keys = [
      '1', '2', '3',
      '4', '5', '6',
      '7', '8', '9',
      '', '0', 'back',
    ];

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
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 22),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Drag handle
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
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ORDER #${widget.order.displayId}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Confirm Delivery',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () => Navigator.of(context).pop(false),
                  borderRadius: BorderRadius.circular(22),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: AppColors.canvas,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, size: 20, color: AppColors.ink),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              decoration: BoxDecoration(
                color: AppColors.canvas,
                borderRadius: BorderRadius.circular(18),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: AppColors.ink,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.phone_outlined,
                      size: 20,
                      color: AppColors.paper,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Ask customer for OTP sent to',
                          style: TextStyle(fontSize: 12, color: AppColors.muted),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.order.maskedPhone,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'ENTER 6-DIGIT OTP',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: List.generate(6, (i) {
                final active = i <= _otp.length;
                final isCaret = i == _otp.length;
                final ch = i < _otp.length ? _otp[i] : '';
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: i == 5 ? 0 : 8),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      height: 56,
                      decoration: BoxDecoration(
                        color: active ? AppColors.paper : AppColors.canvas,
                        borderRadius: BorderRadius.circular(AppRadii.button),
                        border: Border.all(
                          color: active ? AppColors.ink : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: ch.isNotEmpty
                          ? Text(
                              ch,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                              ),
                            )
                          : (isCaret && _caretVisible
                              ? Container(
                                  width: 2,
                                  height: 26,
                                  color: AppColors.ink,
                                )
                              : const SizedBox.shrink()),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: keys.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                mainAxisExtent: 46,
              ),
              itemBuilder: (context, index) {
                final k = keys[index];
                if (k.isEmpty) return const SizedBox.shrink();
                if (k == 'back') {
                  return Material(
                    color: AppColors.line,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: _backspace,
                      borderRadius: BorderRadius.circular(12),
                      child: const Center(
                        child: Icon(
                          Icons.backspace_outlined,
                          size: 22,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  );
                }
                return Material(
                  color: AppColors.canvas,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: () => _pressDigit(k),
                    borderRadius: BorderRadius.circular(12),
                    child: Center(
                      child: Text(
                        k,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            AnimatedOpacity(
              opacity: ready ? 1.0 : 0.3,
              duration: const Duration(milliseconds: 200),
              child: SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: ready && !_submitting ? _submit : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.ink,
                    foregroundColor: AppColors.paper,
                    disabledBackgroundColor: AppColors.ink,
                    disabledForegroundColor: AppColors.paper,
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
                      : const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.check, size: 22),
                              SizedBox(width: 8),
                              Text(
                                'Confirm Delivery',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'OTP is mandatory to complete delivery',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
