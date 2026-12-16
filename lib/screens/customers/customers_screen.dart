import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_helper.dart';
import '../../core/utils/toast_helper.dart';
import '../../models/customer_model.dart';
import '../../providers/customers_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_search_bar.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/loading_shimmer.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CustomersProvider>().fetchCustomers(page: 1, filter: '');
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openAddEditCustomer({CustomerModel? existing}) {
    final prov = context.read<CustomersProvider>();
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final emailCtrl = TextEditingController(text: existing?.email ?? '');
    final birthCtrl = TextEditingController(text: existing?.birthDate ?? '');
    String? gender = existing?.gender;
    bool isMember = existing?.isMember ?? false;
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
                  existing == null ? 'Add Customer' : 'Edit Customer',
                  style: const TextStyle(
                      fontSize: 19, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: phoneCtrl,
                  enabled: existing == null,
                  keyboardType: TextInputType.phone,
                  decoration:
                      const InputDecoration(labelText: 'Phone Number *'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name *'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String?>(
                        value: gender,
                        decoration: const InputDecoration(labelText: 'Gender'),
                        items: const [
                          DropdownMenuItem(value: null, child: Text('Not Set')),
                          DropdownMenuItem(value: 'male', child: Text('Male')),
                          DropdownMenuItem(
                              value: 'female', child: Text('Female')),
                          DropdownMenuItem(
                              value: 'other', child: Text('Other')),
                        ],
                        onChanged: (v) => setModalState(() => gender = v),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: birthCtrl,
                        readOnly: true,
                        decoration: const InputDecoration(
                          labelText: 'Birth Date',
                          hintText: 'YYYY-MM-DD',
                        ),
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: DateTime(1995),
                            firstDate: DateTime(1920),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            birthCtrl.text = DateHelper.toApiDate(picked);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                if (existing == null) ...[
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Loyalty Member'),
                    value: isMember,
                    activeColor: AppColors.restroGreen,
                    onChanged: (v) => setModalState(() => isMember = v),
                  ),
                ],
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: saving
                      ? null
                      : () async {
                          if (phoneCtrl.text.trim().isEmpty ||
                              nameCtrl.text.trim().isEmpty) {
                            ToastHelper.showError(
                              ctx,
                              'Phone and Name are required',
                            );
                            return;
                          }
                          setModalState(() => saving = true);
                          final ok = existing == null
                              ? await prov.addCustomer(
                                  phone: phoneCtrl.text,
                                  name: nameCtrl.text,
                                  email: emailCtrl.text,
                                  birthDate: birthCtrl.text,
                                  gender: gender,
                                  isMember: isMember,
                                )
                              : await prov.updateCustomer(
                                  phone: existing.phone,
                                  name: nameCtrl.text,
                                  email: emailCtrl.text,
                                  birthDate: birthCtrl.text,
                                  gender: gender,
                                );
                          if (!ctx.mounted) return;
                          setModalState(() => saving = false);
                          if (ok) {
                            ToastHelper.showSuccess(
                              context,
                              existing == null
                                  ? 'Customer added'
                                  : 'Customer updated',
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
                        : (existing == null ? 'Add Customer' : 'Save Changes'),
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
    final prov = context.watch<CustomersProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text('Customers (${prov.totalCustomers})'),
        actions: [
          IconButton(
            onPressed: () => prov.fetchCustomers(page: 1),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.restroGreen,
        foregroundColor: Colors.white,
        onPressed: () => _openAddEditCustomer(),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: AppSearchBar(
              controller: _searchCtrl,
              hintText: 'Filter by name or exact phone...',
              onSubmitted: (val) => prov.fetchCustomers(page: 1, filter: val),
              onClear: () => prov.fetchCustomers(page: 1, filter: ''),
            ),
          ),
          Expanded(
            child: prov.isLoading
                ? const LoadingShimmerList(count: 6, height: 82)
                : prov.customers.isEmpty
                    ? EmptyStateWidget(
                        icon: Icons.people_outline_rounded,
                        title: 'No Customers Found',
                        subtitle:
                            'Add your customers to track visits and loyalty.',
                        actionLabel: 'Refresh',
                        onAction: () => prov.fetchCustomers(page: 1, filter: ''),
                      )
                    : RefreshIndicator(
                        color: AppColors.restroGreen,
                        onRefresh: () =>
                            prov.fetchCustomers(page: prov.currentPage),
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
                          itemCount: prov.customers.length + 1,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (_, idx) {
                            if (idx == prov.customers.length) {
                              if (prov.totalPages <= 1) {
                                return const SizedBox.shrink();
                              }
                              return Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  IconButton(
                                    onPressed: prov.currentPage > 1
                                        ? () => prov.fetchCustomers(
                                            page: prov.currentPage - 1)
                                        : null,
                                    icon: const Icon(Icons.chevron_left_rounded),
                                  ),
                                  Text(
                                    'Page ${prov.currentPage} of ${prov.totalPages}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700),
                                  ),
                                  IconButton(
                                    onPressed: prov.currentPage < prov.totalPages
                                        ? () => prov.fetchCustomers(
                                            page: prov.currentPage + 1)
                                        : null,
                                    icon:
                                        const Icon(Icons.chevron_right_rounded),
                                  ),
                                ],
                              );
                            }

                            final c = prov.customers[idx];
                            return AppCard(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: AppColors.restroGreenLight,
                                    child: Text(
                                      c.name.isNotEmpty
                                          ? c.name[0].toUpperCase()
                                          : 'C',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.restroGreenDark,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                c.name,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 15,
                                                ),
                                              ),
                                            ),
                                            if (c.isMember)
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 2,
                                                ),
                                                decoration: BoxDecoration(
                                                  color:
                                                      AppColors.restroGreen10,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: const Text(
                                                  'MEMBER',
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w800,
                                                    color: AppColors
                                                        .restroGreenDarkMode,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${c.phone}${c.email != null ? ' • ${c.email}' : ''}',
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
                                    icon: const Icon(Icons.edit_outlined,
                                        size: 20),
                                    onPressed: () =>
                                        _openAddEditCustomer(existing: c),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 20,
                                      color: AppColors.restroRedDark,
                                    ),
                                    onPressed: () async {
                                      final ok =
                                          await prov.deleteCustomer(c.phone);
                                      if (mounted && ok) {
                                        ToastHelper.showSuccess(
                                          context,
                                          'Customer deleted',
                                        );
                                      }
                                    },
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
