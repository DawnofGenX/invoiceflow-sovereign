/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'api_exception.dart' as _iozummgq;
import 'app_role.dart' as _iiuiw5y4;
import 'app_user.dart' as _i2j2xfrn;
import 'approval_request.dart' as _igj3lg6u;
import 'approval_rule.dart' as _i9d535yr;
import 'approval_status.dart' as _iavug3by;
import 'artifact.dart' as _i8ororvc;
import 'audit_entry.dart' as _i1613bfs;
import 'auth_session.dart' as _i1cqtl3u;
import 'bank_baseline_status.dart' as _ictgeqrg;
import 'export_bundle.dart' as _in6kj6kk;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'invoice.dart' as _ifja8moh;
import 'invoice_status.dart' as _iat4j3t6;
import 'key_registry.dart' as _ioq0zm6f;
import 'ledger_checkpoint.dart' as _ijuybtp4;
import 'purchase_order.dart' as _i4elpxu0;
import 'vendor.dart' as _ibixnps0;
import 'waiver.dart' as _i1hmh36u;
import 'workspace.dart' as _io6eoug6;
import 'workspace_invite.dart' as _iikji7re;
import 'workspace_member.dart' as _iidcmvkk;
export 'api_exception.dart';
export 'app_role.dart';
export 'app_user.dart';
export 'approval_request.dart';
export 'approval_rule.dart';
export 'approval_status.dart';
export 'artifact.dart';
export 'audit_entry.dart';
export 'auth_session.dart';
export 'bank_baseline_status.dart';
export 'export_bundle.dart';
export 'greetings/greeting.dart';
export 'invoice.dart';
export 'invoice_status.dart';
export 'key_registry.dart';
export 'ledger_checkpoint.dart';
export 'purchase_order.dart';
export 'vendor.dart';
export 'waiver.dart';
export 'workspace.dart';
export 'workspace_invite.dart';
export 'workspace_member.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_iozummgq.ApiException>,
          _isc.getType<_iiuiw5y4.AppRole>,
          _isc.getType<_i2j2xfrn.AppUser>,
          _isc.getType<_igj3lg6u.ApprovalRequest>,
          _isc.getType<_i9d535yr.ApprovalRule>,
          _isc.getType<_iavug3by.ApprovalStatus>,
          _isc.getType<_i8ororvc.Artifact>,
          _isc.getType<_i1613bfs.AuditEntry>,
          _isc.getType<_i1cqtl3u.AuthSession>,
          _isc.getType<_ictgeqrg.BankBaselineStatus>,
          _isc.getType<_in6kj6kk.ExportBundle>,
          _isc.getType<_izw8z7ou.Greeting>,
          _isc.getType<_ifja8moh.Invoice>,
          _isc.getType<_iat4j3t6.InvoiceStatus>,
          _isc.getType<_ioq0zm6f.KeyRegistry>,
          _isc.getType<_ijuybtp4.LedgerCheckpoint>,
          _isc.getType<_i4elpxu0.PurchaseOrder>,
          _isc.getType<_ibixnps0.Vendor>,
          _isc.getType<_i1hmh36u.Waiver>,
          _isc.getType<_io6eoug6.Workspace>,
          _isc.getType<_iikji7re.WorkspaceInvite>,
          _isc.getType<_iidcmvkk.WorkspaceMember>,
          _isc.getType<_iozummgq.ApiException?>,
          _isc.getType<_iiuiw5y4.AppRole?>,
          _isc.getType<_i2j2xfrn.AppUser?>,
          _isc.getType<_igj3lg6u.ApprovalRequest?>,
          _isc.getType<_i9d535yr.ApprovalRule?>,
          _isc.getType<_iavug3by.ApprovalStatus?>,
          _isc.getType<_i8ororvc.Artifact?>,
          _isc.getType<_i1613bfs.AuditEntry?>,
          _isc.getType<_i1cqtl3u.AuthSession?>,
          _isc.getType<_ictgeqrg.BankBaselineStatus?>,
          _isc.getType<_in6kj6kk.ExportBundle?>,
          _isc.getType<_izw8z7ou.Greeting?>,
          _isc.getType<_ifja8moh.Invoice?>,
          _isc.getType<_iat4j3t6.InvoiceStatus?>,
          _isc.getType<_ioq0zm6f.KeyRegistry?>,
          _isc.getType<_ijuybtp4.LedgerCheckpoint?>,
          _isc.getType<_i4elpxu0.PurchaseOrder?>,
          _isc.getType<_ibixnps0.Vendor?>,
          _isc.getType<_i1hmh36u.Waiver?>,
          _isc.getType<_io6eoug6.Workspace?>,
          _isc.getType<_iikji7re.WorkspaceInvite?>,
          _isc.getType<_iidcmvkk.WorkspaceMember?>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
        ],
        classNames: const [
          'ApiException',
          'AppRole',
          'AppUser',
          'ApprovalRequest',
          'ApprovalRule',
          'ApprovalStatus',
          'Artifact',
          'AuditEntry',
          'AuthSession',
          'BankBaselineStatus',
          'ExportBundle',
          'Greeting',
          'Invoice',
          'InvoiceStatus',
          'KeyRegistry',
          'LedgerCheckpoint',
          'PurchaseOrder',
          'Vendor',
          'Waiver',
          'Workspace',
          'WorkspaceInvite',
          'WorkspaceMember',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _iozummgq.ApiException) {
      return _iozummgq.ApiException.fromJson(data) as T;
    }
    if (t == _iiuiw5y4.AppRole) {
      return _iiuiw5y4.AppRole.fromJson(data) as T;
    }
    if (t == _i2j2xfrn.AppUser) {
      return _i2j2xfrn.AppUser.fromJson(data) as T;
    }
    if (t == _igj3lg6u.ApprovalRequest) {
      return _igj3lg6u.ApprovalRequest.fromJson(data) as T;
    }
    if (t == _i9d535yr.ApprovalRule) {
      return _i9d535yr.ApprovalRule.fromJson(data) as T;
    }
    if (t == _iavug3by.ApprovalStatus) {
      return _iavug3by.ApprovalStatus.fromJson(data) as T;
    }
    if (t == _i8ororvc.Artifact) {
      return _i8ororvc.Artifact.fromJson(data) as T;
    }
    if (t == _i1613bfs.AuditEntry) {
      return _i1613bfs.AuditEntry.fromJson(data) as T;
    }
    if (t == _i1cqtl3u.AuthSession) {
      return _i1cqtl3u.AuthSession.fromJson(data) as T;
    }
    if (t == _ictgeqrg.BankBaselineStatus) {
      return _ictgeqrg.BankBaselineStatus.fromJson(data) as T;
    }
    if (t == _in6kj6kk.ExportBundle) {
      return _in6kj6kk.ExportBundle.fromJson(data) as T;
    }
    if (t == _izw8z7ou.Greeting) {
      return _izw8z7ou.Greeting.fromJson(data) as T;
    }
    if (t == _ifja8moh.Invoice) {
      return _ifja8moh.Invoice.fromJson(data) as T;
    }
    if (t == _iat4j3t6.InvoiceStatus) {
      return _iat4j3t6.InvoiceStatus.fromJson(data) as T;
    }
    if (t == _ioq0zm6f.KeyRegistry) {
      return _ioq0zm6f.KeyRegistry.fromJson(data) as T;
    }
    if (t == _ijuybtp4.LedgerCheckpoint) {
      return _ijuybtp4.LedgerCheckpoint.fromJson(data) as T;
    }
    if (t == _i4elpxu0.PurchaseOrder) {
      return _i4elpxu0.PurchaseOrder.fromJson(data) as T;
    }
    if (t == _ibixnps0.Vendor) {
      return _ibixnps0.Vendor.fromJson(data) as T;
    }
    if (t == _i1hmh36u.Waiver) {
      return _i1hmh36u.Waiver.fromJson(data) as T;
    }
    if (t == _io6eoug6.Workspace) {
      return _io6eoug6.Workspace.fromJson(data) as T;
    }
    if (t == _iikji7re.WorkspaceInvite) {
      return _iikji7re.WorkspaceInvite.fromJson(data) as T;
    }
    if (t == _iidcmvkk.WorkspaceMember) {
      return _iidcmvkk.WorkspaceMember.fromJson(data) as T;
    }
    if (t == _isc.getType<_iozummgq.ApiException?>()) {
      return (data != null ? _iozummgq.ApiException.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iiuiw5y4.AppRole?>()) {
      return (data != null ? _iiuiw5y4.AppRole.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i2j2xfrn.AppUser?>()) {
      return (data != null ? _i2j2xfrn.AppUser.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_igj3lg6u.ApprovalRequest?>()) {
      return (data != null ? _igj3lg6u.ApprovalRequest.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i9d535yr.ApprovalRule?>()) {
      return (data != null ? _i9d535yr.ApprovalRule.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iavug3by.ApprovalStatus?>()) {
      return (data != null ? _iavug3by.ApprovalStatus.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i8ororvc.Artifact?>()) {
      return (data != null ? _i8ororvc.Artifact.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i1613bfs.AuditEntry?>()) {
      return (data != null ? _i1613bfs.AuditEntry.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i1cqtl3u.AuthSession?>()) {
      return (data != null ? _i1cqtl3u.AuthSession.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ictgeqrg.BankBaselineStatus?>()) {
      return (data != null ? _ictgeqrg.BankBaselineStatus.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_in6kj6kk.ExportBundle?>()) {
      return (data != null ? _in6kj6kk.ExportBundle.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ifja8moh.Invoice?>()) {
      return (data != null ? _ifja8moh.Invoice.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iat4j3t6.InvoiceStatus?>()) {
      return (data != null ? _iat4j3t6.InvoiceStatus.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ioq0zm6f.KeyRegistry?>()) {
      return (data != null ? _ioq0zm6f.KeyRegistry.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ijuybtp4.LedgerCheckpoint?>()) {
      return (data != null ? _ijuybtp4.LedgerCheckpoint.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i4elpxu0.PurchaseOrder?>()) {
      return (data != null ? _i4elpxu0.PurchaseOrder.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ibixnps0.Vendor?>()) {
      return (data != null ? _ibixnps0.Vendor.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i1hmh36u.Waiver?>()) {
      return (data != null ? _i1hmh36u.Waiver.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_io6eoug6.Workspace?>()) {
      return (data != null ? _io6eoug6.Workspace.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iikji7re.WorkspaceInvite?>()) {
      return (data != null ? _iikji7re.WorkspaceInvite.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iidcmvkk.WorkspaceMember?>()) {
      return (data != null ? _iidcmvkk.WorkspaceMember.fromJson(data) : null)
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _iozummgq.ApiException => 'ApiException',
      _iiuiw5y4.AppRole => 'AppRole',
      _i2j2xfrn.AppUser => 'AppUser',
      _igj3lg6u.ApprovalRequest => 'ApprovalRequest',
      _i9d535yr.ApprovalRule => 'ApprovalRule',
      _iavug3by.ApprovalStatus => 'ApprovalStatus',
      _i8ororvc.Artifact => 'Artifact',
      _i1613bfs.AuditEntry => 'AuditEntry',
      _i1cqtl3u.AuthSession => 'AuthSession',
      _ictgeqrg.BankBaselineStatus => 'BankBaselineStatus',
      _in6kj6kk.ExportBundle => 'ExportBundle',
      _izw8z7ou.Greeting => 'Greeting',
      _ifja8moh.Invoice => 'Invoice',
      _iat4j3t6.InvoiceStatus => 'InvoiceStatus',
      _ioq0zm6f.KeyRegistry => 'KeyRegistry',
      _ijuybtp4.LedgerCheckpoint => 'LedgerCheckpoint',
      _i4elpxu0.PurchaseOrder => 'PurchaseOrder',
      _ibixnps0.Vendor => 'Vendor',
      _i1hmh36u.Waiver => 'Waiver',
      _io6eoug6.Workspace => 'Workspace',
      _iikji7re.WorkspaceInvite => 'WorkspaceInvite',
      _iidcmvkk.WorkspaceMember => 'WorkspaceMember',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'invoiceflow_sovereign.',
        '',
      );
    }

    switch (data) {
      case _iozummgq.ApiException():
        return 'ApiException';
      case _iiuiw5y4.AppRole():
        return 'AppRole';
      case _i2j2xfrn.AppUser():
        return 'AppUser';
      case _igj3lg6u.ApprovalRequest():
        return 'ApprovalRequest';
      case _i9d535yr.ApprovalRule():
        return 'ApprovalRule';
      case _iavug3by.ApprovalStatus():
        return 'ApprovalStatus';
      case _i8ororvc.Artifact():
        return 'Artifact';
      case _i1613bfs.AuditEntry():
        return 'AuditEntry';
      case _i1cqtl3u.AuthSession():
        return 'AuthSession';
      case _ictgeqrg.BankBaselineStatus():
        return 'BankBaselineStatus';
      case _in6kj6kk.ExportBundle():
        return 'ExportBundle';
      case _izw8z7ou.Greeting():
        return 'Greeting';
      case _ifja8moh.Invoice():
        return 'Invoice';
      case _iat4j3t6.InvoiceStatus():
        return 'InvoiceStatus';
      case _ioq0zm6f.KeyRegistry():
        return 'KeyRegistry';
      case _ijuybtp4.LedgerCheckpoint():
        return 'LedgerCheckpoint';
      case _i4elpxu0.PurchaseOrder():
        return 'PurchaseOrder';
      case _ibixnps0.Vendor():
        return 'Vendor';
      case _i1hmh36u.Waiver():
        return 'Waiver';
      case _io6eoug6.Workspace():
        return 'Workspace';
      case _iikji7re.WorkspaceInvite():
        return 'WorkspaceInvite';
      case _iidcmvkk.WorkspaceMember():
        return 'WorkspaceMember';
    }
    className = _iaic.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'ApiException') {
      return deserialize<_iozummgq.ApiException>(data['data']);
    }
    if (dataClassName == 'AppRole') {
      return deserialize<_iiuiw5y4.AppRole>(data['data']);
    }
    if (dataClassName == 'AppUser') {
      return deserialize<_i2j2xfrn.AppUser>(data['data']);
    }
    if (dataClassName == 'ApprovalRequest') {
      return deserialize<_igj3lg6u.ApprovalRequest>(data['data']);
    }
    if (dataClassName == 'ApprovalRule') {
      return deserialize<_i9d535yr.ApprovalRule>(data['data']);
    }
    if (dataClassName == 'ApprovalStatus') {
      return deserialize<_iavug3by.ApprovalStatus>(data['data']);
    }
    if (dataClassName == 'Artifact') {
      return deserialize<_i8ororvc.Artifact>(data['data']);
    }
    if (dataClassName == 'AuditEntry') {
      return deserialize<_i1613bfs.AuditEntry>(data['data']);
    }
    if (dataClassName == 'AuthSession') {
      return deserialize<_i1cqtl3u.AuthSession>(data['data']);
    }
    if (dataClassName == 'BankBaselineStatus') {
      return deserialize<_ictgeqrg.BankBaselineStatus>(data['data']);
    }
    if (dataClassName == 'ExportBundle') {
      return deserialize<_in6kj6kk.ExportBundle>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_izw8z7ou.Greeting>(data['data']);
    }
    if (dataClassName == 'Invoice') {
      return deserialize<_ifja8moh.Invoice>(data['data']);
    }
    if (dataClassName == 'InvoiceStatus') {
      return deserialize<_iat4j3t6.InvoiceStatus>(data['data']);
    }
    if (dataClassName == 'KeyRegistry') {
      return deserialize<_ioq0zm6f.KeyRegistry>(data['data']);
    }
    if (dataClassName == 'LedgerCheckpoint') {
      return deserialize<_ijuybtp4.LedgerCheckpoint>(data['data']);
    }
    if (dataClassName == 'PurchaseOrder') {
      return deserialize<_i4elpxu0.PurchaseOrder>(data['data']);
    }
    if (dataClassName == 'Vendor') {
      return deserialize<_ibixnps0.Vendor>(data['data']);
    }
    if (dataClassName == 'Waiver') {
      return deserialize<_i1hmh36u.Waiver>(data['data']);
    }
    if (dataClassName == 'Workspace') {
      return deserialize<_io6eoug6.Workspace>(data['data']);
    }
    if (dataClassName == 'WorkspaceInvite') {
      return deserialize<_iikji7re.WorkspaceInvite>(data['data']);
    }
    if (dataClassName == 'WorkspaceMember') {
      return deserialize<_iidcmvkk.WorkspaceMember>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iaic.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('invoiceflow_sovereign', this);
    _iacc.Protocol().registerHostProtocol('invoiceflow_sovereign', this);
  }

  @override
  String getModuleName() => 'invoiceflow_sovereign';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
