import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/auth_custom_text_field.dart';
import 'account_type_screen.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
const LoginScreen({super.key});

@override
State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
bool _remember = false;

final _formKey = GlobalKey<FormState>();
final _emailController = TextEditingController();
final _passwordController = TextEditingController();

@override
void dispose() {
_emailController.dispose();
_passwordController.dispose();
super.dispose();
}

@override
Widget build(BuildContext context) {
// Media Query
final screenSize = MediaQuery.of(context).size;
final screenWidth = screenSize.width;
final screenHeight = screenSize.height;

final isSmallWidth = screenWidth < 360;
final isSmallHeight = screenHeight < 700;

final horizontalPadding = isSmallWidth ? 20.0 : 30.0;
final topPadding = isSmallHeight ? 30.0 : 80.0;

final logoHeight = isSmallHeight ? 100.0 : 152.0;
final logoWidth = isSmallWidth ? 130.0 : 175.59;

final itemSpacing = isSmallHeight ? 16.0 : 24.0;

return Scaffold(
body: Stack(
children: [
// Background
Positioned.fill(
child: Image.asset(
AppAssets.background,
fit: BoxFit.cover,
),
),

// Responsive content
SafeArea(
child: SingleChildScrollView(
padding: EdgeInsets.only(
top: topPadding,
left: horizontalPadding,
right: horizontalPadding,
bottom: 20,
),
child: Center(
child: ConstrainedBox(
constraints: const BoxConstraints(
maxWidth: 500,
),
child: Form(
key: _formKey,
autovalidateMode:
AutovalidateMode.onUserInteraction,
child: Column(
mainAxisSize: MainAxisSize.min,
spacing: itemSpacing,
children: [
// Logo
Image.asset(
AppAssets.logo,
height: logoHeight,
width: logoWidth,
fit: BoxFit.contain,
),

// Email / ID
CustomTextField(
label: 'Email / ID',
hintText: 'Enter Email or ID',
controller: _emailController,
keyboardType:
TextInputType.emailAddress,
textInputAction: TextInputAction.next,
validator: (value) {
if (value == null ||
value.trim().isEmpty) {
return 'Email or ID is required';
}

final input = value.trim();

if (input.contains('@')) {
return input.validateEmail;
}

// ID validation remains unchanged.
return null;
},
),

// Password
CustomTextField(
label: 'Password',
hintText: 'Enter Password',
controller: _passwordController,
isPassword: true,
textInputAction: TextInputAction.done,
validator: (value) =>
value.validatePassword(),
),

// Remember me / Forgot password
if (isSmallWidth)
Column(
crossAxisAlignment:
CrossAxisAlignment.stretch,
children: [
_rememberMeCheckbox(),
Align(
alignment:
Alignment.centerRight,
child: _forgotPassword(context),
),
],
)
else
Row(
mainAxisAlignment:
MainAxisAlignment.spaceBetween,
children: [
Flexible(
child: _rememberMeCheckbox(),
),
_forgotPassword(context),
],
),

// Login button
CustomButton(
label: 'Login',
onPressed: () {
if (_formKey.currentState!.validate()) {
final emailOrId =
_emailController.text.trim();
final password =
_passwordController.text;

// TODO: Call the login API here.
debugPrint(
'Validation successful: $emailOrId',
);
}
},
),

// Social login title
Text(
'Or Continue with',
style: AppTextStyles.bodySecondary,
),

// Social buttons
Row(
spacing: 12,
children: [
_socialButton(
label: 'Google',
iconPath: AppAssets.googleIcon,
),
_socialButton(
label: 'Apple',
iconPath: AppAssets.appleIcon,
),
],
),

SizedBox(
height: isSmallHeight ? 10 : 20,
),

// Sign up
Wrap(
alignment: WrapAlignment.center,
crossAxisAlignment:
WrapCrossAlignment.center,
spacing: 5,
children: [
Text(
"Don’t have an account?",
style: AppTextStyles.bodySecondary,
),
GestureDetector(
onTap: () {
Navigator.push(
context,
MaterialPageRoute(
builder: (_) =>
const AccountTypeScreen(),
),
);
},
child: Text(
'Sign up',
style: AppTextStyles.body,
),
),
],
),
],
),
),
),
),
),
),
],
),
);
}

// Remember me checkbox
Widget _rememberMeCheckbox() {
return InkWell(
onTap: () {
setState(() {
_remember = !_remember;
});
},
child: Row(
mainAxisSize: MainAxisSize.min,
children: [
Checkbox(
fillColor: WidgetStateProperty.resolveWith(
(states) {
if (states.contains(WidgetState.selected)) {
return AppColors.tealMid;
}

return AppColors.accentSoft;
},
),
value: _remember,
onChanged: (value) {
setState(() {
_remember = value ?? false;
});
},
),
Flexible(
child: Text(
'Remember me',
style: AppTextStyles.bodySecondary,
),
),
],
),
);
}

// Forgot password
Widget _forgotPassword(BuildContext context) {
return InkWell(
onTap: () => Navigator.push(
context,
MaterialPageRoute(
builder: (_) => const ForgotPasswordScreen(),
),
),
child: Text(
'Forgot password ?',
style: AppTextStyles.body,
),
);
}

// Social button
Widget _socialButton({
required String label,
required String iconPath,
VoidCallback? onPressed,
}) {
return Expanded(
child: OutlinedButton.icon(
onPressed: onPressed ?? () {},
icon: SvgPicture.asset(
iconPath,
width: 22,
height: 22,
),
label: Text(label),
style: OutlinedButton.styleFrom(
minimumSize: const Size.fromHeight(44),
backgroundColor: AppColors.background,
foregroundColor: AppColors.textSecondary,
side: BorderSide.none,
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(12),
),
),
),
);
}
}
