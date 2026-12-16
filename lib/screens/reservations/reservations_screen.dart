import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_helper.dart';
import '../../core/utils/toast_helper.dart';
import '../../models/customer_model.dart';
import '../../models/reservation_model.dart';
import '../../providers/customers_provider.dart';
import '../../providers/reservations_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_search_bar.dart';
import '../../widgets/date_filter_chips.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/loading_shimmer.dart';
import '../../widgets/status_badge.dart';

class ReservationsScreen extends StatefulWidget {
  const ReservationsScreen({super.key});

  @override
  State<ReservationsScreen> createState() => _ReservationsScreenState();
}

class _ReservationsScreenState extends State<ReservationsScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReservationsProvider>().initAndFetch();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openAddEditSheet({ReservationModel? existing}) {
    final prov = context.read<ReservationsProvider>();
    final custProv = context.read<CustomersProvider>();
    final phoneCtrl = TextEditingController(text: existing?.customerId ?? '');
    final peopleCtrl = TextEditingController(
      text: existing != null ? existing.peopleCount.toString() : '2',
    );
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');

    DateTime selectedDateTime = existing != null
        ? (DateTime.tryParse(existing.date) ?? DateTime.now().add(const Duration(hours: 1)))
        : DateTime.now().add(const Duration(hours: 1));
    int? selectedTableId = existing?.tableId;
    String selectedStatus = existing?.status ?? 'booked';
    String? foundCustomerName = existing?.customerName;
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
                Text(
                  existing == null ? 'New Reservation' : 'Update Reservation',
                  style: const TextStyle(
                      fontSize: 19, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 16),
                if (existing == null) ...[
                  TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: 'Customer Phone *',
                      suffixIcon: IconButton(
                        tooltip: 'Lookup Customer',
                        icon: const Icon(Icons.search_rounded),
                        onPressed: () async {
                          final list =
                              await custProv.searchCustomers(phoneCtrl.text);
                          if (list.isNotEmpty) {
                            final CustomerModel c = list.first;
                            setModalState(() {
                              phoneCtrl.text = c.phone;
                              foundCustomerName = c.name;
                            });
                          } else if (ctx.mounted) {
                            ToastHelper.showInfo(
                              ctx,
                              'Customer not found. Add them in Customers first.',
                            );
                          }
                        },
                      ),
                    ),
                  ),
                  if (foundCustomerName != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        'Customer: $foundCustomerName',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.restroGreen,
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                ],
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: peopleCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Guests Count *'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<int?>(
                        value: selectedTableId,
                        decoration: const InputDecoration(labelText: 'Table'),
                        items: [
                          const DropdownMenuItem<int?>(
                            value: null,
                            child: Text('Any Table'),
                          ),
                          ...prov.tables.map(
                            (t) => DropdownMenuItem<int?>(
                              value: t.id,
                              child: Text(t.tableTitle),
                            ),
                          ),
                        ],
                        onChanged: (v) =>
                            setModalState(() => selectedTableId = v),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: ctx,
                      initialDate: selectedDateTime,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date == null || !ctx.mounted) return;
                    final time = await showTimePicker(
                      context: ctx,
                      initialTime: TimeOfDay.fromDateTime(selectedDateTime),
                    );
                    if (time == null) return;
                    setModalState(() {
                      selectedDateTime = DateTime(
                        date.year,
                        date.month,
                        date.day,
                        time.hour,
                        time.minute,
                      );
                    });
                  },
                  icon: const Icon(Icons.calendar_today_rounded, size: 17),
                  label: Text(
                    DateHelper.formatDateTime(
                      selectedDateTime.toIso8601String(),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedStatus,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: const [
                    DropdownMenuItem(value: 'booked', child: Text('Booked')),
                    DropdownMenuItem(value: 'paid', child: Text('Paid')),
                    DropdownMenuItem(
                        value: 'cancelled', child: Text('Cancelled')),
                  ],
                  onChanged: (v) =>
                      setModalState(() => selectedStatus = v ?? 'booked'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(labelText: 'Notes'),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: saving
                      ? null
                      : () async {
                          final people =
                              int.tryParse(peopleCtrl.text.trim()) ?? 0;
                          if (people <= 0 || phoneCtrl.text.trim().isEmpty) {
                            ToastHelper.showError(
                              ctx,
                              'Provide customer phone and valid guest count',
                            );
                            return;
                          }
                          setModalState(() => saving = true);
                          final apiDate =
                              DateHelper.toApiDateTime(selectedDateTime);
                          final ok = existing == null
                              ? await prov.addReservation(
                                  customerId: phoneCtrl.text.trim(),
                                  date: apiDate,
                                  tableId: selectedTableId,
                                  status: selectedStatus,
                                  notes: notesCtrl.text.trim(),
                                  peopleCount: people,
                                )
                              : await prov.updateReservation(
                                  id: existing.id,
                                  date: apiDate,
                                  tableId: selectedTableId,
                                  status: selectedStatus,
                                  notes: notesCtrl.text.trim(),
                                  peopleCount: people,
                                );
                          if (!ctx.mounted) return;
                          setModalState(() => saving = false);
                          if (ok) {
                            ToastHelper.showSuccess(
                              context,
                              existing == null
                                  ? 'Reservation added'
                                  : 'Reservation updated',
                            );
                            Navigator.pop(ctx);
                          } else {
                            ToastHelper.showError(
                              context,
                              prov.error ?? 'Operation failed',
                            );
                          }
                        },
                  child: Text(
                    saving
                        ? 'Saving...'
                        : (existing == null
                            ? 'Create Reservation'
                            : 'Save Changes'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<ReservationsProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reservations'),
        actions: [
          IconButton(
            onPressed: () => prov.initAndFetch(type: prov.filterType),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.restroGreen,
        foregroundColor: Colors.white,
        onPressed: () => _openAddEditSheet(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Reserve',
            style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: AppSearchBar(
              controller: _searchCtrl,
              hintText: 'Search by phone, ID, or code...',
              onSubmitted: prov.searchReservations,
              onClear: () => prov.fetchReservations(type: prov.filterType),
            ),
          ),
          DateFilterChips(
            selectedType: prov.filterType,
            options: const [
              DateFilterOption('today', 'Today'),
              DateFilterOption('tomorrow', 'Tomorrow'),
              DateFilterOption('yesterday', 'Yesterday'),
              DateFilterOption('this_month', 'This Month'),
              DateFilterOption('custom', 'Custom'),
            ],
            onSelected: (type, {from, to}) =>
                prov.fetchReservations(type: type, from: from, to: to),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: prov.isLoading
                ? const LoadingShimmerList(count: 5, height: 100)
                : prov.reservations.isEmpty
                    ? EmptyStateWidget(
                        icon: Icons.event_seat_rounded,
                        title: 'No Reservations',
                        subtitle:
                            'No bookings found for the selected filter.',
                        actionLabel: 'Refresh',
                        onAction: () =>
                            prov.fetchReservations(type: prov.filterType),
                      )
                    : RefreshIndicator(
                        color: AppColors.restroGreen,
                        onRefresh: () =>
                            prov.fetchReservations(type: prov.filterType),
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                          itemCount: prov.reservations.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (_, idx) {
                            final r = prov.reservations[idx];
                            return AppCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          r.customerName ?? r.customerId,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      StatusBadge.fromStatus(r.status),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${DateHelper.formatDateTime(r.date)} • ${r.peopleCount} guests',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: isDark
                                          ? AppColors.restroTextDark
                                          : AppColors.restroTextLight,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Phone: ${r.customerId}${r.tableTitle != null ? ' • Table: ${r.tableTitle}' : ''}${r.uniqueCode != null ? ' • #${r.uniqueCode}' : ''}',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: isDark
                                          ? AppColors.restroTextDark
                                          : AppColors.restroTextLight,
                                    ),
                                  ),
                                  if (r.notes != null && r.notes!.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Text(
                                        'Notes: ${r.notes}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      TextButton.icon(
                                        onPressed: () =>
                                            _openAddEditSheet(existing: r),
                                        icon: const Icon(Icons.edit_outlined,
                                            size: 16),
                                        label: const Text('Edit'),
                                      ),
                                      if (r.status.toLowerCase() != 'cancelled')
                                        TextButton.icon(
                                          onPressed: () async {
                                            final ok = await prov
                                                .cancelReservation(r.id);
                                            if (mounted && ok) {
                                              ToastHelper.showSuccess(
                                                context,
                                                'Reservation cancelled',
                                              );
                                            }
                                          },
                                          icon: const Icon(
                                            Icons.cancel_outlined,
                                            size: 16,
                                            color: AppColors.restroAmber,
                                          ),
                                          label: const Text(
                                            'Cancel',
                                            style: TextStyle(
                                                color: AppColors.restroAmber),
                                          ),
                                        ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete_outline_rounded,
                                          color: AppColors.restroRedDark,
                                          size: 20,
                                        ),
                                        onPressed: () async {
                                          final ok = await prov
                                              .deleteReservation(r.id);
                                          if (mounted) {
                                            if (ok) {
                                              ToastHelper.showSuccess(
                                                context,
                                                'Reservation deleted',
                                              );
                                            } else {
                                              ToastHelper.showError(
                                                context,
                                                prov.error ??
                                                    'Cannot delete past reservation',
                                              );
                                            }
                                          }
                                        },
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
