import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/custom_button.dart';
import 'new_password_screen.dart';

class VerifyCodeScreen extends StatefulWidget {
  const VerifyCodeScreen({super.key, required this.contact});

  /// الإيميل أو الموبايل اللي اتبعت له الكود
  final String contact;

  @override
  State<VerifyCodeScreen> createState() => _VerifyCodeScreenState();
}

class _VerifyCodeScreenState extends State<VerifyCodeScreen> {
  static const _length = 6;
  static const _resendSeconds = 30;

  final _controllers =
  List.generate(_length, (_) => TextEditingController());
  final _nodes = List.generate(_length, (_) => FocusNode());

  Timer? _timer;
  int _seconds = _resendSeconds;
  String? _error;

  @override
  void initState() {
    super.initState();
    _startTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _nodes.first.requestFocus();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _seconds = _resendSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_seconds <= 1) {
        t.cancel();
        setState(() => _seconds = 0);
      } else {
        setState(() => _seconds--);
      }
    });
  }

  String get _timeText =>
      '${_seconds ~/ 60}:${(_seconds % 60).toString().padLeft(2, '0')}';

  String _mask(String value) {
    final s = value.trim();
    if (s.contains('@')) {
      final at = s.indexOf('@');
      final name = s.substring(0, at);
      final shown = name.length <= 2 ? name.substring(0, 1) : name.substring(0, 2);
      return '$shown●●●${s.substring(at)}';
    }
    if (s.length <= 5) return s;
    return '${s.substring(0, 3)}●●●●${s.substring(s.length - 2)}';
  }

  void _onChanged(int i, String value) {
    setState(() => _error = null);

    // لصق كود كامل
    if (value.length > 1) {
      final digits = value.replaceAll(RegExp(r'\D'), '');
      var k = 0;
      for (; k < digits.length && i + k < _length; k++) {
        _controllers[i + k].text = digits[k];
      }
      if (i + k < _length) {
        _nodes[i + k].requestFocus();
      } else {
        _nodes[_length - 1].unfocus();
      }
      return;
    }

    if (value.isNotEmpty) {
      if (i < _length - 1) {
        _nodes[i + 1].requestFocus();
      } else {
        _nodes[i].unfocus();
      }
    }
  }

  KeyEventResult _onKey(int i, KeyEvent event) {
    // Backspace على خانة فاضية: ارجع للي قبلها وامسحها
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        _controllers[i].text.isEmpty &&
        i > 0) {
      _controllers[i - 1].clear();
      _nodes[i - 1].requestFocus();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _verify() {
    final code = _controllers.map((c) => c.text).join();

    if (code.length != _length) {
      setState(() {
        _error = 'Enter the 6-digit code';
      });
      return;
    }

    // TODO: Verify the code using AuthCubit first.

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const NewPasswordScreen(),
      ),
    );
  }

  void _resend() {
    for (final c in _controllers) {
      c.clear();
    }
    _nodes.first.requestFocus();
    setState(() {
      _error = null;
      _startTimer();
    });

    // TODO: Call AuthCubit.forgotPassword(widget.contact) again.
  }

  OutlineInputBorder _border(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  Widget _codeBox(int i) {
    return Flexible(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 52),
        child: SizedBox(
          height: 56,
          child: Focus(
            onKeyEvent: (_, event) => _onKey(i, event),
            child: TextField(
              controller: _controllers[i],
              focusNode: _nodes[i],
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              cursorColor: AppColors.primary,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              onChanged: (v) => _onChanged(i, v),
              decoration: InputDecoration(
                counterText: '',
                contentPadding: EdgeInsets.zero,
                border: _border(AppColors.fieldBorder),
                enabledBorder: _border(AppColors.fieldBorder),
                focusedBorder: _border(AppColors.primary, 1.5),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isSmallWidth = MediaQuery.of(context).size.width < 360;
    final horizontalPadding = isSmallWidth ? 20.0 : 32.0;

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Back button
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: InkWell(
                    onTap: () => Navigator.pop(context),
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary),
                      ),
                      child: const Icon(
                        Icons.arrow_back,
                        size: 20,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ),

              // Content (scrollable)
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: 8,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Column(
                        spacing: 16,
                        children: [
                          // Logo
                          Image.asset(
                            AppAssets.logo,
                            height: 120,
                            fit: BoxFit.contain,
                          ),

                          // Mail icon
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.iconDisc,
                              border: Border.all(color: AppColors.primary),
                            ),
                            child: const Icon(
                              Icons.mail_outline,
                              size: 32,
                              color: AppColors.secondary,
                            ),
                          ),

                          // Title
                          Text(
                            'Verify Code',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.h1.copyWith(
                              color: AppColors.primary,
                            ),
                          ),

                          // Description
                          Text.rich(
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodySecondary,
                            TextSpan(
                              children: [
                                const TextSpan(
                                  text: 'We sent a 6-digit code to ',
                                ),
                                TextSpan(
                                  text: _mask(widget.contact),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const TextSpan(text: '. Enter it below.'),
                              ],
                            ),
                          ),

                          const SizedBox(height: 8),

                          // 6 boxes
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            spacing: 8,
                            children: List.generate(_length, _codeBox),
                          ),

                          if (_error != null)
                            Text(
                              _error!,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.error,
                              ),
                            ),

                          const SizedBox(height: 8),

                          // Verify
                          CustomButton(label: 'Verify', onPressed: _verify),

                          // Resend
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 4,
                            children: [
                              const Text(
                                "Didn't get it?",
                                style: AppTextStyles.bodySecondary,
                              ),
                              GestureDetector(
                                onTap: _seconds == 0 ? _resend : null,
                                child: Text(
                                  'Resend code',
                                  style: AppTextStyles.bodySecondary.copyWith(
                                    color: _seconds == 0
                                        ? AppColors.primary
                                        : AppColors.badgeBorder,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              if (_seconds > 0)
                                Text(_timeText, style: AppTextStyles.body),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Use a different email / phone (pinned to the bottom)
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Text(
                    'Use a different email / phone',
                    style: AppTextStyles.bodySecondary.copyWith(
                      color: AppColors.accent,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}