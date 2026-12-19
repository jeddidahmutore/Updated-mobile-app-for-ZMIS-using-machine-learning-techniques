// Smoke tests for ZMIS pure logic that runs without the backend.

import 'package:flutter_test/flutter_test.dart';

import 'package:zmis/constants/roles.dart';
import 'package:zmis/utils/validators.dart';

void main() {
  group('Validators', () {
    test('email rejects empty and malformed input', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.email('inspector@zmis.gov.zm'), isNull);
    });

    test('password requires at least 8 characters', () {
      expect(Validators.password('short'), isNotNull);
      expect(Validators.password('longenough'), isNull);
    });

    test('confirm password must match', () {
      expect(Validators.confirmPassword('abcdefgh', 'abcdefgi'), isNotNull);
      expect(Validators.confirmPassword('abcdefgh', 'abcdefgh'), isNull);
    });
  });

  test('all four dashboard roles are defined', () {
    expect(UserRoles.allRoles, ['admin', 'regulator', 'analyst', 'inspector']);
  });
}
