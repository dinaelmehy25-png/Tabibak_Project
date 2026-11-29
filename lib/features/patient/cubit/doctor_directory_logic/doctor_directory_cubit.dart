import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/published_doctors_model.dart';
import 'doctor_directory_state.dart';

class DoctorsDirectoryCubit extends Cubit<DoctorsDirectoryState> {
  DoctorsDirectoryCubit() : super(const DoctorsDirectoryState());

  /// الدكاترة المنشورين من Firestore (لو فيه)، وإلا البيانات التجريبية.
  Future<void> load() async {
    emit(state.copyWith(status: DirectoryStatus.loading));
    try {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      if (isClosed) return; // screen was left while loading
      final doctors = PublishedDoctorsModel.directoryDoctors();
      emit(state.copyWith(
        status: DirectoryStatus.loaded,
        doctors: doctors,
        governorates: _governorates,
        specialties: PublishedDoctorsModel.hasPublished
            ? {for (final d in doctors) d.specialty}
                .where((s) => s.isNotEmpty)
                .toList()
            : _fakeSpecialties,
      ));
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(
          status: DirectoryStatus.error, errorMessage: 'تعذر تحميل الأطباء'));
    }
  }

  void search(String text) => emit(state.copyWith(query: text.trim()));

  void setGovernorate(String? value) =>
      emit(state.copyWith(governorate: value, clearGovernorate: value == null));

  void setSpecialty(String? value) =>
      emit(state.copyWith(specialty: value, clearSpecialty: value == null));

  void setPrice(DirectoryPrice value) => emit(state.copyWith(price: value));

  void toggleTopRated() =>
      emit(state.copyWith(topRatedOnly: !state.topRatedOnly));

  void setSort(DirectorySort value) => emit(state.copyWith(sort: value));

  /// Clears search + filters (the chosen sort stays).
  void reset() => emit(state.copyWith(
        query: '',
        clearGovernorate: true,
        clearSpecialty: true,
        price: DirectoryPrice.all,
        topRatedOnly: false,
      ));
}

/// All 27 governorates of Egypt (shown in the "المحافظة" filter).
/// Names must match DoctorModel.governorate so the filter finds the doctors.
const _governorates = [
  'القاهرة',
  'الجيزة',
  'الإسكندرية',
  'القليوبية',
  'الشرقية',
  'الدقهلية',
  'الغربية',
  'المنوفية',
  'البحيرة',
  'كفر الشيخ',
  'دمياط',
  'بورسعيد',
  'الإسماعيلية',
  'السويس',
  'شمال سيناء',
  'جنوب سيناء',
  'الفيوم',
  'بني سويف',
  'المنيا',
  'أسيوط',
  'سوهاج',
  'قنا',
  'الأقصر',
  'أسوان',
  'البحر الأحمر',
  'الوادي الجديد',
  'مطروح',
];

const _fakeSpecialties = [
  'باطنة',
  'عظام',
  'أطفال',
  'أسنان',
  'رمد',
  'مخ وأعصاب'
];
