import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/localization/locale_cubit.dart';

class LanguageSwitch extends StatelessWidget {
const LanguageSwitch({super.key});

@override
Widget build(BuildContext context) {
final isArabic = context.watch<LocaleCubit>().isArabic;
return Material(
color: Colors.transparent,
child: InkWell(
borderRadius: BorderRadius.circular(26),
onTap: () =>
context.read<LocaleCubit>().setLanguage(isArabic ? 'en' : 'ar'),
child: Container(
padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
decoration: BoxDecoration(
color: Colors.white,
borderRadius: BorderRadius.circular(26),
border: Border.all(color: AppColors.primary, width: 1.4),
boxShadow: const [
BoxShadow(
color: Color(0x1A000000),
blurRadius: 10,
offset: Offset(0, 3),
),
],
),
child: Row(
mainAxisSize: MainAxisSize.min,
children: [
const Icon(Icons.language, size: 22, color: AppColors.primary),
const SizedBox(width: 8),
Text(
isArabic ? 'عربي' : 'English',
style: const TextStyle(
color: AppColors.primary,
fontSize: 15,
fontWeight: FontWeight.bold,
fontFamily: 'Cairo',
),
),
],
),
),
),
);
}
}