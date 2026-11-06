import 'package:flutter/material.dart';

enum ModalType { success, error, info, warning }

class AppModal extends StatelessWidget {
  final ModalType type;
  final String title;
  final String message;
  final String confirmLabel;
  final VoidCallback? onConfirm;
  final String? cancelLabel;
  final VoidCallback? onCancel;
  final Widget? subtitleWidget;

  const AppModal({
    super.key,
    required this.type,
    required this.title,
    required this.message,
    this.confirmLabel = 'OK',
    this.onConfirm,
    this.cancelLabel,
    this.onCancel,
    this.subtitleWidget,
  });

  // ============================
  // Static Show Method
  // ============================
  static Future<void> show(
    BuildContext context, {
    required ModalType type,
    required String title,
    required String message,
    String confirmLabel = 'OK',
    VoidCallback? onConfirm,
    String? cancelLabel,
    VoidCallback? onCancel,
    Widget? subtitleWidget,
  }) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: '',
      barrierColor: Colors.black.withOpacity(0.45),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, __, ___) => AppModal(
        type: type,
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        onConfirm: onConfirm,
        cancelLabel: cancelLabel,
        onCancel: onCancel,
        subtitleWidget: subtitleWidget,
      ),
      transitionBuilder: (ctx, anim, __, child) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
        return FadeTransition(
          opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.88, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  // ============================
  // Style per ModalType
  // ============================
  _ModalStyle get _style => switch (type) {
    ModalType.success => _ModalStyle(
      bgColor: const Color(0xFFF0FFF4),
      borderColor: const Color(0xFF38A169).withOpacity(0.2),
      iconColor: const Color(0xFF38A169),
      icon: Icons.check_circle_outline_rounded,
      buttonColor: const Color(0xFF38A169),
    ),
    ModalType.error => _ModalStyle(
      bgColor: const Color(0xFFFFF5F5),
      borderColor: const Color(0xFFE53E3E).withOpacity(0.2),
      iconColor: const Color(0xFFE53E3E),
      icon: Icons.error_outline_rounded,
      buttonColor: const Color(0xFF1A6BFF),
    ),
    ModalType.info => _ModalStyle(
      bgColor: const Color(0xFFEBF8FF),
      borderColor: const Color(0xFF3182CE).withOpacity(0.2),
      iconColor: const Color(0xFF3182CE),
      icon: Icons.info_outline_rounded,
      buttonColor: const Color(0xFF1A6BFF),
    ),
    ModalType.warning => _ModalStyle(
      bgColor: const Color(0xFFFFFAF0),
      borderColor: const Color(0xFFD69E2E).withOpacity(0.2),
      iconColor: const Color(0xFFD69E2E),
      icon: Icons.warning_amber_rounded,
      buttonColor: const Color(0xFFD69E2E),
    ),
  };

  // ============================
  // Build
  // ============================
  @override
  Widget build(BuildContext context) {
    final s = _style;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28),
      child: Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 40,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: s.bgColor,
                border: Border.all(color: s.borderColor, width: 1.5),
              ),
              child: Icon(s.icon, color: s.iconColor, size: 28),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                color: Color(0xFF2D3748),
                fontSize: 18,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF718096),
                fontSize: 14,
                height: 1.5,
              ),
            ),
            if (subtitleWidget != null) ...[
              const SizedBox(height: 10),
              subtitleWidget!,
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                if (cancelLabel != null) ...[
                  Expanded(
                    child: _ModalButton(
                      label: cancelLabel!,
                      onTap: () {
                        Navigator.of(context).pop();
                        onCancel?.call();
                      },
                      isOutlined: true,
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: _ModalButton(
                    label: confirmLabel,
                    onTap: () {
                      Navigator.of(context).pop();
                      onConfirm?.call();
                    },
                    color: s.buttonColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ============================
// Internal Style Model
// ============================
class _ModalStyle {
  final Color bgColor;
  final Color borderColor;
  final Color iconColor;
  final IconData icon;
  final Color buttonColor;

  const _ModalStyle({
    required this.bgColor,
    required this.borderColor,
    required this.iconColor,
    required this.icon,
    required this.buttonColor,
  });
}

// ============================
// Internal Button Widget
// ============================
class _ModalButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Color color;
  final bool isOutlined;

  const _ModalButton({
    required this.label,
    required this.onTap,
    this.color = const Color(0xFF1A6BFF),
    this.isOutlined = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: isOutlined ? Colors.white : color,
          border: isOutlined
              ? Border.all(color: const Color(0xFFE2E8F0))
              : null,
          boxShadow: isOutlined
              ? null
              : [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isOutlined ? const Color(0xFF718096) : Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}
