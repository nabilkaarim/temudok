import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isOutlined;
  final Widget? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? height;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.isOutlined = false,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final child = isLoading
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.onPrimary),
            ),
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                icon!,
                const SizedBox(width: 8),
              ],
              Text(label),
            ],
          );

    final style = isOutlined
        ? OutlinedButton.styleFrom(
            minimumSize: Size.fromHeight(height ?? 48),
            side: BorderSide(
              color: onPressed == null || isLoading
                  ? AppColors.secondaryContainer
                  : (backgroundColor ?? AppColors.secondary),
            ),
            foregroundColor: onPressed == null || isLoading
                ? AppColors.secondaryContainer
                : (foregroundColor ?? AppColors.secondary),
            backgroundColor: AppColors.surface,
          )
        : ElevatedButton.styleFrom(
            minimumSize: Size.fromHeight(height ?? 48),
            backgroundColor: onPressed == null || isLoading
                ? AppColors.secondaryContainer
                : (backgroundColor ?? AppColors.secondary),
            foregroundColor: foregroundColor ?? AppColors.onSecondary,
            disabledBackgroundColor: AppColors.secondaryContainer,
            disabledForegroundColor: AppColors.onSecondary,
          );

    if (isOutlined) {
      return OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: style,
        child: child,
      );
    }

    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: style,
      child: child,
    );
  }
}
