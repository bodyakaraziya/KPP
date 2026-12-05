import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../profile/providers/settings_provider.dart';

/// Картка з аватаром, ім'ям.
class UserSummaryCard extends StatelessWidget {
  final String name;
  final String? avatarUrl;
  final String initial;
  final VoidCallback onAvatarTap;
  final DateTime? joinedAt;

  const UserSummaryCard({
    super.key,
    required this.name,
    this.avatarUrl,
    required this.initial,
    required this.onAvatarTap,
    this.joinedAt,
  });

  Widget _buildAvatar() {
    if (avatarUrl != null && avatarUrl!.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          avatarUrl!,
          width: 78,
          height: 78,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _avatarPlaceholder(),
        ),
      );
    }
    return _avatarPlaceholder();
  }

  Widget _avatarPlaceholder() {
    return ClipOval(
      child: Container(
        width: 78,
        height: 78,
        color: AppColors.lightAmberBg,
        alignment: Alignment.center,
        child: Text(
          initial,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: AppColors.accentAmber,
          ),
        ),
      ),
    );
  }


  /// «У спільноті з травня 2023» тощо.
  String _joinedAtText(DateTime date, AppLocalizations l10n) {
    final monthKey = _monthKey(date.month);
    final month = l10n.t(monthKey);
    return l10n.t('profile.personal_data.community', {'month': month, 'year': date.year.toString()});
  }

  String _monthKey(int month) {
    switch (month) {
      case 1: return 'months_genitive.jan';
      case 2: return 'months_genitive.feb';
      case 3: return 'months_genitive.mar';
      case 4: return 'months_genitive.apr';
      case 5: return 'months_genitive.may';
      case 6: return 'months_genitive.jun';
      case 7: return 'months_genitive.jul';
      case 8: return 'months_genitive.aug';
      case 9: return 'months_genitive.sep';
      case 10: return 'months_genitive.oct';
      case 11: return 'months_genitive.nov';
      case 12: return 'months_genitive.dec';
      default: return 'months_genitive.jan';
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: settings.isDarkTheme ? AppColors.cardBackgroundDark : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: settings.isDarkTheme ? AppColors.cardBorderDark : AppColors.cardBorder,
          width: 1.2,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Аватар
              GestureDetector(
                onTap: onAvatarTap,
                child: Stack(
                  children: [
                    Container(
                      width: 78,
                      height: 78,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: settings.isDarkTheme ? AppColors.primaryTealDark : AppColors.primaryTeal,
                          width: 2.2,
                        ),
                      ),
                      child: _buildAvatar(),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: settings.isDarkTheme ? AppColors.primaryTealDark : AppColors.primaryTeal,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.camera_alt_outlined,
                          color: Colors.white,
                          size: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),

              // Ім'я
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: settings.isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (joinedAt != null)
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 14,
                            color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
                          ),
                          SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _joinedAtText(joinedAt!, l10n),
                              style: TextStyle(
                                fontSize: 13,
                                color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
