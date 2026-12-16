import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/date_helper.dart';

class DateFilterOption {
  final String key;
  final String label;
  const DateFilterOption(this.key, this.label);
}

class DateFilterChips extends StatelessWidget {
  final String selectedType;
  final List<DateFilterOption> options;
  final void Function(String type, {String? from, String? to}) onSelected;

  const DateFilterChips({
    super.key,
    required this.selectedType,
    required this.onSelected,
    this.options = const [
      DateFilterOption('today', 'Today'),
      DateFilterOption('yesterday', 'Yesterday'),
      DateFilterOption('last_7days', 'Last 7 Days'),
      DateFilterOption('this_month', 'This Month'),
      DateFilterOption('custom', 'Custom'),
    ],
  });

  Future<void> _pickCustomRange(BuildContext context) async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 1),
      initialDateRange: DateTimeRange(
        start: now.subtract(const Duration(days: 6)),
        end: now,
      ),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppColors.restroGreen,
                ),
          ),
          child: child!,
        );
      },
    );
    if (range != null) {
      onSelected(
        'custom',
        from: DateHelper.toApiDate(range.start),
        to: DateHelper.toApiDate(range.end),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: options.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final opt = options[index];
          final active = opt.key == selectedType;
          return ChoiceChip(
            label: Text(opt.label),
            selected: active,
            showCheckmark: false,
            selectedColor: isDark
                ? AppColors.restroGreenDarkMode
                : AppColors.restroGreen,
            labelStyle: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: active
                  ? Colors.white
                  : (isDark
                      ? AppColors.foregroundDark
                      : AppColors.foregroundLight),
            ),
            onSelected: (_) {
              if (opt.key == 'custom') {
                _pickCustomRange(context);
              } else {
                onSelected(opt.key);
              }
            },
          );
        },
      ),
    );
  }
}
