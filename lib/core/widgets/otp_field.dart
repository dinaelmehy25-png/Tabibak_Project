import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';

/// 6-box code input (doctor invite code). Supports paste and backspace.
class OtpField extends StatefulWidget {
  const OtpField({
    super.key,
    this.length = 6,
    this.onChanged,
    this.onCompleted,
    this.hasError = false,
  });

  final int length;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;
  final bool hasError;

  @override
  State<OtpField> createState() => _OtpFieldState();
}

class _OtpFieldState extends State<OtpField> {
  late final List<TextEditingController> _c =
      List.generate(widget.length, (_) => TextEditingController());
  late final List<FocusNode> _f = List.generate(widget.length, (_) => FocusNode());

  String get _value => _c.map((e) => e.text).join();

  @override
  void dispose() {
    for (final c in _c) {
      c.dispose();
    }
    for (final f in _f) {
      f.dispose();
    }
    super.dispose();
  }

  void _onChanged(int i, String v) {
    final digits = v.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      _c[i].text = '';
    } else {
      // Typing one digit or pasting many: spread forward.
      for (var k = 0; k < digits.length && i + k < widget.length; k++) {
        _c[i + k].text = digits[k];
      }
      final next = (i + digits.length).clamp(0, widget.length - 1);
      _f[next].requestFocus();
    }
    widget.onChanged?.call(_value);
    if (_value.length == widget.length) widget.onCompleted?.call(_value);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(widget.length, (i) {
          return SizedBox(
            width: 48,
            child: Focus(
              onKeyEvent: (_, e) {
                if (e is KeyDownEvent &&
                    e.logicalKey == LogicalKeyboardKey.backspace &&
                    _c[i].text.isEmpty &&
                    i > 0) {
                  _c[i - 1].text = '';
                  _f[i - 1].requestFocus();
                  widget.onChanged?.call(_value);
                  return KeyEventResult.handled;
                }
                return KeyEventResult.ignored;
              },
              child: TextField(
                controller: _c[i],
                focusNode: _f[i],
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                autofillHints: i == 0 ? const [AutofillHints.oneTimeCode] : null,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                onChanged: (v) => _onChanged(i, v),
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  fillColor: _c[i].text.isNotEmpty
                      ? AppColors.primarySoft
                      : Colors.white,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                        color: widget.hasError
                            ? AppColors.error
                            : AppColors.fieldBorder,
                        width: 1.5),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
