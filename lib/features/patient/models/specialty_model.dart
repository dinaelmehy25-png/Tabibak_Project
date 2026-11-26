import 'package:equatable/equatable.dart';

/// تخصص طبي في الصفحة الرئيسية للمريض (اسم + إيموجي).
class SpecialtyModel extends Equatable {
  const SpecialtyModel({
    required this.id,
    required this.name,
    required this.icon,
  });

  final String id;
  final String name;
  final String icon;

  @override
  List<Object?> get props => [id, name, icon];
}
