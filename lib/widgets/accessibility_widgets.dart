import 'package:flutter/material.dart';

/// Accessibility helper for wrapping widgets with semantic labels.
class AccessibleWidget extends StatelessWidget {
  final Widget child;
  final String? label;
  final String? hint;
  final bool isButton;
  final bool isHeader;
  final bool excludeSemantics;

  const AccessibleWidget({
    Key? key,
    required this.child,
    this.label,
    this.hint,
    this.isButton = false,
    this.isHeader = false,
    this.excludeSemantics = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      hint: hint,
      button: isButton,
      header: isHeader,
      excludeSemantics: excludeSemantics,
      child: child,
    );
  }
}

/// TextField with better accessibility support.
class AccessibleTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final int? maxLines;

  const AccessibleTextField({
    Key? key,
    required this.controller,
    required this.label,
    this.hint,
    this.keyboardType,
    this.obscureText = false,
    this.suffixIcon,
    this.validator,
    this.maxLines = 1,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      textField: true,
      label: label,
      hint: hint,
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          suffixIcon: suffixIcon,
        ),
      ),
    );
  }
}

/// Icon with accessible label for screen readers.
/// Icon with accessibility label (supports both IconData and emoji/text).
class AccessibleIcon extends StatelessWidget {
  final dynamic icon; // Can be IconData, String (emoji), or Widget
  final String label;
  final Color? color;
  final double? size;
  final Widget? child;

  const AccessibleIcon({
    Key? key,
    this.icon,
    required this.label,
    this.color,
    this.size,
    this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Widget iconWidget;

    if (child != null) {
      iconWidget = child!;
    } else if (icon is IconData) {
      iconWidget = Icon(
        icon as IconData,
        color: color,
        size: size,
      );
    } else if (icon is String) {
      iconWidget = Text(
        icon as String,
        style: TextStyle(fontSize: size ?? 18),
      );
    } else {
      iconWidget = icon as Widget;
    }

    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: iconWidget,
      ),
    );
  }
}

/// Amount display with currency and accessibility.
class AccessibleAmount extends StatelessWidget {
  final double amount;
  final String? currencyCode;
  final String? label; // Custom semantic label
  final String? currency; // Alias for currencyCode
  final TextStyle? style;
  final Widget? child; // Optional custom child widget

  const AccessibleAmount({
    Key? key,
    required this.amount,
    this.currencyCode,
    this.currency, // Alias for currencyCode
    this.label, // Custom semantic label
    this.style,
    this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final code = currency ?? currencyCode ?? 'TZS';
    final formattedAmount = amount.toStringAsFixed(0);

    // Use custom label if provided, otherwise generate default
    final semanticLabel = label ?? '$formattedAmount $code';

    // Use child if provided, otherwise create default Text widget
    final displayWidget = child ??
        Text(
          formattedAmount,
          style: style,
        );

    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: displayWidget,
      ),
    );
  }
}
