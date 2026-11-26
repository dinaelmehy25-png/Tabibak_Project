import 'package:tabibak/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

import '../../../../../core/storage/hive_service.dart';
import 'appointment_demo.dart';

enum AppointmentStatus {
  upcoming,
  pendingPayment,
  completed,
  cancelled,
}

class AppointmentModel {
  final String id;
  final String doctorName;
  final String specialty;
  final String location;
  final String doctorIcon;
  final String dateLabel;
  final String timeLabel;
  final String visitType;
  final double price;
  final AppointmentStatus status;
  final String? queueNumber;
  final String? cancellationReason;
  final int rescheduleCount;
  final String? lastRescheduledAt;
  final String? referenceNumber;
  final String? paymentCode;
  final String? paymentMethod;

  const AppointmentModel({
    required this.id,
    required this.doctorName,
    this.specialty = 'استشاري الباطنية والسكر',
    this.location = 'شبين الكوم - برج الأطباء',
    this.doctorIcon = '👨‍⚕️',
    required this.dateLabel,
    required this.timeLabel,
    required this.visitType,
    required this.price,
    required this.status,
    this.queueNumber,
    this.cancellationReason,
    this.rescheduleCount = 0,
    this.lastRescheduledAt,
    this.referenceNumber,
    this.paymentCode,
    this.paymentMethod,
  });

  factory AppointmentModel.legacy({
    String id = 'apt_101',
    String doctorName = 'د. أحمد حسام',
    String specialty = 'استشاري الباطنية والسكر',
    String location = 'شبين الكوم - برج الأطباء',
    String doctorIcon = '👨‍⚕️',
    String? dateLabel,
    String? dateText,
    String? timeLabel,
    String? timeText,
    String? visitType,
    String? consultationType,
    double? price,
    double? consultationFee,
    dynamic status = AppointmentStatus.upcoming,
    String? queueNumber,
    String? cancellationReason,
    int rescheduleCount = 0,
    String? lastRescheduledAt,
    String? referenceNumber,
    String? paymentCode,
    String? paymentMethod,
  }) {
    return AppointmentModel(
      id: id,
      doctorName: doctorName,
      specialty: specialty,
      location: location,
      doctorIcon: doctorIcon,
      dateLabel: dateText ?? dateLabel ?? 'السبت 14 نوفمبر',
      timeLabel: timeText ?? timeLabel ?? '05:00 م',
      visitType: consultationType ?? visitType ?? 'كشف',
      price: consultationFee ?? price ?? 250.0,
      status: status is AppointmentStatus ? status : _parseStatus(status),
      queueNumber: queueNumber,
      cancellationReason: cancellationReason,
      rescheduleCount: rescheduleCount,
      lastRescheduledAt: lastRescheduledAt,
      referenceNumber: referenceNumber,
      paymentCode: paymentCode,
      paymentMethod: paymentMethod,
    );
  }

  String get dateText => dateLabel;
  String get timeText => timeLabel;
  String get consultationType => visitType;
  double get consultationFee => price;

  AppointmentModel copyWith({
    String? id,
    String? doctorName,
    String? specialty,
    String? location,
    String? doctorIcon,
    String? dateLabel,
    String? dateText,
    String? timeLabel,
    String? timeText,
    String? visitType,
    String? consultationType,
    double? price,
    double? consultationFee,
    dynamic status,
    String? queueNumber,
    String? cancellationReason,
    int? rescheduleCount,
    String? lastRescheduledAt,
    String? referenceNumber,
    String? paymentCode,
    String? paymentMethod,
  }) {
    AppointmentStatus resolvedStatus = this.status;
    if (status is AppointmentStatus) {
      resolvedStatus = status;
    } else if (status != null) {
      resolvedStatus = _parseStatus(status);
    }

    return AppointmentModel(
      id: id ?? this.id,
      doctorName: doctorName ?? this.doctorName,
      specialty: specialty ?? this.specialty,
      location: location ?? this.location,
      doctorIcon: doctorIcon ?? this.doctorIcon,
      dateLabel: dateText ?? dateLabel ?? this.dateLabel,
      timeLabel: timeText ?? timeLabel ?? this.timeLabel,
      visitType: consultationType ?? visitType ?? this.visitType,
      price: consultationFee ?? price ?? this.price,
      status: resolvedStatus,
      queueNumber: queueNumber ?? this.queueNumber,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      rescheduleCount: rescheduleCount ?? this.rescheduleCount,
      lastRescheduledAt: lastRescheduledAt ?? this.lastRescheduledAt,
      referenceNumber: referenceNumber ?? this.referenceNumber,
      paymentCode: paymentCode ?? this.paymentCode,
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }

  AppointmentModel withPaymentPending() {
    return copyWith(status: AppointmentStatus.pendingPayment);
  }

  AppointmentModel withConfirmedPayment({String? reference}) {
    final trimmedRef = reference?.trim();
    final existingRef = referenceNumber?.trim();
    final resolvedRef = (trimmedRef != null && trimmedRef.isNotEmpty)
        ? trimmedRef
        : ((existingRef != null && existingRef.isNotEmpty)
            ? existingRef
            : AppointmentDemo.sampleReferenceNumber);

    return copyWith(
      status: AppointmentStatus.upcoming,
      referenceNumber: resolvedRef,
    );
  }

  Future<AppointmentModel> persistConfirmedPayment({
    String? reference,
  }) async {
    final updated = withConfirmedPayment(reference: reference);
    try {
      await HiveService.saveBookingDraft(updated.toMap());
    } catch (_) {}
    return updated;
  }

  AppointmentModel withAmanPendingPayment({
    String? paymentCode,
    String? referenceNumber,
    double? totalAmount,
  }) {
    final trimmedCode = paymentCode?.trim();
    final existingCode = this.paymentCode?.trim();
    final resolvedCode = (trimmedCode != null && trimmedCode.isNotEmpty)
        ? trimmedCode
        : ((existingCode != null && existingCode.isNotEmpty)
            ? existingCode
            : AppointmentDemo.sampleAmanPaymentCode);

    final trimmedRef = referenceNumber?.trim();
    final existingRef = this.referenceNumber?.trim();
    final resolvedRef = (trimmedRef != null && trimmedRef.isNotEmpty)
        ? trimmedRef
        : ((existingRef != null && existingRef.isNotEmpty)
            ? existingRef
            : AppointmentDemo.sampleAmanReferenceNumber);

    return copyWith(
      status: AppointmentStatus.pendingPayment,
      paymentCode: resolvedCode,
      referenceNumber: resolvedRef,
      price: totalAmount ?? price,
    );
  }

  Future<AppointmentModel> persistPendingAmanPayment({
    String? paymentCode,
    String? referenceNumber,
    double? totalAmount,
  }) async {
    final updated = withAmanPendingPayment(
      paymentCode: paymentCode,
      referenceNumber: referenceNumber,
      totalAmount: totalAmount,
    );
    try {
      await HiveService.saveBookingDraft(updated.toMap());
    } catch (_) {}
    return updated;
  }

  static AppointmentStatus _parseStatus(dynamic raw) {
    final value = raw?.toString().trim().toLowerCase() ?? '';
    switch (value) {
      case 'pendingpayment':
      case 'pending_payment':
      case 'pending':
      case 'بانتظار الدفع':
        return AppointmentStatus.pendingPayment;
      case 'completed':
      case 'done':
      case 'مكتمل':
        return AppointmentStatus.completed;
      case 'cancelled':
      case 'canceled':
      case 'ملغي':
        return AppointmentStatus.cancelled;
      case 'upcoming':
      case 'confirmed':
      case 'webview_confirmed':
      case 'قادم':
      default:
        return AppointmentStatus.upcoming;
    }
  }

  Map<String, dynamic> toStorageMap() {
    return {
      'id': id,
      'doctorName': doctorName,
      'specialty': specialty,
      'location': location,
      'doctorIcon': doctorIcon,
      'dateLabel': dateLabel,
      'timeLabel': timeLabel,
      'dateText': dateLabel,
      'timeText': timeLabel,
      'visitType': visitType,
      'consultationType': visitType,
      'price': price,
      'consultationFee': price,
      'status': status.name,
      'queueNumber': queueNumber,
      'cancellationReason': cancellationReason,
      'rescheduleCount': rescheduleCount,
      'lastRescheduledAt': lastRescheduledAt,
      'referenceNumber': referenceNumber,
      'paymentCode': paymentCode,
      'paymentMethod': paymentMethod,
    };
  }

  Map<String, dynamic> toMap() => toStorageMap();

  factory AppointmentModel.fromMap(Map<dynamic, dynamic> map) {
    final status = _parseStatus(map['status']);

    final rawPrice = map['price'] ?? map['consultationFee'];
    final double parsedPrice = rawPrice is num
        ? rawPrice.toDouble()
        : double.tryParse(rawPrice?.toString() ?? '') ?? 250.0;

    final rawReschedule = map['rescheduleCount'];
    final int parsedReschedule = rawReschedule is int
        ? rawReschedule
        : int.tryParse(rawReschedule?.toString() ?? '') ?? 0;

    final resolvedDate =
        (map['dateLabel']?.toString().trim().isNotEmpty == true)
            ? map['dateLabel'].toString().trim()
            : (map['dateText']?.toString().trim().isNotEmpty == true)
                ? map['dateText'].toString().trim()
                : (map['date']?.toString().trim().isNotEmpty == true)
                    ? map['date'].toString().trim()
                    : 'السبت 14 نوفمبر';

    final resolvedTime =
        (map['timeLabel']?.toString().trim().isNotEmpty == true)
            ? map['timeLabel'].toString().trim()
            : (map['timeText']?.toString().trim().isNotEmpty == true)
                ? map['timeText'].toString().trim()
                : (map['time']?.toString().trim().isNotEmpty == true)
                    ? map['time'].toString().trim()
                    : '05:00 م';

    final resolvedVisit =
        (map['visitType']?.toString().trim().isNotEmpty == true)
            ? map['visitType'].toString().trim()
            : (map['consultationType']?.toString().trim().isNotEmpty == true)
                ? map['consultationType'].toString().trim()
                : 'كشف';

    return AppointmentModel(
      id: map['id']?.toString().trim().isNotEmpty == true
          ? map['id'].toString().trim()
          : 'apt_101',
      doctorName: map['doctorName']?.toString().trim().isNotEmpty == true
          ? map['doctorName'].toString().trim()
          : 'د. أحمد حسام',
      specialty: map['specialty']?.toString().trim().isNotEmpty == true
          ? map['specialty'].toString().trim()
          : 'استشاري الباطنية والسكر',
      location: map['location']?.toString().trim().isNotEmpty == true
          ? map['location'].toString().trim()
          : 'شبين الكوم - برج الأطباء',
      doctorIcon: map['doctorIcon']?.toString().trim().isNotEmpty == true
          ? map['doctorIcon'].toString().trim()
          : '👨‍⚕️',
      dateLabel: resolvedDate,
      timeLabel: resolvedTime,
      visitType: resolvedVisit,
      price: parsedPrice,
      status: status,
      queueNumber: map['queueNumber']?.toString(),
      cancellationReason: map['cancellationReason']?.toString(),
      rescheduleCount: parsedReschedule,
      lastRescheduledAt: map['lastRescheduledAt']?.toString(),
      referenceNumber: map['referenceNumber']?.toString(),
      paymentCode: map['paymentCode']?.toString(),
      paymentMethod: map['paymentMethod']?.toString(),
    );
  }

  static AppointmentModel fromDraftOrDemo({
    AppointmentModel? appointment,
    String? appointmentId,
    String? dateText,
    String? timeText,
  }) {
    AppointmentModel base = appointment ??
        const AppointmentModel(
          id: 'apt_101',
          doctorName: 'د. أحمد حسام',
          specialty: 'استشاري الباطنية والسكر',
          location: 'شبين الكوم - برج الأطباء',
          doctorIcon: '👨‍⚕️',
          dateLabel: 'السبت 14 نوفمبر',
          timeLabel: '05:00 م',
          visitType: 'كشف',
          price: 250.0,
          status: AppointmentStatus.upcoming,
          queueNumber: '12',
          referenceNumber: AppointmentDemo.sampleReferenceNumber,
        );

    try {
      final draft = HiveService.getBookingDraft();
      if (draft != null && draft.isNotEmpty) {
        final fromDraft = AppointmentModel.fromMap(draft);
        base = base.copyWith(
          id: appointment?.id ?? fromDraft.id,
          doctorName: appointment?.doctorName ?? fromDraft.doctorName,
          specialty: appointment?.specialty ?? fromDraft.specialty,
          location: appointment?.location ?? fromDraft.location,
          doctorIcon: appointment?.doctorIcon ?? fromDraft.doctorIcon,
          dateLabel: dateText ?? appointment?.dateLabel ?? fromDraft.dateLabel,
          timeLabel: timeText ?? appointment?.timeLabel ?? fromDraft.timeLabel,
          visitType: appointment?.visitType ?? fromDraft.visitType,
          price: appointment?.price ?? fromDraft.price,
          status: appointment?.status ?? fromDraft.status,
          queueNumber: appointment?.queueNumber ?? fromDraft.queueNumber,
          referenceNumber:
              appointment?.referenceNumber ?? fromDraft.referenceNumber,
          paymentCode: appointment?.paymentCode ?? fromDraft.paymentCode,
          paymentMethod: appointment?.paymentMethod ?? fromDraft.paymentMethod,
        );
      }
    } catch (_) {}

    return base.copyWith(
      id: (appointmentId != null && appointmentId.trim().isNotEmpty)
          ? appointmentId.trim()
          : base.id,
      dateLabel: (dateText != null && dateText.trim().isNotEmpty)
          ? dateText.trim()
          : base.dateLabel,
      timeLabel: (timeText != null && timeText.trim().isNotEmpty)
          ? timeText.trim()
          : base.timeLabel,
    );
  }

  static String resolveId({
    String? explicitId,
    AppointmentModel? appointment,
    String fallback = 'apt_101',
  }) {
    if (explicitId != null && explicitId.trim().isNotEmpty) {
      return explicitId.trim();
    }
    if (appointment != null && appointment.id.trim().isNotEmpty) {
      return appointment.id.trim();
    }
    return fallback;
  }

  String get statusLabel {
    switch (status) {
      case AppointmentStatus.upcoming:
        return 'قادم';
      case AppointmentStatus.pendingPayment:
        return 'بانتظار الدفع';
      case AppointmentStatus.completed:
        return 'مكتمل';
      case AppointmentStatus.cancelled:
        return 'ملغي';
    }
  }

  Color get statusColor {
    switch (status) {
      case AppointmentStatus.upcoming:
        return AppColors.primary;
      case AppointmentStatus.pendingPayment:
        return const Color(0xFFD9822B);
      case AppointmentStatus.completed:
        return const Color(0xFF2E7D32);
      case AppointmentStatus.cancelled:
        return const Color(0xFFC62828);
    }
  }
}
