import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_helper.dart';
import '../../../models/menu_model.dart';

class PosItemOptionsSheet extends StatefulWidget {
  final MenuItemModel item;
  final String currencyCode;
  final void Function(VariantModel? variant, List<AddonModel> addons) onAdd;

  const PosItemOptionsSheet({
    super.key,
    required this.item,
    required this.currencyCode,
    required this.onAdd,
  });

  @override
  State<PosItemOptionsSheet> createState() => _PosItemOptionsSheetState();
}

class _PosItemOptionsSheetState extends State<PosItemOptionsSheet> {
  VariantModel? _selectedVariant;
  final Set<int> _selectedAddonIds = {};

  @override
  void initState() {
    super.initState();
    if (widget.item.variants.isNotEmpty) {
      _selectedVariant = widget.item.variants.first;
    }
  }

  double get _totalPrice {
    final base = _selectedVariant?.price ?? widget.item.price;
    final addonsSum = widget.item.addons
        .where((a) => _selectedAddonIds.contains(a.id))
        .fold<double>(0, (sum, a) => sum + a.price);
    return base + addonsSum;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 16,
          bottom: 20 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.item.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      if (widget.item.description != null &&
                          widget.item.description!.isNotEmpty)
                        Text(
                          widget.item.description!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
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
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const Divider(height: 22),
            if (widget.item.variants.isNotEmpty) ...[
              const Text(
                'Select Variant',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
              ),
              const SizedBox(height: 8),
              ...widget.item.variants.map((v) {
                final selected = _selectedVariant?.id == v.id;
                return RadioListTile<int>(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  activeColor: AppColors.restroGreen,
                  value: v.id,
                  groupValue: _selectedVariant?.id,
                  title: Text(
                    v.title,
                    style: TextStyle(
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                  secondary: Text(
                    CurrencyHelper.format(
                      v.price,
                      currencyCode: widget.currencyCode,
                    ),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  onChanged: (_) => setState(() => _selectedVariant = v),
                );
              }),
              const SizedBox(height: 10),
            ],
            if (widget.item.addons.isNotEmpty) ...[
              const Text(
                'Add-ons',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
              ),
              const SizedBox(height: 6),
              ...widget.item.addons.map((a) {
                final checked = _selectedAddonIds.contains(a.id);
                return CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  activeColor: AppColors.restroGreen,
                  value: checked,
                  title: Text(
                    a.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  secondary: Text(
                    '+${CurrencyHelper.format(a.price, currencyCode: widget.currencyCode)}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  onChanged: (val) {
                    setState(() {
                      if (val == true) {
                        _selectedAddonIds.add(a.id);
                      } else {
                        _selectedAddonIds.remove(a.id);
                      }
                    });
                  },
                );
              }),
            ],
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                final addons = widget.item.addons
                    .where((a) => _selectedAddonIds.contains(a.id))
                    .toList();
                widget.onAdd(_selectedVariant, addons);
                Navigator.pop(context);
              },
              child: Text(
                'Add to Cart • ${CurrencyHelper.format(_totalPrice, currencyCode: widget.currencyCode)}',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
