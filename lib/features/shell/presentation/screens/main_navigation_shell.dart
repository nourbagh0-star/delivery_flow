import 'package:flutter/material.dart';
import 'package:delivery_flow/features/tracking/data/models/delivery_order.dart';
import 'package:delivery_flow/features/tracking/presentation/controllers/route_telemetry_controller.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/features/tracking/presentation/screens/order_tracking_screen.dart';
import 'package:delivery_flow/features/explore/presentation/screens/explore_screen.dart';
import 'package:delivery_flow/features/history/presentation/screens/order_history_screen.dart';
import 'package:delivery_flow/features/profile/presentation/screens/profile_screen.dart';
import 'package:delivery_flow/features/shell/presentation/widgets/live_activity_banner.dart';
import 'package:delivery_flow/features/notifications/presentation/controllers/notification_controller.dart';
import 'package:delivery_flow/features/notifications/presentation/widgets/heads_up_notification_banner.dart';
import 'package:delivery_flow/features/notifications/presentation/screens/notifications_screen.dart';

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _currentIndex = 0;
  bool _showLiveBanner = true;

  final List<Widget> _screens = const [
    OrderTrackingScreen(),
    ExploreScreen(),
    OrderHistoryScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(index: _currentIndex, children: _screens),

          // Floating Persistent Live Delivery Banner on non-tracking tabs
          if (_currentIndex != 0 && _showLiveBanner)
            Positioned(
              left: 0,
              right: 0,
              bottom: 8,
              child: ListenableBuilder(
                listenable: RouteTelemetryController.instance,
                builder: (context, _) {
                  final telemetry =
                      RouteTelemetryController.instance.currentTelemetry;
                  return LiveActivityBanner(
                    restaurantName:
                        DeliveryOrder.sampleActiveOrder.restaurantName,
                    eta: telemetry.formattedEta,
                    onTap: () {
                      setState(() {
                        _currentIndex = 0; // Return to live tracking map tab
                      });
                    },
                    onDismiss: () {
                      setState(() {
                        _showLiveBanner = false;
                      });
                    },
                  );
                },
              ),
            ),

          // Real-time Heads-up Push Notification Banner
          ListenableBuilder(
            listenable: NotificationController.instance,
            builder: (context, _) {
              final notif = NotificationController.instance.latestHeadsUp;
              if (notif == null) return const SizedBox.shrink();
              return Positioned(
                top: MediaQuery.of(context).padding.top + 8,
                left: 0,
                right: 0,
                child: HeadsUpNotificationBanner(
                  notification: notif,
                  onTap: () {
                    NotificationController.instance.dismissHeadsUp();
                    NotificationController.instance.markAsRead(notif.id);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const NotificationsScreen(),
                      ),
                    );
                  },
                  onDismiss: () {
                    NotificationController.instance.dismissHeadsUp();
                  },
                ),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          border: Border(
            top: BorderSide(
              color: AppColors.borderLight.withValues(alpha: 0.8),
              width: 1,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              offset: const Offset(0, -2),
              blurRadius: 10,
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          backgroundColor: AppColors.surfaceLight,
          indicatorColor: AppColors.primaryLight,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          destinations: const [
            NavigationDestination(
              icon: Badge(
                backgroundColor: AppColors.primary,
                smallSize: 8,
                child: Icon(Icons.delivery_dining_outlined),
              ),
              selectedIcon: Badge(
                backgroundColor: AppColors.primary,
                smallSize: 8,
                child: Icon(
                  Icons.delivery_dining_rounded,
                  color: AppColors.primary,
                ),
              ),
              label: 'Tracking',
            ),
            NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(
                Icons.explore_rounded,
                color: AppColors.primary,
              ),
              label: 'Explore',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(
                Icons.receipt_long_rounded,
                color: AppColors.primary,
              ),
              label: 'Orders',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(
                Icons.person_rounded,
                color: AppColors.primary,
              ),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
