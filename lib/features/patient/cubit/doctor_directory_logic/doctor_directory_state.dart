import 'package:equatable/equatable.dart';

import '../../models/doctor_directory_model.dart';

enum DirectoryStatus { loading, loaded, error }

enum DirectoryPrice {
  all('الكل'),
  lt200('أقل من 200 ج.م'),
  mid('200-500 ج.م'),
  gt500('أكثر من 500 ج.م');

  const DirectoryPrice(this.label);
  final String label;

  bool matches(int price) => switch (this) {
        DirectoryPrice.all => true,
        DirectoryPrice.lt200 => price < 200,
        DirectoryPrice.mid => price >= 200 && price <= 500,
        DirectoryPrice.gt500 => price > 500,
      };
}

enum DirectorySort {
  nearest('الأقرب مسافة'),
  topRated('الأعلى تقييماً'),
  cheapest('الأقل سعراً');

  const DirectorySort(this.label);
  final String label;
}

class DoctorsDirectoryState extends Equatable {
  const DoctorsDirectoryState({
    this.status = DirectoryStatus.loading,
    this.doctors = const [],
    this.governorates = const [],
    this.specialties = const [],
    this.query = '',
    this.governorate, // null = كل المحافظات
    this.specialty, // null = كل التخصصات
    this.price = DirectoryPrice.all,
    this.topRatedOnly = false,
    this.sort = DirectorySort.nearest,
    this.errorMessage,
  });

  final DirectoryStatus status;
  final List<DoctorModel> doctors;
  final List<String> governorates;
  final List<String> specialties;
  final String query;
  final String? governorate;
  final String? specialty;
  final DirectoryPrice price;
  final bool topRatedOnly;
  final DirectorySort sort;
  final String? errorMessage;

  /// How many filter chips are active (search text not included).
  int get activeFilters =>
      (governorate != null ? 1 : 0) +
      (specialty != null ? 1 : 0) +
      (price != DirectoryPrice.all ? 1 : 0) +
      (topRatedOnly ? 1 : 0);

  bool get canReset => activeFilters > 0 || query.isNotEmpty;

  List<DoctorModel> get visible {
    final found = doctors
        .where((d) =>
            (query.isEmpty ||
                '${d.name} ${d.title} ${d.governorate} ${d.area}'
                    .contains(query)) &&
            (governorate == null || d.governorate == governorate) &&
            // المقارنة بمفتاح التخصص: «رمد» في الرئيسية تطابق
            // «طب وجراحة العيون» في بروفايل الدكتور.
            (specialty == null ||
                DoctorModel.specialtyMatches(d.specialty, specialty!)) &&
            price.matches(d.price) &&
            (!topRatedOnly || d.rating >= 4.8))
        .toList();

    // List.sort is not stable, so ties keep the original order explicitly.
    final position = {
      for (var i = 0; i < doctors.length; i++) doctors[i].id: i
    };
    found.sort((a, b) {
      final c = switch (sort) {
        DirectorySort.nearest => (a.distanceKm ?? double.infinity)
            .compareTo(b.distanceKm ?? double.infinity),
        DirectorySort.topRated => b.rating.compareTo(a.rating),
        DirectorySort.cheapest => a.price.compareTo(b.price),
      };
      return c != 0 ? c : position[a.id]!.compareTo(position[b.id]!);
    });
    return found;
  }

  DoctorsDirectoryState copyWith({
    DirectoryStatus? status,
    List<DoctorModel>? doctors,
    List<String>? governorates,
    List<String>? specialties,
    String? query,
    String? governorate,
    bool clearGovernorate = false,
    String? specialty,
    bool clearSpecialty = false,
    DirectoryPrice? price,
    bool? topRatedOnly,
    DirectorySort? sort,
    String? errorMessage,
  }) =>
      DoctorsDirectoryState(
        status: status ?? this.status,
        doctors: doctors ?? this.doctors,
        governorates: governorates ?? this.governorates,
        specialties: specialties ?? this.specialties,
        query: query ?? this.query,
        governorate:
            clearGovernorate ? null : (governorate ?? this.governorate),
        specialty: clearSpecialty ? null : (specialty ?? this.specialty),
        price: price ?? this.price,
        topRatedOnly: topRatedOnly ?? this.topRatedOnly,
        sort: sort ?? this.sort,
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        doctors,
        governorates,
        specialties,
        query,
        governorate,
        specialty,
        price,
        topRatedOnly,
        sort,
        errorMessage,
      ];
}
