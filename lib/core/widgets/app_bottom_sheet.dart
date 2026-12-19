import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:recommendation_app/core/themes/app_theme.dart';
import 'package:recommendation_app/core/widgets/app_container.dart';
import 'package:recommendation_app/core/widgets/app_radius.dart';

class AppBottomSheet extends StatelessWidget {
  final Widget child;
  final bool showHandle;
  final EdgeInsetsGeometry? padding;
  final double? height;
  final Color? backgroundColor;
  final bool wrapInScrollView;

  const AppBottomSheet({
    super.key,
    required this.child,
    this.showHandle = true,
    this.padding,
    this.height,
    this.backgroundColor,
    this.wrapInScrollView = true,
  });

  static Future<T?> show<T>({
    required BuildContext context,
    required Widget child,
    bool isDismissible = true,
    bool enableDrag = true,
    bool isScrollControlled = true,
    bool useRootNavigator = true,
    EdgeInsetsGeometry? padding,
    double? height,
    Color? backgroundColor,
    bool showHandle = true,
    bool wrapInScrollView = true,
    double blurAmount = 4.0,
    Color? barrierColor,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      isScrollControlled: isScrollControlled,
      useRootNavigator: useRootNavigator,
      backgroundColor: Colors.transparent,
      barrierColor: barrierColor ?? Colors.black.withValues(alpha: 0.2),
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.r32),
        ),
      ),
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurAmount, sigmaY: blurAmount),
        child: AppBottomSheet(
          showHandle: showHandle,
          padding: padding,
          height: height,
          backgroundColor:
              backgroundColor ?? context.colors.surfaceContainerLowest,
          wrapInScrollView: wrapInScrollView,
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final defaultMaxHeight = MediaQuery.of(context).size.height * 0.82;
    final targetHeight = height ?? defaultMaxHeight;

    return AppContainer(
      color: backgroundColor ?? context.colors.surfaceContainerLowest,
      width: double.infinity,
      height: height,
      constraints: BoxConstraints(
        maxHeight: targetHeight,
      ),
      opacity: 1.0,
      showBorder: false,
      showShadow: false,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppRadius.r32),
      ),
      clipBehavior: Clip.antiAlias,
      padding: EdgeInsets.zero,
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutQuad,
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: wrapInScrollView
            ? SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (showHandle) _buildHandle(context),
                    Padding(
                      padding:
                          padding ?? const EdgeInsets.fromLTRB(20, 20, 20, 60),
                      child: child,
                    ),
                  ],
                ),
              )
            : SizedBox(
                height: targetHeight,
                child: Column(
                  children: [
                    if (showHandle) _buildHandle(context),
                    Expanded(
                      child: Padding(
                        padding: padding ?? EdgeInsets.zero,
                        child: child,
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildHandle(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.only(top: 12, bottom: 12),
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: context.colors.outline.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

/// Header standar bottom sheet (mengikuti gaya ProductFilterSheet):
/// judul di kiri, aksi/indikator opsional di kanan, deskripsi opsional di bawah,
/// dan garis pemisah tipis penuh di bagian bawah header.
class AppBottomSheetHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const AppBottomSheetHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: context.text.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: context.colors.onSurface,
                      ),
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 12),
                    trailing!,
                  ],
                ],
              ),
              if (subtitle != null && subtitle!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.outline,
                    height: 1.4,
                  ),
                ),
              ],
            ],
          ),
        ),
        Divider(
          height: 1,
          thickness: 1,
          color: context.colors.outline.withValues(alpha: 0.1),
        ),
      ],
    );
  }
}

/// Footer standar bottom sheet (mengikuti gaya ProductFilterSheet):
/// kontainer datar dengan garis pemisah atas tipis dan padding bawah
/// menyesuaikan gesture/navigation bar perangkat.
class AppBottomSheetFooter extends StatelessWidget {
  final Widget child;

  const AppBottomSheetFooter({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.of(context).padding.bottom + 20,
      ),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLowest,
        border: Border(
          top: BorderSide(
            color: context.colors.outline.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
      ),
      child: child,
    );
  }
}