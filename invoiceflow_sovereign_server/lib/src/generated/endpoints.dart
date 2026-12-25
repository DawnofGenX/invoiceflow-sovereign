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
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import '../auth/email_idp_endpoint.dart' as _iuc1hd5t;
import '../auth/jwt_refresh_endpoint.dart' as _inwq3ztq;
import '../endpoints/app_auth_endpoint.dart' as _ifrhcmrx;
import '../endpoints/attestation_endpoint.dart' as _ih8j44d0;
import '../endpoints/audit_endpoint.dart' as _irhfmlkv;
import '../endpoints/export_endpoint.dart' as _i0kmk8zv;
import '../endpoints/invoice_endpoint.dart' as _ito116jz;
import '../greetings/greeting_endpoint.dart' as _il624ik7;

class Endpoints extends _is.EndpointDispatch {
  @override
  void initializeEndpoints(_is.Server server) {
    initializeOwnEndpoints(server);
    modules['serverpod_auth_idp'] = _iais.Endpoints()
      ..initializeOwnEndpoints(server);
    modules['serverpod_auth_core'] = _iacs.Endpoints()
      ..initializeOwnEndpoints(server);
  }

  @override
  void initializeOwnEndpoints(_is.Server server) {
    var endpoints = <String, _is.Endpoint>{
      'emailIdp': _iuc1hd5t.EmailIdpEndpoint()
        ..initialize(
          server,
          'emailIdp',
          null,
        ),
      'jwtRefresh': _inwq3ztq.JwtRefreshEndpoint()
        ..initialize(
          server,
          'jwtRefresh',
          null,
        ),
      'appAuth': _ifrhcmrx.AppAuthEndpoint()
        ..initialize(
          server,
          'appAuth',
          null,
        ),
      'attestation': _ih8j44d0.AttestationEndpoint()
        ..initialize(
          server,
          'attestation',
          null,
        ),
      'audit': _irhfmlkv.AuditEndpoint()
        ..initialize(
          server,
          'audit',
          null,
        ),
      'export': _i0kmk8zv.ExportEndpoint()
        ..initialize(
          server,
          'export',
          null,
        ),
      'invoice': _ito116jz.InvoiceEndpoint()
        ..initialize(
          server,
          'invoice',
          null,
        ),
      'greeting': _il624ik7.GreetingEndpoint()
        ..initialize(
          server,
          'greeting',
          null,
        ),
    };
    connectors['emailIdp'] = _is.EndpointConnector(
      name: 'emailIdp',
      endpoint: endpoints['emailIdp']!,
      methodConnectors: {
        'finishRegistration': _is.MethodConnector(
          name: 'finishRegistration',
          params: {
            'registrationToken': _is.ParameterDescription(
              name: 'registrationToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishRegistration(
                    session,
                    registrationToken: params['registrationToken'],
                    password: params['password'],
                  ),
        ),
        'finishPasswordReset': _is.MethodConnector(
          name: 'finishPasswordReset',
          params: {
            'finishPasswordResetToken': _is.ParameterDescription(
              name: 'finishPasswordResetToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'newPassword': _is.ParameterDescription(
              name: 'newPassword',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishPasswordReset(
                    session,
                    finishPasswordResetToken:
                        params['finishPasswordResetToken'],
                    newPassword: params['newPassword'],
                  ),
        ),
        'login': _is.MethodConnector(
          name: 'login',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint).login(
                    session,
                    email: params['email'],
                    password: params['password'],
                  ),
        ),
        'startRegistration': _is.MethodConnector(
          name: 'startRegistration',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startRegistration(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyRegistrationCode': _is.MethodConnector(
          name: 'verifyRegistrationCode',
          params: {
            'accountRequestId': _is.ParameterDescription(
              name: 'accountRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .verifyRegistrationCode(
                    session,
                    accountRequestId: params['accountRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'startPasswordReset': _is.MethodConnector(
          name: 'startPasswordReset',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startPasswordReset(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyPasswordResetCode': _is.MethodConnector(
          name: 'verifyPasswordResetCode',
          params: {
            'passwordResetRequestId': _is.ParameterDescription(
              name: 'passwordResetRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .verifyPasswordResetCode(
                    session,
                    passwordResetRequestId: params['passwordResetRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'hasAccount': _is.MethodConnector(
          name: 'hasAccount',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .hasAccount(session),
        ),
      },
    );
    connectors['jwtRefresh'] = _is.EndpointConnector(
      name: 'jwtRefresh',
      endpoint: endpoints['jwtRefresh']!,
      methodConnectors: {
        'refreshAccessToken': _is.MethodConnector(
          name: 'refreshAccessToken',
          params: {
            'refreshToken': _is.ParameterDescription(
              name: 'refreshToken',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['jwtRefresh'] as _inwq3ztq.JwtRefreshEndpoint)
                      .refreshAccessToken(
                        session,
                        refreshToken: params['refreshToken'],
                      ),
        ),
      },
    );
    connectors['appAuth'] = _is.EndpointConnector(
      name: 'appAuth',
      endpoint: endpoints['appAuth']!,
      methodConnectors: {
        'bootstrap': _is.MethodConnector(
          name: 'bootstrap',
          params: {
            'preferredWorkspaceId': _is.ParameterDescription(
              name: 'preferredWorkspaceId',
              type: _is.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['appAuth'] as _ifrhcmrx.AppAuthEndpoint).bootstrap(
                    session,
                    preferredWorkspaceId: params['preferredWorkspaceId'],
                  ),
        ),
        'completeSignup': _is.MethodConnector(
          name: 'completeSignup',
          params: {
            'fullName': _is.ParameterDescription(
              name: 'fullName',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'workspaceName': _is.ParameterDescription(
              name: 'workspaceName',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'inviteCode': _is.ParameterDescription(
              name: 'inviteCode',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['appAuth'] as _ifrhcmrx.AppAuthEndpoint)
                  .completeSignup(
                    session,
                    params['fullName'],
                    params['workspaceName'],
                    params['inviteCode'],
                  ),
        ),
        'logout': _is.MethodConnector(
          name: 'logout',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['appAuth'] as _ifrhcmrx.AppAuthEndpoint).logout(
                    session,
                    params['token'],
                  ),
        ),
        'me': _is.MethodConnector(
          name: 'me',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['appAuth'] as _ifrhcmrx.AppAuthEndpoint).me(
                session,
                params['token'],
              ),
        ),
        'workspaces': _is.MethodConnector(
          name: 'workspaces',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['appAuth'] as _ifrhcmrx.AppAuthEndpoint)
                  .workspaces(
                    session,
                    params['token'],
                  ),
        ),
        'switchWorkspace': _is.MethodConnector(
          name: 'switchWorkspace',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['appAuth'] as _ifrhcmrx.AppAuthEndpoint)
                  .switchWorkspace(
                    session,
                    params['token'],
                    params['workspaceId'],
                  ),
        ),
        'renameWorkspace': _is.MethodConnector(
          name: 'renameWorkspace',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'name': _is.ParameterDescription(
              name: 'name',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['appAuth'] as _ifrhcmrx.AppAuthEndpoint)
                  .renameWorkspace(
                    session,
                    params['token'],
                    params['name'],
                  ),
        ),
        'listMembers': _is.MethodConnector(
          name: 'listMembers',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['appAuth'] as _ifrhcmrx.AppAuthEndpoint)
                  .listMembers(
                    session,
                    params['token'],
                  ),
        ),
        'updateMemberRole': _is.MethodConnector(
          name: 'updateMemberRole',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'memberId': _is.ParameterDescription(
              name: 'memberId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'role': _is.ParameterDescription(
              name: 'role',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['appAuth'] as _ifrhcmrx.AppAuthEndpoint)
                  .updateMemberRole(
                    session,
                    params['token'],
                    params['memberId'],
                    params['role'],
                  ),
        ),
        'removeMember': _is.MethodConnector(
          name: 'removeMember',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'memberId': _is.ParameterDescription(
              name: 'memberId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['appAuth'] as _ifrhcmrx.AppAuthEndpoint)
                  .removeMember(
                    session,
                    params['token'],
                    params['memberId'],
                  ),
        ),
        'leaveWorkspace': _is.MethodConnector(
          name: 'leaveWorkspace',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['appAuth'] as _ifrhcmrx.AppAuthEndpoint)
                  .leaveWorkspace(
                    session,
                    params['token'],
                  ),
        ),
        'createInvite': _is.MethodConnector(
          name: 'createInvite',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'role': _is.ParameterDescription(
              name: 'role',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['appAuth'] as _ifrhcmrx.AppAuthEndpoint)
                  .createInvite(
                    session,
                    params['token'],
                    params['role'],
                  ),
        ),
        'listInvites': _is.MethodConnector(
          name: 'listInvites',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['appAuth'] as _ifrhcmrx.AppAuthEndpoint)
                  .listInvites(
                    session,
                    params['token'],
                  ),
        ),
        'revokeInvite': _is.MethodConnector(
          name: 'revokeInvite',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'inviteId': _is.ParameterDescription(
              name: 'inviteId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['appAuth'] as _ifrhcmrx.AppAuthEndpoint)
                  .revokeInvite(
                    session,
                    params['token'],
                    params['inviteId'],
                  ),
        ),
        'redeemInvite': _is.MethodConnector(
          name: 'redeemInvite',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'code': _is.ParameterDescription(
              name: 'code',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['appAuth'] as _ifrhcmrx.AppAuthEndpoint)
                  .redeemInvite(
                    session,
                    params['token'],
                    params['code'],
                  ),
        ),
        'health': _is.MethodConnector(
          name: 'health',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['appAuth'] as _ifrhcmrx.AppAuthEndpoint)
                  .health(session),
        ),
      },
    );
    connectors['attestation'] = _is.EndpointConnector(
      name: 'attestation',
      endpoint: endpoints['attestation']!,
      methodConnectors: {
        'getAttestation': _is.MethodConnector(
          name: 'getAttestation',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'invoiceId': _is.ParameterDescription(
              name: 'invoiceId',
              type: _is.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['attestation'] as _ih8j44d0.AttestationEndpoint)
                      .getAttestation(
                        session,
                        params['token'],
                        invoiceId: params['invoiceId'],
                      ),
        ),
      },
    );
    connectors['audit'] = _is.EndpointConnector(
      name: 'audit',
      endpoint: endpoints['audit']!,
      methodConnectors: {
        'listEntries': _is.MethodConnector(
          name: 'listEntries',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'invoiceId': _is.ParameterDescription(
              name: 'invoiceId',
              type: _is.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['audit'] as _irhfmlkv.AuditEndpoint).listEntries(
                    session,
                    params['token'],
                    invoiceId: params['invoiceId'],
                  ),
        ),
        'verifyLedger': _is.MethodConnector(
          name: 'verifyLedger',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['audit'] as _irhfmlkv.AuditEndpoint).verifyLedger(
                    session,
                    params['token'],
                  ),
        ),
        'metrics': _is.MethodConnector(
          name: 'metrics',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['audit'] as _irhfmlkv.AuditEndpoint).metrics(
                    session,
                    params['token'],
                  ),
        ),
        'auditStream': _is.MethodStreamConnector(
          name: 'auditStream',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'invoiceId': _is.ParameterDescription(
              name: 'invoiceId',
              type: _is.getType<int?>(),
              nullable: true,
            ),
          },
          streamParams: {},
          returnType: _is.MethodStreamReturnType.streamType,
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) => (endpoints['audit'] as _irhfmlkv.AuditEndpoint).auditStream(
                session,
                params['token'],
                invoiceId: params['invoiceId'],
              ),
        ),
      },
    );
    connectors['export'] = _is.EndpointConnector(
      name: 'export',
      endpoint: endpoints['export']!,
      methodConnectors: {
        'exportInvoiceBundle': _is.MethodConnector(
          name: 'exportInvoiceBundle',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'invoiceId': _is.ParameterDescription(
              name: 'invoiceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['export'] as _i0kmk8zv.ExportEndpoint)
                  .exportInvoiceBundle(
                    session,
                    params['token'],
                    params['invoiceId'],
                  ),
        ),
        'exportRegisterBundle': _is.MethodConnector(
          name: 'exportRegisterBundle',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['export'] as _i0kmk8zv.ExportEndpoint)
                  .exportRegisterBundle(
                    session,
                    params['token'],
                  ),
        ),
        'verifyBundle': _is.MethodConnector(
          name: 'verifyBundle',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'bundleJson': _is.ParameterDescription(
              name: 'bundleJson',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['export'] as _i0kmk8zv.ExportEndpoint)
                  .verifyBundle(
                    session,
                    params['token'],
                    params['bundleJson'],
                  ),
        ),
        'getPublicKeys': _is.MethodConnector(
          name: 'getPublicKeys',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['export'] as _i0kmk8zv.ExportEndpoint)
                  .getPublicKeys(
                    session,
                    params['token'],
                  ),
        ),
      },
    );
    connectors['invoice'] = _is.EndpointConnector(
      name: 'invoice',
      endpoint: endpoints['invoice']!,
      methodConnectors: {
        'uploadInvoice': _is.MethodConnector(
          name: 'uploadInvoice',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'fileName': _is.ParameterDescription(
              name: 'fileName',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'fileBase64': _is.ParameterDescription(
              name: 'fileBase64',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['invoice'] as _ito116jz.InvoiceEndpoint)
                  .uploadInvoice(
                    session,
                    params['token'],
                    params['fileName'],
                    params['fileBase64'],
                  ),
        ),
        'uploadOcrText': _is.MethodConnector(
          name: 'uploadOcrText',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'fileName': _is.ParameterDescription(
              name: 'fileName',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'ocrText': _is.ParameterDescription(
              name: 'ocrText',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'ocrDiagnostics': _is.ParameterDescription(
              name: 'ocrDiagnostics',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'ocrLayoutJson': _is.ParameterDescription(
              name: 'ocrLayoutJson',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['invoice'] as _ito116jz.InvoiceEndpoint)
                  .uploadOcrText(
                    session,
                    params['token'],
                    params['fileName'],
                    params['ocrText'],
                    ocrDiagnostics: params['ocrDiagnostics'],
                    ocrLayoutJson: params['ocrLayoutJson'],
                  ),
        ),
        'listInvoices': _is.MethodConnector(
          name: 'listInvoices',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'status': _is.ParameterDescription(
              name: 'status',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['invoice'] as _ito116jz.InvoiceEndpoint)
                  .listInvoices(
                    session,
                    params['token'],
                    status: params['status'],
                  ),
        ),
        'getInvoice': _is.MethodConnector(
          name: 'getInvoice',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'id': _is.ParameterDescription(
              name: 'id',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['invoice'] as _ito116jz.InvoiceEndpoint)
                  .getInvoice(
                    session,
                    params['token'],
                    params['id'],
                  ),
        ),
        'approve': _is.MethodConnector(
          name: 'approve',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'id': _is.ParameterDescription(
              name: 'id',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['invoice'] as _ito116jz.InvoiceEndpoint).approve(
                    session,
                    params['token'],
                    params['id'],
                  ),
        ),
        'reject': _is.MethodConnector(
          name: 'reject',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'id': _is.ParameterDescription(
              name: 'id',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'reason': _is.ParameterDescription(
              name: 'reason',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['invoice'] as _ito116jz.InvoiceEndpoint).reject(
                    session,
                    params['token'],
                    params['id'],
                    params['reason'],
                  ),
        ),
        'hold': _is.MethodConnector(
          name: 'hold',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'id': _is.ParameterDescription(
              name: 'id',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'reason': _is.ParameterDescription(
              name: 'reason',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['invoice'] as _ito116jz.InvoiceEndpoint).hold(
                    session,
                    params['token'],
                    params['id'],
                    params['reason'],
                  ),
        ),
        'waive': _is.MethodConnector(
          name: 'waive',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'id': _is.ParameterDescription(
              name: 'id',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'reason': _is.ParameterDescription(
              name: 'reason',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['invoice'] as _ito116jz.InvoiceEndpoint).waive(
                    session,
                    params['token'],
                    params['id'],
                    params['reason'],
                  ),
        ),
        'verifyBankBaseline': _is.MethodConnector(
          name: 'verifyBankBaseline',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'vendorId': _is.ParameterDescription(
              name: 'vendorId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['invoice'] as _ito116jz.InvoiceEndpoint)
                  .verifyBankBaseline(
                    session,
                    params['token'],
                    params['vendorId'],
                  ),
        ),
        'listVendors': _is.MethodConnector(
          name: 'listVendors',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['invoice'] as _ito116jz.InvoiceEndpoint)
                  .listVendors(
                    session,
                    params['token'],
                  ),
        ),
      },
    );
    connectors['greeting'] = _is.EndpointConnector(
      name: 'greeting',
      endpoint: endpoints['greeting']!,
      methodConnectors: {
        'hello': _is.MethodConnector(
          name: 'hello',
          params: {
            'name': _is.ParameterDescription(
              name: 'name',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['greeting'] as _il624ik7.GreetingEndpoint).hello(
                    session,
                    params['name'],
                  ),
        ),
      },
    );
  }
}
