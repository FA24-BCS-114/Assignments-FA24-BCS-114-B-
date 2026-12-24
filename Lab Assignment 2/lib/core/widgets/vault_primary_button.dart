import 'package:flutter/material.dart';

import '../theme/vault_theme.dart';

/// Primary fintech CTA button with loading state and soft blue shadow.
class VaultPrimaryButton extends StatelessWidget {
  const VaultPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.useNavyStyle = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final bool useNavyStyle;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    final bgColor = useNavyStyle ? VaultColors.deepNavy : VaultColors.electricBlue;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: double.infinity,
      height: 54,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: enabled ? VaultShadows.button : const [],
      ),
      child: ElevatedButton(
        onPressed: enabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          disabledBackgroundColor: bgColor.withOpacity(0.45),
          foregroundColor: VaultColors.surfaceWhite,
          disabledForegroundColor: VaultColors.surfaceWhite.withOpacity(0.85),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 19),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    label,
                    style: VaultTheme.headingStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: VaultColors.surfaceWhite,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Secondary crisp hairline button for alternative navigation actions.
class VaultSecondaryButton extends StatelessWidget {
  const VaultSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isDestructive = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final fg = isDestructive ? VaultColors.danger : VaultColors.deepNavy;
    final border = isDestructive
        ? VaultColors.danger.withOpacity(0.32)
        : VaultColors.hairlineBorder;

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: fg,
          backgroundColor: isDestructive
              ? VaultColors.dangerSoft
              : VaultColors.surfaceWhite,
          side: BorderSide(color: border, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: fg),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: VaultTheme.headingStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
