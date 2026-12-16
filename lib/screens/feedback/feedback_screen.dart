import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_helper.dart';
import '../../providers/feedback_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_search_bar.dart';
import '../../widgets/date_filter_chips.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/loading_shimmer.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FeedbackProvider>().fetchInit();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<FeedbackProvider>();
    final sum = prov.summary;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Customer Feedback'),
        actions: [
          IconButton(
            onPressed: prov.fetchInit,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: prov.isLoading && sum == null
          ? const LoadingShimmerList(count: 5, height: 100)
          : RefreshIndicator(
              color: AppColors.restroGreen,
              onRefresh: prov.fetchInit,
              child: ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  if (sum != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: AppColors.restroGreen10,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        sum.averageRating.toStringAsFixed(1),
                                        style: const TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.w900,
                                          color: AppColors.restroGreen,
                                        ),
                                      ),
                                      const Text(
                                        'Overall',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    children: [
                                      _ratingBar('Food Quality', sum.foodRating),
                                      _ratingBar('Service', sum.serviceRating),
                                      _ratingBar('Staff', sum.staffRating),
                                      _ratingBar('Ambiance', sum.ambianceRating),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 22),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _sentiment('😍', 'Loved', sum.loved),
                                _sentiment('😊', 'Good', sum.good),
                                _sentiment('😐', 'Avg', sum.average),
                                _sentiment('😕', 'Bad', sum.bad),
                                _sentiment('😡', 'Worst', sum.worst),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: AppSearchBar(
                      controller: _searchCtrl,
                      hintText: 'Search invoice ID, customer name, or phone...',
                      onSubmitted: prov.searchFeedbacks,
                      onClear: () =>
                          prov.filterFeedbacks(type: prov.filterType),
                    ),
                  ),
                  DateFilterChips(
                    selectedType: prov.filterType,
                    onSelected: (type, {from, to}) =>
                        prov.filterFeedbacks(type: type, from: from, to: to),
                  ),
                  const SizedBox(height: 12),
                  if (prov.feedbacks.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: EmptyStateWidget(
                        icon: Icons.reviews_outlined,
                        title: 'No Feedback Found',
                        subtitle:
                            'Customer reviews submitted via QR Feedback appear here.',
                      ),
                    )
                  else
                    ...prov.feedbacks.map((f) {
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                        child: AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      f.name ?? f.phone ?? 'Guest',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AppColors.restroGreen10,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.star_rounded,
                                          size: 15,
                                          color: AppColors.restroAmber,
                                        ),
                                        const SizedBox(width: 3),
                                        Text(
                                          f.averageRating.toStringAsFixed(1),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w900,
                                            fontSize: 12.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${DateHelper.formatDate(f.date)}${f.invoiceId != null ? ' • Invoice #${f.invoiceId}' : ''}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark
                                      ? AppColors.restroTextDark
                                      : AppColors.restroTextLight,
                                ),
                              ),
                              if (f.remarks != null && f.remarks!.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    '"${f.remarks}"',
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
    );
  }

  Widget _ratingBar(String label, double score) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: (score / 5).clamp(0.0, 1.0),
                minHeight: 7,
                backgroundColor: AppColors.restroGrayLight,
                color: AppColors.restroGreen,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            score.toStringAsFixed(1),
            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }

  Widget _sentiment(String emoji, String label, int count) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 2),
        Text('$count',
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5)),
        Text(label,
            style: const TextStyle(
                fontSize: 11, color: AppColors.restroTextLight)),
      ],
    );
  }
}
