import 'package:flutter_test/flutter_test.dart';
import 'package:fintrack/app/utils/formatters.dart';
import 'package:fintrack/app/utils/validators.dart';

void main() {
  group('AppFormatters', () {
    test('formats integer Rupiah correctly without decimals', () {
      expect(AppFormatters.formatRupiah(2500000), 'Rp2.500.000');
      expect(AppFormatters.formatRupiah(150000), 'Rp150.000');
      expect(AppFormatters.formatRupiah(25000), 'Rp25.000');
      expect(AppFormatters.formatRupiah(0), 'Rp0');
      expect(AppFormatters.formatRupiah(-50000), '-Rp50.000');
    });

    test('formats signed Rupiah for income and expense', () {
      expect(
        AppFormatters.formatSignedRupiah(150000, isIncome: true),
        '+Rp150.000',
      );
      expect(
        AppFormatters.formatSignedRupiah(25000, isIncome: false),
        '-Rp25.000',
      );
    });

    test('parses Rupiah input digits safely as integer', () {
      expect(AppFormatters.parseRupiahInput('2.500.000'), 2500000);
      expect(AppFormatters.parseRupiahInput('Rp 150.000'), 150000);
      expect(AppFormatters.parseRupiahInput(''), 0);
    });
  });

  group('AppValidators', () {
    test('validates email format', () {
      expect(AppValidators.email(''), isNotNull);
      expect(AppValidators.email('invalid-email'), isNotNull);
      expect(AppValidators.email('mahasiswa@kampus.ac.id'), isNull);
    });

    test('validates password and confirmation', () {
      expect(AppValidators.password('12345'), isNotNull);
      expect(AppValidators.password('123456'), isNull);
      expect(AppValidators.confirmPassword('123456', '654321'), isNotNull);
      expect(AppValidators.confirmPassword('123456', '123456'), isNull);
    });

    test('validates positive integer amount', () {
      expect(AppValidators.amount(''), isNotNull);
      expect(AppValidators.amount('0'), isNotNull);
      expect(AppValidators.amount('25.000'), isNull);
    });
  });
}
