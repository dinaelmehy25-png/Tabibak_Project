import 'package:flutter_test/flutter_test.dart';
import 'package:tabibak/core/utils/validator_extension.dart';

void main() {
  test('egyptian phone', () {
    expect('1012345678'.validateEgyptianPhone, isNull);
    expect('0123'.validateEgyptianPhone, isNotNull);
  });
  test('national id', () {
    expect('29001011234567'.validateNationalId, isNull);
    expect('123'.validateNationalId, isNotNull);
  });
  test('otp', () {
    expect('123456'.validateOtp6, isNull);
    expect('12345'.validateOtp6, isNotNull);
  });
  test('password match', () {
    expect('abc12345'.validateMatches('abc12345'), isNull);
    expect('abc12345'.validateMatches('x'), isNotNull);
  });
}
