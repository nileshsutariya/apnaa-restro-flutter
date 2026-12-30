import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/customers_provider.dart';
import 'providers/dashboard_provider.dart';
import 'providers/feedback_provider.dart';
import 'providers/inventory_provider.dart';
import 'providers/invoices_provider.dart';
import 'providers/kitchen_provider.dart';
import 'providers/orders_provider.dart';
import 'providers/pos_provider.dart';
import 'providers/reports_provider.dart';
import 'providers/reservations_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/auth/inactive_subscription_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/shell/main_shell_screen.dart';
import 'screens/splash/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ApnaaRestroApp());
}

class ApnaaRestroApp extends StatelessWidget {
  const ApnaaRestroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()..loadTheme()),
        ChangeNotifierProvider(create: (_) => AuthProvider()..initSession()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
        ChangeNotifierProvider(create: (_) => PosProvider()),
        ChangeNotifierProvider(create: (_) => OrdersProvider()),
        ChangeNotifierProvider(create: (_) => KitchenProvider()),
        ChangeNotifierProvider(create: (_) => ReservationsProvider()),
        ChangeNotifierProvider(create: (_) => CustomersProvider()),
        ChangeNotifierProvider(create: (_) => InvoicesProvider()),
        ChangeNotifierProvider(create: (_) => InventoryProvider()),
        ChangeNotifierProvider(create: (_) => ReportsProvider()),
        ChangeNotifierProvider(create: (_) => FeedbackProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: Consumer2<ThemeProvider, AuthProvider>(
        builder: (context, themeProv, authProv, _) {
          Widget home;
          if (!authProv.isInitialized) {
            home = const SplashScreen();
          } else if (!authProv.isAuthenticated) {
            home = const LoginScreen();
          } else if (authProv.subscriptionInactive) {
            home = const InactiveSubscriptionScreen();
          } else {
            home = const MainShellScreen();
          }

          return MaterialApp(
            title: AppConfig.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProv.themeMode,
            home: home,
          );
        },
      ),
    );
  }
}
