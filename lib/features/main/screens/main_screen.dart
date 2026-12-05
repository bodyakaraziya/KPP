import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_fab.dart';
import '../../auth/providers/auth_provider.dart';
import '../../auth/screens/login_screen.dart';
import '../../home/screens/home_screen.dart';
import '../../trips/screens/trips_screen.dart';
import '../../water_bodies/screens/water_bodies_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../../profile/providers/settings_provider.dart';
import '../../trips/screens/add_trip_screen.dart';

class MainScreen extends StatefulWidget {
  final int initialIndex;

  const MainScreen({super.key, this.initialIndex = 0});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = -1;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    final auth = context.read<AuthProvider>();
    _checkAuth(auth);
    auth.addListener(() => _checkAuth(auth));
  }

  void _checkAuth(AuthProvider auth) {
    if (auth.user == null && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
            (_) => false,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    // AuthProvider lives in MultiProvider (main.dart), seu dispose не викликаємо тут.
    super.dispose();
  }

  void _switchTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final settings = context.watch<SettingsProvider>();

    // Якщо користувач не авторизований — показуємо екран входу.
    if (auth.user == null) {
      return const LoginScreen();
    }

    final List<Widget> screens = [
      HomeScreen(onNavigateTab: _switchTab),
      TripsScreen(),
      WaterBodiesScreen(),
      const ProfileScreen(),
    ];

    final l10n = AppLocalizations.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        systemNavigationBarColor: settings.isDarkTheme ? Colors.black : Colors.white,
        systemNavigationBarIconBrightness: settings.isDarkTheme ? Brightness.light : Brightness.dark,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarContrastEnforced: false,
      ),
      child: Scaffold(
        body: IndexedStack(index: _currentIndex, children: screens),
        floatingActionButton: _currentIndex == 0 || _currentIndex == 1
            ? AppFab(
                heroTag: 'main_screen_fab',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddTripScreen()),
                  );
                },
                icon: Icons.add,
              )
            : null,
        floatingActionButtonAnimator: FloatingActionButtonAnimator.scaling,
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: settings.isDarkTheme ? AppColors.cardBorderDark : AppColors.cardBorder,
                width: 0.8,
              ),
            ),
          ),
          child: NavigationBar(
            height: 70,
            selectedIndex: _currentIndex,
            onDestinationSelected: _switchTab,
            destinations: [
              NavigationDestination(
                icon: Icon(
                  Icons.home_outlined,
                  color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
                ),
                selectedIcon: Icon(
                  Icons.home,
                  color: settings.isDarkTheme ? AppColors.primaryTealDark : AppColors.primaryTeal,
                ),
                label: l10n.t('nav.home'),
              ),
              NavigationDestination(
                icon: Icon(
                  Icons.calendar_today_outlined,
                  color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
                ),
                selectedIcon: Icon(
                  Icons.calendar_today,
                  color: settings.isDarkTheme ? AppColors.primaryTealDark : AppColors.primaryTeal,
                ),
                label: l10n.t('nav.trips'),
              ),
              NavigationDestination(
                icon: Icon(
                  Icons.water_drop_outlined,
                  color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
                ),
                selectedIcon: Icon(
                  Icons.water_drop,
                  color: settings.isDarkTheme ? AppColors.primaryTealDark : AppColors.primaryTeal,
                ),
                label: l10n.t('nav.water_bodies'),
              ),
              NavigationDestination(
                icon: Icon(
                  Icons.person_outline,
                  color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
                ),
                selectedIcon: Icon(
                  Icons.person,
                  color: settings.isDarkTheme ? AppColors.primaryTealDark : AppColors.primaryTeal,
                ),
                label: l10n.t('nav.profile'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
