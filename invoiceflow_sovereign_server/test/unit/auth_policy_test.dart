import 'package:invoiceflow_sovereign_server/src/auth/email_idp_endpoint.dart';
import 'package:test/test.dart';

void main() {
  test(
    'password policy requires 12-128 chars and rejects common passwords',
    () {
      expect(
        EmailIdpEndpoint.isStrongPassword('Operator!Meridian2026'),
        isTrue,
      );
      expect(EmailIdpEndpoint.isStrongPassword('Manager!Meridian2026'), isTrue);
      expect(EmailIdpEndpoint.isStrongPassword('Auditor!Meridian2026'), isTrue);

      expect(EmailIdpEndpoint.isStrongPassword('short!12345'), isFalse);
      expect(EmailIdpEndpoint.isStrongPassword('x' * 129), isFalse);
      expect(EmailIdpEndpoint.isStrongPassword('invoiceflow123'), isFalse);
      expect(EmailIdpEndpoint.isStrongPassword('Password1234'), isFalse);
      expect(EmailIdpEndpoint.isStrongPassword(' password12345 '), isFalse);
    },
  );
}
