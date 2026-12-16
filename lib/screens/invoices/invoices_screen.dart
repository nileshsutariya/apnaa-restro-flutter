import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_helper.dart';
import '../../core/utils/date_helper.dart';
import '../../models/invoice_model.dart';
import '../../providers/invoices_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_search_bar.dart';
import '../../widgets/date_filter_chips.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/loading_shimmer.dart';

class InvoicesScreen extends StatefulWidget {
  const InvoicesScreen({super.key});

  @override
  State<InvoicesScreen> createState() => _InvoicesScreenState();
}

class _InvoicesScreenState extends State<InvoicesScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InvoicesProvider>().initAndFetch();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _showReceipt(InvoiceModel inv) async {
    final prov = context.read<InvoicesProvider>();
    final details = await prov.fetchInvoiceOrders(inv);
    if (!mounted) return;
    final cc = prov.currency;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Invoice #${inv.invoiceId}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        DateHelper.formatDateTime(inv.createdAt),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.restroTextLight,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              if (prov.storeSettings?.storeName != null) ...[
                const SizedBox(height: 6),
                Text(
                  prov.storeSettings!.storeName!,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
              const Divider(height: 20),
              if (details != null && details.orders.isNotEmpty) ...[
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 240),
                  child: ListView(
                    shrinkWrap: true,
                    children: details.orders.expand((o) => o.items).map((item) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${item.quantity}x ${item.itemTitle}${item.variantTitle != null ? ' (${item.variantTitle})' : ''}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                            Text(
                              CurrencyHelper.format(
                                item.price * item.quantity,
                                currencyCode: cc,
                              ),
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const Divider(height: 20),
              ],
              _receiptRow(
                  'Subtotal', CurrencyHelper.format(inv.subTotal, currencyCode: cc)),
              const SizedBox(height: 6),
              _receiptRow(
                  'Tax', CurrencyHelper.format(inv.taxTotal, currencyCode: cc)),
              if (inv.serviceChargeTotal > 0) ...[
                const SizedBox(height: 6),
                _receiptRow(
                  'Service Charge',
                  CurrencyHelper.format(inv.serviceChargeTotal,
                      currencyCode: cc),
                ),
              ],
              const Divider(height: 18),
              _receiptRow(
                'Total Paid',
                CurrencyHelper.format(inv.total, currencyCode: cc),
                bold: true,
              ),
              if (inv.paymentMethods.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: inv.paymentMethods
                      .map((m) => Chip(
                            label: Text(
                              '${m.title}: ${CurrencyHelper.format(m.amount, currencyCode: cc)}',
                            ),
                          ))
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _receiptRow(String l, String r, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(l,
            style: TextStyle(
                fontWeight: bold ? FontWeight.w900 : FontWeight.w600,
                fontSize: bold ? 16 : 13.5)),
        Text(r,
            style: TextStyle(
                fontWeight: bold ? FontWeight.w900 : FontWeight.w700,
                fontSize: bold ? 17 : 13.5,
                color: bold ? AppColors.restroGreen : null)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<InvoicesProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Invoices'),
        actions: [
          IconButton(
            onPressed: () => prov.initAndFetch(type: prov.filterType),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: AppSearchBar(
              controller: _searchCtrl,
              hintText: 'Search invoice ID, customer, or phone...',
              onSubmitted: prov.searchInvoices,
              onClear: () => prov.fetchInvoices(type: prov.filterType),
            ),
          ),
          DateFilterChips(
            selectedType: prov.filterType,
            onSelected: (type, {from, to}) =>
                prov.fetchInvoices(type: type, from: from, to: to),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: prov.isLoading
                ? const LoadingShimmerList(count: 5, height: 94)
                : prov.invoices.isEmpty
                    ? EmptyStateWidget(
                        icon: Icons.receipt_long_outlined,
                        title: 'No Invoices',
                        subtitle: 'No invoices found for the selected period.',
                        actionLabel: 'Refresh',
                        onAction: () =>
                            prov.fetchInvoices(type: prov.filterType),
                      )
                    : RefreshIndicator(
                        color: AppColors.restroGreen,
                        onRefresh: () =>
                            prov.fetchInvoices(type: prov.filterType),
                        child: ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: prov.invoices.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (_, idx) {
                            final inv = prov.invoices[idx];
                            return AppCard(
                              onTap: () => _showReceipt(inv),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? AppColors.restroGreen10Dark
                                          : AppColors.restroGreenLight,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.receipt_long_rounded,
                                      color: AppColors.restroGreen,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Invoice #${inv.invoiceId}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 15,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${inv.customerName ?? 'Walk-in'} • ${DateHelper.formatDateTime(inv.createdAt)}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: isDark
                                                ? AppColors.restroTextDark
                                                : AppColors.restroTextLight,
                                          ),
                                        ),
                                        if (inv.tableTitle != null ||
                                            inv.deliveryType != null)
                                          Text(
                                            [
                                              if (inv.tableTitle != null)
                                                inv.tableTitle!,
                                              if (inv.deliveryType != null)
                                                inv.deliveryType!.toUpperCase(),
                                            ].join(' • '),
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              color: isDark
                                                  ? AppColors.restroTextDark
                                                  : AppColors.restroTextLight,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        CurrencyHelper.format(
                                          inv.total,
                                          currencyCode: prov.currency,
                                        ),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 15.5,
                                          color: AppColors.restroGreen,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      const Text(
                                        'View Receipt',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
