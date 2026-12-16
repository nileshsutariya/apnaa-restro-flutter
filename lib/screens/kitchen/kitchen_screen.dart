import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/network/socket_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_helper.dart';
import '../../core/utils/toast_helper.dart';
import '../../providers/kitchen_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/loading_shimmer.dart';
import '../../widgets/status_badge.dart';

class KitchenScreen extends StatefulWidget {
  const KitchenScreen({super.key});

  @override
  State<KitchenScreen> createState() => _KitchenScreenState();
}

class _KitchenScreenState extends State<KitchenScreen> {
  late final VoidCallback _socketListener;

  @override
  void initState() {
    super.initState();
    _socketListener = () {
      if (mounted) {
        context.read<KitchenProvider>().fetchKitchenOrders(silent: true);
      }
    };
    SocketService.instance.addNewOrderListener(_socketListener);
    SocketService.instance.addOrderUpdateListener(_socketListener);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<KitchenProvider>().fetchKitchenOrders();
    });
  }

  @override
  void dispose() {
    SocketService.instance.removeNewOrderListener(_socketListener);
    SocketService.instance.removeOrderUpdateListener(_socketListener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<KitchenProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final orders = prov.filteredOrders;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kitchen Display (KDS)'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () => prov.fetchKitchenOrders(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _filterChip(prov, 'all', 'All Tickets'),
                const SizedBox(width: 8),
                _filterChip(prov, 'created', 'New'),
                const SizedBox(width: 8),
                _filterChip(prov, 'preparing', 'Preparing'),
                const SizedBox(width: 8),
                _filterChip(prov, 'completed', 'Completed'),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: prov.isLoading && prov.orders.isEmpty
                ? const LoadingShimmerList(count: 4, height: 150)
                : orders.isEmpty
                    ? EmptyStateWidget(
                        icon: Icons.soup_kitchen_outlined,
                        title: 'Kitchen Queue Clear',
                        subtitle:
                            'Orders sent to the kitchen will show up live here.',
                        actionLabel: 'Refresh',
                        onAction: () => prov.fetchKitchenOrders(),
                      )
                    : RefreshIndicator(
                        color: AppColors.restroGreen,
                        onRefresh: () => prov.fetchKitchenOrders(silent: true),
                        child: ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: orders.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 14),
                          itemBuilder: (_, idx) {
                            final order = orders[idx];
                            return AppCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.restroGreenDark,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          'Token #${order.tokenNo}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w900,
                                            fontSize: 13.5,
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
                                              order.tableTitle != null
                                                  ? '${order.tableTitle} (${order.floor ?? ''})'
                                                  : order.deliveryType
                                                      .toUpperCase(),
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w800,
                                                fontSize: 14,
                                              ),
                                            ),
                                            Text(
                                              DateHelper.formatTime(order.date),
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
                                          order.paymentStatus),
                                    ],
                                  ),
                                  const Divider(height: 20),
                                  ...order.items.map((item) {
                                    final isDone = item.status == 'completed';
                                    final isPrep = item.status == 'preparing';
                                    final isCancelled =
                                        item.status == 'cancelled';
                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 10),
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? AppColors.surfaceSecondaryDark
                                            : AppColors.restroGrayLight,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  '${item.quantity}x ${item.itemTitle}',
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.w800,
                                                    fontSize: 14,
                                                    decoration: isCancelled
                                                        ? TextDecoration
                                                            .lineThrough
                                                        : null,
                                                  ),
                                                ),
                                                if (item.variantTitle != null ||
                                                    item.addons.isNotEmpty)
                                                  Text(
                                                    [
                                                      if (item.variantTitle !=
                                                          null)
                                                        item.variantTitle!,
                                                      ...item.addons
                                                          .map((a) => a.title),
                                                    ].join(' + '),
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: isDark
                                                          ? AppColors
                                                              .restroTextDark
                                                          : AppColors
                                                              .restroTextLight,
                                                    ),
                                                  ),
                                                if (item.notes != null &&
                                                    item.notes!.isNotEmpty)
                                                  Text(
                                                    'Note: ${item.notes}',
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      color:
                                                          AppColors.restroAmber,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                          if (!isCancelled && !isDone)
                                            ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                minimumSize: const Size(88, 36),
                                                backgroundColor: isPrep
                                                    ? AppColors.restroGreen
                                                    : AppColors.restroAmber,
                                              ),
                                              onPressed: () async {
                                                final nextStatus = isPrep
                                                    ? 'completed'
                                                    : 'preparing';
                                                final ok =
                                                    await prov.updateItemStatus(
                                                        item.id, nextStatus);
                                                if (mounted && ok) {
                                                  ToastHelper.showSuccess(
                                                    context,
                                                    isPrep
                                                        ? 'Marked Completed'
                                                        : 'Started Preparing',
                                                  );
                                                }
                                              },
                                              child: Text(
                                                isPrep ? 'Done' : 'Start',
                                                style: const TextStyle(
                                                    fontSize: 12.5),
                                              ),
                                            )
                                          else
                                            StatusBadge.fromStatus(item.status),
                                        ],
                                      ),
                                    );
                                  }),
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

  Widget _filterChip(KitchenProvider prov, String key, String label) {
    final active = prov.statusFilter == key;
    return ChoiceChip(
      label: Text(label),
      selected: active,
      showCheckmark: false,
      selectedColor: AppColors.restroGreen,
      labelStyle: TextStyle(
        fontWeight: FontWeight.w700,
        color: active ? Colors.white : null,
      ),
      onSelected: (_) => prov.setStatusFilter(key),
    );
  }
}
