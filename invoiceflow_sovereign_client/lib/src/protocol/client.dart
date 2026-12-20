/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'package:http/http.dart' as _i85jenna;
import 'package:invoiceflow_sovereign_client/src/protocol/audit_entry.dart'
    as _if8kuz07;
import 'package:invoiceflow_sovereign_client/src/protocol/greetings/greeting.dart'
    as _iozludxc;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'protocol.dart' as _il2as5qe;

/// By extending [EmailOtpIdpBaseEndpoint], the email identity provider
/// endpoints, including the passwordless sign-in with one-time passwords, are
/// made available on the server and enable the corresponding sign-in widget on
/// the client.
///
/// Extend [EmailIdpBaseEndpoint] instead for the password based sign-in only.
/// {@category Endpoint}
class EndpointEmailIdp extends _iaic.EndpointEmailOtpIdpBase {
  EndpointEmailIdp(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'emailIdp';

  /// Starts a passwordless login by sending a one-time password to [email].
  ///
  /// The code is sent whether or not an account is registered for the email.
  /// If none is, verifying the code lets the user create a new account.
  ///
  /// Always returns a login request ID, which must be passed to
  /// [verifyOtpLoginCode] together with the one-time password.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the email is
  ///   not valid.
  /// - [EmailAccountRequestExceptionReason.tooManyAttempts] if too many
  ///   one-time passwords have been requested for the email.
  @override
  _ida.Future<_isc.UuidValue> startOtpLogin({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startOtpLogin',
        {'email': email},
      );

  /// Verifies a one-time password and returns a token to complete the login.
  ///
  /// If [EmailAccountOtpVerificationResult.accountExists] is `true`, pass the
  /// token to [finishOtpLogin] to sign in. Otherwise, have the user accept the
  /// terms (and optionally set a password if
  /// [EmailAccountOtpVerificationResult.allowPassword] is `true`) and pass it
  /// to [finishOtpRegistration] to create the account.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts to verify the code.
  /// - [EmailAccountRequestExceptionReason.invalid] if no request exists for
  ///   the given [otpLoginRequestId] or [verificationCode] is invalid.
  @override
  _ida.Future<_iaic.EmailAccountOtpVerificationResult> verifyOtpLoginCode({
    required _isc.UuidValue otpLoginRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<_iaic.EmailAccountOtpVerificationResult>(
    'emailIdp',
    'verifyOtpLoginCode',
    {
      'otpLoginRequestId': otpLoginRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a passwordless login for an existing account and returns a new
  /// session.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [otpLoginToken] is
  ///   invalid or no account exists for the email.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<_iacc.AuthSuccess> finishOtpLogin({
    required String otpLoginToken,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishOtpLogin',
    {'otpLoginToken': otpLoginToken},
  );

  /// Completes a passwordless login for an email without an account, by
  /// creating a new auth user with a profile and attaching the verified email
  /// to it.
  ///
  /// Must only be called after the user accepted the terms. The [password] is
  /// optional, and may only be set if
  /// [EmailAccountOtpVerificationResult.allowPassword] was `true`.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if a password is
  ///   given but not allowed, or it does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [otpLoginToken] is
  ///   invalid or an account already exists for the email.
  ///
  /// Returns a session for the newly created user.
  @override
  _ida.Future<_iacc.AuthSuccess> finishOtpRegistration({
    required String otpLoginToken,
    String? password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishOtpRegistration',
    {
      'otpLoginToken': otpLoginToken,
      'password': password,
    },
  );

  /// Logs in the user and returns a new session.
  ///
  /// Throws an [EmailAccountLoginException] in case of errors, with reason:
  /// - [EmailAccountLoginExceptionReason.invalidCredentials] if the email or
  ///   password is incorrect.
  /// - [EmailAccountLoginExceptionReason.tooManyAttempts] if there have been
  ///   too many failed login attempts.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<_iacc.AuthSuccess> login({
    required String email,
    required String password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'login',
    {
      'email': email,
      'password': password,
    },
  );

  /// Starts the registration for a new user account with an email-based login
  /// associated to it.
  ///
  /// Upon successful completion of this method, an email will have been
  /// sent to [email] with a verification link, which the user must open to
  /// complete the registration.
  ///
  /// Returns an account request ID, which can be used to complete the
  /// registration. If the email is already registered, the returned ID will not
  /// be valid.
  ///
  /// Throws an [EmailAccountRequestException] with reason
  /// [EmailAccountRequestExceptionReason.tooManyAttempts] if too many
  /// registrations have been started for [email] within the configured
  /// timeframe.
  @override
  _ida.Future<_isc.UuidValue> startRegistration({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startRegistration',
        {'email': email},
      );

  /// Verifies an account request code and returns a token
  /// that can be used to complete the account creation.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if no request exists
  ///   for the given [accountRequestId] or [verificationCode] is invalid.
  @override
  _ida.Future<String> verifyRegistrationCode({
    required _isc.UuidValue accountRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyRegistrationCode',
    {
      'accountRequestId': accountRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a new account registration, creating a new auth user with a
  /// profile and attaching the given email account to it.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [registrationToken]
  ///   is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  ///
  /// Returns a session for the newly created user.
  @override
  _ida.Future<_iacc.AuthSuccess> finishRegistration({
    required String registrationToken,
    required String password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishRegistration',
    {
      'registrationToken': registrationToken,
      'password': password,
    },
  );

  /// Requests a password reset for [email].
  ///
  /// If the email address is registered, an email with reset instructions will
  /// be send out. If the email is unknown, this method will have no effect.
  ///
  /// Always returns a password reset request ID, which can be used to complete
  /// the reset. If the email is not registered, the returned ID will not be
  /// valid.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to request a password reset.
  ///
  @override
  _ida.Future<_isc.UuidValue> startPasswordReset({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startPasswordReset',
        {'email': email},
      );

  /// Verifies a password reset code and returns a finishPasswordResetToken
  /// that can be used to finish the password reset.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to verify the password reset.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// If multiple steps are required to complete the password reset, this endpoint
  /// should be overridden to return credentials for the next step instead
  /// of the credentials for setting the password.
  @override
  _ida.Future<String> verifyPasswordResetCode({
    required _isc.UuidValue passwordResetRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyPasswordResetCode',
    {
      'passwordResetRequestId': passwordResetRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a password reset request by setting a new password.
  ///
  /// The [verificationCode] returned from [verifyPasswordResetCode] is used to
  /// validate the password reset request.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.policyViolation] if the new
  ///   password does not comply with the password policy.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<void> finishPasswordReset({
    required String finishPasswordResetToken,
    required String newPassword,
  }) => caller.callServerEndpoint<void>(
    'emailIdp',
    'finishPasswordReset',
    {
      'finishPasswordResetToken': finishPasswordResetToken,
      'newPassword': newPassword,
    },
  );

  @override
  _ida.Future<bool> hasAccount() => caller.callServerEndpoint<bool>(
    'emailIdp',
    'hasAccount',
    {},
  );
}

/// By extending [RefreshJwtTokensEndpoint], the JWT token refresh endpoint
/// is made available on the server and enables automatic token refresh on the client.
/// {@category Endpoint}
class EndpointJwtRefresh extends _iacc.EndpointRefreshJwtTokens {
  EndpointJwtRefresh(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'jwtRefresh';

  /// Creates a new token pair for the given [refreshToken].
  ///
  /// If [refreshToken] is omitted, cookie-mode web clients fall back to the
  /// configured HttpOnly refresh cookie. When neither source is present this
  /// throws [RefreshTokenNotFoundException], the same public "no usable refresh
  /// credential" exception used for unknown refresh tokens.
  ///
  /// Can throw the following exceptions:
  /// -[RefreshTokenMalformedException]: refresh token is malformed and could
  ///   not be parsed. Not expected to happen for tokens issued by the server.
  /// -[RefreshTokenNotFoundException]: refresh token is unknown to the server.
  ///   Either the token was deleted or generated by a different server.
  /// -[RefreshTokenExpiredException]: refresh token has expired. Will happen
  ///   only if it has not been used within configured `refreshTokenLifetime`.
  /// -[RefreshTokenInvalidSecretException]: refresh token is incorrect, meaning
  ///   it does not refer to the current secret refresh token. This indicates
  ///   either a malfunctioning client or a malicious attempt by someone who has
  ///   obtained the refresh token. In this case the underlying refresh token
  ///   will be deleted, and access to it will expire fully when the last access
  ///   token is elapsed.
  ///
  /// This endpoint is unauthenticated, meaning the client won't include any
  /// authentication information with the call.
  @override
  _ida.Future<_iacc.AuthSuccess> refreshAccessToken({String? refreshToken}) =>
      caller.callServerEndpoint<_iacc.AuthSuccess>(
        'jwtRefresh',
        'refreshAccessToken',
        {'refreshToken': refreshToken},
        authenticated: false,
      );
}

/// Demo session endpoints (server-verified opaque tokens with RBAC roles).
/// Named AppAuthEndpoint to avoid clashing with client.auth (auth module).
/// {@category Endpoint}
class EndpointAppAuth extends _isc.EndpointRef {
  EndpointAppAuth(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'appAuth';

  /// One-click demo login for operator / manager / auditor seeded users.
  _ida.Future<String> demoLogin(String role) =>
      caller.callServerEndpoint<String>(
        'appAuth',
        'demoLogin',
        {'role': role},
      );

  _ida.Future<String> listDemoUsers() => caller.callServerEndpoint<String>(
    'appAuth',
    'listDemoUsers',
    {},
  );

  _ida.Future<String> logout(String token) => caller.callServerEndpoint<String>(
    'appAuth',
    'logout',
    {'token': token},
  );

  _ida.Future<String> me(String token) => caller.callServerEndpoint<String>(
    'appAuth',
    'me',
    {'token': token},
  );

  /// Lightweight health/attestation honesty check (does not require auth).
  _ida.Future<String> health() => caller.callServerEndpoint<String>(
    'appAuth',
    'health',
    {},
  );
}

/// {@category Endpoint}
class EndpointAttestation extends _isc.EndpointRef {
  EndpointAttestation(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'attestation';

  _ida.Future<String> getAttestation(
    String token, {
    int? invoiceId,
  }) => caller.callServerEndpoint<String>(
    'attestation',
    'getAttestation',
    {
      'token': token,
      'invoiceId': invoiceId,
    },
  );
}

/// {@category Endpoint}
class EndpointAudit extends _isc.EndpointRef {
  EndpointAudit(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'audit';

  _ida.Future<String> listEntries(
    String token, {
    int? invoiceId,
  }) => caller.callServerEndpoint<String>(
    'audit',
    'listEntries',
    {
      'token': token,
      'invoiceId': invoiceId,
    },
  );

  _ida.Future<String> verifyLedger(String token) =>
      caller.callServerEndpoint<String>(
        'audit',
        'verifyLedger',
        {'token': token},
      );

  _ida.Future<String> metrics(String token) =>
      caller.callServerEndpoint<String>(
        'audit',
        'metrics',
        {'token': token},
      );

  /// Live audit feed: initial recent entries + new rows broadcast via
  /// session.messages (in-process on Starter plan, no Redis needed).
  _ida.Stream<_if8kuz07.AuditEntry> auditStream(
    String token, {
    int? invoiceId,
  }) =>
      caller.callStreamingServerEndpoint<
        _ida.Stream<_if8kuz07.AuditEntry>,
        _if8kuz07.AuditEntry
      >(
        'audit',
        'auditStream',
        {
          'token': token,
          'invoiceId': invoiceId,
        },
        {},
      );
}

/// {@category Endpoint}
class EndpointExport extends _isc.EndpointRef {
  EndpointExport(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'export';

  _ida.Future<String> exportInvoiceBundle(
    String token,
    int invoiceId,
  ) => caller.callServerEndpoint<String>(
    'export',
    'exportInvoiceBundle',
    {
      'token': token,
      'invoiceId': invoiceId,
    },
  );

  _ida.Future<String> exportRegisterBundle(String token) =>
      caller.callServerEndpoint<String>(
        'export',
        'exportRegisterBundle',
        {'token': token},
      );

  _ida.Future<String> verifyBundle(
    String token,
    String bundleJson,
  ) => caller.callServerEndpoint<String>(
    'export',
    'verifyBundle',
    {
      'token': token,
      'bundleJson': bundleJson,
    },
  );

  _ida.Future<String> getPublicKeys(String token) =>
      caller.callServerEndpoint<String>(
        'export',
        'getPublicKeys',
        {'token': token},
      );
}

/// {@category Endpoint}
class EndpointInvoice extends _isc.EndpointRef {
  EndpointInvoice(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'invoice';

  _ida.Future<String> demoFixturesList(String token) =>
      caller.callServerEndpoint<String>(
        'invoice',
        'demoFixturesList',
        {'token': token},
      );

  /// Ingest a demo fixture server-side (used by Upload screen "try demo").
  _ida.Future<String> ingestDemo(
    String token,
    String demoId,
  ) => caller.callServerEndpoint<String>(
    'invoice',
    'ingestDemo',
    {
      'token': token,
      'demoId': demoId,
    },
  );

  /// Ingest an uploaded JSON or plain-text file (base64 content).
  /// Binary/scanned documents fail closed with local_engine_unavailable.
  _ida.Future<String> uploadInvoice(
    String token,
    String fileName,
    String fileBase64,
  ) => caller.callServerEndpoint<String>(
    'invoice',
    'uploadInvoice',
    {
      'token': token,
      'fileName': fileName,
      'fileBase64': fileBase64,
    },
  );

  _ida.Future<String> listInvoices(
    String token, {
    String? status,
  }) => caller.callServerEndpoint<String>(
    'invoice',
    'listInvoices',
    {
      'token': token,
      'status': status,
    },
  );

  _ida.Future<String> getInvoice(
    String token,
    int id,
  ) => caller.callServerEndpoint<String>(
    'invoice',
    'getInvoice',
    {
      'token': token,
      'id': id,
    },
  );

  _ida.Future<String> approve(
    String token,
    int id,
  ) => caller.callServerEndpoint<String>(
    'invoice',
    'approve',
    {
      'token': token,
      'id': id,
    },
  );

  _ida.Future<String> reject(
    String token,
    int id,
    String reason,
  ) => caller.callServerEndpoint<String>(
    'invoice',
    'reject',
    {
      'token': token,
      'id': id,
      'reason': reason,
    },
  );

  _ida.Future<String> hold(
    String token,
    int id,
    String reason,
  ) => caller.callServerEndpoint<String>(
    'invoice',
    'hold',
    {
      'token': token,
      'id': id,
      'reason': reason,
    },
  );

  _ida.Future<String> waive(
    String token,
    int id,
    String reason,
  ) => caller.callServerEndpoint<String>(
    'invoice',
    'waive',
    {
      'token': token,
      'id': id,
      'reason': reason,
    },
  );

  _ida.Future<String> verifyBankBaseline(
    String token,
    int vendorId,
  ) => caller.callServerEndpoint<String>(
    'invoice',
    'verifyBankBaseline',
    {
      'token': token,
      'vendorId': vendorId,
    },
  );

  _ida.Future<String> listVendors(String token) =>
      caller.callServerEndpoint<String>(
        'invoice',
        'listVendors',
        {'token': token},
      );
}

/// This is an example endpoint that returns a greeting message through
/// its [hello] method.
/// {@category Endpoint}
class EndpointGreeting extends _isc.EndpointRef {
  EndpointGreeting(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'greeting';

  /// Returns a personalized greeting message: "Hello {name}".
  _ida.Future<_iozludxc.Greeting> hello(String name) =>
      caller.callServerEndpoint<_iozludxc.Greeting>(
        'greeting',
        'hello',
        {'name': name},
      );
}

class Modules {
  Modules(Client client) : _client = client;

  final Client _client;

  late final _iaic.Caller serverpod_auth_idp = _iaic.Caller(_client);

  late final _iacc.Caller serverpod_auth_core = _iacc.Caller(_client);
}

class Client extends _isc.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _isc.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_isc.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
    _i85jenna.Client? httpClientOverride,
  }) : super(
         host,
         _il2as5qe.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
         httpClientOverride: httpClientOverride,
       );

  late final EndpointEmailIdp emailIdp = EndpointEmailIdp(this);

  late final EndpointJwtRefresh jwtRefresh = EndpointJwtRefresh(this);

  late final EndpointAppAuth appAuth = EndpointAppAuth(this);

  late final EndpointAttestation attestation = EndpointAttestation(this);

  late final EndpointAudit audit = EndpointAudit(this);

  late final EndpointExport export = EndpointExport(this);

  late final EndpointInvoice invoice = EndpointInvoice(this);

  late final EndpointGreeting greeting = EndpointGreeting(this);

  late final Modules modules = Modules(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'emailIdp': emailIdp,
    'jwtRefresh': jwtRefresh,
    'appAuth': appAuth,
    'attestation': attestation,
    'audit': audit,
    'export': export,
    'invoice': invoice,
    'greeting': greeting,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {
    'serverpod_auth_idp': modules.serverpod_auth_idp,
    'serverpod_auth_core': modules.serverpod_auth_core,
  };
}
