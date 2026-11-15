import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/auth_custom_text_field.dart';
import 'account_type_screen.dart';

class RegisterScreen extends StatefulWidget {
const RegisterScreen({super.key, required this.role});

final AccountType role;

@override
State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
final _formKey = GlobalKey<FormState>();

final _nameController = TextEditingController();
final _emailController = TextEditingController();
final _ageController = TextEditingController();
final _passwordController = TextEditingController();
final _confirmController = TextEditingController();
final _passcodeController = TextEditingController();
final _licenseController = TextEditingController();
final _experienceController = TextEditingController();

String? _gender;
String? _specialty;
String? _degree;
PlatformFile? _card;

bool _agreed = false;
bool _showTermsError = false;
bool _showCardError = false;

static const _specialties = [
'Cardiology',
'Internal Medicine',
'Orthopedics',
'Pediatrics',
'Dentistry',
'Ophthalmology',
'Neurology',
'Obstetrics & Gynecology',
'Dermatology',
];

static const _degrees = [
'Consultant',
'Specialist',
'Resident',
'General Practitioner',
];

bool get _isAssistant => widget.role == AccountType.assistant;
bool get _isDoctor => widget.role == AccountType.doctor;

@override
void dispose() {
_nameController.dispose();
_emailController.dispose();
_ageController.dispose();
_passwordController.dispose();
_confirmController.dispose();
_passcodeController.dispose();
_licenseController.dispose();
_experienceController.dispose();
super.dispose();
}

void _submit() {
final formOk = _formKey.currentState!.validate();
final cardOk = !_isDoctor || _card != null;

setState(() {
_showTermsError = !_agreed;
_showCardError = !cardOk;
});

if (!formOk || !_agreed || !cardOk) return;

// TODO: Call AuthCubit.register(...) here.
debugPrint('Register OK as ${widget.role.name}');
}

Future<void> _pickCard() async {
final result = await FilePicker.platform.pickFiles(
type: FileType.custom,
allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
);

final file = result?.files.single;
if (file == null) return;

if (!mounted) return;

if (file.size > 5 * 1024 * 1024) {
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
content: Text('Choose a file under 5 MB'),
),
);
return;
}

setState(() {
_card = file;
_showCardError = false;
});
}

@override
Widget build(BuildContext context) {
final screenSize = MediaQuery.of(context).size;
final screenWidth = screenSize.width;
final screenHeight = screenSize.height;

final isSmallWidth = screenWidth < 360;
final isSmallHeight = screenHeight < 750;

final horizontalPadding = isSmallWidth ? 16.0 : 30.0;
final verticalPadding = isSmallHeight ? 12.0 : 20.0;
final itemSpacing = isSmallHeight ? 12.0 : 16.0;
final logoWidth = isSmallWidth ? 105.0 : 132.0;

return Scaffold(
body: AppBackground(
child: SafeArea(
child: SingleChildScrollView(
padding: EdgeInsets.symmetric(
horizontal: horizontalPadding,
vertical: verticalPadding,
),
child: Center(
child: ConstrainedBox(
constraints: const BoxConstraints(maxWidth: 500),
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
width: logoWidth,
fit: BoxFit.contain,
),

// Username
CustomTextField(
label: 'Username',
hintText: 'Enter Name',
controller: _nameController,
textInputAction: TextInputAction.next,
validator: (v) => v.validateRequired,
),

// Email
CustomTextField(
label: 'Email',
hintText: 'Enter Email',
controller: _emailController,
keyboardType: TextInputType.emailAddress,
textInputAction: TextInputAction.next,
validator: (v) =>
v.validateRequired ?? v.validateEmail,
),

// Age
CustomTextField(
label: 'Age',
hintText: 'Enter age',
controller: _ageController,
keyboardType: TextInputType.number,
textInputAction: TextInputAction.next,
maxLength: 3,
inputFormatters: [
FilteringTextInputFormatter.digitsOnly,
],
validator: (v) {
final n = int.tryParse((v ?? '').trim());

if (n == null || n < 18 || n > 100) {
return 'Enter a valid age';
}

return null;
},
),

// Gender
_selectField(
label: 'Gender',
hint: 'Enter Gender',
items: const ['Male', 'Female'],
value: _gender,
onSelected: (v) => setState(() => _gender = v),
errorMessage: 'Please select your gender',
),

// Doctor only
if (_isDoctor) ..._doctorFields(),

// Password
CustomTextField(
label: 'Password',
hintText: 'Enter Password',
controller: _passwordController,
isPassword: true,
textInputAction: TextInputAction.next,
validator: (v) => v.validatePassword(),
),

// Confirm password
CustomTextField(
label: 'Re-password',
hintText: 'Enter Re-password',
controller: _confirmController,
isPassword: true,
textInputAction: TextInputAction.done,
validator: (v) {
if (v.validateRequired != null) {
return v.validateRequired;
}

return v.validateMatches(
_passwordController.text,
'Passwords do not match',
);
},
),

// Assistant only
if (_isAssistant)
CustomTextField(
label: 'Passcode',
hintText: 'Enter Passcode',
controller: _passcodeController,
textInputAction: TextInputAction.done,
validator: (v) => v.validateRequired,
),

// Terms
_termsRow(),

// Sign up button
CustomButton(
label: 'Sign up',
onPressed: _submit,
),

// Social login
const Text(
'Or Continue with',
style: AppTextStyles.bodySecondary,
),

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

// Login link
Wrap(
alignment: WrapAlignment.center,
crossAxisAlignment: WrapCrossAlignment.center,
spacing: 5,
children: [
const Text(
'Already have an account?',
style: AppTextStyles.bodySecondary,
),
GestureDetector(
onTap: () {
Navigator.popUntil(
context,
(route) => route.isFirst,
);
},
child: const Text(
'Login',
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
),
);
}

// ---------------- Doctor fields ----------------

List<Widget> _doctorFields() {
return [
const Divider(color: AppColors.divider),
Align(
alignment: Alignment.centerLeft,
child: Text(
'Professional details',
style: AppTextStyles.h3.copyWith(
color: AppColors.accent,
),
),
),
_selectField(
label: 'Specialty',
hint: 'Select Specialty',
items: _specialties,
value: _specialty,
onSelected: (v) => setState(() => _specialty = v),
errorMessage: 'Please select your specialty',
),
_selectField(
label: 'Scientific Degree',
hint: 'Select Degree',
items: _degrees,
value: _degree,
onSelected: (v) => setState(() => _degree = v),
errorMessage: 'Please select your degree',
),
CustomTextField(
label: 'Syndicate License Number',
hintText: 'e.g. 129845',
controller: _licenseController,
textInputAction: TextInputAction.next,
validator: (v) {
final value = (v ?? '').trim();

if (value.isEmpty) {
return 'Please enter your license number';
}

if (!RegExp(r'^[A-Za-z0-9\-/#]{4,}$').hasMatch(value)) {
return 'Enter a valid license number';
}

return null;
},
),
CustomTextField(
label: 'Years of Experience',
hintText: 'Enter years',
controller: _experienceController,
keyboardType: TextInputType.number,
textInputAction: TextInputAction.next,
maxLength: 2,
inputFormatters: [
FilteringTextInputFormatter.digitsOnly,
],
validator: (v) {
final n = int.tryParse((v ?? '').trim());

if (n == null || n < 0 || n > 60) {
return 'Enter a valid number';
}

return null;
},
),
_cardUpload(),
const Text(
'Doctor accounts are reviewed before activation. We check your '
'license number and syndicate card, usually within 24 hours.',
style: AppTextStyles.caption,
),
];
}

Widget _cardUpload() {
return Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
const Text(
'Syndicate Card',
style: TextStyle(
fontSize: 15,
fontWeight: FontWeight.w600,
color: AppColors.textSecondary,
),
),
const SizedBox(height: 6),
Container(
padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
decoration: BoxDecoration(
borderRadius: BorderRadius.circular(12),
border: Border.all(
color: _showCardError
? AppColors.error
    : AppColors.fieldBorder,
),
),
child: Row(
children: [
Expanded(
child: Text(
_card?.name ??
'No file chosen (photo or PDF, max 5 MB)',
maxLines: 1,
overflow: TextOverflow.ellipsis,
style: TextStyle(
fontSize: 14,
color: _card == null
? AppColors.textDisabled
    : AppColors.textPrimary,
),
),
),
OutlinedButton(
onPressed: _pickCard,
style: OutlinedButton.styleFrom(
foregroundColor: AppColors.primary,
side: const BorderSide(
color: AppColors.primary,
),
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(9),
),
),
child: const Text('Upload'),
),
],
),
),
if (_showCardError)
Padding(
padding: const EdgeInsets.only(top: 6, left: 12),
child: Text(
'Please upload your syndicate card',
style: AppTextStyles.caption.copyWith(
color: AppColors.error,
),
),
),
],
);
}

// ---------------- Select field ----------------

OutlineInputBorder _border(
Color color, [
double width = 1,
]) {
return OutlineInputBorder(
borderRadius: BorderRadius.circular(12),
borderSide: BorderSide(
color: color,
width: width,
),
);
}

Widget _selectField({
required String label,
required String hint,
required List<String> items,
required String? value,
required ValueChanged<String> onSelected,
required String errorMessage,
}) {
return FormField<String>(
initialValue: value,
autovalidateMode: AutovalidateMode.onUserInteraction,
validator: (_) => value == null ? errorMessage : null,
builder: (state) {
return Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
label,
style: const TextStyle(
fontSize: 15,
fontWeight: FontWeight.w600,
color: AppColors.textSecondary,
),
),
const SizedBox(height: 6),
LayoutBuilder(
builder: (context, constraints) {
return PopupMenuButton<String>(
offset: const Offset(0, 56),
constraints: BoxConstraints.tightFor(
width: constraints.maxWidth,
),
menuPadding: EdgeInsets.zero,
color: Colors.white,
surfaceTintColor: Colors.transparent,
elevation: 1,
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(4),
side: const BorderSide(
color: AppColors.fieldBorder,
),
),
onSelected: (v) {
onSelected(v);
state.didChange(v);
},
itemBuilder: (_) => items.map((item) {
final selected = value == item;

return PopupMenuItem<String>(
value: item,
height: 40,
child: Text(
item,
style: TextStyle(
fontSize: 16,
color: selected
? AppColors.textPrimary
    : AppColors.textSecondary,
),
),
);
}).toList(),
child: InputDecorator(
decoration: InputDecoration(
isDense: true,
contentPadding: const EdgeInsets.symmetric(
horizontal: 14,
vertical: 14,
),
errorText: state.errorText,
suffixIcon: const Icon(
Icons.arrow_drop_down,
color: AppColors.textSecondary,
),
border: _border(AppColors.fieldBorder),
enabledBorder: _border(AppColors.fieldBorder),
errorBorder: _border(AppColors.error),
),
child: Text(
value ?? hint,
style: TextStyle(
fontSize: 16,
color: value == null
? AppColors.textDisabled
    : AppColors.textPrimary,
),
),
),
);
},
),
],
);
},
);
}

// ---------------- Terms ----------------

Widget _termsRow() {
return Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Wrap(
crossAxisAlignment: WrapCrossAlignment.center,
children: [
Checkbox(
fillColor: WidgetStateProperty.resolveWith(
(states) => states.contains(WidgetState.selected)
? AppColors.tealMid
    : AppColors.accentSoft,
),
value: _agreed,
onChanged: (value) {
setState(() {
_agreed = value ?? false;
_showTermsError = false;
});
},
),
const Text(
'Agree with ',
style: AppTextStyles.bodySecondary,
),
GestureDetector(
onTap: () {
// TODO: Open Terms & conditions.
},
child: Text(
'Terms & conditions',
style: AppTextStyles.body.copyWith(
color: AppColors.primary,
fontWeight: FontWeight.w600,
decoration: TextDecoration.underline,
),
),
),
],
),
if (_showTermsError)
Padding(
padding: const EdgeInsets.only(left: 12),
child: Text(
'Please accept the terms and conditions',
style: AppTextStyles.caption.copyWith(
color: AppColors.error,
),
),
),
],
);
}

// ---------------- Social button ----------------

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
