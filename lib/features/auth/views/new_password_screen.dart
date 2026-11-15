import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/auth_custom_text_field.dart';
import '../../../core/widgets/custom_button.dart';

class NewPasswordScreen extends StatefulWidget {
const NewPasswordScreen({super.key});

@override
State<NewPasswordScreen> createState() =>
_NewPasswordScreenState();
}

class _NewPasswordScreenState extends State<NewPasswordScreen> {
final _formKey = GlobalKey<FormState>();
final _passController = TextEditingController();
final _confirmController = TextEditingController();

bool _done = false;

@override
void dispose() {
_passController.dispose();
_confirmController.dispose();
super.dispose();
}

// Password rules
bool _hasLen(String v) => v.length >= 8;

bool _hasNum(String v) => RegExp(r'\d').hasMatch(v);

bool _hasCase(String v) =>
RegExp(r'[a-z]').hasMatch(v) &&
RegExp(r'[A-Z]').hasMatch(v);

bool _isStrong(String v) =>
_hasLen(v) && _hasNum(v) && _hasCase(v);

// Password strength score: 0..4
int get _score {
final v = _passController.text;

if (v.isEmpty) return 0;

final n = [
_hasLen(v),
_hasNum(v),
_hasCase(v),
].where((e) => e).length;

final s = n + (v.length >= 12 ? 1 : 0);

return s.clamp(1, 4);
}

// Same color as the button
Color get _meterColor => AppColors.primary;

// Validate new password using the extension
String? _validatePassword(String? v) {
if (v == null || v.isEmpty) {
return 'Please enter a new password';
}

if (!_isStrong(v)) {
return 'Password doesn’t meet the requirements below';
}

return v.validatePassword();
}

// Validate confirmation using the extension
String? _validateConfirm(String? v) {
if (v == null || v.isEmpty) {
return 'Please confirm your password';
}

return v.validateMatches(
_passController.text,
'Passwords don’t match',
);
}

void _submit() {
if (!_formKey.currentState!.validate()) return;

// TODO: Call AuthCubit.resetPassword(
//   newPassword: _passController.text,
// );

setState(() => _done = true);
}

void _backToLogin() {
Navigator.popUntil(context, (route) => route.isFirst);
}

@override
Widget build(BuildContext context) {
final isSmallWidth =
MediaQuery.of(context).size.width < 360;

final horizontalPadding = isSmallWidth ? 20.0 : 32.0;

return Scaffold(
body: AppBackground(
child: SafeArea(
child: Column(
children: [
// Back button
SizedBox(
height: 64,
child: _done
? null
    : Align(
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
border: Border.all(
color: AppColors.primary,
),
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
),

// Scrollable content
Expanded(
child: SingleChildScrollView(
padding: EdgeInsets.symmetric(
horizontal: horizontalPadding,
vertical: 8,
),
child: Center(
child: ConstrainedBox(
constraints:
const BoxConstraints(maxWidth: 420),
child: _done ? _successView() : _formView(),
),
),
),
),

// Bottom button
Padding(
padding: EdgeInsets.fromLTRB(
horizontalPadding,
8,
horizontalPadding,
20,
),
child: Center(
child: ConstrainedBox(
constraints:
const BoxConstraints(maxWidth: 420),
child: CustomButton(
label:
_done ? 'Back to Login' : 'Reset Password',
onPressed: _done ? _backToLogin : _submit,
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

// Form view
Widget _formView() {
final value = _passController.text;

return Form(
key: _formKey,
autovalidateMode: AutovalidateMode.onUserInteraction,
child: Column(
spacing: 16,
children: [
Image.asset(
AppAssets.logo,
height: 120,
fit: BoxFit.contain,
),

// Steps: 3 of 3
const Row(
mainAxisAlignment: MainAxisAlignment.center,
spacing: 6,
children: [
_StepDot(width: 8, faded: true),
_StepDot(width: 8, faded: true),
_StepDot(width: 28),
],
),

// Key icon
Container(
width: 72,
height: 72,
decoration: BoxDecoration(
shape: BoxShape.circle,
color: AppColors.iconDisc,
border: Border.all(color: AppColors.primary),
),
child: const Icon(
Icons.vpn_key_outlined,
size: 32,
color: AppColors.secondary,
),
),

Text(
'New Password',
textAlign: TextAlign.center,
style: AppTextStyles.h1.copyWith(
color: AppColors.primary,
),
),

const Text(
'Create a strong password you haven’t used before.',
textAlign: TextAlign.center,
style: AppTextStyles.bodySecondary,
),

// New password
CustomTextField(
label: 'New Password',
hintText: 'Enter New Password',
controller: _passController,
isPassword: true,
textInputAction: TextInputAction.next,
onChanged: (_) {
setState(() {});

// Revalidate confirmation when password changes.
_formKey.currentState?.validate();
},
validator: _validatePassword,
),

// Password strength progress
Row(
spacing: 5,
children: List.generate(4, (i) {
return Expanded(
child: AnimatedContainer(
duration: const Duration(milliseconds: 200),
height: 4,
decoration: BoxDecoration(
color: i < _score
? _meterColor
    : AppColors.divider,
borderRadius: BorderRadius.circular(99),
),
),
);
}),
),

// Password rules
Column(
spacing: 6,
children: [
_Rule(
label: 'At least 8 characters',
ok: _hasLen(value),
),
_Rule(
label: 'Contains a number',
ok: _hasNum(value),
),
_Rule(
label: 'Upper & lower case letters',
ok: _hasCase(value),
),
],
),

// Confirm password
CustomTextField(
label: 'Confirm Password',
hintText: 'Re-enter Password',
controller: _confirmController,
isPassword: true,
textInputAction: TextInputAction.done,
onSubmitted: (_) => _submit(),
validator: _validateConfirm,
),
],
),
);
}

// Success view
Widget _successView() {
return Column(
spacing: 16,
children: [
const SizedBox(height: 32),
Container(
padding: const EdgeInsets.all(12),
decoration: BoxDecoration(
shape: BoxShape.circle,
border: Border.all(color: AppColors.badgeBorder),
),
child: Container(
width: 96,
height: 96,
decoration: BoxDecoration(
shape: BoxShape.circle,
color: AppColors.iconDisc,
border: Border.all(color: AppColors.primary),
),
child: const Icon(
Icons.check,
size: 46,
color: AppColors.primary,
),
),
),
const SizedBox(height: 8),
Text(
'Password Updated',
textAlign: TextAlign.center,
style: AppTextStyles.h1.copyWith(
color: AppColors.primary,
),
),
const Text(
'Your password was changed successfully. '
'You can now log in with your new password.',
textAlign: TextAlign.center,
style: AppTextStyles.bodySecondary,
),
],
);
}
}

// Small widgets
class _StepDot extends StatelessWidget {
const _StepDot({
required this.width,
this.faded = false,
});

final double width;
final bool faded;

@override
Widget build(BuildContext context) {
return Container(
width: width,
height: 6,
decoration: BoxDecoration(
color: AppColors.primary.withValues(
alpha: faded ? 0.45 : 1,
),
borderRadius: BorderRadius.circular(99),
),
);
}
}

class _Rule extends StatelessWidget {
const _Rule({
required this.label,
required this.ok,
});

final String label;
final bool ok;

@override
Widget build(BuildContext context) {
return Row(
spacing: 8,
children: [
AnimatedContainer(
duration: const Duration(milliseconds: 150),
width: 16,
height: 16,
decoration: BoxDecoration(
shape: BoxShape.circle,
color: ok ? AppColors.primary : Colors.white,
border: Border.all(
color: ok
? AppColors.primary
    : AppColors.fieldBorder,
width: 1.3,
),
),
child: ok
? const Icon(
Icons.check,
size: 11,
color: Colors.white,
)
    : null,
),
Text(
label,
style: AppTextStyles.bodySecondary.copyWith(
fontSize: 14.5,
color: ok
? AppColors.accent
    : AppColors.textSecondary,
),
),
],
);
}
}
