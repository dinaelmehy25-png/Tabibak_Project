import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tabibak/features/patient/models/booking_%20result_model_demo/booking_doctor.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../cubit/patient_home_logic/patient_home_cubit.dart';
import '../cubit/patient_home_logic/patient_home_state.dart';
import '../models/doctor_directory_model.dart';
import 'patient_navigation.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/localization/locale_cubit.dart';

/// Text style from the shared font (AppTextStyles.fontAr).
TextStyle _text(double size,
        {bool bold = false, Color color = AppColors.textPrimary}) =>
    TextStyle(
      fontFamily: AppTextStyles.fontAr,
      fontSize: size,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      color: color,
    );

/// الرئيسية
///
/// الكيوبت بيتعمل جوه الشاشة نفسها (مش من برّه) عشان تشتغل من أي نقطة
/// دخول: ملف تشغيل بيفتحها مباشرة، أو user_role، أو تبويبات النافيجيشن.
class PatientHomeScreen extends StatelessWidget {
  const PatientHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PatientHomeCubit()..loadHome(),
      child: const _PatientHomeView(),
    );
  }
}

class _PatientHomeView extends StatelessWidget {
  const _PatientHomeView();

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: Directionality.of(context),
      child: Scaffold(
        body: AppBackground(
          child: SafeArea(
            bottom: false,
            child: BlocBuilder<PatientHomeCubit, PatientHomeState>(
              builder: (context, state) {
                if (state.status == PatientHomeStatus.initial ||
                    state.status == PatientHomeStatus.loading) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }
                if (state.status == PatientHomeStatus.error) {
                  return _ErrorView(message: state.errorMessage);
                }
                return _HomeContent(state: state);
              },
            ),
          ),
        ),
        bottomNavigationBar: const PatientBottomNav(currentIndex: 0),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({this.message});
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message ?? AppLocalizations.of(context)!.anErrorOccurred,
              style: _text(15, color: AppColors.error)),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => context.read<PatientHomeCubit>().loadHome(),
            child: Text(AppLocalizations.of(context)!.retry),
          ),
        ],
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.state});
  final PatientHomeState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PatientHomeCubit>();
    final filtering = state.searchQuery.trim().isNotEmpty;
    // Top 3 by rating; all matches while searching / filtering.
    final doctors =
        filtering ? cubit.topRatedDoctors : cubit.topRatedDoctors.take(3);

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        _Header(
          name: state.patientName,
          photoPath: state.patientPhotoPath,
          unread: state.unreadNotifications,
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _SearchRow(onChanged: cubit.searchDoctors),
        ),
        const SizedBox(height: 20),
        const _Banners(),
        const SizedBox(height: 24),
        _SectionTitle(
          title: AppLocalizations.of(context)!.medicalSpecialties,
          onSeeAll: PatientNavigation.openDoctorsDirectory,
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: LayoutBuilder(builder: (context, box) {
            // عمودين على الفونات الضيقة جدًا، وتلاتة على الباقي.
            final cols = box.maxWidth < 340 ? 2 : 3;
            return GridView.count(
              crossAxisCount: cols,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: .95,
              children: [
                for (final s in state.specialties)
                  _SpecialtyTile(
                    emoji: s.icon,
                    name: LocaleCubit.dv(s.name),
                    // الضغط على تخصص بيفتح دليل الأطباء مفلتر بالتخصص ده.
                    onTap: () => PatientNavigation.openDoctorsDirectory(
                        specialty: s.name),
                  ),
              ],
            );
          }),
        ),
        const SizedBox(height: 24),
        _SectionTitle(
          title: AppLocalizations.of(context)!.topRatedDoctors,
          onSeeAll: PatientNavigation.openDoctorsDirectory,
        ),
        const SizedBox(height: 12),
        if (doctors.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Text(AppLocalizations.of(context)!.noMatchingDoctors,
                  style: _text(15, color: AppColors.textSecondary)),
            ),
          )
        else
          for (final doctor in doctors)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: _DoctorCard(
                doctor: doctor,
                onOpen: () => PatientNavigation.openDoctorProfile(doctor.id),
                onBook: () => PatientNavigation.openBooking(
                    BookingDoctor.fromDirectory(doctor)),
              ),
            ),
      ],
    );
  }
}

// ───────────────────────── Header ─────────────────────────

class _Header extends StatelessWidget {
  const _Header({this.name, this.photoPath, this.unread = 0});
  final String? name;
  final String? photoPath;

  /// عدد الإشعارات غير المقروءة على الجرس (0 = مفيش بادج).
  final int unread;

  @override
  Widget build(BuildContext context) {
    final fullName = name?.trim() ?? '';
    final firstName = fullName.isEmpty ? '' : fullName.split(' ').first;
    final initial = fullName.isEmpty ? '' : fullName.substring(0, 1);
    final hasPhoto = photoPath != null && File(photoPath!).existsSync();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: [
          Stack(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [AppColors.primary, AppColors.tealLight],
                  ),
                ),
                child: hasPhoto
                    ? ClipOval(
                        child: Image.file(
                          File(photoPath!),
                          width: 48,
                          height: 48,
                          fit: BoxFit.cover,
                        ),
                      )
                    : initial.isEmpty
                        ? const Icon(Icons.person, color: Colors.white)
                        : Text(initial,
                            style: _text(18, bold: true, color: Colors.white)),
              ),
              // Small "online" dot, like the design.
              PositionedDirectional(
                bottom: 0,
                end: 0,
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: AppColors.tealLight,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.background, width: 2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  firstName.isEmpty
                      ? AppLocalizations.of(context)!.welcome
                      : AppLocalizations.of(context)!.welcome2(firstName),
                  style: _text(17, bold: true),
                ),
                Text(AppLocalizations.of(context)!.howAreYouFeelingToday,
                    style: _text(14, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Stack(
            clipBehavior: Clip.none,
            children: [
              RoundIconButton(
                icon: Icons.notifications_none,
                tooltip: AppLocalizations.of(context)!.notifications,
                onPressed: PatientNavigation.openAlerts,
              ),
              if (unread > 0)
                PositionedDirectional(
                  top: -4,
                  start: -4,
                  child: CircleAvatar(
                    radius: 10,
                    backgroundColor: AppColors.secondary,
                    child: Text('$unread',
                        style:
                            AppTextStyles.badge.copyWith(color: Colors.white)),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── Search ─────────────────────────

class _SearchRow extends StatelessWidget {
  const _SearchRow({required this.onChanged});
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.fieldBorder),
            ),
            child: Row(
              children: [
                const Icon(Icons.search, color: AppColors.textSecondary),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    onChanged: onChanged,
                    textInputAction: TextInputAction.search,
                    style: _text(15),
                    decoration: InputDecoration(
                      hintText: AppLocalizations.of(context)!
                          .searchForADoctorSpecialty,
                      hintStyle: _text(14, color: AppColors.textDisabled),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        // Filter button opens the Doctors Directory (all filters are there).
        Material(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: PatientNavigation.openDoctorsDirectory,
            child: SizedBox(
              width: 56,
              height: 56,
              child: Tooltip(
                message: AppLocalizations.of(context)!.filter,
                child: Icon(Icons.tune, color: Colors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ───────────────────────── Banners ─────────────────────────

class _BannerData {
  const _BannerData(this.title, this.subtitle, this.tag, this.colors);
  final String title;
  final String subtitle;

  /// الشيب الصغير فوق العنوان (null = من غير شيب).
  final String? tag;
  final List<Color> colors;
}

// Same slides as the design (marketing text is placeholder content).
List<_BannerData> _banners(AppLocalizations l) => [
      _BannerData(
        l.bookYourVisitOnlineEasily,
        l.moreThan5000DoctorsAcross,
        null,
        [AppColors.primary, AppColors.secondary, AppColors.accent],
      ),
      _BannerData(
        l.bookYourVisitEasily,
        l.chooseYourDoctorAndTime,
        null,
        [AppColors.tealMid, AppColors.primary, AppColors.secondary],
      ),
      _BannerData(
        l.trackingYourHealthIsEasier,
        l.keepYourTestsAndScans,
        null,
        [AppColors.secondary, AppColors.primary, AppColors.tealLight],
      ),
    ];

class _Banners extends StatefulWidget {
  const _Banners();

  @override
  State<_Banners> createState() => _BannersState();
}

class _BannersState extends State<_Banners> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 170,
          child: PageView.builder(
            controller: _controller,
            itemCount: _banners(AppLocalizations.of(context)!).length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (_, i) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child:
                  _BannerCard(data: _banners(AppLocalizations.of(context)!)[i]),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0;
                i < _banners(AppLocalizations.of(context)!).length;
                i++)
              GestureDetector(
                onTap: () => _controller.animateToPage(
                  i,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOut,
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: _page == i ? 22 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color:
                        _page == i ? AppColors.primary : AppColors.fieldBorder,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({required this.data});
  final _BannerData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: data.colors,
        ),
      ),
      child: Stack(
        children: [
          // Soft decorative circles.
          PositionedDirectional(
            start: -32,
            bottom: -40,
            child: _circle(144),
          ),
          PositionedDirectional(
            start: 40,
            top: -32,
            child: _circle(80),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (data.tag != null) ...[
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(data.tag!,
                        style: _text(12, bold: true, color: Colors.white)),
                  ),
                  const SizedBox(height: 6),
                ],
                Text(data.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _text(19, bold: true, color: Colors.white)),
                Text(data.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _text(12, color: Colors.white70)),
                const Spacer(),
                // Opens the directory to choose a doctor (booking comes later).
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: PatientNavigation.openDoctorsDirectory,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 7),
                      child: Text(AppLocalizations.of(context)!.bookNow,
                          style:
                              _text(14, bold: true, color: AppColors.primary)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _circle(double size) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: .10),
        ),
      );
}

// ───────────────────────── Sections ─────────────────────────

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.onSeeAll});
  final String title;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(child: Text(title, style: _text(19, bold: true))),
          InkWell(
            onTap: onSeeAll,
            child: Text(AppLocalizations.of(context)!.viewAll,
                style: _text(14, bold: true, color: AppColors.primary)),
          ),
        ],
      ),
    );
  }
}

class _SpecialtyTile extends StatelessWidget {
  const _SpecialtyTile({
    required this.emoji,
    required this.name,
    required this.onTap,
  });
  final String emoji;
  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.fieldBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
              ),
              child: Text(emoji, style: const TextStyle(fontSize: 26)),
            ),
            const SizedBox(height: 8),
            Text(name,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _text(14, bold: true)),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── Doctor card ─────────────────────────

class _DoctorCard extends StatelessWidget {
  const _DoctorCard({
    required this.doctor,
    required this.onOpen,
    required this.onBook,
  });
  final DoctorModel doctor;
  final VoidCallback onOpen;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.cardBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(16),
                      image: doctor.photoBytes == null
                          ? null
                          : DecorationImage(
                              image: MemoryImage(doctor.photoBytes!),
                              fit: BoxFit.cover,
                            ),
                    ),
                    child: doctor.photoBytes == null
                        ? const Text('🩺', style: TextStyle(fontSize: 30))
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(doctor.name, style: _text(16, bold: true)),
                        Text(LocaleCubit.dv(doctor.title),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: _text(13,
                                bold: true, color: AppColors.primary)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _InfoChip(
                    icon: Icons.location_on_outlined,
                    text: AppLocalizations.of(context)!
                        .str(doctor.area, doctor.governorate),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, color: AppColors.divider),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppLocalizations.of(context)!.consultationFee,
                            style: _text(11, color: AppColors.textSecondary)),
                        Text(AppLocalizations.of(context)!.egp(doctor.price),
                            style: _text(18,
                                bold: true, color: AppColors.secondary)),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: onBook,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                    ),
                    child:
                        Text(AppLocalizations.of(context)!.bookAnAppointment),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Grey chip (location).
class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(text, style: _text(12, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
