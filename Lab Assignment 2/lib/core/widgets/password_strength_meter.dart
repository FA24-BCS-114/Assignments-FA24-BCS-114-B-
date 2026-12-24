import 'package:flutter/material.dart';

import '../theme/vault_theme.dart';
import '../utils/auth_validators.dart';

/// Animated 4-segment pill password strength bar with live 4-rule checklist.
class PasswordStrengthMeter extends StatelessWidget {
  const PasswordStrengthMeter({
    super.key,
    required this.password,
  });

  final String password;

  Color _activeColor(int score) {
    switch (score) {
      case 1:
        return VaultColors.danger;
      case 2:
        return VaultColors.warning;
      case 3:
        return VaultColors.electricBlue;
      case 4:
        return VaultColors.success;
      default:
        return VaultColors.hairlineBorder;
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = AuthValidators.evaluatePasswordStrength(password);
    final activeColor = _activeColor(result.score);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: VaultColors.crispOffWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: VaultColors.hairlineBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Password Strength',
                style: VaultTheme.bodyStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: VaultColors.inkSecondary,
                ),
              ),
              const Spacer(),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Text(
                  result.label,
                  key: ValueKey(result.label),
                  style: VaultTheme.bodyStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: result.score == 0 ? VaultColors.inkMuted : activeColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(4, (index) {
              final isActive = index < result.score;
              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  height: 6,
                  margin: EdgeInsets.only(right: index < 3 ? 6 : 0),
                  decoration: BoxDecoration(
                    color: isActive ? activeColor : const Color(0xFFDCE4F2),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              _RequirementChip(
                label: '8+ characters',
                met: result.hasMinLength,
              ),
              _RequirementChip(
                label: 'Uppercase (A-Z)',
                met: result.hasUppercase,
              ),
              _RequirementChip(
                label: 'Number (0-9)',
                met: result.hasDigit,
              ),
              _RequirementChip(
                label: 'Special (!@#\$)',
                met: result.hasSpecialChar,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RequirementChip extends StatelessWidget {
  const _RequirementChip({
    required this.label,
    required this.met,
  });

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 17,
          height: 17,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: met ? VaultColors.success : Colors.transparent,
            border: Border.all(
              color: met ? VaultColors.success : const Color(0xFFB7C4DA),
              width: 1.4,
            ),
          ),
          child: met
              ? const Icon(Icons.check, size: 11, color: Colors.white)
              : null,
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: VaultTheme.bodyStyle(
            fontSize: 12,
            fontWeight: met ? FontWeight.w600 : FontWeight.w400,
            color: met ? VaultColors.deepNavy : VaultColors.inkMuted,
          ),
        ),
      ],
    );
  }
}
