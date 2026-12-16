import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/config/app_config.dart';
import '../../core/config/scopes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/toast_helper.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/loading_shimmer.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;

  final _storeNameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _currencyCtrl = TextEditingController(text: 'INR');
  final _timezoneCtrl = TextEditingController(text: 'Asia/Kolkata');
  final _resetTimeCtrl = TextEditingController(text: '00:00');
  final _serviceChargeCtrl = TextEditingController(text: '0');

  bool _isQRMenuEnabled = false;
  bool _isQROrderEnabled = false;
  bool _isFeedbackEnabled = false;
  bool _hydrated = false;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 6, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<SettingsProvider>().fetchAllSettings();
      _hydrateStoreFields();
    });
  }

  void _hydrateStoreFields() {
    if (!mounted) return;
    final prov = context.read<SettingsProvider>();
    final s = prov.storeSettings;
    if (s != null && !_hydrated) {
      _storeNameCtrl.text = s.storeName ?? '';
      _addressCtrl.text = s.address ?? '';
      _phoneCtrl.text = s.phone ?? '';
      _emailCtrl.text = s.email ?? '';
      _currencyCtrl.text = s.currency ?? 'INR';
      _timezoneCtrl.text = s.timezone ?? 'Asia/Kolkata';
      _resetTimeCtrl.text = s.resetTokenTime ?? '00:00';
      _isQRMenuEnabled = s.isQRMenuEnabled;
      _isQROrderEnabled = s.isQROrderEnabled;
      _isFeedbackEnabled = s.isFeedbackEnabled;
      _serviceChargeCtrl.text = prov.serviceCharge.toString();
      _hydrated = true;
      setState(() {});
    }
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _storeNameCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _currencyCtrl.dispose();
    _timezoneCtrl.dispose();
    _resetTimeCtrl.dispose();
    _serviceChargeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Store & App Settings'),
        bottom: TabBar(
          controller: _tabCtrl,
          isScrollable: true,
          indicatorColor: AppColors.restroGreen,
          labelColor: AppColors.restroGreen,
          labelStyle: const TextStyle(fontWeight: FontWeight.w800),
          tabs: const [
            Tab(text: 'Store & QR'),
            Tab(text: 'Tables'),
            Tab(text: 'Categories'),
            Tab(text: 'Payments'),
            Tab(text: 'Taxes'),
            Tab(text: 'Staff Users'),
          ],
        ),
      ),
      body: prov.isLoading && prov.storeSettings == null
          ? const LoadingShimmerList(count: 5, height: 86)
          : TabBarView(
              controller: _tabCtrl,
              children: [
                _buildStoreTab(prov),
                _buildTablesTab(prov),
                _buildCategoriesTab(prov),
                _buildPaymentsTab(prov),
                _buildTaxesTab(prov),
                _buildUsersTab(prov),
              ],
            ),
    );
  }

  Widget _buildStoreTab(SettingsProvider prov) {
    final qrCode = prov.storeSettings?.uniqueQRCode;
    final qrUrl =
        qrCode != null ? '${AppConfig.frontendDomain}/m/$qrCode' : null;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (qrUrl != null && _isQRMenuEnabled)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: AppCard(
              child: Column(
                children: [
                  const Text(
                    'Store Digital QR Menu',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: QrImageView(
                      data: qrUrl,
                      version: QrVersions.auto,
                      size: 160,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SelectableText(
                    qrUrl,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.restroGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _storeNameCtrl,
                decoration: const InputDecoration(labelText: 'Store Name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _addressCtrl,
                decoration: const InputDecoration(labelText: 'Address'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _phoneCtrl,
                decoration: const InputDecoration(labelText: 'Phone'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _emailCtrl,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _currencyCtrl,
                      decoration: const InputDecoration(labelText: 'Currency'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _timezoneCtrl,
                      decoration: const InputDecoration(labelText: 'Timezone'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Enable QR Menu'),
                value: _isQRMenuEnabled,
                activeColor: AppColors.restroGreen,
                onChanged: (v) => setState(() => _isQRMenuEnabled = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Enable QR Self-Ordering'),
                value: _isQROrderEnabled,
                activeColor: AppColors.restroGreen,
                onChanged: (v) => setState(() => _isQROrderEnabled = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Enable Customer Feedback'),
                value: _isFeedbackEnabled,
                activeColor: AppColors.restroGreen,
                onChanged: (v) => setState(() => _isFeedbackEnabled = v),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () async {
                  final ok = await prov.saveStoreDetails(
                    storeName: _storeNameCtrl.text,
                    address: _addressCtrl.text,
                    phone: _phoneCtrl.text,
                    email: _emailCtrl.text,
                    currency: _currencyCtrl.text.trim().toUpperCase(),
                    timezone: _timezoneCtrl.text.trim(),
                    resetTokenTime: _resetTimeCtrl.text.trim(),
                    isQRMenuEnabled: _isQRMenuEnabled,
                    isQROrderEnabled: _isQROrderEnabled,
                    isFeedbackEnabled: _isFeedbackEnabled,
                  );
                  if (mounted) {
                    if (ok) {
                      ToastHelper.showSuccess(context, 'Store settings saved');
                    } else {
                      ToastHelper.showError(
                          context, prov.error ?? 'Failed to save');
                    }
                  }
                },
                child: const Text('Save Store Details'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTablesTab(SettingsProvider prov) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: ElevatedButton.icon(
            onPressed: () => _showAddTableDialog(prov),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Table'),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: prov.tables.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final t = prov.tables[i];
              return AppCard(
                child: Row(
                  children: [
                    const Icon(Icons.table_restaurant_rounded,
                        color: AppColors.restroGreen),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.tableTitle,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800)),
                          Text('${t.floor} • ${t.seatingCapacity} seats',
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.restroTextLight)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded,
                          color: AppColors.restroRedDark),
                      onPressed: () => prov.deleteTable(t.id),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategoriesTab(SettingsProvider prov) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: ElevatedButton.icon(
            onPressed: () => _showAddCategoryDialog(prov),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Category'),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: prov.categories.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final c = prov.categories[i];
              return AppCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(c.title,
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                    ),
                    Switch(
                      value: c.isEnabled,
                      activeColor: AppColors.restroGreen,
                      onChanged: (v) => prov.toggleCategoryVisibility(c.id, v),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded,
                          color: AppColors.restroRedDark),
                      onPressed: () => prov.deleteCategory(c.id),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentsTab(SettingsProvider prov) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: ElevatedButton.icon(
            onPressed: () => _showAddPaymentDialog(prov),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Payment Method'),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: prov.paymentTypes.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final pt = prov.paymentTypes[i];
              return AppCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(pt.title,
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                    ),
                    Switch(
                      value: pt.isActive,
                      activeColor: AppColors.restroGreen,
                      onChanged: (v) => prov.togglePaymentType(pt.id, v),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded,
                          color: AppColors.restroRedDark),
                      onPressed: () => prov.deletePaymentType(pt.id),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTaxesTab(SettingsProvider prov) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Service Charge (%)',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _serviceChargeCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(hintText: 'e.g. 5'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        minimumSize: const Size(90, 48)),
                    onPressed: () async {
                      final val =
                          double.tryParse(_serviceChargeCtrl.text.trim()) ?? -1;
                      if (val < 0 || val > 100) {
                        ToastHelper.showError(
                            context, 'Enter valid % (0-100)');
                        return;
                      }
                      final ok = await prov.updateServiceCharge(val);
                      if (mounted && ok) {
                        ToastHelper.showSuccess(
                            context, 'Service charge updated');
                      }
                    },
                    child: const Text('Save'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ElevatedButton.icon(
          onPressed: () => _showAddTaxDialog(prov),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add Tax Rate'),
        ),
        const SizedBox(height: 12),
        ...prov.taxes.map((t) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.title,
                            style:
                                const TextStyle(fontWeight: FontWeight.w800)),
                        Text('${t.rate}% • ${t.type.toUpperCase()}',
                            style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.restroTextLight)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded,
                        color: AppColors.restroRedDark),
                    onPressed: () => prov.deleteTax(t.id),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildUsersTab(SettingsProvider prov) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: ElevatedButton.icon(
            onPressed: () => _showAddStaffDialog(prov),
            icon: const Icon(Icons.person_add_rounded),
            label: const Text('Add Staff User'),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: prov.users.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final u = prov.users[i];
              return AppCard(
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppColors.restroGreenLight,
                      child: Text(
                        u.name.isNotEmpty ? u.name[0].toUpperCase() : 'U',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: AppColors.restroGreenDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(u.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800)),
                          Text(
                            '${u.username} • ${u.role.toUpperCase()}${u.designation != null ? ' (${u.designation})' : ''}',
                            style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.restroTextLight),
                          ),
                        ],
                      ),
                    ),
                    if (!u.isAdmin)
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded,
                            color: AppColors.restroRedDark),
                        onPressed: () => prov.deleteStaffUser(u.username),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _showAddTableDialog(SettingsProvider prov) async {
    final titleCtrl = TextEditingController();
    final floorCtrl = TextEditingController(text: 'Ground');
    final capCtrl = TextEditingController(text: '4');
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Table'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Table Name')),
            const SizedBox(height: 10),
            TextField(
                controller: floorCtrl,
                decoration: const InputDecoration(labelText: 'Floor')),
            const SizedBox(height: 10),
            TextField(
              controller: capCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Seats'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: const Size(80, 40)),
            onPressed: () async {
              final cap = int.tryParse(capCtrl.text) ?? 4;
              if (titleCtrl.text.trim().isEmpty) return;
              await prov.addTable(titleCtrl.text, floorCtrl.text, cap);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddCategoryDialog(SettingsProvider prov) async {
    final titleCtrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Category'),
        content: TextField(
          controller: titleCtrl,
          decoration: const InputDecoration(labelText: 'Category Title'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: const Size(80, 40)),
            onPressed: () async {
              if (titleCtrl.text.trim().isEmpty) return;
              await prov.addCategory(titleCtrl.text);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddPaymentDialog(SettingsProvider prov) async {
    final titleCtrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Payment Method'),
        content: TextField(
          controller: titleCtrl,
          decoration: const InputDecoration(labelText: 'Title (e.g. UPI, Card)'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: const Size(80, 40)),
            onPressed: () async {
              if (titleCtrl.text.trim().isEmpty) return;
              await prov.addPaymentType(titleCtrl.text, true);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddTaxDialog(SettingsProvider prov) async {
    final titleCtrl = TextEditingController();
    final rateCtrl = TextEditingController();
    String taxType = 'exclusive';
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Add Tax'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Tax Name (GST)')),
              const SizedBox(height: 10),
              TextField(
                controller: rateCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Rate (%)'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: taxType,
                items: const [
                  DropdownMenuItem(value: 'exclusive', child: Text('Exclusive')),
                  DropdownMenuItem(value: 'inclusive', child: Text('Inclusive')),
                ],
                onChanged: (v) => setS(() => taxType = v ?? 'exclusive'),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(80, 40)),
              onPressed: () async {
                final rate = double.tryParse(rateCtrl.text) ?? 0;
                if (titleCtrl.text.trim().isEmpty || rate <= 0) return;
                await prov.addTax(titleCtrl.text, rate, taxType);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddStaffDialog(SettingsProvider prov) async {
    final nameCtrl = TextEditingController();
    final usernameCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();
    final designationCtrl = TextEditingController();
    final selectedScopes = <String>{AppScopes.pos, AppScopes.orders};

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Add Staff User'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Full Name *')),
                const SizedBox(height: 8),
                TextField(
                    controller: usernameCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Username / Email *')),
                const SizedBox(height: 8),
                TextField(
                    controller: passwordCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Password *')),
                const SizedBox(height: 8),
                TextField(
                    controller: designationCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Designation')),
                const SizedBox(height: 12),
                const Text('Permissions',
                    style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: AppScopes.allScopes.map((sc) {
                    final active = selectedScopes.contains(sc);
                    return FilterChip(
                      label: Text(sc, style: const TextStyle(fontSize: 11)),
                      selected: active,
                      selectedColor: AppColors.restroGreen10,
                      onSelected: (v) {
                        setS(() {
                          if (v) {
                            selectedScopes.add(sc);
                          } else {
                            selectedScopes.remove(sc);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(80, 40)),
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty ||
                    usernameCtrl.text.trim().isEmpty ||
                    passwordCtrl.text.isEmpty) {
                  return;
                }
                final ok = await prov.addStaffUser(
                  username: usernameCtrl.text,
                  password: passwordCtrl.text,
                  name: nameCtrl.text,
                  designation: designationCtrl.text,
                  scopes: selectedScopes.toList(),
                );
                if (ctx.mounted) {
                  if (ok) {
                    Navigator.pop(ctx);
                  } else {
                    ToastHelper.showError(
                        context, prov.error ?? 'Failed to add user');
                  }
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
}
