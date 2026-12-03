import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/storage/hive_service.dart';
import '../../models/doctor_model.dart';
import '../../models/fake_doctors.dart';
import '../../models/published_doctors_model.dart';
import 'doctor_profile_state.dart';

class DoctorProfileCubit extends Cubit<DoctorProfileState> {
  DoctorProfileCubit() : super(const DoctorProfileState());

  void loadProfile(String doctorId) {
    // الدكتور مش موجود (اتشال من النشر مثلًا): رسالة خطأ بدل ما نفتح دكتور تاني
    // (الدكاترة الوهميين مبقوش بيتفتحوا: دكتور مش منشور = غير متاح)
    final exists = PublishedDoctorsModel.directoryDoctorById(doctorId) != null;
    if (!exists) {
      emit(state.copyWith(
        status: DoctorProfileStatus.error,
        message: 'الدكتور ده مش متاح دلوقتي',
      ));
      return;
    }
    // TODO: replace fake data with the doctor profile API once the backend
    // is ready.
    emit(state.copyWith(
      status: DoctorProfileStatus.loaded,
      profile: _fakeProfile(doctorId),
      isFavorite: HiveService.getFavoriteDoctorIds().contains(doctorId),
    ));
  }

  void changeTab(int index) => emit(state.copyWith(tabIndex: index));

  /// Bookmark icon: adds / removes the doctor from the favourites in Hive
  /// (the same favourites as the heart on the Home page).
  Future<void> toggleFavorite() async {
    final profile = state.profile;
    if (profile == null) return;

    final favorites = HiveService.getFavoriteDoctorIds();
    final isFavorite = !favorites.remove(profile.id);
    if (isFavorite) favorites.add(profile.id);

    emit(state.copyWith(isFavorite: isFavorite));
    await HiveService.saveFavoriteDoctorIds(favorites);
  }

  /// Builds the profile from the published doctor (Firestore) when found,
  /// otherwise from the shared fake doctors list.
  DoctorProfileModel _fakeProfile(String id) {
    final published = PublishedDoctorsModel.directoryDoctorById(id);
    final doctor = published ??
        fakeDoctors.firstWhere(
          (d) => d.id == id,
          orElse: () => fakeDoctors.first,
        );
    // دكتور منشور (حقيقي): ممنوع أرقام وهمية — الخبرة والمرضى والتقييمات
    // بتتخفي من الشاشة (hasVerifiedStats = false)، والبايو من غير ادعاءات.
    // دكتور الديمو (مش منشور): نفس الأرقام القديمة زي ما هي.
    final isReal = published != null;
    return DoctorProfileModel(
      id: doctor.id,
      name: doctor.name,
      specialty: doctor.title,
      rating: doctor.rating,
      reviewsCount: doctor.reviewsCount,
      price: doctor.price,
      waitMinutes: doctor.waitMinutes ?? 15,
      experienceYears: isReal ? 0 : 12,
      patientsCount: isReal ? 0 : 1500,
      bio: isReal
          ? '${doctor.title}. متخصص في ${doctor.specialty}.'
          : '${doctor.title}. يتمتع بخبرة تزيد عن 12 عاماً في تشخيص وعلاج '
              'حالات ${doctor.specialty}، مع اهتمام خاص بالمتابعة الدورية وراحة '
              'المريض.',
      services: _fakeServices[doctor.specialty] ??
          const ['كشف واستشارة', 'متابعة دورية'],
      address: PublishedDoctorsModel.addressOf(id) ??
          '${doctor.governorate} - ${doctor.area}',
      workingHours: PublishedDoctorsModel.workingHoursLabel(id, doctor.name),
      ratingPercents:
          isReal ? const {} : const {5: 82, 4: 12, 3: 4, 2: 1, 1: 1},
      reviews: isReal
          ? const []
          : const [
              ReviewModel(
                name: 'محمود A.',
                rating: 5,
                comment:
                    'طبيب ممتاز ومستمع جيد جداً، والتنظيم في العيادة ممتاز.',
                timeAgo: 'منذ أسبوع',
              ),
              ReviewModel(
                name: 'سارة ك.',
                rating: 5,
                comment: 'شرح مفصل للحالة وخطة علاج واضحة. أنصح به بشدة.',
                timeAgo: 'منذ أسبوعين',
              ),
              ReviewModel(
                name: 'يوسف م.',
                rating: 4,
                comment: 'كشف دقيق ومحترم، والانتظار كان معقولاً.',
                timeAgo: 'منذ شهر',
              ),
            ],
      hasVerifiedStats: !isReal,
      photoBytes: doctor.photoBytes,
    );
  }
}

/// Fake services for each specialty (until the API is ready).
const _fakeServices = {
  'باطنة': [
    'متابعة السكر التراكمي',
    'فحص الباطنة الشامل',
    'متابعة الضغط والكوليسترول',
  ],
  'عظام': ['علاج آلام المفاصل والظهر', 'متابعة الكسور', 'حقن المفاصل'],
  'أطفال': ['متابعة نمو الطفل', 'التطعيمات', 'علاج أمراض الأطفال الشائعة'],
  'أسنان': ['حشو وعلاج الجذور', 'تنظيف وتبييض الأسنان', 'تركيبات الأسنان'],
  'رمد': ['فحص النظر', 'متابعة المياه البيضاء', 'علاج التهابات العين'],
  'مخ وأعصاب': ['علاج الصداع النصفي', 'رسم الأعصاب', 'متابعة الجلطات'],
};
