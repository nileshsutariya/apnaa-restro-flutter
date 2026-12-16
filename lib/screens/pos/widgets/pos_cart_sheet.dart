import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_helper.dart';
import '../../../core/utils/toast_helper.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/pos_provider.dart';

class PosCartSheet extends StatefulWidget {
  const PosCartSheet({super.key});

  @override
  State<PosCartSheet> createState() => _PosCartSheetState();
}

class _PosCartSheetState extends State<PosCartSheet> {
  int? _selectedPaymentTypeId;
  bool _isSplitPayment = false;
  final Map<int, TextEditingController> _splitControllers = {};

  @override
  void initState() {
    super.initState();
    final pos = context.read<PosProvider>();
    if (pos.paymentTypes.isNotEmpty) {
      _selectedPaymentTypeId = pos.paymentTypes.first.id;
    }
    for (final pt in pos.paymentTypes) {
      _splitControllers[pt.id] = TextEditingController();
    }
  }

  @override
  void dispose() {
    for (final c in _splitControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _editNotes(BuildContext context, int index, String? existing) async {
    final ctrl = TextEditingController(text: existing ?? '');
    final res = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Order Item Notes'),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'e.g. Less spicy, no onion...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(80, 40),
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (res != null && mounted) {
      context.read<PosProvider>().updateCartItemNotes(index, res);
    }
  }

  Future<void> _saveDraft(BuildContext context) async {
    final ctrl = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Save Order as Draft'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            hintText: 'e.g. Table 4 Waitlist',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            style: ElevatedButton.styleFrom(minimumSize: const Size(90, 40)),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (title != null && mounted) {
      await context.read<PosProvider>().saveCurrentAsDraft(title);
      if (mounted) {
        ToastHelper.showSuccess(context, 'Draft saved');
        Navigator.pop(context);
      }
    }
  }

  Future<void> _sendToKitchen() async {
    final pos = context.read<PosProvider>();
    final tenantId = context.read<AuthProvider>().user?.tenantId;
    final res = await pos.sendToKitchen(tenantId);
    if (!mounted) return;
    if (res != null) {
      ToastHelper.showSuccess(
        context,
        'Order sent to Kitchen! Token #${res['tokenNo']}',
      );
      Navigator.pop(context);
    } else {
      ToastHelper.showError(
        context,
        pos.error ?? 'Unable to send order to kitchen.',
      );
    }
  }

  Future<void> _payAndComplete() async {
    final pos = context.read<PosProvider>();
    final tenantId = context.read<AuthProvider>().user?.tenantId;

    if (!_isSplitPayment) {
      if (_selectedPaymentTypeId == null) {
        ToastHelper.showError(context, 'Please select a payment method');
        return;
      }
      final res = await pos.payAndCreateOrder(
        paymentTypeId: _selectedPaymentTypeId!,
        tenantId: tenantId,
      );
      if (!mounted) return;
      if (res != null) {
        ToastHelper.showSuccess(
          context,
          'Paid & Order Created! Token #${res['tokenNo']}',
        );
        Navigator.pop(context);
      } else {
        ToastHelper.showError(context, pos.error ?? 'Payment failed');
      }
    } else {
      final payments = <Map<String, dynamic>>[];
      double enteredSum = 0;
      for (final pt in pos.paymentTypes) {
        final amt =
            double.tryParse(_splitControllers[pt.id]?.text.trim() ?? '') ?? 0;
        if (amt > 0) {
          payments.add({'paymentTypeId': pt.id, 'amount': amt});
          enteredSum += amt;
        }
      }
      if (payments.isEmpty) {
        ToastHelper.showError(context, 'Enter amount for at least one method');
        return;
      }
      if ((enteredSum - pos.summary.payableTotal).abs() > 0.05) {
        ToastHelper.showError(
          context,
          'Split total (${enteredSum.toStringAsFixed(2)}) must equal ${pos.summary.payableTotal.toStringAsFixed(2)}',
        );
        return;
      }

      final res = await pos.payPartialAndCreateOrder(
        partialPayments: payments,
        tenantId: tenantId,
      );
      if (!mounted) return;
      if (res != null) {
        ToastHelper.showSuccess(
          context,
          'Split Payment Complete! Token #${res['tokenNo']}',
        );
        Navigator.pop(context);
      } else {
        ToastHelper.showError(context, pos.error ?? 'Split payment failed');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pos = context.watch<PosProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sum = pos.summary;
    final cc = pos.currencyCode;

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, scrollCtrl) {
        return Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? Colors.white24 : Colors.black12,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Current Order Cart',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed:
                        pos.cart.isEmpty ? null : () => _saveDraft(context),
                    icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                    label: const Text('Draft'),
                  ),
                  IconButton(
                    tooltip: 'Clear Cart',
                    onPressed: pos.cart.isEmpty
                        ? null
                        : () {
                            pos.clearCart();
                            Navigator.pop(context);
                          },
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.restroRedDark,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                controller: scrollCtrl,
                padding: const EdgeInsets.all(16),
                children: [
                  ...List.generate(pos.cart.length, (index) {
                    final item = pos.cart[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.surfaceSecondaryDark
                            : AppColors.restroGrayLight,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.menuItem.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14.5,
                                  ),
                                ),
                                if (item.selectedVariant != null)
                                  Text(
                                    'Variant: ${item.selectedVariant!.title}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isDark
                                          ? AppColors.restroTextDark
                                          : AppColors.restroTextLight,
                                    ),
                                  ),
                                if (item.selectedAddons.isNotEmpty)
                                  Text(
                                    'Add-ons: ${item.selectedAddons.map((a) => a.title).join(", ")}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isDark
                                          ? AppColors.restroTextDark
                                          : AppColors.restroTextLight,
                                    ),
                                  ),
                                if (item.notes != null &&
                                    item.notes!.trim().isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 3),
                                    child: Text(
                                      'Note: ${item.notes}',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.restroAmber,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                const SizedBox(height: 4),
                                Text(
                                  CurrencyHelper.format(
                                    item.lineTotal,
                                    currencyCode: cc,
                                  ),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.restroGreen,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Notes',
                            onPressed: () =>
                                _editNotes(context, index, item.notes),
                            icon: const Icon(Icons.edit_note_rounded, size: 22),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              color:
                                  isDark ? AppColors.surfaceDark : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  constraints: const BoxConstraints(
                                      minWidth: 34, minHeight: 34),
                                  padding: EdgeInsets.zero,
                                  icon: const Icon(Icons.remove_rounded,
                                      size: 18),
                                  onPressed: () => pos.decrementCartItem(index),
                                ),
                                Text(
                                  '${item.quantity}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 14,
                                  ),
                                ),
                                IconButton(
                                  constraints: const BoxConstraints(
                                      minWidth: 34, minHeight: 34),
                                  padding: EdgeInsets.zero,
                                  icon: const Icon(Icons.add_rounded, size: 18),
                                  onPressed: () => pos.incrementCartItem(index),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 8),

                  // Summary Totals
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDark
                            ? AppColors.restroBorderDark
                            : AppColors.restroBorderGreen,
                      ),
                    ),
                    child: Column(
                      children: [
                        _summaryRow(
                          'Items Net',
                          CurrencyHelper.format(sum.itemsTotal, currencyCode: cc),
                        ),
                        const SizedBox(height: 6),
                        _summaryRow(
                          'Tax',
                          CurrencyHelper.format(sum.taxTotal, currencyCode: cc),
                        ),
                        if (sum.serviceChargeTotal > 0) ...[
                          const SizedBox(height: 6),
                          _summaryRow(
                            'Service Charge (${pos.serviceChargePercent.toStringAsFixed(0)}%)',
                            CurrencyHelper.format(
                              sum.serviceChargeTotal,
                              currencyCode: cc,
                            ),
                          ),
                        ],
                        const Divider(height: 18),
                        _summaryRow(
                          'Payable Total',
                          CurrencyHelper.format(
                            sum.payableTotal,
                            currencyCode: cc,
                          ),
                          isBold: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Payment Method Selection
                  if (pos.paymentTypes.isNotEmpty) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Payment Method',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                        TextButton(
                          onPressed: () => setState(
                              () => _isSplitPayment = !_isSplitPayment),
                          child: Text(
                            _isSplitPayment
                                ? 'Switch to Single Pay'
                                : 'Split Payment',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.restroGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (!_isSplitPayment)
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: pos.paymentTypes.map((pt) {
                          final active = _selectedPaymentTypeId == pt.id;
                          return ChoiceChip(
                            label: Text(pt.title),
                            selected: active,
                            selectedColor: AppColors.restroGreen,
                            labelStyle: TextStyle(
                              color: active ? Colors.white : null,
                              fontWeight: FontWeight.w700,
                            ),
                            onSelected: (_) =>
                                setState(() => _selectedPaymentTypeId = pt.id),
                          );
                        }).toList(),
                      )
                    else
                      ...pos.paymentTypes.map((pt) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: TextField(
                            controller: _splitControllers[pt.id],
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            decoration: InputDecoration(
                              labelText: '${pt.title} Amount',
                              isDense: true,
                            ),
                          ),
                        );
                      }),
                  ],
                ],
              ),
            ),

            // Sticky Action Buttons
            Container(
              padding: EdgeInsets.fromLTRB(
                16,
                12,
                16,
                16 + MediaQuery.of(context).padding.bottom,
              ),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : Colors.white,
                border: Border(
                  top: BorderSide(
                    color: isDark
                        ? AppColors.restroBorderDark
                        : AppColors.restroBorderGreen,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: pos.isSubmitting ? null : _sendToKitchen,
                      icon: const Icon(Icons.soup_kitchen_rounded, size: 18),
                      label: const Text('Send to Kitchen'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: pos.isSubmitting ? null : _payAndComplete,
                      icon: pos.isSubmitting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.payments_rounded, size: 18),
                      label: const Text('Pay & Complete'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _summaryRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.w900 : FontWeight.w600,
            fontSize: isBold ? 15.5 : 13.5,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.w900 : FontWeight.w700,
            fontSize: isBold ? 17 : 13.5,
            color: isBold ? AppColors.restroGreen : null,
          ),
        ),
      ],
    );
  }
}
