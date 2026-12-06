import 'package:flutter_test/flutter_test.dart';
import 'package:pk_rishta/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('validateAdText enforces 1 to 300 characters', () {
      expect(Validators.validateAdText(''), isNotNull);
      expect(Validators.validateAdText('   '), isNotNull);
      expect(Validators.validateAdText('a' * 301), isNotNull);
      expect(Validators.validateAdText('a' * 300), isNull);
      expect(Validators.validateAdText('Educated match in Islamabad.'), isNull);
    });

    test('validateAge enforces 18 to 100 range', () {
      expect(Validators.validateAge(''), isNotNull);
      expect(Validators.validateAge('17'), isNotNull);
      expect(Validators.validateAge('101'), isNotNull);
      expect(Validators.validateAge('abc'), isNotNull);
      expect(Validators.validateAge('18'), isNull);
      expect(Validators.validateAge('100'), isNull);
    });

    test('validateGender accepts only Male or Female', () {
      expect(Validators.validateGender(''), isNotNull);
      expect(Validators.validateGender('Other'), isNotNull);
      expect(Validators.validateGender('Male'), isNull);
      expect(Validators.validateGender('Female'), isNull);
    });

    test('validateMaritalStatus accepts documented values only', () {
      expect(Validators.validateMaritalStatus(''), isNotNull);
      expect(Validators.validateMaritalStatus('Never Married'), isNull);
      expect(Validators.validateMaritalStatus('Divorced'), isNull);
      expect(Validators.validateMaritalStatus('Widowed'), isNull);
    });

    test('validatePhoneNumber checks digit count and allowed characters', () {
      expect(Validators.validatePhoneNumber(''), isNotNull);
      expect(Validators.validatePhoneNumber('12345'), isNotNull);
      expect(Validators.validatePhoneNumber('0300-1234567'), isNull);
      expect(Validators.validatePhoneNumber('+92 300 1234567'), isNull);
    });

    test('validateOptionalEmail permits empty or valid emails', () {
      expect(Validators.validateOptionalEmail(''), isNull);
      expect(Validators.validateOptionalEmail('not-an-email'), isNotNull);
      expect(Validators.validateOptionalEmail('user@example.com'), isNull);
    });
  });
}
