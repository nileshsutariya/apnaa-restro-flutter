import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/config/scopes.dart';
import '../../core/theme/app_colors.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../customers/customers_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../feedback/feedback_screen.dart';
import '../inventory/inventory_screen.dart';
import '../invoices/invoices_screen.dart';
import '../kitchen/kitchen_screen.dart';
import '../orders/orders_screen.dart';
import '../pos/pos_screen.dart';
import '../reports/reports_screen.dart';
import '../reservations/reservations_screen.dart';
import '../settings/profile_screen.dart';
import '../settings/settings_screen.dart';

class _ShellTab {
  final String key;
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final Widget page;

  const _ShellTab({
    required this.key,
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.page,
  });
}

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;

  void _navigateByKey(String key, List<_ShellTab> tabs) {
    if (key == 'more') {
      _openMoreSheet(context.read<AuthProvider>().user);
      return;
    }
    final idx = tabs.indexWhere((t) => t.key == key);
    if (idx != -1) {
      setState(() => _currentIndex = idx);
    }
  }

  List<_ShellTab> _buildTabs(UserModel? user) {
    final tabs = <_ShellTab>[];

    if (user?.hasScope(AppScopes.dashboard) ?? true) {
      tabs.add(_ShellTab(
        key: 'dashboard',
        label: 'Home',
        icon: Icons.dashboard_outlined,
        activeIcon: Icons.dashboard_rounded,
        page: DashboardScreen(
          onNavigateTab: (k) => _navigateByKey(k, tabs),
        ),
      ));
    }

    if (user?.hasScope(AppScopes.pos) ?? false) {
      tabs.add(const _ShellTab(
        key: 'pos',
        label: 'POS',
        icon: Icons.point_of_sale_outlined,
        activeIcon: Icons.point_of_sale_rounded,
        page: PosScreen(),
      ));
    }

    if (user?.hasAnyScope([
          AppScopes.pos,
          AppScopes.orders,
          AppScopes.orderStatus,
          AppScopes.orderStatusDisplay,
        ]) ??
        false) {
      tabs.add(const _ShellTab(
        key: 'orders',
        label: 'Orders',
        icon: Icons.receipt_long_outlined,
        activeIcon: Icons.receipt_long_rounded,
        page: OrdersScreen(),
      ));
    }

    if (user?.hasAnyScope([AppScopes.kitchen, AppScopes.kitchenDisplay]) ??
        false) {
      tabs.add(const _ShellTab(
        key: 'kitchen',
        label: 'Kitchen',
        icon: Icons.soup_kitchen_outlined,
        activeIcon: Icons.soup_kitchen_rounded,
        page: KitchenScreen(),
      ));
    }

    if (tabs.isEmpty) {
      tabs.add(const _ShellTab(
        key: 'profile',
        label: 'Profile',
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        page: ProfileScreen(),
      ));
    }

    return tabs;
  }

  void _openMoreSheet(UserModel? user) {
    final themeProv = context.read<ThemeProvider>();
    final authProv = context.read<AuthProvider>();

    final tiles = <Widget>[];

    void addModule({
      required bool allowed,
      required IconData icon,
      required String title,
      required String subtitle,
      required Widget destination,
    }) {
      if (!allowed) return;
      tiles.add(
        ListTile(
          leading: Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: AppColors.restroGreen10,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.restroGreen, size: 22),
          ),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
          subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () {
            Navigator.pop(context);
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => destination),
            );
          },
        ),
      );
    }

    addModule(
      allowed: user?.hasAnyScope([
            AppScopes.reservations,
            AppScopes.viewReservations,
            AppScopes.manageReservations,
          ]) ??
          false,
      icon: Icons.event_seat_rounded,
      title: 'Reservations',
      subtitle: 'Table bookings & guest schedule',
      destination: const ReservationsScreen(),
    );
    addModule(
      allowed: user?.hasAnyScope([
            AppScopes.customers,
            AppScopes.viewCustomers,
            AppScopes.manageCustomers,
          ]) ??
          false,
      icon: Icons.people_rounded,
      title: 'Customers',
      subtitle: 'Customer directory & loyalty members',
      destination: const CustomersScreen(),
    );
    addModule(
      allowed:
          user?.hasAnyScope([AppScopes.invoices, AppScopes.pos]) ?? false,
      icon: Icons.receipt_rounded,
      title: 'Invoices',
      subtitle: 'Billing history & digital receipts',
      destination: const InvoicesScreen(),
    );
    addModule(
      allowed: user?.hasScope(AppScopes.inventory) ?? false,
      icon: Icons.inventory_2_rounded,
      title: 'Inventory',
      subtitle: 'Stock levels, additions & wastage logs',
      destination: const InventoryScreen(),
    );
    addModule(
      allowed: user?.hasScope(AppScopes.reports) ?? false,
      icon: Icons.bar_chart_rounded,
      title: 'Reports & Analytics',
      subtitle: 'Revenue, tax, payment mix & top items',
      destination: const ReportsScreen(),
    );
    addModule(
      allowed: user?.hasScope(AppScopes.feedback) ?? false,
      icon: Icons.reviews_rounded,
      title: 'Customer Feedback',
      subtitle: 'Ratings & guest reviews',
      destination: const FeedbackScreen(),
    );
    addModule(
      allowed: user?.hasScope(AppScopes.settings) ?? false,
      icon: Icons.settings_rounded,
      title: 'Store & Settings',
      subtitle: 'Tables, categories, taxes, payments, staff',
      destination: const SettingsScreen(),
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: DraggableScrollableSheet(
          initialChildSize: 0.72,
          minChildSize: 0.45,
          maxChildSize: 0.92,
          expand: false,
          builder: (_, scrollCtrl) => ListView(
            controller: scrollCtrl,
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Text(
                  'All Restaurant Modules',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
                ),
              ),
              ...tiles,
              const Divider(height: 20),
              ListTile(
                leading: const Icon(Icons.person_outline_rounded),
                title: const Text('Profile & Active Devices',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ProfileScreen()),
                  );
                },
              ),
              ListTile(
                leading: Icon(themeProv.isDarkMode
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded),
                title: Text(
                  themeProv.isDarkMode
                      ? 'Switch to Light Mode'
                      : 'Switch to Dark Mode',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                onTap: () {
                  themeProv.toggleTheme();
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.logout_rounded,
                  color: AppColors.restroRedDark,
                ),
                title: const Text(
                  'Sign Out',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.restroRedDark,
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  authProv.signOut();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final tabs = _buildTabs(user);
    final safeIndex = _currentIndex.clamp(0, tabs.length - 1);

    return Scaffold(
      body: IndexedStack(
        index: safeIndex,
        children: tabs.map((t) => t.page).toList(),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: safeIndex,
        onTap: (index) {
          if (index == tabs.length) {
            _openMoreSheet(user);
          } else {
            setState(() => _currentIndex = index);
          }
        },
        items: [
          ...tabs.map(
            (t) => BottomNavigationBarItem(
              icon: Icon(t.icon),
              activeIcon: Icon(t.activeIcon),
              label: t.label,
            ),
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.grid_view_rounded),
            activeIcon: Icon(Icons.grid_view_rounded),
            label: 'More',
          ),
        ],
      ),
    );
  }
}
