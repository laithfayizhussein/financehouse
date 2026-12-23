import 'package:financehouse/application/style/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// 52-high field: label above, border turns blue with a glow on focus and
/// red on error; helper text and counter below.
class AppTextField extends StatefulWidget {
  final String label;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final String? hint;
  final Widget? prefix;
  final String? helper;
  final String? error;
  final String? counter;
  final bool counterIsError;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;
  final bool autofocus;
  final bool enabled;
  final TextDirection? textDirection;
  final ValueChanged<String>? onSubmitted;

  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.onChanged,
    this.hint,
    this.prefix,
    this.helper,
    this.error,
    this.counter,
    this.counterIsError = false,
    this.keyboardType,
    this.inputFormatters,
    this.textInputAction,
    this.autofocus = false,
    this.enabled = true,
    this.textDirection,
    this.onSubmitted,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hasError = widget.error != null;
    final focused = _focus.hasFocus;
    final borderColor = hasError ? c.error : (focused ? c.primary : c.line);
    final helperText = widget.error ?? widget.helper;

    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.label,
            style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700, color: c.navy),
          ),
          6.verticalSpace,
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            height: 52,
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: borderColor, width: 1.5),
              boxShadow: focused && !hasError ? [BoxShadow(color: c.primary.withAlpha(30), spreadRadius: 4)] : null,
            ),
            child: Row(
              children: [
                if (widget.prefix != null) ...[
                  widget.prefix!,
                  Container(
                    width: 1,
                    height: 24,
                    color: c.line,
                    margin: EdgeInsetsDirectional.only(start: 10.w, end: 10.w),
                  ),
                ],
                Expanded(
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _focus,
                    onChanged: widget.onChanged,
                    onSubmitted: widget.onSubmitted,
                    enabled: widget.enabled,
                    autofocus: widget.autofocus,
                    keyboardType: widget.keyboardType,
                    inputFormatters: widget.inputFormatters,
                    textInputAction: widget.textInputAction,
                    textDirection: widget.textDirection,
                    style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w600, color: c.ink),
                    decoration: InputDecoration(
                      isCollapsed: true,
                      border: InputBorder.none,
                      hintText: widget.hint,
                      hintStyle: TextStyle(color: c.placeholder, fontWeight: FontWeight.w500),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (helperText != null || widget.counter != null)
            Padding(
              padding: EdgeInsets.only(top: 6.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      helperText ?? '',
                      style: TextStyle(fontSize: 11.sp, color: hasError ? c.error : c.muted),
                    ),
                  ),
                  if (widget.counter != null)
                    Text(
                      widget.counter!,
                      textDirection: TextDirection.ltr,
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: widget.counterIsError ? c.error : c.muted,
                        fontWeight: widget.counterIsError ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
