import 'package:flutter_test/flutter_test.dart';
import 'package:warmups/warmup3/email_rule.dart';

void main() {
  test('validateEmail', () {
    expect(validateEmail('a@b.kz'), isNull);
    expect(validateEmail(''), 'Enter an email');
    expect(validateEmail('a@b'), 'Not an email');
    expect(validateEmail(' a b@c.kz'), 'Not an email');
  });
}
