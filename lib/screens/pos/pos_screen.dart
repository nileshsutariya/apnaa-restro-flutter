import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_helper.dart';
import '../../core/utils/toast_helper.dart';
import '../../models/customer_model.dart';
import '../../models/menu_model.dart';
import '../../providers/customers_provider.dart';
import '../../providers/pos_provider.dart';
import '../../widgets/app_search_bar.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/loading_shimmer.dart';
import 'widgets/pos_cart_sheet.dart';
import 'widgets/pos_item_options_sheet.dart';

class PosScreen extends StatefulWidget {
  const PosScreen({super.key});

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PosProvider>().initPOS();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onTapMenuItem(MenuItemModel item) {
    final pos = context.read<PosProvider>();
    if (item.hasOptions) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (_) => PosItemOptionsSheet(
          item: item,
          currencyCode: pos.currencyCode,
          onAdd: (variant, addons) {
            pos.addToCart(item, variant: variant, addons: addons);
            ToastHelper.showInfo(context, 'Added ${item.title}');
          },
        ),
      );
    } else {
      pos.addToCart(item);
    }
  }

  void _openTablePicker() {
    final pos = context.read<PosProvider>();
    showModalBottomSheet(
      context: context,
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
              const Text(
                'Select Table',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 14),
              if (pos.storeTables.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Text('No tables configured in Settings.'),
                )
              else
                Flexible(
                  child: GridView.builder(
                    shrinkWrap: true,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 1.5,
                    ),
                    itemCount: pos.storeTables.length,
                    itemBuilder: (_, i) {
                      final t = pos.storeTables[i];
                      final selected = pos.selectedTable?.id == t.id;
                      return InkWell(
                        onTap: () {
                          pos.setSelectedTable(t);
                          Navigator.pop(ctx);
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.restroGreen
                                : AppColors.restroGreen10,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected
                                  ? AppColors.restroGreen
                                  : AppColors.restroBorderGreen,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                t.tableTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: selected ? Colors.white : null,
                                ),
                              ),
                              Text(
                                '${t.floor} • ${t.seatingCapacity}p',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: selected
                                      ? Colors.white70
                                      : AppColors.restroTextLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _openCustomerPicker() {
    final pos = context.read<PosProvider>();
    final custProv = context.read<CustomersProvider>();
    final queryCtrl = TextEditingController();
    List<CustomerModel> results = [];
    bool searching = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          return Padding(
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Select Customer',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                    ),
                    if (pos.selectedCustomer != null)
                      TextButton(
                        onPressed: () {
                          pos.clearCustomer();
                          Navigator.pop(ctx);
                        },
                        child: const Text('Use Walk-in'),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: queryCtrl,
                  decoration: InputDecoration(
                    hintText: 'Search by phone or name...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.arrow_forward_rounded),
                      onPressed: () async {
                        setModalState(() => searching = true);
                        results =
                            await custProv.searchCustomers(queryCtrl.text);
                        setModalState(() => searching = false);
                      },
                    ),
                  ),
                  onSubmitted: (val) async {
                    setModalState(() => searching = true);
                    results = await custProv.searchCustomers(val);
                    setModalState(() => searching = false);
                  },
                ),
                const SizedBox(height: 12),
                if (searching)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(
                        color: AppColors.restroGreen,
                      ),
                    ),
                  )
                else if (results.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text(
                      'Enter phone or name and tap search.',
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 240),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: results.length,
                      itemBuilder: (_, i) {
                        final c = results[i];
                        return ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: AppColors.restroGreenLight,
                            child: Icon(
                              Icons.person_rounded,
                              color: AppColors.restroGreenDark,
                            ),
                          ),
                          title: Text(c.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(c.phone),
                          onTap: () {
                            pos.setSelectedCustomer(c);
                            Navigator.pop(ctx);
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _openQROrdersSheet() async {
    final pos = context.read<PosProvider>();
    await pos.fetchQROrders();
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Consumer<PosProvider>(
            builder: (_, p, __) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'QR Menu Orders (${p.qrOrders.length})',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if (p.qrOrders.isNotEmpty)
                      TextButton(
                        onPressed: () async {
                          await p.cancelAllQROrders();
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                        child: const Text(
                          'Clear All',
                          style: TextStyle(color: AppColors.restroRedDark),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                if (p.qrOrders.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 28),
                    child: Text(
                      'No pending QR orders right now.',
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 360),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: p.qrOrders.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) {
                        final qr = p.qrOrders[i];
                        return ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: const BorderSide(
                              color: AppColors.restroBorderGreen,
                            ),
                          ),
                          title: Text(
                            qr.tableTitle ?? 'QR Order #${qr.id}',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          subtitle: Text(
                            '${qr.items.length} items • ${qr.customerName ?? 'Guest'}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.close_rounded,
                                  color: AppColors.restroRedDark,
                                ),
                                onPressed: () => p.cancelQROrder(qr.id),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  minimumSize: const Size(74, 36),
                                ),
                                onPressed: () {
                                  p.loadQROrderToCart(qr);
                                  Navigator.pop(ctx);
                                  ToastHelper.showInfo(
                                      context, 'Loaded QR order into cart');
                                },
                                child: const Text('Load'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openDraftsSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Consumer<PosProvider>(
            builder: (_, p, __) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Saved Drafts (${p.drafts.length})',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 12),
                if (p.drafts.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Text('No saved drafts.', textAlign: TextAlign.center),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 320),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: p.drafts.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final d = p.drafts[i];
                        return ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: const BorderSide(
                              color: AppColors.restroBorderGreen,
                            ),
                          ),
                          title: Text(d.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800)),
                          subtitle: Text('${d.cart.length} items • ${d.date}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: AppColors.restroRedDark,
                                ),
                                onPressed: () => p.deleteDraft(i),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  minimumSize: const Size(74, 36),
                                ),
                                onPressed: () async {
                                  await p.loadDraft(i);
                                  if (ctx.mounted) Navigator.pop(ctx);
                                },
                                child: const Text('Load'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openCartSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const PosCartSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pos = context.watch<PosProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final items = pos.filteredMenuItems;

    return Scaffold(
      appBar: AppBar(
        title: const Text('POS Terminal'),
        actions: [
          IconButton(
            tooltip: 'Drafts',
            onPressed: _openDraftsSheet,
            icon: Badge(
              isLabelVisible: pos.drafts.isNotEmpty,
              label: Text('${pos.drafts.length}'),
              backgroundColor: AppColors.restroGreen,
              child: const Icon(Icons.bookmarks_outlined),
            ),
          ),
          IconButton(
            tooltip: 'QR Orders',
            onPressed: _openQROrdersSheet,
            icon: Badge(
              isLabelVisible: pos.qrOrdersCount > 0,
              label: Text('${pos.qrOrdersCount}'),
              backgroundColor: AppColors.accentOrange,
              child: const Icon(Icons.qr_code_2_rounded),
            ),
          ),
          IconButton(
            tooltip: 'Refresh Menu',
            onPressed: pos.initPOS,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: pos.isLoading
          ? const LoadingShimmerList(count: 5, height: 100)
          : pos.error != null && pos.filteredMenuItems.isEmpty
              ? EmptyStateWidget(
                  icon: Icons.point_of_sale_rounded,
                  title: 'Failed to load POS',
                  subtitle: pos.error!,
                  actionLabel: 'Retry',
                  onAction: pos.initPOS,
                )
              : Column(
                  children: [
                    // Dining Type + Table + Customer Bar
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              _DiningPill(
                                label: 'Dine In',
                                icon: Icons.restaurant_rounded,
                                selected: pos.deliveryType == 'dinein',
                                onTap: () => pos.setDeliveryType('dinein'),
                              ),
                              const SizedBox(width: 8),
                              _DiningPill(
                                label: 'Take Away',
                                icon: Icons.takeout_dining_rounded,
                                selected: pos.deliveryType == 'takeaway',
                                onTap: () => pos.setDeliveryType('takeaway'),
                              ),
                              const SizedBox(width: 8),
                              _DiningPill(
                                label: 'Delivery',
                                icon: Icons.delivery_dining_rounded,
                                selected: pos.deliveryType == 'delivery',
                                onTap: () => pos.setDeliveryType('delivery'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              if (pos.deliveryType == 'dinein') ...[
                                Expanded(
                                  child: OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size.fromHeight(40),
                                    ),
                                    onPressed: _openTablePicker,
                                    icon: const Icon(
                                      Icons.table_restaurant_rounded,
                                      size: 17,
                                    ),
                                    label: Text(
                                      pos.selectedTable?.tableTitle ??
                                          'Select Table *',
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                              ],
                              Expanded(
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size.fromHeight(40),
                                  ),
                                  onPressed: _openCustomerPicker,
                                  icon: const Icon(
                                    Icons.person_search_rounded,
                                    size: 17,
                                  ),
                                  label: Text(
                                    pos.selectedCustomer?.name ?? 'Walk-in',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          AppSearchBar(
                            controller: _searchCtrl,
                            hintText: 'Search menu items...',
                            onChanged: pos.setSearchQuery,
                          ),
                        ],
                      ),
                    ),

                    // Categories Strip
                    SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: const Text('All'),
                              selected: pos.selectedCategoryId == 'all',
                              showCheckmark: false,
                              selectedColor: AppColors.restroGreen,
                              labelStyle: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: pos.selectedCategoryId == 'all'
                                    ? Colors.white
                                    : null,
                              ),
                              onSelected: (_) => pos.setCategory('all'),
                            ),
                          ),
                          ...pos.categories.map((cat) {
                            final active =
                                pos.selectedCategoryId == cat.id.toString();
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(cat.title),
                                selected: active,
                                showCheckmark: false,
                                selectedColor: AppColors.restroGreen,
                                labelStyle: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: active ? Colors.white : null,
                                ),
                                onSelected: (_) =>
                                    pos.setCategory(cat.id.toString()),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Menu Grid
                    Expanded(
                      child: items.isEmpty
                          ? const EmptyStateWidget(
                              icon: Icons.restaurant_menu_rounded,
                              title: 'No menu items found',
                              subtitle:
                                  'Try another category or clear your search filter.',
                            )
                          : LayoutBuilder(
                              builder: (context, constraints) {
                                final cols = constraints.maxWidth > 680 ? 3 : 2;
                                return GridView.builder(
                                  padding: EdgeInsets.fromLTRB(
                                    16,
                                    4,
                                    16,
                                    pos.cart.isNotEmpty ? 92 : 20,
                                  ),
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: cols,
                                    mainAxisSpacing: 12,
                                    crossAxisSpacing: 12,
                                    childAspectRatio: 0.82,
                                  ),
                                  itemCount: items.length,
                                  itemBuilder: (_, i) {
                                    final item = items[i];
                                    final imgUrl =
                                        AppConfig.getImageUrl(item.image);
                                    return Material(
                                      color: isDark
                                          ? AppColors.surfaceDark
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      child: InkWell(
                                        onTap: () => _onTapMenuItem(item),
                                        borderRadius: BorderRadius.circular(16),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(16),
                                            border: Border.all(
                                              color: isDark
                                                  ? AppColors.restroBorderDark
                                                  : AppColors.restroBorderGreen,
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.stretch,
                                            children: [
                                              Expanded(
                                                child: ClipRRect(
                                                  borderRadius:
                                                      const BorderRadius.vertical(
                                                    top: Radius.circular(15),
                                                  ),
                                                  child: imgUrl.isNotEmpty
                                                      ? CachedNetworkImage(
                                                          imageUrl: imgUrl,
                                                          fit: BoxFit.cover,
                                                          errorWidget: (_, __,
                                                                  ___) =>
                                                              _fallbackTile(
                                                                  isDark),
                                                        )
                                                      : _fallbackTile(isDark),
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.all(10),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      item.title,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        fontSize: 13.5,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Text(
                                                          CurrencyHelper.format(
                                                            item.price,
                                                            currencyCode: pos
                                                                .currencyCode,
                                                          ),
                                                          style:
                                                              const TextStyle(
                                                            fontWeight:
                                                                FontWeight.w900,
                                                            fontSize: 13.5,
                                                            color: AppColors
                                                                .restroGreen,
                                                          ),
                                                        ),
                                                        Container(
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(4),
                                                          decoration:
                                                              BoxDecoration(
                                                            color: AppColors
                                                                .restroGreen10,
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        8),
                                                          ),
                                                          child: Icon(
                                                            item.hasOptions
                                                                ? Icons
                                                                    .tune_rounded
                                                                : Icons
                                                                    .add_rounded,
                                                            size: 16,
                                                            color: AppColors
                                                                .restroGreenDarkMode,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                    ),
                  ],
                ),
      bottomSheet: pos.cart.isEmpty
          ? null
          : Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.restroGreenDarkMode
                    : AppColors.restroGreenDark,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.16),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: InkWell(
                onTap: _openCartSheet,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${pos.totalCartItems} items',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        CurrencyHelper.format(
                          pos.summary.payableTotal,
                          currencyCode: pos.currencyCode,
                        ),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 17,
                        ),
                      ),
                    ),
                    const Row(
                      children: [
                        Text(
                          'View Cart',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 14,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _fallbackTile(bool isDark) {
    return Container(
      color: isDark ? AppColors.surfaceSecondaryDark : AppColors.restroGreenLight,
      child: const Center(
        child: Icon(
          Icons.restaurant_rounded,
          size: 36,
          color: AppColors.restroGreen,
        ),
      ),
    );
  }
}

class _DiningPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _DiningPill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected
                ? (isDark
                    ? AppColors.restroGreenDarkMode
                    : AppColors.restroGreen)
                : (isDark
                    ? AppColors.surfaceSecondaryDark
                    : AppColors.restroGrayLight),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: selected
                    ? Colors.white
                    : (isDark
                        ? AppColors.restroTextDark
                        : AppColors.restroTextLight),
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: selected
                      ? Colors.white
                      : (isDark
                          ? AppColors.foregroundDark
                          : AppColors.foregroundLight),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
