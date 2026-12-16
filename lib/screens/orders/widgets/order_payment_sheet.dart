import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_helper.dart';
import '../../../core/utils/toast_helper.dart';
import '../../../models/order_model.dart';
import '../../../providers/orders_provider.dart';

class OrderPaymentSheet extends StatefulWidget {
  final List<int> orderIds;
  final OrderPaymentSummary summary;

  const OrderPaymentSheet({
    super.key,
    required this.orderIds,
    required this.summary,
  });

  @override
  State<OrderPaymentSheet> createState() => _OrderPaymentSheetState();
}

class _OrderPaymentSheetState extends State<OrderPaymentSheet> {
  int? _selectedPaymentTypeId;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final types = context.read<OrdersProvider>().paymentTypes;
    if (types.isNotEmpty) {
      _selectedPaymentTypeId = types.first.id;
    }
  }

  Future<void> _submitPayment() async {
    if (_selectedPaymentTypeId == null) {
      ToastHelper.showError(context, 'Select a payment method');
      return;
    }
    setState(() => _submitting = true);
    final ok = await context.read<OrdersProvider>().payAndCompleteOrders(
          orderIds: widget.orderIds,
          subTotal: widget.summary.subtotal,
          taxTotal: widget.summary.taxTotal,
          serviceChargeTotal: widget.summary.serviceChargeTotal,
          total: widget.summary.total,
          selectedPaymentType: _selectedPaymentTypeId!,
        );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (ok) {
      ToastHelper.showSuccess(context, 'Payment collected & order completed!');
      Navigator.pop(context);
    } else {
      ToastHelper.showError(
        context,
        context.read<OrdersProvider>().error ?? 'Failed to complete payment',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ordersProv = context.watch<OrdersProvider>();
    final cc = ordersProv.currency;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Complete & Pay Order',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 14),
            _row('Subtotal', CurrencyHelper.format(widget.summary.subtotal, currencyCode: cc)),
            const SizedBox(height: 6),
            _row('Tax', CurrencyHelper.format(widget.summary.taxTotal, currencyCode: cc)),
            if (widget.summary.serviceChargeTotal > 0) ...[
              const SizedBox(height: 6),
              _row(
                'Service Charge',
                CurrencyHelper.format(widget.summary.serviceChargeTotal, currencyCode: cc),
              ),
            ],
            const Divider(height: 20),
            _row(
              'Grand Total',
              CurrencyHelper.format(widget.summary.total, currencyCode: cc),
              bold: true,
            ),
            const SizedBox(height: 16),
            const Text(
              'Select Payment Method',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
            ),
            const SizedBox(height: 8),
            if (ordersProv.paymentTypes.isEmpty)
              const Text('No active payment methods configured.')
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ordersProv.paymentTypes.map((pt) {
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
              ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _submitting ? null : _submitPayment,
              icon: _submitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.check_circle_rounded),
              label: const Text('Confirm Payment & Complete'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String val, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: bold ? FontWeight.w900 : FontWeight.w600,
            fontSize: bold ? 16 : 14,
          ),
        ),
        Text(
          val,
          style: TextStyle(
            fontWeight: bold ? FontWeight.w900 : FontWeight.w700,
            fontSize: bold ? 18 : 14,
            color: bold ? AppColors.restroGreen : null,
          ),
        ),
      ],
    );
  }
}
