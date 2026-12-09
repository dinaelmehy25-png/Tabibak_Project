import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/storage/hive_service.dart';
import '../../models/published_doctors_model.dart';
import 'doctor_directory_state.dart';
import '../../../../core/localization/locale_cubit.dart';

class DoctorsDirectoryCubit extends Cubit<DoctorsDirectoryState> {
  DoctorsDirectoryCubit() : super(const DoctorsDirectoryState());

  /// اشتراك على كاش الدكاترة المنشورين: أول ما بيانات أو صورة دكتور توصل
  /// من Firestore بتتحدث القايمة في الدليل لحظيًا من غير إعادة فتح الشاشة.
  StreamSubscription<BoxEvent>? _doctorsSub;

  /// الدكاترة المنشورين من Firestore (لو فيه)، وإلا البيانات التجريبية.
  Future<void> load() async {
    emit(state.copyWith(status: DirectoryStatus.loading));
    try {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      if (isClosed) return; // screen was left while loading
      _emitLoaded();
      _watchPublishedDoctors();
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(
          status: DirectoryStatus.error,
          errorMessage: LocaleCubit.strings.couldNotLoadDoctors));
    }
  }

  void _emitLoaded() {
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
  }

  void _watchPublishedDoctors() {
    _doctorsSub ??= HiveService.box(HiveService.appointments)
        .watch(key: 'published_doctors')
        .listen((_) {
      if (isClosed || state.status != DirectoryStatus.loaded) return;
      _emitLoaded();
    });
  }

  @override
  Future<void> close() {
    _doctorsSub?.cancel();
    return super.close();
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
