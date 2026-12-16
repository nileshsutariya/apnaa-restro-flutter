import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/toast_helper.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/app_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<Map<String, dynamic>> _devices = [];
  bool _loadingDevices = true;

  @override
  void initState() {
    super.initState();
    _loadDevices();
  }

  Future<void> _loadDevices() async {
    setState(() => _loadingDevices = true);
    try {
      final list = await context.read<AuthProvider>().fetchDevices();
      if (mounted) setState(() => _devices = list);
    } catch (_) {}
    if (mounted) setState(() => _loadingDevices = false);
  }

  Future<void> _removeDevice(dynamic deviceId) async {
    try {
      await context.read<AuthProvider>().removeDevice(deviceId);
      if (mounted) {
        ToastHelper.showSuccess(context, 'Device removed');
        _loadDevices();
      }
    } catch (e) {
      if (mounted) ToastHelper.showError(context, 'Unable to remove device');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final themeProv = context.watch<ThemeProvider>();
    final user = auth.user;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Devices')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: AppColors.restroGreenLight,
                  backgroundImage: const AssetImage('assets/images/avatar.png'),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.name ?? 'User',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user?.username ?? '',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark
                              ? AppColors.restroTextDark
                              : AppColors.restroTextLight,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.restroGreen10,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${(user?.role ?? 'user').toUpperCase()}${user?.designation != null ? ' • ${user!.designation}' : ''}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.restroGreenDarkMode,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Dark Mode',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text('Switch between light and dark theme'),
              secondary: Icon(
                themeProv.isDarkMode
                    ? Icons.dark_mode_rounded
                    : Icons.light_mode_rounded,
                color: AppColors.restroGreen,
              ),
              value: themeProv.isDarkMode,
              activeColor: AppColors.restroGreen,
              onChanged: (_) => themeProv.toggleTheme(),
            ),
          ),
          if (user != null && user.scopes.isNotEmpty) ...[
            const SizedBox(height: 16),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Assigned Permissions',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: user.scopes
                        .map((s) => Chip(label: Text(s)))
                        .toList(),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Active Devices',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
              IconButton(
                onPressed: _loadDevices,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_loadingDevices)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(color: AppColors.restroGreen),
              ),
            )
          else if (_devices.isEmpty)
            const AppCard(
              child: Text('No active sessions found.'),
            )
          else
            ..._devices.map((d) {
              final isMine = d['isMyDevice'] == true;
              final name =
                  (d['device_name'] ?? 'Device').toString().replaceAll('\n', ' • ');
              final ip = (d['device_ip'] ?? '').toString();
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  child: Row(
                    children: [
                      Icon(
                        Icons.devices_rounded,
                        color: isMine
                            ? AppColors.restroGreen
                            : AppColors.restroTextLight,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                            if (ip.isNotEmpty)
                              Text(
                                ip,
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
                      if (isMine)
                        const Chip(label: Text('This Device'))
                      else
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.restroRedDark,
                          ),
                          onPressed: () => _removeDevice(d['device_id']),
                        ),
                    ],
                  ),
                ),
              );
            }),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () async {
              await auth.signOut();
              if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.restroRedDark,
              side: const BorderSide(color: AppColors.restroRed),
            ),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Sign Out'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
