/// Grupo 4 — G4 LETA
/// Réplica Flutter del prototipo TaskFlow con arquitectura MVC.
///
/// CAPA: VIEW - Componente reutilizable
/// PrimaryButton - Botón reutilizable estilizado.
library;

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

enum PrimaryButtonVariant { primary, secondary, danger, ghost }

class PrimaryButton extends StatefulWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.disabled = false,
    this.variant = PrimaryButtonVariant.primary,
    this.icon,
    this.style,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final bool disabled;
  final PrimaryButtonVariant variant;
  final String? icon;
  final BoxConstraints? style;

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  double _scale = 1;

  void _onPressIn(_) => setState(() => _scale = 0.95);
  void _onPressOut(_) => setState(() => _scale = 1.0);

  @override
  Widget build(BuildContext context) {
    final isDisabled = widget.disabled || widget.loading;
    final background = _backgroundFor(widget.variant);
    final border = _borderFor(widget.variant);
    final textColor = _textColorFor(widget.variant);

    return AnimatedScale(
      scale: _scale,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: border, width: 1),
        ),
        child: InkWell(
          onTap: isDisabled ? null : widget.onPressed,
          onTapDown: _onPressIn,
          onTapUp: _onPressOut,
          onTapCancel: () => setState(() => _scale = 1.0),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: Opacity(
            opacity: isDisabled ? 0.5 : 1.0,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              constraints: widget.style ?? const BoxConstraints(minHeight: 52),
              alignment: Alignment.center,
              child: widget.loading
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          widget.variant == PrimaryButtonVariant.primary
                              ? Colors.white
                              : AppColors.primary,
                        ),
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        if (widget.icon != null) ...<Widget>[
                          Text(
                            widget.icon!,
                            style: const TextStyle(fontSize: AppFontSize.md),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                        ],
                        Text(
                          widget.label,
                          style: TextStyle(
                            fontSize: AppFontSize.md,
                            fontWeight: AppFontWeight.semibold,
                            color: textColor,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Color _backgroundFor(PrimaryButtonVariant v) {
    switch (v) {
      case PrimaryButtonVariant.primary:
        return AppColors.primary;
      case PrimaryButtonVariant.secondary:
        return AppColors.backgroundCard;
      case PrimaryButtonVariant.danger:
        return AppColors.dangerBg;
      case PrimaryButtonVariant.ghost:
        return Colors.transparent;
    }
  }

  Color _borderFor(PrimaryButtonVariant v) {
    switch (v) {
      case PrimaryButtonVariant.primary:
        return AppColors.primary;
      case PrimaryButtonVariant.secondary:
        return AppColors.primary;
      case PrimaryButtonVariant.danger:
        return AppColors.danger;
      case PrimaryButtonVariant.ghost:
        return Colors.transparent;
    }
  }

  Color _textColorFor(PrimaryButtonVariant v) {
    switch (v) {
      case PrimaryButtonVariant.primary:
        return AppColors.textOnPrimary;
      case PrimaryButtonVariant.secondary:
        return AppColors.primary;
      case PrimaryButtonVariant.danger:
        return AppColors.danger;
      case PrimaryButtonVariant.ghost:
        return AppColors.textSecondary;
    }
  }
}
