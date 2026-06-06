import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/theme/app_colors.dart';
import '../../config/theme/app_typography.dart';

/// Primary gradient button with loading and disabled states.
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isOutlined;
  final IconData? prefixIcon;
  final Color? backgroundColor;
  final Color? textColor;
  final double? width;
  final double height;
  final Widget? leadingWidget;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.isOutlined = false,
    this.prefixIcon,
    this.backgroundColor,
    this.textColor,
    this.width,
    this.height = 52,
    this.leadingWidget,
  });

  /// Google sign-in button variant.
  factory AppButton.google({
    required VoidCallback? onPressed,
    bool isLoading = false,
  }) {
    return AppButton(
      label: 'Continue with Google',
      onPressed: onPressed,
      isLoading: isLoading,
      isOutlined: true,
      leadingWidget: Image.network(
        'https://www.google.com/favicon.ico',
        width: 20,
        height: 20,
        errorBuilder: (_, __, ___) => const Icon(Icons.g_mobiledata, size: 22),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null || isLoading;

    if (isOutlined) {
      return SizedBox(
        width: width ?? double.infinity,
        height: height,
        child: OutlinedButton(
          onPressed: isDisabled ? null : onPressed,
          style: OutlinedButton.styleFrom(
            side: BorderSide(
              color: isDisabled ? AppColors.border : AppColors.primary,
              width: 1.5,
            ),
          ),
          child: _buildChild(),
        ),
      );
    }

    return Container(
      width: width ?? double.infinity,
      height: height,
      decoration: BoxDecoration(
        gradient: isDisabled
            ? const LinearGradient(
                colors: [AppColors.border, AppColors.border],
              )
            : AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(14),
        boxShadow: isDisabled
            ? []
            : [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isDisabled ? null : onPressed,
          borderRadius: BorderRadius.circular(14),
          child: Center(child: _buildChild()),
        ),
      ),
    ).animate().scale(
          duration: 100.ms,
          curve: Curves.easeOut,
        );
  }

  Widget _buildChild() {
    if (isLoading) {
      return SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          valueColor: AlwaysStoppedAnimation<Color>(
            isOutlined ? AppColors.primary : Colors.white,
          ),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (leadingWidget != null) ...[
          leadingWidget!,
          const SizedBox(width: 10),
        ] else if (prefixIcon != null) ...[
          Icon(
            prefixIcon,
            size: 20,
            color: isOutlined
                ? AppColors.primary
                : (textColor ?? Colors.white),
          ),
          const SizedBox(width: 8),
        ],
        Text(
          label,
          style: AppTypography.textTheme.labelLarge?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: isOutlined
                ? AppColors.primary
                : (textColor ?? Colors.white),
          ),
        ),
      ],
    );
  }
}
