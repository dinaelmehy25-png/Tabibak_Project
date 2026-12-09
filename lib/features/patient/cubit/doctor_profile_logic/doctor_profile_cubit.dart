import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/doctor_model.dart';
import '../../models/published_doctors_model.dart';
import 'doctor_profile_state.dart';
import '../../../../core/localization/locale_cubit.dart';

class DoctorProfileCubit extends Cubit<DoctorProfileState> {
  DoctorProfileCubit() : super(const DoctorProfileState());

  void loadProfile(String doctorId) {
    // الدكتور مش موجود (اتشال من النشر مثلًا): رسالة خطأ بدل ما نفتح دكتور تاني
    // (دكتور مش منشور = غير متاح).
    if (PublishedDoctorsModel.directoryDoctorById(doctorId) == null) {
      emit(state.copyWith(
        status: DoctorProfileStatus.error,
        message: LocaleCubit.strings.thisDoctorIsNotAvailable,
      ));
      return;
    }
    emit(state.copyWith(
      status: DoctorProfileStatus.loaded,
      profile: _buildProfile(doctorId),
    ));
  }

  void changeTab(int index) => emit(state.copyWith(tabIndex: index));

  /// بروفايل الدكتور المنشور (Firestore) زي ما هو: مفيش خبرة أو عدد مرضى أو
  /// تقييمات ثابتة، والشاشة بتخفي القسم كله (hasVerifiedStats = false).
  DoctorProfileModel _buildProfile(String id) {
    final doctor = PublishedDoctorsModel.directoryDoctorById(id)!;
    final bio = [
      doctor.title,
      if (doctor.specialty.trim().isNotEmpty) 'متخصص في ${doctor.specialty}.',
    ].where((s) => s.trim().isNotEmpty).join(' ');
    return DoctorProfileModel(
      id: doctor.id,
      name: doctor.name,
      specialty: doctor.title,
      rating: doctor.rating,
      reviewsCount: doctor.reviewsCount,
      price: doctor.price,
      waitMinutes: doctor.waitMinutes ?? 15,
      experienceYears: 0,
      patientsCount: 0,
      bio: bio,
      services: const [],
      address: PublishedDoctorsModel.addressOf(id) ??
          '${doctor.governorate} - ${doctor.area}',
      workingHours: PublishedDoctorsModel.workingHoursLabel(id, doctor.name),
      ratingPercents: const {},
      reviews: const [],
      hasVerifiedStats: false,
      photoBytes: doctor.photoBytes,
    );
  }
}
