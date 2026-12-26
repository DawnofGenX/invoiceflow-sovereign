import 'package:invoiceflow_sovereign_server/src/services/seed_service.dart';
import 'package:test/test.dart';

void main() {
  group('SeedService.resolveSeedPassword', () {
    test('prefers passwords map over environment and trims whitespace', () {
      final result = SeedService.resolveSeedPassword(
        passwords: {'demoOperatorPassword': '  from-passwords  '},
        environment: {'DEMO_OPERATOR_PASSWORD': 'from-env'},
        passwordKey: 'demoOperatorPassword',
        envKey: 'DEMO_OPERATOR_PASSWORD',
      );
      expect(result, 'from-passwords');
    });

    test('falls back to environment when passwords entry is empty', () {
      final result = SeedService.resolveSeedPassword(
        passwords: {'demoOperatorPassword': '   '},
        environment: {'DEMO_OPERATOR_PASSWORD': '  from-env  '},
        passwordKey: 'demoOperatorPassword',
        envKey: 'DEMO_OPERATOR_PASSWORD',
      );
      expect(result, 'from-env');
    });

    test('returns null when both sources are missing or blank', () {
      final result = SeedService.resolveSeedPassword(
        passwords: {'demoOperatorPassword': ''},
        environment: {'DEMO_OPERATOR_PASSWORD': '   '},
        passwordKey: 'demoOperatorPassword',
        envKey: 'DEMO_OPERATOR_PASSWORD',
      );
      expect(result, isNull);
    });
  });

  group('SeedService.reconcileDemoAuthAccount', () {
    test('syncs password for linked demo account when syncDemoPasswords is true', () async {
      var foundCalled = false;
      var createCalled = false;
      String? updatedPassword;

      final id = await SeedService.reconcileDemoAuthAccount(
        email: 'operator@demo.invoiceflow.local',
        existingAuthUserId: 'auth-1',
        configuredPassword: '  new-secret-password  ',
        syncDemoPasswords: true,
        findExistingAuthUserId: () async {
          foundCalled = true;
          return null;
        },
        createAuthAccount: (_) async {
          createCalled = true;
          return 'auth-new';
        },
        updatePassword: (pwd) async {
          updatedPassword = pwd;
        },
      );

      expect(id, 'auth-1');
      expect(foundCalled, isFalse);
      expect(createCalled, isFalse);
      expect(updatedPassword, 'new-secret-password');
    });

    test('skips password sync for linked demo account by default (syncDemoPasswords: false)', () async {
      var foundCalled = false;
      var createCalled = false;
      var updateCalled = false;

      final id = await SeedService.reconcileDemoAuthAccount(
        email: 'operator@demo.invoiceflow.local',
        existingAuthUserId: 'auth-1',
        configuredPassword: 'new-secret-password',
        findExistingAuthUserId: () async {
          foundCalled = true;
          return null;
        },
        createAuthAccount: (_) async {
          createCalled = true;
          return 'auth-new';
        },
        updatePassword: (_) async {
          updateCalled = true;
        },
      );

      expect(id, 'auth-1');
      expect(foundCalled, isFalse);
      expect(createCalled, isFalse);
      expect(updateCalled, isFalse);
    });

    test('is a no-op for linked demo account when password is null/empty', () async {
      var updateCalled = false;
      var foundCalled = false;
      var createCalled = false;

      for (final pwd in [null, '', '   ']) {
        final id = await SeedService.reconcileDemoAuthAccount(
          email: 'manager@demo.invoiceflow.local',
          existingAuthUserId: 'auth-2',
          configuredPassword: pwd,
          findExistingAuthUserId: () async {
            foundCalled = true;
            return null;
          },
          createAuthAccount: (_) async {
            createCalled = true;
            return 'auth-new';
          },
          updatePassword: (_) async {
            updateCalled = true;
          },
        );
        expect(id, 'auth-2');
      }

      expect(updateCalled, isFalse);
      expect(foundCalled, isFalse);
      expect(createCalled, isFalse);
    });

    test('never updates password for non-demo email', () async {
      var updateCalled = false;

      final id = await SeedService.reconcileDemoAuthAccount(
        email: 'alice@example.com',
        existingAuthUserId: 'auth-alice',
        configuredPassword: 'some-password',
        syncDemoPasswords: true,
        findExistingAuthUserId: () async => null,
        createAuthAccount: (_) async => 'auth-new',
        updatePassword: (_) async {
          updateCalled = true;
        },
      );

      expect(id, 'auth-alice');
      expect(updateCalled, isFalse);
    });

    test('creates account for unlinked demo user when none exists and password set', () async {
      String? createdPassword;
      var updateCalled = false;

      final id = await SeedService.reconcileDemoAuthAccount(
        email: 'auditor@demo.invoiceflow.local',
        existingAuthUserId: null,
        configuredPassword: 'fresh-password',
        findExistingAuthUserId: () async => null,
        createAuthAccount: (pwd) async {
          createdPassword = pwd;
          return 'auth-created';
        },
        updatePassword: (_) async {
          updateCalled = true;
        },
      );

      expect(id, 'auth-created');
      expect(createdPassword, 'fresh-password');
      expect(updateCalled, isFalse);
    });

    test('logs warning and returns null when unlinked demo user lacks password', () async {
      String? warning;
      var createCalled = false;

      final id = await SeedService.reconcileDemoAuthAccount(
        email: 'operator@demo.invoiceflow.local',
        existingAuthUserId: null,
        configuredPassword: null,
        findExistingAuthUserId: () async => null,
        createAuthAccount: (_) async {
          createCalled = true;
          return 'auth-created';
        },
        updatePassword: (_) async {},
        logWarning: (msg) => warning = msg,
      );

      expect(id, isNull);
      expect(createCalled, isFalse);
      expect(warning, isNotNull);
      expect(warning, contains('operator@demo.invoiceflow.local'));
    });

    test('updates password and returns existing id for unlinked demo user with existing account', () async {
      String? updatedPassword;
      var createCalled = false;

      final id = await SeedService.reconcileDemoAuthAccount(
        email: 'operator@demo.invoiceflow.local',
        existingAuthUserId: null,
        configuredPassword: 'rotated-password',
        syncDemoPasswords: true,
        findExistingAuthUserId: () async => 'auth-existing',
        createAuthAccount: (_) async {
          createCalled = true;
          return 'auth-created';
        },
        updatePassword: (pwd) async {
          updatedPassword = pwd;
        },
      );

      expect(id, 'auth-existing');
      expect(createCalled, isFalse);
      expect(updatedPassword, 'rotated-password');
    });
  });
}
