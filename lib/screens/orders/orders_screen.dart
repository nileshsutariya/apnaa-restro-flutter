import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/network/socket_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_helper.dart';
import '../../core/utils/toast_helper.dart';
import '../../models/order_model.dart';
import '../../providers/orders_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/loading_shimmer.dart';
import '../../widgets/status_badge.dart';
import 'widgets/order_payment_sheet.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  late final VoidCallback _socketListener;

  @override
  void initState() {
    super.initState();
    _socketListener = () {
      if (mounted) context.read<OrdersProvider>().refreshOrders();
    };
    SocketService.instance.addNewOrderListener(_socketListener);
    SocketService.instance.addOrderUpdateListener(_socketListener);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrdersProvider>().initAndFetch();
    });
  }

  @override
  void dispose() {
    SocketService.instance.removeNewOrderListener(_socketListener);
    SocketService.instance.removeOrderUpdateListener(_socketListener);
    super.dispose();
  }

  Future<void> _openPayAndComplete(TableOrderGroup group) async {
    final prov = context.read<OrdersProvider>();
    final summary = await prov.getPaymentSummary(group.orderIds);
    if (!mounted) return;
    if (summary == null) {
      ToastHelper.showError(
        context,
        prov.error ?? 'Unable to load payment summary',
      );
      return;
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => OrderPaymentSheet(
        orderIds: group.orderIds,
        summary: summary,
      ),
    );
  }

  Future<void> _confirmCancel(TableOrderGroup group) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Order?'),
        content: Text(
          'Are you sure you want to cancel ${group.displayTitle}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('No'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.restroRedDark,
              minimumSize: const Size(80, 40),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cancel Order'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final ok =
          await context.read<OrdersProvider>().cancelOrders(group.orderIds);
      if (mounted) {
        if (ok) {
          ToastHelper.showSuccess(context, 'Order cancelled');
        } else {
          ToastHelper.showError(context, 'Failed to cancel order');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<OrdersProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Orders'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: prov.initAndFetch,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: prov.isLoading && prov.groups.isEmpty
          ? const LoadingShimmerList(count: 4, height: 140)
          : prov.error != null && prov.groups.isEmpty
              ? EmptyStateWidget(
                  icon: Icons.receipt_long_rounded,
                  title: 'Failed to load orders',
                  subtitle: prov.error!,
                  actionLabel: 'Retry',
                  onAction: prov.initAndFetch,
                )
              : prov.groups.isEmpty
                  ? EmptyStateWidget(
                      icon: Icons.receipt_long_outlined,
                      title: 'No Active Orders',
                      subtitle:
                          'New orders sent from POS or QR Menu will appear here automatically.',
                      actionLabel: 'Refresh',
                      onAction: prov.initAndFetch,
                    )
                  : RefreshIndicator(
                      color: AppColors.restroGreen,
                      onRefresh: prov.refreshOrders,
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: prov.groups.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 14),
                        itemBuilder: (_, idx) {
                          final group = prov.groups[idx];
                          return AppCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? AppColors.restroGreen10Dark
                                            : AppColors.restroGreenLight,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        group.tableId != null
                                            ? Icons.table_restaurant_rounded
                                            : Icons.receipt_rounded,
                                        color: AppColors.restroGreen,
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            group.displayTitle,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                          Text(
                                            'Tokens: ${group.orders.map((o) => '#${o.tokenNo}').join(', ')}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: isDark
                                                  ? AppColors.restroTextDark
                                                  : AppColors.restroTextLight,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    StatusBadge.fromStatus(
                                      group.isAllPaid ? 'paid' : 'pending',
                                    ),
                                  ],
                                ),
                                const Divider(height: 22),
                                ...group.orders.map((order) {
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 6),
                                        child: Text(
                                          'Token #${order.tokenNo} • ${order.deliveryType.toUpperCase()} • ${DateHelper.formatTime(order.date)}',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w800,
                                            color: isDark
                                                ? AppColors.restroTextDark
                                                : AppColors.restroTextLight,
                                          ),
                                        ),
                                      ),
                                      ...order.items.map((oi) {
                                        return Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 8),
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 28,
                                                height: 28,
                                                alignment: Alignment.center,
                                                decoration: BoxDecoration(
                                                  color: isDark
                                                      ? AppColors
                                                          .surfaceSecondaryDark
                                                      : AppColors
                                                          .restroGrayLight,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  '${oi.quantity}x',
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w900,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      oi.itemTitle,
                                                      style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        fontSize: 13.5,
                                                      ),
                                                    ),
                                                    if (oi.variantTitle != null ||
                                                        oi.addons.isNotEmpty)
                                                      Text(
                                                        [
                                                          if (oi.variantTitle !=
                                                              null)
                                                            oi.variantTitle!,
                                                          ...oi.addons.map(
                                                              (a) => a.title),
                                                        ].join(' + '),
                                                        style: TextStyle(
                                                          fontSize: 11.5,
                                                          color: isDark
                                                              ? AppColors
                                                                  .restroTextDark
                                                              : AppColors
                                                                  .restroTextLight,
                                                        ),
                                                      ),
                                                    if (oi.notes != null &&
                                                        oi.notes!.isNotEmpty)
                                                      Text(
                                                        'Note: ${oi.notes}',
                                                        style: const TextStyle(
                                                          fontSize: 11,
                                                          color: AppColors
                                                              .restroAmber,
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              ),
                                              PopupMenuButton<String>(
                                                onSelected: (status) => prov
                                                    .updateOrderItemStatus(
                                                        oi.id, status),
                                                itemBuilder: (_) => const [
                                                  PopupMenuItem(
                                                    value: 'created',
                                                    child: Text('Created'),
                                                  ),
                                                  PopupMenuItem(
                                                    value: 'preparing',
                                                    child: Text('Preparing'),
                                                  ),
                                                  PopupMenuItem(
                                                    value: 'completed',
                                                    child: Text('Completed'),
                                                  ),
                                                  PopupMenuItem(
                                                    value: 'cancelled',
                                                    child: Text('Cancelled'),
                                                  ),
                                                ],
                                                child: StatusBadge.fromStatus(
                                                  oi.status,
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      }),
                                    ],
                                  );
                                }),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor:
                                              AppColors.restroRedDark,
                                          side: const BorderSide(
                                            color: AppColors.restroRed,
                                          ),
                                          minimumSize: const Size(0, 42),
                                        ),
                                        onPressed: () => _confirmCancel(group),
                                        child: const Text('Cancel'),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      flex: 2,
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          minimumSize: const Size(0, 42),
                                        ),
                                        onPressed: () async {
                                          if (group.isAllPaid) {
                                            final ok = await prov.completeOrders(
                                                group.orderIds);
                                            if (mounted && ok) {
                                              ToastHelper.showSuccess(
                                                context,
                                                'Order marked as completed',
                                              );
                                            }
                                          } else {
                                            await _openPayAndComplete(group);
                                          }
                                        },
                                        child: Text(
                                          group.isAllPaid
                                              ? 'Complete Order'
                                              : 'Pay & Complete',
                                        ),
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
    );
  }
}
