import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_helper.dart';
import '../../providers/reports_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/date_filter_chips.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/loading_shimmer.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  static const List<Color> _chartColors = [
    AppColors.restroGreen,
    AppColors.accentTeal,
    AppColors.accentPurple,
    AppColors.accentOrange,
    AppColors.restroAmber,
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReportsProvider>().fetchReports(type: 'today');
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<ReportsProvider>();
    final s = prov.summary;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cc = s?.currency ?? 'INR';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics & Reports'),
        actions: [
          IconButton(
            onPressed: () => prov.fetchReports(type: prov.filterType),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 6),
          DateFilterChips(
            selectedType: prov.filterType,
            onSelected: (type, {from, to}) =>
                prov.fetchReports(type: type, from: from, to: to),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: prov.isLoading
                ? const LoadingShimmerList(count: 5, height: 110)
                : s == null
                    ? EmptyStateWidget(
                        icon: Icons.bar_chart_rounded,
                        title: 'Unable to Load Reports',
                        subtitle: prov.error ?? 'Try selecting a date range.',
                        actionLabel: 'Retry',
                        onAction: () =>
                            prov.fetchReports(type: prov.filterType),
                      )
                    : RefreshIndicator(
                        color: AppColors.restroGreen,
                        onRefresh: () =>
                            prov.fetchReports(type: prov.filterType),
                        child: ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            GridView.count(
                              crossAxisCount: 2,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: 1.6,
                              children: [
                                _metricCard(
                                  'Total Revenue',
                                  CurrencyHelper.format(s.revenueTotal,
                                      currencyCode: cc),
                                  AppColors.restroGreen,
                                ),
                                _metricCard(
                                  'Net Sales',
                                  CurrencyHelper.format(s.netRevenue,
                                      currencyCode: cc),
                                  AppColors.accentTeal,
                                ),
                                _metricCard(
                                  'Orders Count',
                                  '${s.ordersCount}',
                                  AppColors.accentPurple,
                                ),
                                _metricCard(
                                  'Avg Order Value',
                                  CurrencyHelper.format(s.averageOrderValue,
                                      currencyCode: cc),
                                  AppColors.accentOrange,
                                ),
                                _metricCard(
                                  'Tax Collected',
                                  CurrencyHelper.format(s.taxTotal,
                                      currencyCode: cc),
                                  AppColors.restroAmber,
                                ),
                                _metricCard(
                                  'Service Charge',
                                  CurrencyHelper.format(s.serviceChargeTotal,
                                      currencyCode: cc),
                                  AppColors.restroGreenDarkMode,
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Customer Stats
                            AppCard(
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  _miniStat('Total', '${s.totalCustomers}'),
                                  _miniStat('New', '${s.newCustomers}'),
                                  _miniStat('Repeat', '${s.repeatedCustomers}'),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Payment Mix PieChart
                            if (s.paymentTypes.isNotEmpty) ...[
                              AppCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Payments by Method',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    SizedBox(
                                      height: 180,
                                      child: PieChart(
                                        PieChartData(
                                          sectionsSpace: 2,
                                          centerSpaceRadius: 36,
                                          sections: List.generate(
                                            s.paymentTypes.length,
                                            (i) {
                                              final pt = s.paymentTypes[i];
                                              return PieChartSectionData(
                                                value: pt.total <= 0
                                                    ? 0.01
                                                    : pt.total,
                                                title: '',
                                                radius: 42,
                                                color: _chartColors[
                                                    i % _chartColors.length],
                                              );
                                            },
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    ...List.generate(s.paymentTypes.length, (i) {
                                      final pt = s.paymentTypes[i];
                                      final col = _chartColors[
                                          i % _chartColors.length];
                                      return Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 6),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 12,
                                              height: 12,
                                              decoration: BoxDecoration(
                                                color: col,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                pt.title,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                            Text(
                                              CurrencyHelper.format(pt.total,
                                                  currencyCode: cc),
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w800,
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
                            ],

                            // Top Selling Items
                            AppCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Top Selling Items',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  if (s.topSellingItems.isEmpty)
                                    Text(
                                      'No item sales in this period.',
                                      style: TextStyle(
                                        color: isDark
                                            ? AppColors.restroTextDark
                                            : AppColors.restroTextLight,
                                      ),
                                    )
                                  else
                                    ...s.topSellingItems.map((item) {
                                      return Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 10),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                item.title,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                            Text(
                                              '${item.ordersCount}x • ${CurrencyHelper.format(item.price, currencyCode: cc)}',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w800,
                                                color: AppColors.restroGreen,
                                              ),
                                            ),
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
          ),
        ],
      ),
    );
  }

  Widget _metricCard(String title, String value, Color accent) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color:
                  isDark ? AppColors.restroTextDark : AppColors.restroTextLight,
            ),
          ),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String label, String value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color:
                isDark ? AppColors.restroTextDark : AppColors.restroTextLight,
          ),
        ),
      ],
    );
  }
}
