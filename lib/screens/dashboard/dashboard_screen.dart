import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/config/app_config.dart';
import '../../core/config/scopes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_helper.dart';
import '../../core/utils/date_helper.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/loading_shimmer.dart';
import '../../widgets/status_badge.dart';
import '../reports/reports_screen.dart';
import '../settings/profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  final void Function(String tabKey)? onNavigateTab;

  const DashboardScreen({super.key, this.onNavigateTab});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final user = context.read<AuthProvider>().user;
    final canSeeReports = user?.hasScope(AppScopes.reports) ?? false;
    await context.read<DashboardProvider>().fetchDashboard(
          includeTodayReport: canSeeReports,
        );
  }

  @override
  Widget build(BuildContext context) {
    final dash = context.watch<DashboardProvider>();
    final auth = context.watch<AuthProvider>();
    final themeProv = context.watch<ThemeProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Image.asset(
              'assets/images/logo_mark.png',
              width: 30,
              height: 30,
            ),
            const SizedBox(width: 10),
            const Text(AppConfig.appName),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Toggle Theme',
            onPressed: themeProv.toggleTheme,
            icon: Icon(
              themeProv.isDarkMode
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                );
              },
              borderRadius: BorderRadius.circular(20),
              child: const CircleAvatar(
                radius: 17,
                backgroundColor: AppColors.restroGreenLight,
                backgroundImage: AssetImage('assets/images/avatar.png'),
              ),
            ),
          ),
        ],
      ),
      body: dash.isLoading && dash.data == null
          ? const LoadingShimmerList(count: 5, height: 110)
          : dash.error != null && dash.data == null
              ? EmptyStateWidget(
                  icon: Icons.cloud_off_rounded,
                  title: 'Unable to load dashboard',
                  subtitle: dash.error!,
                  actionLabel: 'Retry',
                  onAction: _load,
                )
              : RefreshIndicator(
                  color: AppColors.restroGreen,
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                    children: [
                      // Greeting Banner
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${DateHelper.greetingForNow()}, ${user?.name.split(' ').first ?? 'Chef'} 👋',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  DateHelper.todayFormatted(),
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: isDark
                                        ? AppColors.restroTextDark
                                        : AppColors.restroTextLight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (user?.hasScope(AppScopes.reports) ?? false)
                            TextButton.icon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const ReportsScreen(),
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.bar_chart_rounded,
                                size: 18,
                                color: AppColors.restroGreen,
                              ),
                              label: const Text(
                                'Reports',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.restroGreen,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // KPI Grid
                      Builder(builder: (context) {
                        final data = dash.data;
                        final currency = data?.currency ?? 'INR';
                        return GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 1.55,
                          children: [
                            _KpiCard(
                              label: "Today's Revenue",
                              value: data?.todayRevenue != null
                                  ? CurrencyHelper.format(
                                      data!.todayRevenue,
                                      currencyCode: currency,
                                    )
                                  : '${data?.ordersCount ?? 0} Orders',
                              subtitle: data?.todayRevenue != null
                                  ? '${data?.ordersCount ?? 0} total orders'
                                  : 'Live count today',
                              icon: Icons.receipt_long_rounded,
                              accentColor: AppColors.restroGreen,
                            ),
                            _KpiCard(
                              label: 'Avg Order Value',
                              value: data?.averageOrderValue != null
                                  ? CurrencyHelper.format(
                                      data!.averageOrderValue,
                                      currencyCode: currency,
                                    )
                                  : '${data?.repeatedCustomerCount ?? 0}',
                              subtitle: data?.averageOrderValue != null
                                  ? 'Per invoice average'
                                  : 'Repeat customers',
                              icon: Icons.confirmation_number_outlined,
                              accentColor: AppColors.accentPurple,
                            ),
                            _KpiCard(
                              label: "Today's Orders",
                              value: '${data?.ordersCount ?? 0}',
                              subtitle: 'Active & completed',
                              icon: Icons.shopping_bag_outlined,
                              accentColor: AppColors.accentTeal,
                            ),
                            _KpiCard(
                              label: 'New Customers',
                              value: '${data?.newCustomerCount ?? 0}',
                              subtitle:
                                  '${data?.repeatedCustomerCount ?? 0} returning',
                              icon: Icons.person_add_alt_1_outlined,
                              accentColor: AppColors.accentOrange,
                            ),
                          ],
                        );
                      }),
                      const SizedBox(height: 18),

                      // Quick Actions
                      const Text(
                        'Quick Actions',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            if (user?.hasScope(AppScopes.pos) ?? false)
                              _QuickActionChip(
                                icon: Icons.point_of_sale_rounded,
                                label: 'New Order (POS)',
                                color: AppColors.restroGreen,
                                onTap: () => widget.onNavigateTab?.call('pos'),
                              ),
                            if (user?.hasAnyScope([
                                  AppScopes.pos,
                                  AppScopes.orders,
                                ]) ??
                                false)
                              _QuickActionChip(
                                icon: Icons.receipt_rounded,
                                label: 'Live Orders',
                                color: AppColors.accentTeal,
                                onTap: () =>
                                    widget.onNavigateTab?.call('orders'),
                              ),
                            if (user?.hasAnyScope([
                                  AppScopes.kitchen,
                                  AppScopes.kitchenDisplay,
                                ]) ??
                                false)
                              _QuickActionChip(
                                icon: Icons.soup_kitchen_rounded,
                                label: 'Kitchen KDS',
                                color: AppColors.accentOrange,
                                onTap: () =>
                                    widget.onNavigateTab?.call('kitchen'),
                              ),
                            _QuickActionChip(
                              icon: Icons.more_horiz_rounded,
                              label: 'All Modules',
                              color: AppColors.accentPurple,
                              onTap: () => widget.onNavigateTab?.call('more'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Top Selling Items
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Top Selling Today',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  '${dash.data?.topSellingItems.length ?? 0} items',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? AppColors.restroTextDark
                                        : AppColors.restroTextLight,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if ((dash.data?.topSellingItems ?? []).isEmpty)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                child: Center(
                                  child: Text(
                                    'No sales recorded yet today.',
                                    style: TextStyle(
                                      color: isDark
                                          ? AppColors.restroTextDark
                                          : AppColors.restroTextLight,
                                    ),
                                  ),
                                ),
                              )
                            else
                              ...dash.data!.topSellingItems.take(6).map((item) {
                                final imgUrl = AppConfig.getImageUrl(item.image);
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Row(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: imgUrl.isNotEmpty
                                            ? CachedNetworkImage(
                                                imageUrl: imgUrl,
                                                width: 44,
                                                height: 44,
                                                fit: BoxFit.cover,
                                                errorWidget: (_, __, ___) =>
                                                    _itemFallbackIcon(isDark),
                                              )
                                            : _itemFallbackIcon(isDark),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                                fontSize: 14,
                                              ),
                                            ),
                                            Text(
                                              CurrencyHelper.format(
                                                item.price,
                                                currencyCode:
                                                    dash.data?.currency,
                                              ),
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
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 5),
                                        decoration: BoxDecoration(
                                          color: AppColors.restroGreen10,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          '${item.ordersCount} sold',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.restroGreenDarkMode,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Today's Reservations
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  "Today's Reservations",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  '${dash.data?.reservations.length ?? 0}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.restroGreen,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if ((dash.data?.reservations ?? []).isEmpty)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                child: Center(
                                  child: Text(
                                    'No reservations scheduled for today.',
                                    style: TextStyle(
                                      color: isDark
                                          ? AppColors.restroTextDark
                                          : AppColors.restroTextLight,
                                    ),
                                  ),
                                ),
                              )
                            else
                              ...dash.data!.reservations.take(5).map((r) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? AppColors.surfaceSecondaryDark
                                              : AppColors.restroGreenLight,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: const Icon(
                                          Icons.event_seat_rounded,
                                          size: 20,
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
                                              r.customerName ?? r.customerId,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                                fontSize: 14,
                                              ),
                                            ),
                                            Text(
                                              '${DateHelper.formatTime(r.date)} • ${r.peopleCount} guests${r.tableTitle != null ? ' • ${r.tableTitle}' : ''}',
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
                                      StatusBadge.fromStatus(r.status),
                                    ],
                                  ),
                                );
                              }),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _itemFallbackIcon(bool isDark) {
    return Container(
      width: 44,
      height: 44,
      color: isDark ? AppColors.surfaceSecondaryDark : AppColors.restroGreenLight,
      child: const Icon(
        Icons.fastfood_rounded,
        size: 20,
        color: AppColors.restroGreen,
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color accentColor;

  const _KpiCard({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.restroTextDark
                        : AppColors.restroTextLight,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 17, color: accentColor),
              ),
            ],
          ),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.3,
            ),
          ),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: isDark
                  ? AppColors.restroTextDark
                  : AppColors.restroTextLight,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Material(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark
                    ? AppColors.restroBorderDark
                    : AppColors.restroBorderGreen,
              ),
            ),
            child: Row(
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
