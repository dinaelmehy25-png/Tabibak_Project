import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

part 'live_queue_state.dart';

class LiveQueueCubit extends Cubit<LiveQueueState> {
  LiveQueueCubit() : super(LiveQueueLoading());

  void fetchLiveQueueData() {
    emit(LiveQueueLoading());

    // جلب البيانات (يمكن استبدالها بـ API حقيقي أو Firebase)
    Future.delayed(const Duration(milliseconds: 400), () {
      emit(LiveQueueLoaded(
        myQueueNumber: 12,
        currentInsideQueue: 10,
        progressValue: 0.75, // نسبة التقدم الدائرية المتغيرة ديناميكياً
      ));
    });
  }

  // دالة لتحديث البيانات فورياً عند دخول أو خروج مرضى جدد في الطابور
  void updateQueueStatus(
      {required int newMyQueue,
      required int newInside,
      required double newProgress}) {
    emit(LiveQueueLoaded(
      myQueueNumber: newMyQueue,
      currentInsideQueue: newInside,
      progressValue: newProgress,
    ));
  }
}
