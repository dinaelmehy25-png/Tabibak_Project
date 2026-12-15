import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:tabibak/features/patient/models/booking_%20result_model_demo/booking_doctor.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/skeleton_list.dart';
import '../models/doctor_directory_model.dart';
import '../cubit/doctor_directory_logic/doctor_directory_cubit.dart';
import '../cubit/doctor_directory_logic/doctor_directory_state.dart';
import 'patient_navigation.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/localization/locale_cubit.dart';

/// Text style from the shared font (AppTextStyles.fontAr).
TextStyle _text(double size,
        {bool bold = false,
        Color color = AppColors.textPrimary,
        double? height}) =>
    TextStyle(
      fontFamily: AppTextStyles.fontAr,
      fontSize: size,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      color: color,
      height: height,
    );

/// دليل الأطباء والعيادات
class DoctorsDirectoryScreen extends StatelessWidget {
  const DoctorsDirectoryScreen({super.key, this.initialSpecialty});

  /// تخصص مختار مسبقًا (من شبكة التخصصات في الرئيسية).
  final String? initialSpecialty;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = DoctorsDirectoryCubit();
        if (initialSpecialty != null) cubit.setSpecialty(initialSpecialty);
        return cubit..load();
      },
      child: const _DirectoryView(),
    );
  }
}

class _DirectoryView extends StatefulWidget {
  const _DirectoryView();

  @override
  State<_DirectoryView> createState() => _DirectoryViewState();
}

class _DirectoryViewState extends State<_DirectoryView> {
  final TextEditingController _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  DoctorsDirectoryCubit get _cubit => context.read<DoctorsDirectoryCubit>();

  // ── actions ──

  void _openDetails(DoctorModel d) => PatientNavigation.openDoctorProfile(d.id);

  /// Opens the booking page for this doctor.
  void _openBooking(DoctorModel d) =>
      PatientNavigation.openBooking(BookingDoctor.fromDirectory(d));

  Future<void> _pick<T>({
    required String title,
    required List<({T value, String label})> options,
    required T selected,
    required ValueChanged<T> onPick,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      barrierColor: AppColors.overlay,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints:
              BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * .7),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(24, 16, 12, 4),
                child: Row(
                  children: [
                    Expanded(child: Text(title, style: _text(22, bold: true))),
                    IconButton(
                      onPressed: () => Get.back(),
                      icon: const Icon(Icons.close,
                          color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.only(bottom: 12),
                  children: [
                    for (final o in options)
                      _SheetOption(
                        label: o.label,
                        selected: o.value == selected,
                        onTap: () {
                          Get.back();
                          onPick(o.value);
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _pickGovernorate(DoctorsDirectoryState s) => _pick<String?>(
        title: AppLocalizations.of(context)!.governorate,
        options: [
          (value: null, label: AppLocalizations.of(context)!.allGovernorates),
          for (final g in s.governorates) (value: g, label: LocaleCubit.dv(g)),
        ],
        selected: s.governorate,
        onPick: _cubit.setGovernorate,
      );

  void _pickSpecialty(DoctorsDirectoryState s) => _pick<String?>(
        title: AppLocalizations.of(context)!.specialty,
        options: [
          (value: null, label: AppLocalizations.of(context)!.allSpecialties),
          for (final x in s.specialties) (value: x, label: LocaleCubit.dv(x)),
        ],
        selected: s.specialty,
        onPick: _cubit.setSpecialty,
      );

  void _pickPrice(DoctorsDirectoryState s) => _pick<DirectoryPrice>(
        title: AppLocalizations.of(context)!.consultationFee,
        options: [
          for (final p in DirectoryPrice.values) (value: p, label: p.label),
        ],
        selected: s.price,
        onPick: _cubit.setPrice,
      );

  // ── build ──

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const RoundBackButton(),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                                AppLocalizations.of(context)!
                                    .doctorsAndClinicsDirectory,
                                style: _text(22,
                                    bold: true, color: AppColors.primary)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _SearchBox(
                        controller: _query,
                        onChanged: (v) {
                          setState(() {});
                          _cubit.search(v);
                        },
                        onClear: () {
                          _query.clear();
                          setState(() {});
                          _cubit.search('');
                        },
                      ),
                    ],
                  ),
                ),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _PinnedBar(
                  height: 68,
                  child: _FilterBar(
                    onGovernorate: _pickGovernorate,
                    onSpecialty: _pickSpecialty,
                    onPrice: _pickPrice,
                  ),
                ),
              ),
              BlocBuilder<DoctorsDirectoryCubit, DoctorsDirectoryState>(
                builder: _results,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _results(BuildContext context, DoctorsDirectoryState s) {
    if (s.status == DirectoryStatus.loading) {
      return const SliverFillRemaining(
          child: SkeletonList(count: 4, itemHeight: 220));
    }
    if (s.status == DirectoryStatus.error) {
      return SliverFillRemaining(
        child: ErrorState(
            message: s.errorMessage ??
                AppLocalizations.of(context)!.anUnexpectedErrorOccurred,
            onRetry: _cubit.load),
      );
    }

    final doctors = s.visible;
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      sliver: SliverList(
        delegate: SliverChildListDelegate([
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                      AppLocalizations.of(context)!
                          .foundDoctors(doctors.length),
                      style: _text(16, bold: true)),
                ),
              ],
            ),
          ),
          if (doctors.isEmpty)
            const _NoResults()
          else
            for (final d in doctors)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _DoctorCard(
                  doctor: d,
                  onDetails: () => _openDetails(d),
                  onBook: () => _openBooking(d),
                ),
              ),
        ]),
      ),
    );
  }
}

// ───────────────────────── Search ─────────────────────────

class _SearchBox extends StatelessWidget {
  const _SearchBox({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.fieldBorder),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, size: 24, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              cursorColor: AppColors.primary,
              style: _text(16),
              decoration: InputDecoration.collapsed(
                hintText:
                    AppLocalizations.of(context)!.searchByDoctorHospitalOr,
                hintStyle: _text(16, color: AppColors.textDisabled),
              ),
            ),
          ),
          if (controller.text.isNotEmpty)
            InkWell(
              onTap: onClear,
              child: const Icon(Icons.close,
                  size: 20, color: AppColors.textSecondary),
            ),
        ],
      ),
    );
  }
}

// ───────────────────────── Pinned filter bar ─────────────────────────

class _PinnedBar extends SliverPersistentHeaderDelegate {
  _PinnedBar({required this.height, required this.child});
  final double height;
  final Widget child;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
          BuildContext context, double shrinkOffset, bool overlapsContent) =>
      SizedBox.expand(child: child);

  @override
  bool shouldRebuild(covariant _PinnedBar oldDelegate) => false;
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.onGovernorate,
    required this.onSpecialty,
    required this.onPrice,
  });
  final ValueChanged<DoctorsDirectoryState> onGovernorate;
  final ValueChanged<DoctorsDirectoryState> onSpecialty;
  final ValueChanged<DoctorsDirectoryState> onPrice;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DoctorsDirectoryCubit, DoctorsDirectoryState>(
      builder: (context, s) {
        final chips = <Widget>[
          _FilterChip(
              emoji: '📍',
              label: AppLocalizations.of(context)!.governorate,
              active: s.governorate != null,
              onTap: () => onGovernorate(s)),
          _FilterChip(
              emoji: '🩺',
              label: AppLocalizations.of(context)!.specialty,
              active: s.specialty != null,
              onTap: () => onSpecialty(s)),
          _FilterChip(
              emoji: '💰',
              label: AppLocalizations.of(context)!.consultationFee,
              active: s.price != DirectoryPrice.all,
              onTap: () => onPrice(s)),
        ];
        return Container(
          color: AppColors.background,
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: chips.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (_, i) => chips[i],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.emoji,
    required this.label,
    required this.active,
    required this.onTap,
  });
  final String emoji;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = active ? Colors.white : AppColors.textPrimary;
    return Center(
      child: Material(
        color: active ? AppColors.primary : Colors.white,
        shape: StadiumBorder(
            side:
                BorderSide(color: AppColors.primary, width: active ? 1.5 : 1)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: SizedBox(
            height: 50,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(emoji, style: const TextStyle(fontSize: 18)),
                  const SizedBox(width: 6),
                  Text(label, style: _text(16, bold: true, color: fg)),
                  const SizedBox(width: 8),
                  Icon(Icons.keyboard_arrow_down, size: 20, color: fg),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SheetOption extends StatelessWidget {
  const _SheetOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textPrimary;
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.divider)),
        ),
        child: Row(
          children: [
            Expanded(child: Text(label, style: _text(17, color: color))),
            if (selected) Icon(Icons.check, size: 22, color: color),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── Doctor card ─────────────────────────

const _avatarShades = [
  AppColors.primary,
  AppColors.secondary,
  AppColors.accent,
  AppColors.tealMid,
];

class _DoctorCard extends StatelessWidget {
  const _DoctorCard({
    required this.doctor,
    required this.onDetails,
    required this.onBook,
  });
  final DoctorModel doctor;
  final VoidCallback onDetails;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final d = doctor;
    final km = d.distanceKm;

    return SectionCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Avatar(
                  initials: d.initials,
                  photoBytes: d.photoBytes,
                  color: _avatarShades[d.avatarShade % _avatarShades.length]),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(d.name, style: _text(20, bold: true, height: 1.4)),
                    const SizedBox(height: 4),
                    Text(LocaleCubit.dv(d.title),
                        style: _text(14,
                            color: AppColors.textSecondary, height: 1.5)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 4,
            children: [
              if (d.waitMinutes != null) ...[
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.schedule,
                        size: 18, color: AppColors.textPrimary),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                          AppLocalizations.of(context)!
                              .expectedWaitMinutes(d.waitMinutes!),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _text(14, color: AppColors.textSecondary)),
                    ),
                  ],
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              style: _text(14, color: AppColors.textSecondary),
              children: [
                TextSpan(text: '📍 ${LocaleCubit.dv(d.location)} '),
                if (km != null && km < 5)
                  TextSpan(
                      text: AppLocalizations.of(context)!.nearYou,
                      style: _text(14, bold: true, color: AppColors.primary)),
                if (km != null && km >= 5)
                  TextSpan(
                      text: AppLocalizations.of(context)!
                          .km(km.toStringAsFixed(km % 1 == 0 ? 0 : 1))),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.secondary),
            ),
            child: Text(AppLocalizations.of(context)!.feeEgp(d.price),
                style: _text(17, bold: true, color: AppColors.secondary)),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _CardButton(
                    label: AppLocalizations.of(context)!.details,
                    icon: Icons.person_outline,
                    outlined: true,
                    onPressed: onDetails),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _CardButton(
                    label: AppLocalizations.of(context)!.bookNow,
                    icon: Icons.calendar_today_outlined,
                    onPressed: onBook),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initials, required this.color, this.photoBytes});
  final String initials;
  final Color color;
  final Uint8List? photoBytes;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 80,
          height: 80,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(18),
            image: photoBytes == null
                ? null
                : DecorationImage(
                    image: MemoryImage(photoBytes!),
                    fit: BoxFit.cover,
                  ),
          ),
          child: photoBytes == null
              ? Text(initials,
                  style: _text(26, bold: true, color: Colors.white))
              : null,
        ),
        PositionedDirectional(
          bottom: -6,
          end: -6,
          child: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.5),
            ),
            child: const Icon(Icons.check, size: 16, color: Colors.white),
          ),
        ),
      ],
    );
  }
}

class _CardButton extends StatelessWidget {
  const _CardButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.outlined = false,
  });
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final color = outlined ? AppColors.primary : Colors.white;
    final content = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _text(16, bold: true, color: color)),
        ),
        const SizedBox(width: 8),
        Icon(icon, size: 20, color: color),
      ],
    );
    const size = Size(0, 55);
    const padding = EdgeInsets.symmetric(horizontal: 8);
    final shape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));

    return outlined
        ? OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              minimumSize: size,
              padding: padding,
              shape: shape,
              backgroundColor: Colors.white,
              side: const BorderSide(color: AppColors.primary),
            ),
            child: content,
          )
        : ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              minimumSize: size,
              padding: padding,
              shape: shape,
              backgroundColor: AppColors.primary,
              elevation: 0,
            ),
            child: content,
          );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults();

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: const EdgeInsets.all(32),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            const Text('🔍', style: TextStyle(fontSize: 36)),
            const SizedBox(height: 8),
            Text(AppLocalizations.of(context)!.noMatchingResultsTryChanging,
                textAlign: TextAlign.center,
                style: _text(14, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}
