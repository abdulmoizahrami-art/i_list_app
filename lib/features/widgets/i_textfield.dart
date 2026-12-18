import 'package:ilist/ilist.dart';
import 'package:flutter/services.dart';

class ITextField extends StatelessWidget {
  const ITextField({
    super.key,
    this.hintText,
    this.controller,
    this.textAlign = TextAlign.start,
    this.keyboardType,
    this.inputFormatters,
    this.textInputAction,
    this.autofocus = false,
  });
  final String? hintText;
  final TextEditingController? controller;
  final TextAlign textAlign;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textColor =
        Theme.of(context).textTheme.bodyMedium?.color ?? Colors.black;

    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      textInputAction: textInputAction,
      autofocus: autofocus,
      textAlign: textAlign,
      style: TextStyle(color: textColor),
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderSide: BorderSide(color: textColor.withAlpha(20)),
          borderRadius: BorderRadius.all(Radius.circular(18)),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: textColor.withAlpha(30)),
          borderRadius: BorderRadius.all(Radius.circular(18)),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: colorScheme.primary),
          borderRadius: BorderRadius.all(Radius.circular(18)),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        hintText: hintText ?? '',
        hintStyle: TextStyle(color: textColor.withAlpha(110)),
        fillColor: colorScheme.surface.withAlpha(235),
        filled: true,
      ),
    );
  }
}
