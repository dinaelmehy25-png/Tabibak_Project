import 'package:flutter_test/flutter_test.dart';
import 'package:tabibak/core/models/queue_ticket_model.dart';
import 'package:tabibak/features/assistant/models/queue_control_model.dart';

QueueEntryModel entry(int n, TicketState s, {PaymentKind pay = PaymentKind.none, int fee = 0}) =>
    QueueEntryModel(number: n, patientName: 'مريض $n', state: s, payment: pay, fee: fee);

// جوه: 10 | التالي: 11 | انتظار: 12, 13
QueueControlModel queue({bool open = true}) => QueueControlModel(
      clinicOpen: open,
      capacity: 20,
      smartWaitlist: 0,
      current: entry(10, TicketState.inside),
      next: entry(11, TicketState.next),
      waiting: [entry(12, TicketState.waiting), entry(13, TicketState.waiting)],
      done: const [],
      absent: const [],
    );

List<int> numbers(List<QueueEntryModel> l) => [for (final e in l) e.number];

void main() {
  group('QueueControlModel', () {
    test('finishCurrent: الحالي يروح للي خلّصوا', () {
      final q = queue().finishCurrent();
      expect(q.current, isNull);
      expect(numbers(q.done), [10]);
      expect(q.done.first.state, TicketState.done);
    });

    test('enterNext: مش بيدخّل لو في حد جوه', () {
      expect(queue().enterNext(), queue());
    });

    test('enterNext: بيدخّل التالي ويطلّع اللي بعده مكانه', () {
      final q = queue().finishCurrent().enterNext(now: DateTime(2026, 1, 1));
      expect(q.current!.number, 11);
      expect(q.current!.startedAt, DateTime(2026, 1, 1));
      expect(q.next!.number, 12);
      expect(numbers(q.waiting), [13]);
    });

    test('advance: يخلّص الحالي ويدخّل التالي في خطوة', () {
      final q = queue().advance();
      expect(numbers(q.done), [10]);
      expect(q.current!.number, 11);
      expect(q.next!.number, 12);
    });

    test('advance: مفيش حاجة بتحصل لو العيادة مقفولة', () {
      expect(queue(open: false).advance(), queue(open: false));
    });

    test('advance: مفيش حاجة بتحصل لو مفيش تالي', () {
      final q = queue().markNextAbsent().markNextAbsent().markNextAbsent();
      expect(q.next, isNull);
      expect(q.advance(), q);
    });

    test('markNextAbsent: التالي يروح للغايبين واللي بعده ياخد مكانه', () {
      final q = queue().markNextAbsent();
      expect(numbers(q.absent), [11]);
      expect(q.next!.number, 12);
      expect(numbers(q.waiting), [13]);
    });

    test('pauseCurrent: الحالي يرجع أول الانتظار', () {
      final q = queue().pauseCurrent();
      expect(q.current, isNull);
      expect(numbers(q.waiting), [10, 12, 13]);
      expect(q.next!.number, 11);
    });

    test('move: تقديم وتأخير مريض في الانتظار', () {
      expect(numbers(queue().move(0, 1).waiting), [13, 12]);
      expect(queue().move(0, -1), queue()); // برا الحدود
    });

    test('markAbsent: مريض من الانتظار يتسجل غائب', () {
      final q = queue().markAbsent(1);
      expect(numbers(q.absent), [13]);
      expect(numbers(q.waiting), [12]);
    });

    test('الأرقام: المنتظرين واللي دخلوا والكاش', () {
      final q = QueueControlModel(
        clinicOpen: true,
        capacity: 20,
        smartWaitlist: 0,
        current: entry(10, TicketState.inside),
        next: entry(11, TicketState.next),
        waiting: [entry(12, TicketState.waiting)],
        done: [
          entry(9, TicketState.done, pay: PaymentKind.cash, fee: 350),
          entry(8, TicketState.done, pay: PaymentKind.online, fee: 350),
          entry(7, TicketState.done, pay: PaymentKind.cash, fee: 150),
        ],
        absent: const [],
      );
      expect(q.waitingCount, 2);
      expect(q.entered, 4);
      expect(q.cashTotal, 500); // الأونلاين مش كاش
    });

    test('toMap / fromMap: نفس الطابور بعد التخزين', () {
      final q = QueueControlModel.sample();
      expect(QueueControlModel.fromMap(q.toMap()), q);
    });
  });
}