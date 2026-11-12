import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/validation/field_check.dart';
import 'package:sunbula/core/validation/validation_failure.dart';
import 'package:sunbula/core/validation/validators.dart';

void main() {
  group('phone', () {
    test('phone accepts 0944123456, +963944123456, 00963 944 123 456 and '
        '٠٩٤٤١٢٣٤٥٦', () {
      for (final phone in [
        '0944123456',
        '+963944123456',
        '00963 944 123 456',
        '٠٩٤٤١٢٣٤٥٦',
      ]) {
        expect(Validators.phone(phone), isNull, reason: phone);
      }
    });

    test('also accepts dashes, spaces around it and Persian digits', () {
      for (final phone in [
        '0944-123-456',
        ' 0944 123 456 ',
        '+963 944-123-456',
        '۰۹۴۴۱۲۳۴۵۶',
      ]) {
        expect(Validators.phone(phone), isNull, reason: phone);
      }
    });

    test('phone rejects 0944', () {
      expect(Validators.phone('0944'), ValidationFailure.invalidPhone);
    });

    test('rejects letters and an empty value', () {
      for (final phone in ['abc', '', '09441234567890', '0911111111']) {
        expect(
          Validators.phone(phone),
          ValidationFailure.invalidPhone,
          reason: phone,
        );
      }
    });
  });

  group('required', () {
    test('required rejects spaces', () {
      expect(Validators.required('   '), ValidationFailure.required);
      expect(Validators.required(''), ValidationFailure.required);
    });

    test('accepts any other text', () {
      expect(Validators.required(' a '), isNull);
    });
  });

  group('password', () {
    test('password rejects 7 characters', () {
      expect(
        Validators.password('1234567'),
        ValidationFailure.passwordTooShort,
      );
    });

    test('accepts 8 to 128 characters', () {
      expect(Validators.password('12345678'), isNull);
      expect(Validators.password('a' * 128), isNull);
    });

    test('rejects more than 128 characters', () {
      expect(Validators.password('a' * 129), ValidationFailure.passwordTooLong);
    });

    test('confirmMatches compares exactly', () {
      expect(Validators.confirmMatches('secret-123', 'secret-123'), isNull);
      expect(
        Validators.confirmMatches('secret-123 ', 'secret-123'),
        ValidationFailure.confirmMismatch,
      );
    });
  });

  group('codes', () {
    test('inviteCode accepts k7mq-2x9p', () {
      expect(Validators.inviteCode('k7mq-2x9p'), isNull);
    });

    test('codes ignore spaces, dashes and case', () {
      expect(Validators.inviteCode(' K7MQ 2X9P '), isNull);
      expect(Validators.transferCode('ab12-CD34'), isNull);
    });

    test('codes must be eight letters and digits', () {
      for (final code in ['K7MQ2X9', 'K7MQ2X9PQ', 'K7MQ2X9!', '']) {
        expect(
          Validators.inviteCode(code),
          ValidationFailure.invalidInviteCode,
          reason: code,
        );
        expect(
          Validators.transferCode(code),
          ValidationFailure.invalidTransferCode,
          reason: code,
        );
      }
    });
  });

  group('names', () {
    test('are 1 to 120 characters once trimmed', () {
      expect(Validators.personName('  خالد  '), isNull);
      expect(Validators.studentName('أ' * 120), isNull);
      expect(Validators.circleName('حلقة الفجر'), isNull);
      expect(Validators.personName('   '), ValidationFailure.invalidPersonName);
      expect(
        Validators.studentName('أ' * 121),
        ValidationFailure.invalidStudentName,
      );
      expect(Validators.circleName(''), ValidationFailure.invalidCircleName);
    });
  });

  test('scheduleDays needs at least one day', () {
    expect(Validators.scheduleDays(const {}), ValidationFailure.noScheduleDays);
    expect(Validators.scheduleDays(const {0, 2}), isNull);
  });

  group('compose', () {
    test('compose returns the first failure', () {
      expect(
        Validators.compose('', const [Validators.required, Validators.phone]),
        ValidationFailure.required,
      );
      expect(
        Validators.compose('0944', const [
          Validators.required,
          Validators.phone,
        ]),
        ValidationFailure.invalidPhone,
      );
      expect(
        Validators.compose('0944123456', const [
          Validators.required,
          Validators.phone,
        ]),
        isNull,
      );
    });
  });

  group('FieldCheck', () {
    test('shows nothing until submitted, then follows each edit', () {
      var value = '';
      final check = FieldCheck(() => Validators.required(value));

      expect(check.failure, isNull);
      expect(check.submit(), ValidationFailure.required);
      expect(check.failure, ValidationFailure.required);

      value = 'x';
      expect(check.failure, isNull);
      value = ' ';
      expect(check.failure, ValidationFailure.required);

      check.reset();
      expect(check.failure, isNull);
    });
  });

  group('phones in one form', () {
    test('canonicalPhone reads a number as the server stores it', () {
      expect(Validators.canonicalPhone('0944 123 456'), '+963944123456');
      expect(Validators.canonicalPhone('٠٩٤٤١٢٣٤٥٦'), '+963944123456');
      expect(Validators.canonicalPhone('00963944123456'), '+963944123456');
      expect(Validators.canonicalPhone('12'), isNull);
    });

    test('repeatedPhones marks every later copy of a number', () {
      expect(
        Validators.repeatedPhones([
          '0944123456',
          '0955000111',
          '+963 944 123 456',
          '',
          '0944-123-456',
        ]),
        {2, 4},
      );
      expect(Validators.repeatedPhones(['', '']), isEmpty);
    });
  });
}
