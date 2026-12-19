import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:recommendation_app/core/localization/app_strings.dart';
import 'package:recommendation_app/core/themes/app_colors.dart';
import 'package:recommendation_app/core/themes/app_theme.dart';
import 'package:recommendation_app/core/widgets/app_avatar.dart';
import 'package:recommendation_app/core/widgets/app_bar.dart';
import 'package:recommendation_app/core/widgets/app_bottom_sheet.dart';
import 'package:recommendation_app/core/widgets/app_button.dart';
import 'package:recommendation_app/core/widgets/app_container.dart';
import 'package:recommendation_app/core/widgets/app_navigation.dart';
import 'package:recommendation_app/core/widgets/app_radius.dart';
import 'package:recommendation_app/core/widgets/app_scaffold.dart';
import 'package:recommendation_app/core/widgets/app_snackbar.dart';
import 'package:recommendation_app/core/widgets/app_spacing.dart';
import 'package:recommendation_app/core/widgets/app_text_field.dart';
import 'package:recommendation_app/core/widgets/app_tile.dart';
import 'package:recommendation_app/features/auth/models/user_model.dart';
import 'package:recommendation_app/features/auth/provider/auth_provider.dart';
import 'package:recommendation_app/features/auth/services/auth_service.dart';

/// Halaman detail dan edit Profil Akun pengguna (nama lengkap dan foto profil).
class AccountProfileScreen extends StatefulWidget {
  const AccountProfileScreen({super.key});

  @override
  State<AccountProfileScreen> createState() => _AccountProfileScreenState();
}

class _AccountProfileScreenState extends State<AccountProfileScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  double _scrollOffset = 0.0;
  String _initialName = '';
  Uint8List? _pendingAvatarBytes;
  bool _removeAvatar = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    final user = context.read<AuthProvider>().currentUser;
    _initialName = (user?.namaLengkap ?? '').trim();
    _nameController.text = _initialName;
    _nameController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final clamped = _scrollController.offset.clamp(0.0, 40.0);
    if (clamped != _scrollOffset) {
      setState(() => _scrollOffset = clamped);
    }
  }

  bool get _hasChanges {
    final currentName = _nameController.text.trim();
    return currentName != _initialName ||
        _pendingAvatarBytes != null ||
        _removeAvatar;
  }

  bool _hasDisplayedPhoto(UserModel user) {
    if (_pendingAvatarBytes != null) return true;
    if (_removeAvatar) return false;
    return (user.fotoProfile ?? '').trim().isNotEmpty;
  }

  Future<void> _pickImage(ImageSource source) async {
    final accStrings = context.l10nRead.account;
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (picked == null || !mounted) return;

      final bytes = await picked.readAsBytes();
      if (!mounted) return;

      if (bytes.lengthInBytes > AuthService.maxAvatarBytes) {
        AppSnackBar.showError(context, accStrings.photoTooLargeError);
        return;
      }

      setState(() {
        _pendingAvatarBytes = bytes;
        _removeAvatar = false;
      });
    } on MissingPluginException catch (e) {
      debugPrint('ImagePicker MissingPluginException: $e');
      if (mounted) {
        AppSnackBar.showError(
          context,
          '${accStrings.photoPickError} (Perlu rebuild penuh: hentikan & jalankan ulang aplikasi)',
        );
      }
    } on PlatformException catch (e) {
      debugPrint('ImagePicker PlatformException (${e.code}): ${e.message}');
      if (mounted) {
        final detail = (e.message ?? '').trim();
        AppSnackBar.showError(
          context,
          detail.isNotEmpty
              ? '${accStrings.photoPickError} ($detail)'
              : accStrings.photoPickError,
        );
      }
    } catch (e) {
      debugPrint('ImagePicker error: $e');
      if (mounted) {
        AppSnackBar.showError(context, accStrings.photoPickError);
      }
    }
  }

  void _openPhotoSheet(UserModel user) {
    final accStrings = context.l10nRead.account;
    final bottomPad = MediaQuery.of(context).padding.bottom + 20;
    final hasPhoto = _hasDisplayedPhoto(user);

    AppBottomSheet.show(
      context: context,
      showHandle: true,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppBottomSheetHeader(
            title: accStrings.photoSheetTitle,
            subtitle: accStrings.photoSheetDesc,
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, bottomPad),
            child: AppContainer.bordered(
              borderRadius: AppRadius.br24,
              borderColor: context.colors.outline.withValues(alpha: 0.12),
              padding: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppTile.modern(
                    icon: HugeIcons.strokeRoundedImage01,
                    iconColor: AppColors.accentBlue,
                    title: accStrings.pickFromGallery,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    showDivider: true,
                    onTap: () {
                      Navigator.pop(context);
                      _pickImage(ImageSource.gallery);
                    },
                  ),
                  AppTile.modern(
                    icon: HugeIcons.strokeRoundedCamera01,
                    iconColor: context.colors.primary,
                    title: accStrings.takeFromCamera,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    showDivider: hasPhoto,
                    onTap: () {
                      Navigator.pop(context);
                      _pickImage(ImageSource.camera);
                    },
                  ),
                  if (hasPhoto)
                    AppTile.modern(
                      icon: HugeIcons.strokeRoundedDelete02,
                      title: accStrings.removePhotoBtn,
                      isDanger: true,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      onTap: () {
                        Navigator.pop(context);
                        setState(() {
                          _pendingAvatarBytes = null;
                          _removeAvatar =
                              (user.fotoProfile ?? '').trim().isNotEmpty;
                        });
                      },
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final authProvider = context.read<AuthProvider>();
    final accStrings = context.l10nRead.account;

    final success = await authProvider.updateProfile(
      fullName: _nameController.text.trim(),
      newAvatarBytes: _pendingAvatarBytes,
      removeAvatar: _removeAvatar,
    );

    if (!mounted) return;

    if (success) {
      AppSnackBar.showSuccess(context, accStrings.profileSavedToast);
      context.pop();
    } else {
      AppSnackBar.showError(
        context,
        authProvider.errorMessage ?? accStrings.photoPickError,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accStrings = l10n.account;
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;

    if (user == null) {
      return const SizedBox.shrink();
    }

    final displayName = _nameController.text.trim().isNotEmpty
        ? _nameController.text.trim()
        : (user.namaLengkap ?? l10n.common.guestUser);

    return AppScaffold(
      backgroundColor: context.colors.lightBackground,
      appBar: AppAppBar(
        title: accStrings.profileTitle,
        scrollOffset: _scrollOffset,
        leadingWidth: 66,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: NavigationCircleButton(
              size: 48,
              onTap: () => context.pop(),
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedArrowLeft02,
                color: context.colors.onSurface,
                size: 24,
              ),
            ),
          ),
        ),
        actions: const [],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              // ── Kartu Avatar ──
              _AvatarEditCard(
                fullName: displayName,
                imageUrl: _removeAvatar ? null : user.fotoProfile,
                imageBytes: _pendingAvatarBytes,
                hasPhoto: _hasDisplayedPhoto(user),
                changePhotoLabel: accStrings.changePhotoBtn,
                removePhotoLabel: accStrings.removePhotoBtn,
                helperNote: accStrings.photoHelperNote,
                onChangePhotoTap: () => _openPhotoSheet(user),
                onRemovePhotoTap: () {
                  setState(() {
                    _pendingAvatarBytes = null;
                    _removeAvatar =
                        (user.fotoProfile ?? '').trim().isNotEmpty;
                  });
                },
              ),
              AppSpacing.v20,

              // ── Grup 1: Informasi Akun (Editable) ──
              _SectionLabel(accStrings.profileInfoSection),
              AppSpacing.v8,
              AppContainer.bordered(
                borderRadius: AppRadius.br24,
                padding: const EdgeInsets.all(18),
                child: AppTextField(
                  label: accStrings.fullNameLabel,
                  hintText: accStrings.fullNameHint,
                  controller: _nameController,
                  prefixIcon: HugeIcons.strokeRoundedUser,
                  validator: (val) {
                    final trimmed = (val ?? '').trim();
                    if (trimmed.isEmpty) return accStrings.fullNameRequired;
                    if (trimmed.length < 2) return accStrings.fullNameTooShort;
                    return null;
                  },
                ),
              ),
              AppSpacing.v20,

              // ── Grup 2: Detail Akun (Read-only) ──
              _SectionLabel(accStrings.profileDetailSection),
              AppSpacing.v8,
              AppContainer.bordered(
                borderRadius: AppRadius.br24,
                padding: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppTile.modern(
                      icon: HugeIcons.strokeRoundedMail01,
                      iconColor: AppColors.accentBlue,
                      title: accStrings.emailLabel,
                      value: user.email ?? '-',
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      showDivider: true,
                    ),
                    if ((user.userCode ?? '').trim().isNotEmpty)
                      AppTile.modern(
                        icon: HugeIcons.strokeRoundedUserIdVerification,
                        iconColor: AppColors.accentLavender,
                        title: accStrings.userCodeLabel,
                        value: user.userCode!,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        showDivider: true,
                      ),
                    AppTile.modern(
                      icon: HugeIcons.strokeRoundedSecurityCheck,
                      iconColor: user.statusAkun
                          ? AppColors.success
                          : context.colors.error,
                      title: accStrings.accountStatusLabel,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      showDivider: true,
                      trailing: _StatusDotValue(
                        label: user.statusAkun
                            ? accStrings.statusActive
                            : accStrings.statusInactive,
                        color: user.statusAkun
                            ? AppColors.success
                            : context.colors.error,
                      ),
                    ),
                    AppTile.modern(
                      icon: HugeIcons.strokeRoundedCalendar01,
                      iconColor: AppColors.accentTeal,
                      title: accStrings.joinedSinceLabel,
                      value: accStrings.formatDate(user.createdAt),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      showDivider: user.updatedAt != null,
                    ),
                    if (user.updatedAt != null)
                      AppTile.modern(
                        icon: HugeIcons.strokeRoundedClock01,
                        iconColor: context.colors.outline,
                        title: accStrings.lastUpdatedLabel,
                        value: accStrings.formatDateTime(user.updatedAt!),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppContainer(
        width: double.infinity,
        borderRadius: AppRadius.only(topLeft: 32, topRight: 32),
        borderColor: context.colors.outline.withValues(alpha: 0.12),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        showShadow: false,
        child: SafeArea(
          top: false,
          child: Opacity(
            opacity: (_hasChanges || authProvider.isLoading) ? 1.0 : 0.55,
            child: AppButton.primary(
              title: accStrings.saveProfileBtn,
              height: 52,
              borderRadius: AppRadius.br32,
              isLoading: authProvider.isLoading,
              onTap: _hasChanges ? _saveProfile : null,
            ),
          ),
        ),
      ),
    );
  }
}

class _AvatarEditCard extends StatelessWidget {
  final String fullName;
  final String? imageUrl;
  final Uint8List? imageBytes;
  final bool hasPhoto;
  final String changePhotoLabel;
  final String removePhotoLabel;
  final String helperNote;
  final VoidCallback onChangePhotoTap;
  final VoidCallback onRemovePhotoTap;

  const _AvatarEditCard({
    required this.fullName,
    required this.imageUrl,
    required this.imageBytes,
    required this.hasPhoto,
    required this.changePhotoLabel,
    required this.removePhotoLabel,
    required this.helperNote,
    required this.onChangePhotoTap,
    required this.onRemovePhotoTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppContainer.bordered(
      borderRadius: AppRadius.br24,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: onChangePhotoTap,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: context.colors.outline.withValues(alpha: 0.14),
                      width: 1.5,
                    ),
                  ),
                  child: AppAvatar(
                    fullName: fullName,
                    imageUrl: imageUrl,
                    imageBytes: imageBytes,
                    size: 84,
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: context.colors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: context.colors.surfaceContainerLowest,
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: HugeIcon(
                        icon: HugeIcons.strokeRoundedCamera01,
                        size: 14,
                        color: context.colors.surface,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          AppSpacing.v12,
          Wrap(
            spacing: 16,
            alignment: WrapAlignment.center,
            children: [
              InkWell(
                onTap: onChangePhotoTap,
                borderRadius: AppRadius.br12,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Text(
                    changePhotoLabel,
                    style: context.text.labelLarge?.copyWith(
                      color: context.colors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              if (hasPhoto)
                InkWell(
                  onTap: onRemovePhotoTap,
                  borderRadius: AppRadius.br12,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Text(
                      removePhotoLabel,
                      style: context.text.labelLarge?.copyWith(
                        color: context.colors.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            helperNote,
            style: context.text.labelSmall?.copyWith(
              color: context.colors.outline,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: context.text.labelSmall?.copyWith(
        color: context.colors.outline,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.9,
      ),
    );
  }
}

class _StatusDotValue extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusDotValue({
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: context.text.bodyMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
