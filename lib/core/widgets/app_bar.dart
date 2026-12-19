import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:recommendation_app/core/routes/app_router.dart';
import 'package:recommendation_app/core/themes/app_theme.dart';
import 'package:recommendation_app/core/widgets/app_avatar.dart';
import 'package:recommendation_app/core/widgets/app_container.dart';
import 'package:recommendation_app/core/widgets/app_radius.dart';
import 'package:recommendation_app/features/auth/provider/auth_provider.dart';
import 'package:recommendation_app/features/home/provider/bookmark_provider.dart';

class AppAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Widget? titleWidget;
  final double? titleSpacing;
  final String? initialName;
  final double scrollOffset;
  final double toolbarHeight;
  final VoidCallback? onBookmarkPressed;
  final VoidCallback? onProfilePressed;
  final Widget? leading;
  final double? leadingWidth;
  final bool automaticallyImplyLeading;
  final List<Widget>? actions;

  const AppAppBar({
    super.key,
    required this.title,
    this.titleWidget,
    this.titleSpacing,
    this.initialName,
    this.scrollOffset = 0.0,
    this.toolbarHeight = 65.0,
    this.onBookmarkPressed,
    this.onProfilePressed,
    this.leading,
    this.leadingWidth,
    this.automaticallyImplyLeading = true,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;
    final bookmarkCount = context.select<BookmarkProvider, int>(
      (provider) => provider.count,
    );

    return AppBar(
      leading: leading,
      leadingWidth: leadingWidth,
      automaticallyImplyLeading: automaticallyImplyLeading,
      toolbarHeight: toolbarHeight,
      titleSpacing: titleSpacing,
      elevation: (scrollOffset / 40.0).clamp(0.0, 1.0) * 1.5,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      shadowColor: context.colors.shadow.withValues(
        alpha: (scrollOffset / 40.0).clamp(0.0, 1.0) * 0.12,
      ),
      backgroundColor: context.colors.lightBackground,
      title: titleWidget ??
          Text(
            title,
            style: context.text.headlineMedium?.copyWith(
              color: context.colors.onSurface,
            ),
          ),
      actions: actions ?? [
        Padding(
          padding: const EdgeInsets.only(right: 20),
          child: AppContainer(
            opacity: 0.8,
            width: null,
            height: 50,
            showShadow: false,
            borderRadius: AppRadius.br32,
            padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onBookmarkPressed ??
                        () => context.push(AppRouter.favoritesPath),
                    borderRadius: BorderRadius.circular(100),
                    child: AppContainer(
                      color: Colors.transparent,
                      showBorder: false,
                      showShadow: false,
                      width: 46,
                      height: 46,
                      padding: EdgeInsets.zero,
                      shape: BoxShape.circle,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          HugeIcon(
                            icon: HugeIcons.strokeRoundedBookmark02,
                            size: 22,
                            color: context.colors.onSurface,
                          ),
                          if (bookmarkCount > 0)
                            Positioned(
                              top: 10,
                              right: 10,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF59E0B),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: context.colors.surfaceContainerLowest,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                AppAvatar(
                  fullName: user?.namaLengkap,
                  initialName: initialName,
                  imageUrl: user?.fotoProfile,
                  size: 46,
                  onTap: onProfilePressed,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(toolbarHeight);
}
