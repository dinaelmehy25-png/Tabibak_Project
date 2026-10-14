import 'package:flutter_test/flutter_test.dart';
import 'package:tabibak/core/utils/validators.dart';

void main() {
  test('egyptian phone', () {
    expect(Validators.egyptianPhone('1012345678'), isNull);
    expect(Validators.egyptianPhone('0123'), isNotNull);
  });
  test('national id', () {
    expect(Validators.nationalId('29001011234567'), isNull);
    expect(Validators.nationalId('123'), isNotNull);
  });
  test('otp', () {
    expect(Validators.otp6('123456'), isNull);
    expect(Validators.otp6('12345'), isNotNull);
  });
}
