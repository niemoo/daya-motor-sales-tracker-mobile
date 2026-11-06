import 'package:flutter/material.dart';

class InputTextFieldWidget extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool isFocused;
  final Function(bool) onFocusChange;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffixWidget;
  final String? Function(String?)? validator;

  const InputTextFieldWidget({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
    required this.isFocused,
    required this.onFocusChange,
    this.keyboardType,
    this.obscureText = false,
    this.suffixWidget,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: onFocusChange,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isFocused
                ? const Color(0xFF1A6BFF)
                : const Color(0xFFE2E8F0),
            width: isFocused ? 1.5 : 1,
          ),
          color: isFocused
              ? const Color(0xFF1A6BFF).withOpacity(0.03)
              : const Color(0xFFF8F9FA),
        ),
        child: TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          validator: validator,
          style: const TextStyle(color: Color(0xFF2D3748), fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFFADB5BD), fontSize: 14),
            prefixIcon: Icon(
              icon,
              size: 18,
              color: isFocused
                  ? const Color(0xFF1A6BFF)
                  : const Color(0xFFADB5BD),
            ),
            suffixIcon: suffixWidget != null
                ? Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: suffixWidget,
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            errorStyle: const TextStyle(color: Color(0xFFE53E3E), fontSize: 12),
          ),
        ),
      ),
    );
  }
}
