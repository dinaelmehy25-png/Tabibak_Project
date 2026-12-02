import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:tabibak/features/notifications/cubit/notifications_cubit.dart';
import 'package:tabibak/features/patient/models/booking_%20result_model_demo/booking_doctor.dart';
import 'package:tabibak/features/patient/models/published_doctors_model.dart';
import 'package:tabibak/features/patient/views/book_appointment_screen.dart';

import '../../notifications/models/notification_model.dart';
import '../../notifications/views/notification_kind_ui.dart';

class PatientAlertsScreen extends StatelessWidget {
  const PatientAlertsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NotificationsCubit()..load('patient:me'),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: const Color(0xFFF4F8F8),
          body: SafeArea(
            child: BlocBuilder<NotificationsCubit, NotificationsState>(
              builder: (context, state) {
                if (state.status == NotificationsStatus.failure) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('تعذّر تحميل التنبيهات',
                            style: TextStyle(fontFamily: 'Cairo')),
                        TextButton(
                          onPressed: context.read<NotificationsCubit>().retry,
                          child: const Text('إعادة المحاولة',
                              style: TextStyle(fontFamily: 'Cairo')),
                        ),
                      ],
                    ),
                  );
                }
                if (state.status != NotificationsStatus.ready) {
                  return const Center(child: CircularProgressIndicator());
                }
                return _body(context, state);
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, NotificationsState state) {
    final cubit = context.read<NotificationsCubit>();
    final unread = state.unreadCount();
    final allRead = unread == 0;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            ' Patient Alerts',
            style: TextStyle(
              color: Color(0xFF113F42),
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          // Header Card
          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.symmetric(horizontal: 18.0, vertical: 20.0),
            decoration: BoxDecoration(
              color: const Color(0xFF1B7A7E),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.notifications_rounded,
                            color: Colors.white, size: 24),
                        SizedBox(width: 8),
                        Text(
                          'التنبيهات والإشعارات',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ],
                    ),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.2),
                      ),
                      child: const Icon(Icons.chevron_right_rounded,
                          color: Colors.white, size: 22),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: allRead ? null : cubit.markAllRead,
                      child: Text(
                        'تحديد الكل كمقروء',
                        style: TextStyle(
                          color: allRead
                              ? Colors.white.withOpacity(0.55)
                              : Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ),
                    Text(
                      allRead
                          ? 'لا توجد تنبيهات جديدة'
                          : '$unread تنبيهات غير مقروءة',
                      style: const TextStyle(
                        color: Color(0xFFEAF5F5),
                        fontSize: 13,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Filter Tabs (الكل، المواعيد، قائمة الانتظار)
          Row(
            children: [
              Expanded(
                  child: _tab(context, null, 'الكل', state.unreadCount(),
                      state.tab == null)),
              const SizedBox(width: 6),
              Expanded(
                  child: _tab(
                      context,
                      NotificationGroup.appointments,
                      'المواعيد',
                      state.unreadCount(NotificationGroup.appointments),
                      state.tab == NotificationGroup.appointments)),
              const SizedBox(width: 6),
              Expanded(
                  child: _tab(
                      context,
                      NotificationGroup.queue,
                      'قائمة الانتظار',
                      state.unreadCount(NotificationGroup.queue),
                      state.tab == NotificationGroup.queue)),
            ],
          ),
          const SizedBox(height: 16),

          // Cards
          if (state.visible.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text('لا توجد تنبيهات هنا',
                    style: TextStyle(fontFamily: 'Cairo')),
              ),
            )
          else
            for (final n in state.visible) ...[
              _alertCard(context, n),
              const SizedBox(height: 12),
            ],
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _tab(BuildContext context, NotificationGroup? group, String title,
      int count, bool isSelected) {
    return GestureDetector(
      onTap: () => context.read<NotificationsCubit>().selectTab(group),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1B7A7E) : Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: const Color(0xFF1B7A7E), width: 1.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isSelected ? Colors.white : const Color(0xFF1B7A7E),
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cairo',
                ),
              ),
            ),
            if (count > 0) ...[
              const SizedBox(width: 4),
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected
                      ? Colors.white.withOpacity(0.3)
                      : const Color(0xFFEAF5F5),
                ),
                child: Center(
                  child: Text(
                    '$count',
                    style: TextStyle(
                      color:
                          isSelected ? Colors.white : const Color(0xFF1B7A7E),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// زرار «تأكيد الحجز الآن» في إشعار «موعد متاح»: يفتح شاشة الحجز على نفس
  /// الدكتور واليوم والمعاد اللي اتاح، عشان المريض يكمل التأكيد والدفع
  /// (بدل ما الزرار كان بيقفل الكارت بس). بيانات الدكتور بتتجاب من الأطباء
  /// المنشورين بالاسم، ولو مش موجود يتبنى كارت باسمه من الإشعار نفسه.
  void _openOfferedSlot(NotificationModel n) {
    final doctorName = n.data['doctorName']?.toString() ?? '';
    if (doctorName.isEmpty) return;
    BookingDoctor? doctor;
    for (final d in PublishedDoctorsModel.docs()) {
      if (d['name']?.toString() == doctorName) {
        doctor = BookingDoctor(
          id: d['id']?.toString() ?? '',
          name: doctorName,
          specialty: (d['title']?.toString().trim().isNotEmpty == true)
              ? d['title'].toString()
              : (d['specialty']?.toString() ?? ''),
          location: d['address']?.toString() ?? '',
          rating: (d['rating'] as num?)?.toDouble() ?? 4.5,
          price: (d['price'] as num?)?.toInt() ?? 350,
        );
        break;
      }
    }
    doctor ??= BookingDoctor(
      id: '',
      name: doctorName,
      specialty: '',
      location: '',
      rating: 4.5,
      price: 350,
    );
    Get.to(() => BookAppointmentScreen(
          doctor: doctor,
          initialDate: n.data['date']?.toString(),
          initialTime: n.data['time']?.toString(),
        ));
  }

  Widget _alertCard(BuildContext context, NotificationModel n) {
    final cubit = context.read<NotificationsCubit>();
    final bold = const TextStyle(
      color: Color(0xFF113F42),
      fontSize: 12.5,
      fontWeight: FontWeight.bold,
      fontFamily: 'Cairo',
    );
    return GestureDetector(
      onTap: () => cubit.markRead(n.id),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFF1B7A7E).withOpacity(0.3),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!n.isRead)
                  Container(
                    margin: const EdgeInsets.only(top: 6, left: 10),
                    width: 9,
                    height: 9,
                    decoration: const BoxDecoration(
                      color: Color(0xFF1B7A7E),
                      shape: BoxShape.circle,
                    ),
                  )
                else
                  const SizedBox(width: 19),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        n.displayTitle,
                        style: const TextStyle(
                          color: Color(0xFF113F42),
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Cairo',
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text.rich(
                        TextSpan(
                          children: notificationSpans(
                              n.displayBody, n.highlights,
                              bold: bold),
                          style: TextStyle(
                            color: Colors.grey[700],
                            fontSize: 12.5,
                            fontFamily: 'Cairo',
                            height: 1.3,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        n.timeLabel(),
                        style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 11,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF5F5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    n.isDone ? Icons.check_rounded : n.kind.icon,
                    color: const Color(0xFF1B7A7E),
                    size: 24,
                  ),
                ),
              ],
            ),
            if (n.actionLabel != null && !n.isDone) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () {
                    cubit.performAction(n.id);
                    // «موعد متاح» من قائمة الانتظار: افتح الحجز على نفس المعاد
                    if (n.kind == NotificationKind.slotAvailable) {
                      _openOfferedSlot(n);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B7A7E),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    n.actionLabel!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
