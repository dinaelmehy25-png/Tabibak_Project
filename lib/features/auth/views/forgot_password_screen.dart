import 'package:flutter/material.dart';
import 'package:tabibak/features/auth/views/verify_doctor_code_screen.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/auth_custom_text_field.dart';
import '../../../core/widgets/custom_button.dart';
class ForgotPasswordScreen extends StatefulWidget {
const ForgotPasswordScreen({super.key});

@override
State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
final _formKey = GlobalKey<FormState>();
final _controller = TextEditingController();

@override
void dispose() {
_controller.dispose();
super.dispose();
}

String? _validate(String? v) {
if (v.validateRequired != null) {
return 'Please enter your email or phone';
}

final input = v!.trim();

if (input.contains('@')) {
return input.validateEmail == null
? null
    : 'Enter a valid email address';
}

// موبايل مصري: 01012345678 أو 1012345678
if (!RegExp(r'^0?1\d{9}$').hasMatch(input)) {
return 'Enter a valid phone number';
}

return null;
}

void _sendCode() {
if (!_formKey.currentState!.validate()) return;

// TODO: Call AuthCubit.forgotPassword(_controller.text.trim()) here.
Navigator.push(
context,
MaterialPageRoute(
builder: (_) => VerifyCodeScreen(
contact: _controller.text.trim(),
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
child: Form(
key: _formKey,
autovalidateMode:
AutovalidateMode.onUserInteraction,
child: Column(
spacing: 16,
children: [
// Logo
Image.asset(
AppAssets.logo,
height: 120,
fit: BoxFit.contain,
),

// Progress dots (step 1 of 3)
const Row(
mainAxisAlignment: MainAxisAlignment.center,
spacing: 6,
children: [
_Dot(active: true),
_Dot(),
_Dot(),
],
),

// Lock icon
Container(
width: 72,
height: 72,
decoration: BoxDecoration(
shape: BoxShape.circle,
color: AppColors.iconDisc,
border: Border.all(
color: AppColors.primary,
),
),
child: const Icon(
Icons.lock_outline,
size: 32,
color: AppColors.secondary,
),
),

// Title
Text(
'Forgot Password?',
textAlign: TextAlign.center,
style: AppTextStyles.h1.copyWith(
color: AppColors.primary,
),
),

// Description
const Text(
"Don't worry. Enter the email or phone number "
"linked to your account and we'll send you a "
"verification code.",
textAlign: TextAlign.center,
style: AppTextStyles.bodySecondary,
),

// Email / Phone
CustomTextField(
label: 'Email / Phone',
hintText: 'Enter Email or Phone',
controller: _controller,
keyboardType: TextInputType.emailAddress,
textInputAction: TextInputAction.done,
onSubmitted: (_) => _sendCode(),
validator: _validate,
),
],
),
),
),
),
),
),

// Send Code + Back to Login (pinned to the bottom)
Padding(
padding: EdgeInsets.fromLTRB(
horizontalPadding,
8,
horizontalPadding,
20,
),
child: Center(
child: ConstrainedBox(
constraints: const BoxConstraints(maxWidth: 420),
child: Column(
mainAxisSize: MainAxisSize.min,
spacing: 16,
children: [
CustomButton(
label: 'Send Code',
onPressed: _sendCode,
),
Wrap(
alignment: WrapAlignment.center,
crossAxisAlignment: WrapCrossAlignment.center,
children: [
const Text(
'Remembered it? ',
style: AppTextStyles.bodySecondary,
),
GestureDetector(
onTap: () => Navigator.pop(context),
child: Text(
'Back to Login',
style: AppTextStyles.bodySecondary.copyWith(
color: AppColors.primary,
decoration: TextDecoration.underline,
),
),
),
],
),
],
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

class _Dot extends StatelessWidget {
const _Dot({this.active = false});

final bool active;

@override
Widget build(BuildContext context) {
return Container(
width: active ? 28 : 8,
height: 6,
decoration: BoxDecoration(
color: active ? AppColors.primary : AppColors.divider,
borderRadius: BorderRadius.circular(99),
),
);
}
}
