import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_helper.dart';
import '../../core/utils/toast_helper.dart';
import '../../models/inventory_model.dart';
import '../../providers/inventory_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/loading_shimmer.dart';
import '../../widgets/status_badge.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final prov = context.read<InventoryProvider>();
      prov.fetchItems(status: 'all');
      prov.fetchLogs();
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  void _openAddItemSheet() {
    final prov = context.read<InventoryProvider>();
    final titleCtrl = TextEditingController();
    final qtyCtrl = TextEditingController();
    final unitCtrl = TextEditingController(text: 'kg');
    final minCtrl = TextEditingController(text: '5');
    final expCtrl = TextEditingController(text: '30');
    bool saving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            20 + MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Add Inventory Item',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Item Title *'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: qtyCtrl,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        decoration:
                            const InputDecoration(labelText: 'Quantity *'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: unitCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Unit (kg, pcs, L) *'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: minCtrl,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        decoration:
                            const InputDecoration(labelText: 'Low Threshold *'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: expCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Expire Days *'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: saving
                      ? null
                      : () async {
                          final q = double.tryParse(qtyCtrl.text.trim()) ?? 0;
                          final min = double.tryParse(minCtrl.text.trim()) ?? 0;
                          final exp = int.tryParse(expCtrl.text.trim()) ?? 0;
                          if (titleCtrl.text.trim().isEmpty ||
                              q <= 0 ||
                              unitCtrl.text.trim().isEmpty ||
                              min <= 0 ||
                              exp <= 0) {
                            ToastHelper.showError(
                              ctx,
                              'Please fill all fields with valid positive values',
                            );
                            return;
                          }
                          setModalState(() => saving = true);
                          final ok = await prov.addItem(
                            title: titleCtrl.text,
                            quantity: q,
                            unit: unitCtrl.text,
                            minThreshold: min,
                            expireDays: exp,
                          );
                          if (!ctx.mounted) return;
                          setModalState(() => saving = false);
                          if (ok) {
                            ToastHelper.showSuccess(
                                context, 'Inventory item added');
                            prov.fetchLogs();
                            Navigator.pop(ctx);
                          } else {
                            ToastHelper.showError(
                              context,
                              prov.error ?? 'Failed to add item',
                            );
                          }
                        },
                  child: Text(saving ? 'Adding...' : 'Add Item'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openStockMovementSheet(InventoryItemModel item) {
    final prov = context.read<InventoryProvider>();
    final qtyCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    String movementType = 'IN';
    bool saving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            20 + MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Update Stock: ${item.title}',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
              Text(
                'Current: ${item.quantity} ${item.unit}',
                style: const TextStyle(color: AppColors.restroTextLight),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                children: ['IN', 'OUT', 'WASTAGE'].map((m) {
                  final active = movementType == m;
                  return ChoiceChip(
                    label: Text(m),
                    selected: active,
                    selectedColor: AppColors.restroGreen,
                    labelStyle: TextStyle(
                      color: active ? Colors.white : null,
                      fontWeight: FontWeight.w800,
                    ),
                    onSelected: (_) => setModalState(() => movementType = m),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: qtyCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Quantity (${item.unit}) *',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteCtrl,
                decoration: const InputDecoration(labelText: 'Note (optional)'),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: saving
                    ? null
                    : () async {
                        final q = double.tryParse(qtyCtrl.text.trim()) ?? 0;
                        if (q <= 0) {
                          ToastHelper.showError(ctx, 'Enter a valid quantity');
                          return;
                        }
                        setModalState(() => saving = true);
                        final ok = await prov.addStockMovement(
                          itemId: item.id,
                          movementType: movementType,
                          quantity: q,
                          note: noteCtrl.text,
                        );
                        if (!ctx.mounted) return;
                        setModalState(() => saving = false);
                        if (ok) {
                          ToastHelper.showSuccess(context, 'Stock updated');
                          prov.fetchLogs();
                          Navigator.pop(ctx);
                        } else {
                          ToastHelper.showError(
                            context,
                            prov.error ?? 'Failed to update stock',
                          );
                        }
                      },
                child: Text(saving ? 'Updating...' : 'Save Stock Movement'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<InventoryProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory'),
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: AppColors.restroGreen,
          labelColor: AppColors.restroGreen,
          labelStyle: const TextStyle(fontWeight: FontWeight.w800),
          tabs: const [
            Tab(text: 'Stock Items'),
            Tab(text: 'Movement Logs'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.restroGreen,
        foregroundColor: Colors.white,
        onPressed: _openAddItemSheet,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Item',
            style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          // Tab 1: Stock Items
          Column(
            children: [
              const SizedBox(height: 10),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _statusPill(prov, 'all', 'All (${prov.counts.total})'),
                    const SizedBox(width: 8),
                    _statusPill(prov, 'in', 'In Stock (${prov.counts.inCount})'),
                    const SizedBox(width: 8),
                    _statusPill(prov, 'low', 'Low (${prov.counts.lowCount})'),
                    const SizedBox(width: 8),
                    _statusPill(prov, 'out', 'Out (${prov.counts.outCount})'),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: prov.isLoading
                    ? const LoadingShimmerList(count: 5, height: 84)
                    : prov.items.isEmpty
                        ? EmptyStateWidget(
                            icon: Icons.inventory_2_outlined,
                            title: 'No Inventory Items',
                            subtitle:
                                'Add raw materials or stock items to track usage.',
                            actionLabel: 'Refresh',
                            onAction: () =>
                                prov.fetchItems(status: prov.statusFilter),
                          )
                        : RefreshIndicator(
                            color: AppColors.restroGreen,
                            onRefresh: () =>
                                prov.fetchItems(status: prov.statusFilter),
                            child: ListView.separated(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 8, 16, 88),
                              itemCount: prov.items.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (_, idx) {
                                final item = prov.items[idx];
                                return AppCard(
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    item.title,
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      fontSize: 15,
                                                    ),
                                                  ),
                                                ),
                                                StatusBadge.fromStatus(
                                                    item.status),
                                              ],
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              'Stock: ${item.quantity} ${item.unit} • Min: ${item.minQuantityThreshold} ${item.unit}',
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                color: isDark
                                                    ? AppColors.restroTextDark
                                                    : AppColors.restroTextLight,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      OutlinedButton(
                                        style: OutlinedButton.styleFrom(
                                          minimumSize: const Size(74, 36),
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10),
                                        ),
                                        onPressed: () =>
                                            _openStockMovementSheet(item),
                                        child: const Text('Stock +/-'),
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

          // Tab 2: Logs
          prov.logs.isEmpty
              ? EmptyStateWidget(
                  icon: Icons.history_rounded,
                  title: 'No Stock Logs',
                  subtitle: 'Recent IN, OUT, and WASTAGE logs appear here.',
                  actionLabel: 'Refresh',
                  onAction: () => prov.fetchLogs(),
                )
              : RefreshIndicator(
                  color: AppColors.restroGreen,
                  onRefresh: () => prov.fetchLogs(),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                    itemCount: prov.logs.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, idx) {
                      final log = prov.logs[idx];
                      return AppCard(
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    log.itemTitle,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14.5,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${log.previousQuantity} → ${log.newQuantity} ${log.unit}${log.note != null && log.note!.isNotEmpty ? ' • ${log.note}' : ''}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isDark
                                          ? AppColors.restroTextDark
                                          : AppColors.restroTextLight,
                                    ),
                                  ),
                                  Text(
                                    DateHelper.formatDateTime(log.createdAt),
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isDark
                                          ? AppColors.restroTextDark
                                          : AppColors.restroTextLight,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            StatusBadge.fromStatus(log.type),
                          ],
                        ),
                      );
                    },
                  ),
                ),
        ],
      ),
    );
  }

  Widget _statusPill(InventoryProvider prov, String key, String label) {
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
      onSelected: (_) => prov.fetchItems(status: key),
    );
  }
}
