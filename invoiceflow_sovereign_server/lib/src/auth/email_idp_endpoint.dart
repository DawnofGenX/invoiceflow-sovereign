import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';

/// Serverpod email/password IDP with the product's password policy and
/// product-specific sign-up completion handled by [AppAuthEndpoint].
class EmailIdpEndpoint extends EmailIdpBaseEndpoint {
  static const _commonPasswords = {
    '123456789012',
    'password1234',
    'password12345',
    'qwertyuiop12',
    'letmein12345',
    'welcome12345',
    'admin1234567',
    'changeme1234',
    'invoiceflow123',
    'invoiceflow2026',
    'meridian1234',
  };

  static bool isStrongPassword(String password) {
    if (password.length < 12 || password.length > 128) return false;
    if (password.trim() != password) return false;
    if (_commonPasswords.contains(password.toLowerCase())) return false;
    return true;
  }

  @override
  Future<AuthSuccess> finishRegistration(
    Session session, {
    required String registrationToken,
    required String password,
  }) async {
    if (!isStrongPassword(password)) {
      throw EmailAccountRequestException(
        reason: EmailAccountRequestExceptionReason.policyViolation,
      );
    }
    return super.finishRegistration(
      session,
      registrationToken: registrationToken,
      password: password,
    );
  }

  @override
  Future<void> finishPasswordReset(
    Session session, {
    required String finishPasswordResetToken,
    required String newPassword,
  }) async {
    if (!isStrongPassword(newPassword)) {
      throw EmailAccountPasswordResetException(
        reason: EmailAccountPasswordResetExceptionReason.policyViolation,
      );
    }
    return super.finishPasswordReset(
      session,
      finishPasswordResetToken: finishPasswordResetToken,
      newPassword: newPassword,
    );
  }
}
