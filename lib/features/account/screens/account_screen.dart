import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:recommendation_app/core/routes/app_router.dart';
import 'package:recommendation_app/core/themes/app_theme.dart';
import 'package:recommendation_app/core/widgets/app_bar.dart';
import 'package:recommendation_app/core/widgets/app_scaffold.dart';
import 'package:recommendation_app/core/widgets/app_spacing.dart';
import 'package:recommendation_app/features/account/widgets/confirm_sheet.dart';
import 'package:recommendation_app/features/account/widgets/group_title.dart';
import 'package:recommendation_app/features/auth/provider/auth_provider.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:recommendation_app/core/localization/app_strings.dart';
import 'package:recommendation_app/core/localization/locale_provider.dart';
import 'package:recommendation_app/core/themes/app_colors.dart';
import 'package:recommendation_app/core/widgets/app_container.dart';
import 'package:recommendation_app/core/widgets/app_radius.dart';
import 'package:recommendation_app/core/widgets/app_tile.dart';
import 'package:recommendation_app/features/account/widgets/account_profile.dart';
import 'package:recommendation_app/features/account/widgets/languange_sheet.dart';
import 'package:recommendation_app/features/account/widgets/notification_sheet.dart';
import 'package:recommendation_app/features/account/widgets/theme_sheet.dart';
import 'package:recommendation_app/features/navigations/provider/navigation_provider.dart';
import 'package:recommendation_app/features/skin_profile/provider/skin_profile_provider.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  String _notificationStatus = 'Aktif';
  String _themeMode = 'Terang';

  void _goToChangePassword() {}

  void _goToAuthentication() async {}

  void _goToPrivacy() async {}

  void _tapToNotification() async {
    NotificationSheet.show(
      context: context,
      currentValue: _notificationStatus,
      onSelected: (value) {
        setState(() {
          _notificationStatus = value;
        });
      },
    );
  }

  void _tapToLanguage() async {
    final localeProvider = context.read<LocaleProvider>();
    LanguangeSheet.show(
      context: context,
      currentValue: localeProvider.languageValue,
      onSelected: (value) {
        localeProvider.setLanguage(value);
      },
    );
  }

  void _tapToTheme() async {
    ThemeSheet.show(
      context: context,
      currentValue: _themeMode,
      onSelected: (value) {
        setState(() {
          _themeMode = value;
        });
      },
    );
  }

  void _tapToLogout() async {
    final accountStrings = context.l10nRead.account;
    final userName =
        context.read<AuthProvider>().currentUser?.namaLengkap ??
        context.l10nRead.common.guestUser;
    bool confirmed = false;
    await ConfirmSheet.show(
      context: context,
      title: accountStrings.signOutTitle,
      description: accountStrings.signOutDescription(userName),
      confirmText: accountStrings.signOutConfirm,
      isDanger: true,
      icon: HugeIcons.strokeRoundedLogout01,
      onConfirm: () {
        confirmed = true;
      },
    );

    if (confirmed) {
      if (mounted) {
        final auth = context.read<AuthProvider>();
        final nav = context.read<NavigationProvider>();
        nav.changeIndex(0);
        auth.signOut();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final localeProvider = context.watch<LocaleProvider>();
    final skinProfile = context.watch<SkinProfileProvider>().profile;
    final user = context.watch<AuthProvider>().currentUser;
    if (user == null) {
      return const SizedBox.shrink();
    }
    final fullName = user.namaLengkap ?? l10n.common.guestUser;
    final email = user.email ?? 'email@domain.com';

    final skinProfileSummary = skinProfile == null
        ? l10n.skinProfile.accountNotSet
        : '${skinProfile.skinType.localizedName(isEn: l10n.isEnglish)} · '
            '${skinProfile.texturePreference} · '
            '${skinProfile.finishPreference}';

    return AppScaffold(
      backgroundColor: context.colors.lightBackground,
      appBar: AppAppBar(
        title: l10n.account.myAccount,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 124),
          children: [
            AccountProfile(
              name: fullName,
              email: email,
              avatarUrl: user.fotoProfile,
              isOnline: true,
              accountStatus: user.statusAkun == true
                  ? l10n.account.statusActive
                  : l10n.account.statusInactive,
              // onTap: () => _showProfileDetail(),
            ),
            AppSpacing.v20,

            AppContainer.bordered(
              borderRadius: AppRadius.br24,
              padding: EdgeInsets.zero,
              child: AppTile.modern(
                icon: HugeIcons.strokeRoundedDroplet,
                iconColor: AppColors.accentPurple,
                title: l10n.skinProfile.accountTileTitle,
                subtitle: skinProfileSummary,
                onTap: () => context.push(AppRouter.skinProfilePath),
              ),
            ),
            AppSpacing.v20,

            GroupTitle(title: l10n.account.personalization),
            AppContainer.bordered(
              borderRadius: AppRadius.br24,
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  AppTile.modern(
                    icon: _notificationStatus == 'Aktif'
                        ? HugeIcons.strokeRoundedNotification01
                        : HugeIcons.strokeRoundedNotificationOff01,
                    iconColor: AppColors.accentAmber,
                    title: l10n.account.notifications,
                    value: l10n.account.localizeNotificationValue(
                      _notificationStatus,
                    ),
                    onTap: () => _tapToNotification(),
                    showDivider: true,
                  ),
                  AppTile.modern(
                    icon: localeProvider.isIndonesian
                        ? HugeIcons.strokeRoundedTranslation
                        : HugeIcons.strokeRoundedGlobal,
                    iconColor: AppColors.accentBlue,
                    title: l10n.account.language,
                    value: localeProvider.languageValue,
                    onTap: () => _tapToLanguage(),
                    showDivider: true,
                  ),
                  AppTile.modern(
                    icon: _themeMode == 'Terang'
                        ? HugeIcons.strokeRoundedSun03
                        : _themeMode == 'Gelap'
                        ? HugeIcons.strokeRoundedMoon02
                        : HugeIcons.strokeRoundedSettings03,
                    iconColor: AppColors.accentPink,
                    title: l10n.account.themeMode,
                    value: l10n.account.localizeThemeValue(_themeMode),
                    onTap: () => _tapToTheme(),
                  ),
                ],
              ),
            ),
            AppSpacing.v20,

            GroupTitle(title: l10n.account.privacyAndSecurity),
            AppContainer.bordered(
              borderRadius: AppRadius.br24,
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  AppTile.modern(
                    icon: HugeIcons.strokeRoundedKey01,
                    iconColor: AppColors.accentTeal,
                    title: l10n.account.changePassword,
                    onTap: () => _goToChangePassword(),
                    showDivider: true,
                  ),
                  AppTile.modern(
                    icon: HugeIcons.strokeRoundedUserIdVerification,
                    iconColor: AppColors.accentLavender,
                    title: l10n.account.accountAuth,
                    onTap: () => _goToAuthentication(),
                    showDivider: true,
                  ),
                  AppTile.modern(
                    icon: HugeIcons.strokeRoundedSecurityCheck,
                    iconColor: AppColors.accentIndigo,
                    title: l10n.account.privacyAndSecurity,
                    onTap: () => _goToPrivacy(),
                  ),
                ],
              ),
            ),
            AppSpacing.v20,

            AppContainer.bordered(
              borderRadius: AppRadius.br24,
              padding: EdgeInsets.zero,
              child: AppTile.modern(
                icon: HugeIcons.strokeRoundedLogout01,
                title: l10n.account.signOut,
                isDanger: true,
                onTap: () => _tapToLogout(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
