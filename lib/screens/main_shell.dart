import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../providers/transformer_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/low_oil_alert_dialog.dart';
import 'alerts_screen.dart';
import 'analytics_screen.dart';
import 'home_screen.dart';
import 'maintenance_screen.dart';
import 'profile_screen.dart';
import 'transformer_detail_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  bool _dialogOpen = false;

  void _navigateToTab(int index) {
    setState(() => _currentIndex = index);
  }

  void _maybeShowLowOilDialog(TransformerProvider provider) {
    if (_dialogOpen || !provider.shouldShowAutoLowOilPopup) return;
    final alert = provider.unacknowledgedLowOilAlert;
    final tr = alert != null ? provider.getById(alert.transformerId) : null;
    if (alert == null || tr == null) return;

    _dialogOpen = true;
    provider.markLowOilPopupShown();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        _dialogOpen = false;
        return;
      }
      LowOilAlertDialog.show(
        context,
        transformer: tr,
        onAcknowledge: () {
          _dialogOpen = false;
          provider.acknowledgeAlert(alert.id);
        },
        onViewTransformer: () {
          _dialogOpen = false;
          provider.acknowledgeAlert(alert.id);
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => TransformerDetailScreen(transformerId: tr.id),
            ),
          );
        },
      ).then((_) {
        _dialogOpen = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransformerProvider>();
    _maybeShowLowOilDialog(provider);

    final activeAlerts = provider.activeAlertCount;
    final pendingMaintenance =
        provider.pendingTasks.length + provider.inProgressTasks.length;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomeScreen(
            onOpenAlerts: () => _navigateToTab(2),
            onOpenProfile: () => _navigateToTab(4),
          ),
          const AnalyticsScreen(),
          const AlertsScreen(),
          const MaintenanceScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.borderSubtle
                  : AppColors.lightBorder,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _navigateToTab,
          height: 66,
          destinations: [
            const NavigationDestination(
              icon: Icon(LucideIcons.home),
              label: 'Home',
            ),
            const NavigationDestination(
              icon: Icon(LucideIcons.barChart3),
              label: 'Analytics',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: activeAlerts > 0,
                label: Text('$activeAlerts'),
                backgroundColor: AppColors.critical,
                child: const Icon(LucideIcons.bell),
              ),
              label: 'Alerts',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: pendingMaintenance > 0,
                label: Text('$pendingMaintenance'),
                backgroundColor: AppColors.accent,
                child: const Icon(LucideIcons.wrench),
              ),
              label: 'Maintenance',
            ),
            const NavigationDestination(
              icon: Icon(LucideIcons.user),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
