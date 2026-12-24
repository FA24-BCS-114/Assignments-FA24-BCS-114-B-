import 'package:flutter/material.dart';

import '../theme/vault_theme.dart';

/// Fintech-styled rounded input field with subtle electric-blue focus glow.
class VaultTextField extends StatefulWidget {
  const VaultTextField({
    super.key,
    required this.label,
    required this.hintText,
    this.controller,
    this.validator,
    this.onChanged,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.prefixIcon,
    this.isPassword = false,
    this.enabled = true,
    this.autofillHints,
    this.fieldKey,
    this.toggleVisibilityKey,
    this.maxLength,
  });

  final String label;
  final String hintText;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final IconData? prefixIcon;
  final bool isPassword;
  final bool enabled;
  final Iterable<String>? autofillHints;
  final Key? fieldKey;
  final Key? toggleVisibilityKey;
  final int? maxLength;

  @override
  State<VaultTextField> createState() => _VaultTextFieldState();
}

class _VaultTextFieldState extends State<VaultTextField> {
  final FocusNode _focusNode = FocusNode();
  bool _hasFocus = false;
  bool _obscureText = true;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.isPassword;
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (mounted) {
      setState(() => _hasFocus = _focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChange)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: VaultTheme.bodyStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: VaultColors.deepNavy,
          ),
        ),
        const SizedBox(height: 8),
        AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            boxShadow: _hasFocus ? VaultShadows.focusGlow : const [],
          ),
          child: TextFormField(
            key: widget.fieldKey,
            controller: widget.controller,
            focusNode: _focusNode,
            enabled: widget.enabled,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            obscureText: widget.isPassword && _obscureText,
            validator: widget.validator,
            onChanged: widget.onChanged,
            autofillHints: widget.autofillHints,
            maxLength: widget.maxLength,
            style: VaultTheme.bodyStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: VaultColors.inkPrimary,
            ),
            decoration: InputDecoration(
              counterText: '',
              hintText: widget.hintText,
              hintStyle: VaultTheme.bodyStyle(
                fontSize: 14,
                color: VaultColors.inkMuted,
              ),
              filled: true,
              fillColor: widget.enabled
                  ? VaultColors.surfaceWhite
                  : const Color(0xFFF1F4FA),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 15,
              ),
              prefixIcon: widget.prefixIcon != null
                  ? Icon(
                      widget.prefixIcon,
                      size: 20,
                      color: _hasFocus
                          ? VaultColors.electricBlue
                          : VaultColors.inkMuted,
                    )
                  : null,
              suffixIcon: widget.isPassword
                  ? IconButton(
                      key: widget.toggleVisibilityKey,
                      tooltip: _obscureText ? 'Show password' : 'Hide password',
                      icon: Icon(
                        _obscureText
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 20,
                        color: VaultColors.inkSecondary,
                      ),
                      onPressed: () {
                        setState(() => _obscureText = !_obscureText);
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: VaultColors.hairlineBorder,
                  width: 1.2,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: VaultColors.hairlineBorder,
                  width: 1.2,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: VaultColors.electricBlue,
                  width: 1.6,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: VaultColors.danger,
                  width: 1.4,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: VaultColors.danger,
                  width: 1.6,
                ),
              ),
              errorStyle: VaultTheme.bodyStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: VaultColors.danger,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
