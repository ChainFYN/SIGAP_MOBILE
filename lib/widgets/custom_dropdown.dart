import 'package:flutter/material.dart';

class StyledDropdownOption<T> {
  final T value;
  final String label;

  const StyledDropdownOption({required this.value, required this.label});
}

class DropdownStyleHelpers {
  DropdownStyleHelpers._();

  static Widget shadowContainer({
    required Widget child,
    bool isSelected = false,
    bool isEnabled = true,
    double borderRadius = 14,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: isEnabled
            ? [
                BoxShadow(
                  color: isSelected
                      ? const Color(0x1F2563EB)
                      : const Color(0x142563EB),
                  blurRadius: isSelected ? 14 : 12,
                  offset: Offset(0, isSelected ? 3 : 2),
                ),
              ]
            : const [],
      ),
      child: child,
    );
  }

  static Widget chevronIcon({
    bool isEnabled = true,
    bool isSelected = false,
    double iconSize = 18,
    double padding = 4,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: !isEnabled
            ? const Color(0xFFF1F5F9)
            : isSelected
            ? const Color(0xFFDBEAFE)
            : const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        Icons.keyboard_arrow_down_rounded,
        color: isEnabled ? const Color(0xFF2563EB) : const Color(0xFF94A3B8),
        size: iconSize,
      ),
    );
  }

  static Widget selectedText({
    required String text,
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w500,
  }) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: fontSize,
          color: const Color(0xFF0F172A),
          fontWeight: fontWeight,
        ),
      ),
    );
  }

  static Widget hintText({required String text, double fontSize = 13}) {
    return Text(
      text,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: fontSize, color: const Color(0xFF94A3B8)),
    );
  }

  static Widget menuItemContent({
    required String text,
    required bool isSelected,
    double fontSize = 13,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOut,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: isSelected ? const Color(0xFFEFF6FF) : Colors.transparent,
        border: isSelected
            ? Border.all(color: const Color(0x4D2563EB), width: 1.2)
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: fontSize,
                color: isSelected
                    ? const Color(0xFF2563EB)
                    : const Color(0xFF334155),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
          if (isSelected)
            const Icon(Icons.check_rounded, size: 16, color: Color(0xFF2563EB)),
        ],
      ),
    );
  }

  static InputDecoration inputDecoration({
    String? labelText,
    Widget? prefixIcon,
    EdgeInsetsGeometry contentPadding = const EdgeInsets.symmetric(
      horizontal: 14,
      vertical: 14,
    ),
    bool isEnabled = true,
    bool isSelected = false,
  }) {
    final radius = BorderRadius.circular(14);
    final normalBorder = BorderSide(
      color: isEnabled && isSelected
          ? const Color(0x662563EB)
          : const Color(0xFFE2E8F0),
    );

    return InputDecoration(
      labelText: labelText,
      prefixIcon: prefixIcon,
      filled: true,
      fillColor: isEnabled ? Colors.white : const Color(0xFFF8FAFC),
      border: OutlineInputBorder(
        borderRadius: radius,
        borderSide: normalBorder,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: normalBorder,
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: Color(0xFFE11D48)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: Color(0xFFE11D48), width: 1.5),
      ),
      contentPadding: contentPadding,
    );
  }
}

class StyledDropdownFormField<T> extends StatelessWidget {
  final Key? fieldKey;
  final T? value;
  final List<StyledDropdownOption<T>> options;
  final String hintText;
  final ValueChanged<T?>? onChanged;
  final String? Function(T?)? validator;
  final String? labelText;
  final Widget? prefixIcon;
  final EdgeInsetsGeometry contentPadding;
  final double fontSize;

  const StyledDropdownFormField({
    super.key,
    this.fieldKey,
    required this.value,
    required this.options,
    required this.hintText,
    required this.onChanged,
    this.validator,
    this.labelText,
    this.prefixIcon,
    this.contentPadding = const EdgeInsets.symmetric(
      horizontal: 14,
      vertical: 14,
    ),
    this.fontSize = 13,
  });

  @override
  Widget build(BuildContext context) {
    final bool isEnabled = onChanged != null;
    final bool isSelected = value != null;

    return DropdownStyleHelpers.shadowContainer(
      isEnabled: isEnabled,
      isSelected: isSelected,
      child: DropdownButtonFormField<T>(
        key: fieldKey,
        initialValue: value,
        isExpanded: true,
        borderRadius: BorderRadius.circular(14),
        dropdownColor: Colors.white,
        elevation: 6,
        menuMaxHeight: 300,
        validator: validator,
        decoration: DropdownStyleHelpers.inputDecoration(
          labelText: labelText,
          prefixIcon: prefixIcon,
          contentPadding: contentPadding,
          isEnabled: isEnabled,
          isSelected: isSelected,
        ),
        icon: DropdownStyleHelpers.chevronIcon(
          isEnabled: isEnabled,
          isSelected: isSelected,
        ),
        selectedItemBuilder: (context) {
          return options
              .map(
                (opt) => DropdownStyleHelpers.selectedText(
                  text: opt.label,
                  fontSize: fontSize,
                ),
              )
              .toList();
        },
        hint: DropdownStyleHelpers.hintText(text: hintText, fontSize: fontSize),
        items: options.map((opt) {
          return DropdownMenuItem<T>(
            value: opt.value,
            child: DropdownStyleHelpers.menuItemContent(
              text: opt.label,
              isSelected: opt.value == value,
              fontSize: fontSize,
            ),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }
}

class CustomDropdown extends StatelessWidget {
  final String title;
  final List<String> items;
  final String? value;
  final ValueChanged<String?>? onChanged; // null = dropdown nonaktif

  // Opsional, dipakai form pendaftaran
  final String? hint;
  final String? Function(String?)? validator;
  final IconData? icon;

  const CustomDropdown({
    super.key,
    required this.title,
    required this.items,
    this.value,
    this.onChanged,
    this.hint,
    this.validator,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return StyledDropdownFormField<String>(
      value: value,
      labelText: title,
      prefixIcon: icon == null
          ? null
          : Icon(icon, color: const Color(0xFF2563EB), size: 20),
      hintText: hint ?? title,
      validator: validator,
      onChanged: onChanged,
      options: items
          .map((item) => StyledDropdownOption(value: item, label: item))
          .toList(),
    );
  }
}
