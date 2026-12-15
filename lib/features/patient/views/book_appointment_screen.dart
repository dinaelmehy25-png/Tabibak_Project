import 'package:tabibak/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:tabibak/features/patient/models/booking_%20result_model_demo/booking_doctor.dart';
import '../models/booking_ result_model_demo/booking_appointment_model.dart';
import '../cubit/bookin_cuibt_state/booking_cubit.dart';
import '../cubit/bookin_cuibt_state/booking_state.dart';
import 'package:tabibak/core/storage/hive_service.dart';
import '../models/published_doctors_model.dart';
import '../models/slot_hold_model.dart';
import 'patient_navigation.dart';
import 'payment_screen.dart';
import 'package:tabibak/core/widgets/empty_state.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/localization/locale_cubit.dart';

class BookAppointmentScreen extends StatelessWidget {
  const BookAppointmentScreen(
      {Key? key, this.doctor, this.initialDate, this.initialTime})
      : super(key: key);

  /// الدكتور المختار من الرئيسية/الدليل/البروفايل. لو null بنستخدم
  /// دكتور فاضي (من غير أي بيانات وهمية).
  final BookingDoctor? doctor;

  /// احتياطي فاضي لو الشاشة اتفتحت من غير دكتور.
  static const BookingDoctor _emptyDoctor = BookingDoctor(
    id: '',
    name: '',
    specialty: '',
    location: '',
    rating: 0,
    price: 0,
  );

  /// يوم/معاد محدد مسبقًا (من إشعار «موعد متاح» لقائمة الانتظار): الشاشة
  /// بتفتح عليه مباشرة. لو null السلوك القديم زي ما هو.
  final String? initialDate;
  final String? initialTime;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final d = doctor ?? _emptyDoctor;
        return BookingCubit(
          initialAmount: d.price.toDouble(),
          // معاد جاي من إشعار؟ افتح عليه. وإلا لو الدكتور نشر جدوله:
          // الحجز يفتح على أول يوم شغال قادم
          initialDate:
              initialDate ?? PublishedDoctorsModel.defaultDateFor(d.id, d.name),
          initialTime: initialTime,
        );
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F8F8),
        appBar: _buildCustomAppBar(context),
        body: ValueListenableBuilder(
          // لحظي: لما الدكتور أو المساعدة يفتح/يقفل العيادة الحالة بتتزامن في
          // box الطوابير على كل الأجهزة، فالبانر والأزرار بتتحدث فورًا.
          valueListenable: HiveService.box(HiveService.queue).listenable(),
          builder: (context, _, __) => BlocBuilder<BookingCubit, BookingState>(
            builder: (context, state) {
              if (state is BookingLoaded) {
                // العيادة مقفولة مؤقتًا = مفيش حجز جديد ولا انضمام للانتظار
                final clinicOpen = BookingAppointmentModel.isClinicOpen(
                    (doctor ?? _emptyDoctor).id);
                return SafeArea(
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              _buildDoctorMiniCard(doctor ?? _emptyDoctor),
                              const SizedBox(height: 20),
                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  AppLocalizations.of(context)!
                                      .chooseASuitableDay,
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Cairo',
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              _buildDaysHorizontalList(
                                  context, state, state.selectedDate),
                              const SizedBox(height: 20),
                              _buildSectionHeaderWithDate(
                                  context, state.selectedDate),
                              const SizedBox(height: 12),
                              // يتحدث لحظيًا لما حجز مؤقت يتزامن من جهاز تاني
                              StreamBuilder<dynamic>(
                                stream:
                                    HiveService.box(HiveService.appointments)
                                        .watch(key: 'slot_holds'),
                                builder: (context, _) => _buildTimeSlotsGrid(
                                    context,
                                    state,
                                    state.selectedDate,
                                    state.selectedTime),
                              ),
                              const SizedBox(height: 12),
                              _buildLegend(context),
                              if (!clinicOpen) ...[
                                const SizedBox(height: 16),
                                _buildClinicClosedBanner(context),
                              ],
                              const SizedBox(height: 20),
                              _buildSmartWaitlistBanner(context, state),
                              const SizedBox(height: 24),
                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  AppLocalizations.of(context)!.visitType,
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Cairo',
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              _buildConsultationTypeSelector(
                                  context, state, state.consultationType),
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ),
                      _buildBottomStickyBar(context, state),
                    ],
                  ),
                );
              }
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            },
          ),
        ),
      ),
    );
  }

  /// المعاد المختار وقته عدّى خلاص؟ (الشاشة ممكن تفضل مفتوحة لوقت متأخر)
  bool _isPastSelection(BookingLoaded state) =>
      state.selectedTime != null &&
      PublishedDoctorsModel.isPastSlot(state.selectedDate, state.selectedTime!);

  /// رسالة موحدة لما الحجز يتحاول والعيادة مقفولة.
  void _showClinicClosedSnack(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context)!.theClinicIsTemporarilyClosed,
          style: TextStyle(fontFamily: 'Cairo'),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildCustomAppBar(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(60),
      child: AppBar(
        backgroundColor: const Color(0xFFF4F8F8),
        elevation: 0,
        automaticallyImplyLeading: false,
        flexibleSpace: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Directionality(
              textDirection: Directionality.of(context),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.maybePop(context),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border:
                            Border.all(color: AppColors.primary, width: 1.5),
                      ),
                      child: const Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: AppColors.primary,
                        size: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    AppLocalizations.of(context)!.bookANewAppointment,
                    textDirection: Directionality.of(context),
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDoctorMiniCard(BookingDoctor d) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF4BA3A6), width: 2.2),
        boxShadow: [
          BoxShadow(
            color: Color.fromARGB((0.03 * 255).round(), 27, 122, 126),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F8F8),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.star_border_rounded,
                    color: AppColors.primary, size: 16),
                SizedBox(width: 2),
                Text(
                  d.ratingLabel,
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  d.name,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  LocaleCubit.dv(d.specialty),
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: Color(0xFF5A6B6B),
                    fontSize: 11,
                    fontFamily: 'Cairo',
                  ),
                ),
                SizedBox(height: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Flexible: عنوان طويل بيتقصّر بنقط بدل ما يزق
                    // الأيقونة ويخرج بره الكارت.
                    Flexible(
                      child: Text(
                        d.location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Color(0xFF5A6B6B),
                          fontSize: 10,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ),
                    SizedBox(width: 2),
                    Icon(Icons.location_on_outlined,
                        color: Color(0xFF5A6B6B), size: 12),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFE6F2F2),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(
              d.initials,
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDaysHorizontalList(
      BuildContext context, BookingLoaded state, String selectedDate) {
    // أيام الدكتور المنشورة (7 أيام من النهارده)
    final d = doctor ?? _emptyDoctor;
    final days = PublishedDoctorsModel.daysFor(d.id, d.name);

    if (days.isEmpty) {
      return EmptyState(
        title: AppLocalizations.of(context)!.noAppointmentsAvailableToBook,
        message: AppLocalizations.of(context)!.theDoctorHasNotPublished,
        icon: Icons.event_busy_outlined,
      );
    }

    return SizedBox(
      height: 112,
      child: Directionality(
        textDirection: Directionality.of(context),
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          itemCount: days.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (context, index) {
            final item = days[index] as Map;
            final fullDateString = item['fullDate'] as String;
            final isSelected = selectedDate == fullDateString ||
                (selectedDate == '17 أكتوبر' && index == 1);
            final isCompleted = (item['status'] as String).contains('مكتمل');

            return GestureDetector(
              onTap: () {
                BookingAppointmentModel.onDateSelected(
                  BlocProvider.of<BookingCubit>(context),
                  state,
                  fullDateString,
                  doctor: doctor,
                );
              },
              child: Container(
                width: 76,
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : const Color(0xFF4BA3A6),
                    width: isSelected ? 2 : 1.8,
                  ),
                ),
                // لو النص أكبر من مساحة الكارت (مثلًا بعد تكبير خط الموبايل)
                // بنصغّر الخط تلقائيًا بدل ما يحصل overflow.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        LocaleCubit.dv(item['day'] as String),
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.grey[700],
                          fontSize: 12,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.w500,
                          fontFamily: 'Cairo',
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item['date'] as String,
                        style: TextStyle(
                          color: isSelected ? Colors.white : AppColors.primary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Cairo',
                        ),
                      ),
                      Text(
                        LocaleCubit.dv(item['month'] as String),
                        style: TextStyle(
                          color: isSelected ? Colors.white70 : Colors.grey,
                          fontSize: 10,
                          fontFamily: 'Cairo',
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.white.withValues(alpha: 0.18)
                              : (isCompleted
                                  ? const Color(0xFFEAF2F2)
                                  : const Color(0xFFE6F4F3)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          LocaleCubit.dv(item['status'] as String),
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : (isCompleted
                                    ? Colors.grey
                                    : AppColors.primary),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSectionHeaderWithDate(
      BuildContext context, String selectedDate) {
    final String displayDate = selectedDate == '17 أكتوبر'
        ? BookingAppointmentModel.fallbackDateLabel
        : selectedDate;
    return Directionality(
      textDirection: Directionality.of(context),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            AppLocalizations.of(context)!.availableTimes,
            textDirection: Directionality.of(context),
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'Cairo',
            ),
          ),
          Text(
            displayDate,
            textDirection: Directionality.of(context),
            style: const TextStyle(
              color: Color(0xFF8E9BAE),
              fontSize: 13,
              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSlotsGrid(BuildContext context, BookingLoaded state,
      String selectedDate, String? selectedTime) {
    // مواعيد الدكتور المنشورة
    final d = doctor ?? _emptyDoctor;
    final allTimes = PublishedDoctorsModel.timesFor(d.id, d.name);
    final int availableCount =
        PublishedDoctorsModel.availableCountFor(d.id, d.name, selectedDate);

    if (allTimes.isEmpty) {
      return EmptyState(
        title: AppLocalizations.of(context)!.noTimesAvailableOnThis,
        message: AppLocalizations.of(context)!.pickAnotherDayOrCheck,
        icon: Icons.schedule_outlined,
      );
    }

    return Directionality(
      textDirection: Directionality.of(context),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 2.2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: allTimes.length,
        itemBuilder: (context, index) {
          final timeStr = allTimes[index] as String;
          // محجوز: عدّى الأماكن المتاحة (ديمو الجدول)، أو حد حجزه فعلًا
          // (موعد مؤكد أو حجز مؤقت ساري من أي جهاز)
          // المعاد اللي وقته عدّى النهارده بيتقفل زي المحجوز بالظبط
          final isBooked = index >= availableCount ||
              PublishedDoctorsModel.isPastSlot(selectedDate, timeStr) ||
              SlotHoldModel.isSlotTaken(
                doctorName: (doctor ?? _emptyDoctor).name,
                date: selectedDate,
                time: timeStr,
              );
          final isSelected = selectedTime == timeStr;

          if (isBooked) {
            return Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFE5ECEC),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                timeStr,
                style: const TextStyle(
                  color: Color(0xFF90A4A4),
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.lineThrough,
                  fontFamily: 'Cairo',
                ),
              ),
            );
          }

          return GestureDetector(
            onTap: () {
              BookingAppointmentModel.onTimeSelected(
                BlocProvider.of<BookingCubit>(context),
                state,
                timeStr,
                doctor: doctor,
              );
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.primary,
                  width: 1.5,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    timeStr,
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppColors.primary,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                    ),
                  ),
                  if (isSelected) ...[
                    const SizedBox(width: 4),
                    const Icon(Icons.check, color: Colors.white, size: 14),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLegend(BuildContext context) {
    return Directionality(
      textDirection: Directionality.of(context),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          _legendItem(
              AppLocalizations.of(context)!.available, AppColors.primary,
              isOutline: true),
          const SizedBox(width: 14),
          _legendItem(AppLocalizations.of(context)!.selected, AppColors.primary,
              isFilled: true),
          const SizedBox(width: 14),
          _legendItem(
              AppLocalizations.of(context)!.booked, const Color(0xFFE5ECEC),
              isFilled: true),
        ],
      ),
    );
  }

  Widget _legendItem(String label, Color color,
      {bool isOutline = false, bool isFilled = false}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: isOutline ? Colors.transparent : color,
            border: isOutline ? Border.all(color: color, width: 2) : null,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF5A6B6B),
            fontSize: 12,
            fontWeight: FontWeight.w600,
            fontFamily: 'Cairo',
          ),
        ),
      ],
    );
  }

  /// بانر واضح إن العيادة مقفولة مؤقتًا (الحالة متزامنة من دوكيومنت الطابور).
  Widget _buildClinicClosedBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4E5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFD8A8), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  AppLocalizations.of(context)!.clinicTemporarilyClosed,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: Color(0xFFB26A00),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                  ),
                ),
              ),
              Icon(Icons.lock_clock, color: Color(0xFFB26A00), size: 20),
            ],
          ),
          SizedBox(height: 6),
          Text(
            AppLocalizations.of(context)!.theDoctorHasTemporarilyClosed,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: Color(0xFF8A6A3B),
              fontSize: 12,
              height: 1.6,
              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmartWaitlistBanner(BuildContext context, BookingLoaded state) {
    // العيادة مقفولة: زرار الانضمام بيتقفل (البانر اللي فوق بيوضّح السبب)
    final clinicOpen =
        BookingAppointmentModel.isClinicOpen((doctor ?? _emptyDoctor).id);
    // اليوم اللي الدكتور قافله بنفسه: مفيش قائمة انتظار خالص. البانر يظهر بس
    // لما اليوم شغال وكل مواعيده بقت مش قابلة للحجز (مليانة أو وقتها عدّى).
    final d = doctor ?? _emptyDoctor;
    final works =
        PublishedDoctorsModel.worksOnDate(d.id, d.name, state.selectedDate);
    final hasBookable =
        PublishedDoctorsModel.hasBookableSlot(d.id, d.name, state.selectedDate);
    if (!works || hasBookable) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF5F5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFC0E3E3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  AppLocalizations.of(context)!.isTheTimeYouWant,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                  ),
                ),
              ),
              SizedBox(width: 6),
              Text('📢', style: TextStyle(fontSize: 16)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)!.weWillSendYouAn,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: Color(0xFF5A6B6B),
              fontSize: 12,
              fontFamily: 'Cairo',
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
              onPressed: !clinicOpen
                  ? null
                  : () async {
                      await BookingAppointmentModel.joinSmartWaitlist(state,
                          doctor: doctor);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              AppLocalizations.of(context)!
                                  .youJoinedTheSmartWaitlist,
                              style: TextStyle(fontFamily: 'Cairo'),
                            ),
                          ),
                        );
                      }
                    },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    AppLocalizations.of(context)!.joinTheSmartWaitlist,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                    ),
                  ),
                  SizedBox(width: 8),
                  Text('🔔', style: TextStyle(fontSize: 15)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConsultationTypeCard({
    required BuildContext context,
    required BookingLoaded state,
    required bool isSelected,
    required String typeKey,
    required double fee,
    required String title,
    required String subtitle,
    required IconData leadingIcon,
  }) {
    return GestureDetector(
      onTap: () {
        BookingAppointmentModel.onConsultationTypeSelected(
          BlocProvider.of<BookingCubit>(context),
          state,
          typeKey,
          fee,
          doctor: doctor,
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? AppColors.primary : const Color(0xFF4BA3A6),
            width: isSelected ? 2.4 : 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected ? AppColors.primary : Colors.transparent,
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : const Color(0xFF4BA3A6),
                      width: 2,
                    ),
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, color: Colors.white, size: 14)
                      : null,
                ),
                Icon(leadingIcon, color: AppColors.primary, size: 22),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 13,
                fontWeight: FontWeight.bold,
                fontFamily: 'Cairo',
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: Color(0xFF6F8080),
                fontSize: 10.5,
                fontFamily: 'Cairo',
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConsultationTypeSelector(
      BuildContext context, BookingLoaded state, String currentType) {
    return Directionality(
      textDirection: Directionality.of(context),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _buildConsultationTypeCard(
                context: context,
                state: state,
                isSelected: currentType == 'clinic',
                typeKey: 'clinic',
                fee: (doctor ?? _emptyDoctor).price.toDouble(),
                title: AppLocalizations.of(context)!.clinicVisit,
                subtitle: AppLocalizations.of(context)!.payOnline,
                leadingIcon: Icons.apartment,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildConsultationTypeCard(
                context: context,
                state: state,
                isSelected: currentType == 'clinic_pay_at_clinic',
                typeKey: 'clinic_pay_at_clinic',
                fee: (doctor ?? _emptyDoctor).price.toDouble(),
                title: AppLocalizations.of(context)!.clinicVisit,
                subtitle: AppLocalizations.of(context)!.payAtTheClinic,
                leadingIcon: Icons.apartment,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomStickyBar(BuildContext context, BookingLoaded state) {
    // العيادة مقفولة: زرار التأكيد بيتقفل (نفس حالة البانر اللي فوق)
    final clinicOpen =
        BookingAppointmentModel.isClinicOpen((doctor ?? _emptyDoctor).id);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE2EEEE))),
        boxShadow: [
          BoxShadow(
              color: Colors.black12, blurRadius: 10, offset: Offset(0, -3)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Flexible: التاريخ والوقت بيتقصّروا بنقط بدل ما يزقوا
              // السعر ويخرجوا بره الشريط.
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.selectedTime,
                      style: TextStyle(
                          color: Colors.grey,
                          fontSize: 11,
                          fontFamily: 'Cairo'),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            state.selectedTime != null
                                ? '${state.selectedDate} - ${state.selectedTime}'
                                : AppLocalizations.of(context)!.notSelectedYet,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Cairo'),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Text('⏰', style: TextStyle(fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppLocalizations.of(context)!.total,
                    style: TextStyle(
                        color: Colors.grey, fontSize: 11, fontFamily: 'Cairo'),
                  ),
                  Text(
                    AppLocalizations.of(context)!
                        .egp(state.totalAmount.toInt()),
                    style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Cairo'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              onPressed: (state.selectedTime == null ||
                      !clinicOpen ||
                      _isPastSelection(state))
                  ? null
                  : () async {
                      // الدفع في العيادة: طلب كاش يوصل للمساعد، ومفيش دفع أونلاين
                      if (state.consultationType == 'clinic_pay_at_clinic') {
                        final String cashId = await BookingAppointmentModel
                            .submitClinicCashRequest(state, doctor: doctor);
                        if (!context.mounted) return;
                        // العيادة اتقفلت في نفس اللحظة: مفيش طلب اتبعت
                        if (cashId.isEmpty) {
                          _showClinicClosedSnack(context);
                          return;
                        }
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              AppLocalizations.of(context)!
                                  .theBookingRequestWasSent,
                              style: TextStyle(fontFamily: 'Cairo'),
                            ),
                          ),
                        );
                        PatientNavigation.openMyAppointmentsAfterFlow();
                        return;
                      }
                      final String appointmentId = await BookingAppointmentModel
                          .persistBookingDraftAndAppointment(state,
                              doctor: doctor);
                      if (!context.mounted) return;
                      // العيادة اتقفلت في نفس اللحظة: مفيش دفع ولا موعد
                      if (appointmentId.isEmpty) {
                        _showClinicClosedSnack(context);
                        return;
                      }
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PaymentScreen(
                            selectedDate: state.selectedDate,
                            selectedTime: state.selectedTime!,
                            consultationFee: state.totalAmount,
                            appointmentId: appointmentId,
                          ),
                        ),
                      );
                    },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    !clinicOpen
                        ? AppLocalizations.of(context)!.clinicTemporarilyClosed
                        : _isPastSelection(state)
                            ? AppLocalizations.of(context)!
                                .thisTimeHasPassedChoose
                            : state.selectedTime == null
                                ? AppLocalizations.of(context)!
                                    .chooseATimeToContinue
                                : (state.consultationType ==
                                        'clinic_pay_at_clinic'
                                    ? AppLocalizations.of(context)!
                                        .confirmBooking
                                    : AppLocalizations.of(context)!
                                        .confirmBookingAndGoTo),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Cairo'),
                  ),
                  if (clinicOpen &&
                      state.selectedTime != null &&
                      !_isPastSelection(state)) ...[
                    const SizedBox(width: 6),
                    const Icon(Icons.rocket_launch,
                        color: Colors.white, size: 16),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
