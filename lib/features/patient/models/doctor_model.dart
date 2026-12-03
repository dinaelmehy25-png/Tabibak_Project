// TODO(tabibak): implement doctor_model

import 'dart:typed_data';

import 'package:equatable/equatable.dart';

class ReviewModel extends Equatable {
  final String name;
  final int rating;
  final String comment;
  final String timeAgo;

  const ReviewModel({
    required this.name,
    required this.rating,
    required this.comment,
    required this.timeAgo,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      name: json['name'] ?? '',
      rating: json['rating'] ?? 0,
      comment: json['comment'] ?? '',
      timeAgo: json['timeAgo'] ?? '',
    );
  }
  @override
  List<Object?> get props => [name, rating, comment, timeAgo];
}

class DoctorProfileModel extends Equatable {
  final String id;
  final String name;
  final String specialty;
  final double rating;
  final int reviewsCount;
  final int price;
  final int waitMinutes;
  final int experienceYears;
  final int patientsCount;
  final String bio;
  final List<String> services;
  final String address;
  final String workingHours;
  final Map<int, int> ratingPercents; // star -> percent
  final List<ReviewModel> reviews;

  /// صورة بروفايل الدكتور المنشورة من Firestore (null = نعرض الأيقونة).
  final Uint8List? photoBytes;

  /// الإحصائيات والتقييمات دي حقيقية ولا ديمو؟ false للدكتور المنشور
  /// (الحقيقي) عشان الشاشة تخفي أرقام الخبرة والمرضى والتقييمات بدل ما
  /// تعرض أرقام ثابتة وهمية عليه.
  final bool hasVerifiedStats;

  const DoctorProfileModel({
    required this.id,
    required this.name,
    required this.specialty,
    required this.rating,
    required this.reviewsCount,
    required this.price,
    required this.waitMinutes,
    required this.experienceYears,
    required this.patientsCount,
    required this.bio,
    required this.services,
    required this.address,
    required this.workingHours,
    required this.ratingPercents,
    required this.reviews,
    this.hasVerifiedStats = true,
    this.photoBytes,
  });

  factory DoctorProfileModel.fromJson(Map<String, dynamic> json) {
    final percents = <int, int>{};
    (json['ratingPercents'] as Map<String, dynamic>? ?? {}).forEach(
      (star, value) => percents[int.parse(star)] = value as int,
    );

    return DoctorProfileModel(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      specialty: json['specialty'] ?? '',
      rating: (json['rating'] ?? 0).toDouble(),
      reviewsCount: json['reviewsCount'] ?? 0,
      price: json['price'] ?? 0,
      waitMinutes: json['waitMinutes'] ?? 0,
      experienceYears: json['experienceYears'] ?? 0,
      patientsCount: json['patientsCount'] ?? 0,
      bio: json['bio'] ?? '',
      services: List<String>.from(json['services'] ?? []),
      address: json['address'] ?? '',
      workingHours: json['workingHours'] ?? '',
      ratingPercents: percents,
      reviews: (json['reviews'] as List? ?? [])
          .map((e) => ReviewModel.fromJson(e))
          .toList(),
      hasVerifiedStats: json['hasVerifiedStats'] ?? true,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        specialty,
        rating,
        reviewsCount,
        price,
        waitMinutes,
        experienceYears,
        patientsCount,
        bio,
        services,
        address,
        workingHours,
        ratingPercents,
        reviews,
        hasVerifiedStats,
      ];
}
