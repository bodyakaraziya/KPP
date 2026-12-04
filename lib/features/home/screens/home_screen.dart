import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/providers/auth_provider.dart';
import '../../profile/providers/settings_provider.dart';
import '../../statistics/screens/statistics_screen.dart';
import '../../tackle/screens/tackle_screen.dart';
import '../widgets/arsenal_card.dart';
import '../widgets/recent_trips_section.dart';
import '../widgets/statistics_card.dart';

class HomeScreen extends StatelessWidget {
  final ValueChanged<int>? onNavigateTab;

  const HomeScreen({super.key, this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final profile = auth.profile;
    final settings = context.watch<SettingsProvider>();

    final rawName = (profile?.displayName ?? user?.displayName ?? '').trim();
    final isGuest = rawName.isEmpty;
    final userName = isGuest
        ? l10n.t('home.guest_name')
        : rawName;
    final avatarUrl = (profile?.photoURL ?? user?.photoURL ?? '').isNotEmpty
        ? (profile?.photoURL ?? user?.photoURL)
        : null;
    final userInitial = userName.isNotEmpty ? userName[0].toUpperCase() : l10n.t('home.default_initial');

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            settings.isDarkTheme ? AppColors.backgroundTopDark : AppColors.backgroundTop,
            settings.isDarkTheme ? AppColors.backgroundBottomDark : AppColors.backgroundBottom,
          ],
          stops: [0.0, 0.35],
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context, userName, avatarUrl, userInitial),
              const SizedBox(height: 22),

              StatisticsCard(
                onStatisticsTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const StatisticsScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              ArsenalCard(
                onTackleTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TackleScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),

              const RecentTripsSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
      BuildContext context, String userName, String? avatarUrl, String userInitial) {
    final l10n = AppLocalizations.of(context);
    final settings = context.watch<SettingsProvider>();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.t('home.greeting', {'name': userName}),
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: settings.isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.t('home.day_wish'),
                style: TextStyle(
                  fontSize: 14,
                  color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _buildAvatar(context, avatarUrl, userInitial),
      ],
    );
  }

  Widget _buildAvatar(BuildContext context, String? avatarUrl, String userInitial) {
    Widget avatar;
    if (avatarUrl != null && avatarUrl.isNotEmpty) {
      avatar = CircleAvatar(
        radius: 24,
        backgroundColor: AppColors.lightAmberBg,
        backgroundImage: NetworkImage(avatarUrl),
      );
    } else {
      avatar = CircleAvatar(
        radius: 24,
        backgroundColor: AppColors.lightAmberBg,
        child: Text(
          userInitial,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.accentAmber,
          ),
        ),
      );
    }

    return InkWell(
      onTap: () {
        onNavigateTab?.call(3);
      },
      borderRadius: BorderRadius.circular(24),
      child: avatar,
    );
  }
}
