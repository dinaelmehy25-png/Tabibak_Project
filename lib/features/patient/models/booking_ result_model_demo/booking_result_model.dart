import 'package:tabibak/core/storage/hive_service.dart';

class BookingResultModel {
  final String doctorName;
  final String appointmentDate;
  final String appointmentTime;
  final String statusText;
  final String referenceNumber;
  final bool isWaitlist;

  const BookingResultModel({
    required this.doctorName,
    required this.appointmentDate,
    required this.appointmentTime,
    required this.statusText,
    required this.referenceNumber,
    required this.isWaitlist,
  });

  Map toDraftMap() {
    return {
      'doctorName': doctorName,
      'date': appointmentDate,
      'time': appointmentTime,
      'statusText': statusText,
      'referenceNumber': referenceNumber,
      'isWaitlist': isWaitlist,
    };
  }

  Map toUpcomingMap() {
    return {
      'doctorName': doctorName,
      'date': appointmentDate,
      'time': appointmentTime,
      'referenceNumber': referenceNumber,
      'status': 'confirmed',
    };
  }

  Future<void> persistResult() async {
    await HiveService.saveBookingDraft(toDraftMap());

    if (!isWaitlist) {
      final upcoming = HiveService.getUpcomingAppointments();
      final exists = upcoming.any((item) {
        if (item is Map) {
          return item['referenceNumber'] == referenceNumber ||
              (item['doctorName'] == doctorName &&
                  item['date'] == appointmentDate &&
                  item['time'] == appointmentTime);
        }
        return false;
      });

      if (!exists) {
        upcoming.add(toUpcomingMap());
        await HiveService.saveUpcomingAppointments(upcoming);
      }
    }
  }
}
