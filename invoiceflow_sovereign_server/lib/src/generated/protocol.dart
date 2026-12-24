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
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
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

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_iozummgq.ApiException>,
          _is.getType<_iiuiw5y4.AppRole>,
          _is.getType<_i2j2xfrn.AppUser>,
          _is.getType<_igj3lg6u.ApprovalRequest>,
          _is.getType<_i9d535yr.ApprovalRule>,
          _is.getType<_iavug3by.ApprovalStatus>,
          _is.getType<_i8ororvc.Artifact>,
          _is.getType<_i1613bfs.AuditEntry>,
          _is.getType<_i1cqtl3u.AuthSession>,
          _is.getType<_ictgeqrg.BankBaselineStatus>,
          _is.getType<_in6kj6kk.ExportBundle>,
          _is.getType<_izw8z7ou.Greeting>,
          _is.getType<_ifja8moh.Invoice>,
          _is.getType<_iat4j3t6.InvoiceStatus>,
          _is.getType<_ioq0zm6f.KeyRegistry>,
          _is.getType<_ijuybtp4.LedgerCheckpoint>,
          _is.getType<_i4elpxu0.PurchaseOrder>,
          _is.getType<_ibixnps0.Vendor>,
          _is.getType<_i1hmh36u.Waiver>,
          _is.getType<_io6eoug6.Workspace>,
          _is.getType<_iikji7re.WorkspaceInvite>,
          _is.getType<_iidcmvkk.WorkspaceMember>,
          _is.getType<_iozummgq.ApiException?>,
          _is.getType<_iiuiw5y4.AppRole?>,
          _is.getType<_i2j2xfrn.AppUser?>,
          _is.getType<_igj3lg6u.ApprovalRequest?>,
          _is.getType<_i9d535yr.ApprovalRule?>,
          _is.getType<_iavug3by.ApprovalStatus?>,
          _is.getType<_i8ororvc.Artifact?>,
          _is.getType<_i1613bfs.AuditEntry?>,
          _is.getType<_i1cqtl3u.AuthSession?>,
          _is.getType<_ictgeqrg.BankBaselineStatus?>,
          _is.getType<_in6kj6kk.ExportBundle?>,
          _is.getType<_izw8z7ou.Greeting?>,
          _is.getType<_ifja8moh.Invoice?>,
          _is.getType<_iat4j3t6.InvoiceStatus?>,
          _is.getType<_ioq0zm6f.KeyRegistry?>,
          _is.getType<_ijuybtp4.LedgerCheckpoint?>,
          _is.getType<_i4elpxu0.PurchaseOrder?>,
          _is.getType<_ibixnps0.Vendor?>,
          _is.getType<_i1hmh36u.Waiver?>,
          _is.getType<_io6eoug6.Workspace?>,
          _is.getType<_iikji7re.WorkspaceInvite?>,
          _is.getType<_iidcmvkk.WorkspaceMember?>,
        ],
        modules: const [
          _iais.Protocol.new,
          _iacs.Protocol.new,
          _isp.Protocol.new,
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

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._iais.Protocol().getOwnTableDefinitions(),
    ..._iacs.Protocol().getOwnTableDefinitions(),
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'app_user',
      dartName: 'AppUser',
      schema: 'public',
      module: 'invoiceflow_sovereign',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'email',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'displayName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'authUserId',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'role',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:AppRole',
          columnDefault: '\'apOperator\'',
        ),
        _isp.ColumnDefinition(
          name: 'active',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'app_user__email__unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'email',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'app_user__authUserId__unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'authUserId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'approval_request',
      dartName: 'ApprovalRequest',
      schema: 'public',
      module: 'invoiceflow_sovereign',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'workspaceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '1',
        ),
        _isp.ColumnDefinition(
          name: 'invoiceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'ruleToken',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'requiredRole',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:ApprovalStatus',
          columnDefault: '\'pending\'',
        ),
        _isp.ColumnDefinition(
          name: 'decidedBy',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'reason',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'decidedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'approval_rule',
      dartName: 'ApprovalRule',
      schema: 'public',
      module: 'invoiceflow_sovereign',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'workspaceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '1',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'ruleToken',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'minAmountCents',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'maxAmountCents',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'approverRole',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'priority',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'active',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'artifact',
      dartName: 'Artifact',
      schema: 'public',
      module: 'invoiceflow_sovereign',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'workspaceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '1',
        ),
        _isp.ColumnDefinition(
          name: 'invoiceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'exportId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'kind',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'fileName',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'aeadAlg',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
          columnDefault: '\'AES-256-GCM\'',
        ),
        _isp.ColumnDefinition(
          name: 'nonceBase64',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'ciphertextBase64',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'wrappedDekJson',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'audit_entry',
      dartName: 'AuditEntry',
      schema: 'public',
      module: 'invoiceflow_sovereign',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'workspaceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '1',
        ),
        _isp.ColumnDefinition(
          name: 'seq',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'invoiceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'actor',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'actorRole',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'action',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'reasoning',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'confidence',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'ruleFired',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'inputSnapshot',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'outputSnapshot',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'durationMs',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'prevHash',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'entryHash',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'signatureJson',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'auth_session',
      dartName: 'AuthSession',
      schema: 'public',
      module: 'invoiceflow_sovereign',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'tokenHash',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'userId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'workspaceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'expiresAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'auth_session__tokenHash__unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'tokenHash',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'export_bundle',
      dartName: 'ExportBundle',
      schema: 'public',
      module: 'invoiceflow_sovereign',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'workspaceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '1',
        ),
        _isp.ColumnDefinition(
          name: 'scope',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'invoiceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'manifestJson',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'wrappedKeysJson',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'signatureJson',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'checksum',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdBy',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'invoice',
      dartName: 'Invoice',
      schema: 'public',
      module: 'invoiceflow_sovereign',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'workspaceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '1',
        ),
        _isp.ColumnDefinition(
          name: 'invoiceNumber',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'vendorName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'vendorEmail',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'amountCents',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'currency',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
          columnDefault: '\'USD\'',
        ),
        _isp.ColumnDefinition(
          name: 'taxAmountCents',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'invoiceDate',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'dueDate',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'poNumber',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'bankName',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'bankAccount',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'bankAccountLast4',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'bankFingerprint',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'lineItemsJson',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'rawText',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'sourceFileName',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'documentType',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
          columnDefault: '\'invoice\'',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:InvoiceStatus',
          columnDefault: '\'pending\'',
        ),
        _isp.ColumnDefinition(
          name: 'extractedFieldsJson',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'issuesJson',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'brief',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'key_registry',
      dartName: 'KeyRegistry',
      schema: 'public',
      module: 'invoiceflow_sovereign',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'workspaceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '1',
        ),
        _isp.ColumnDefinition(
          name: 'purpose',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'algIds',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'publicKeyBase64',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'keyFingerprint',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'privateKeyBase64',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'ledger_checkpoint',
      dartName: 'LedgerCheckpoint',
      schema: 'public',
      module: 'invoiceflow_sovereign',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'workspaceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '1',
        ),
        _isp.ColumnDefinition(
          name: 'headSeq',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'headEntryHash',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'scope',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'signatureJson',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'publicKeyIdsJson',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'signedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'purchase_order',
      dartName: 'PurchaseOrder',
      schema: 'public',
      module: 'invoiceflow_sovereign',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'workspaceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '1',
        ),
        _isp.ColumnDefinition(
          name: 'poNumber',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'vendorName',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'itemsJson',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'totalCents',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'vendor',
      dartName: 'Vendor',
      schema: 'public',
      module: 'invoiceflow_sovereign',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'workspaceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '1',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'normalizedName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'bankName',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'bankAccountLast4',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'bankFingerprint',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'bankBaselineStatus',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:BankBaselineStatus',
          columnDefault: '\'unverified_legacy\'',
        ),
        _isp.ColumnDefinition(
          name: 'bankVerifiedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'isEstablished',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'waiver',
      dartName: 'Waiver',
      schema: 'public',
      module: 'invoiceflow_sovereign',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'workspaceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '1',
        ),
        _isp.ColumnDefinition(
          name: 'invoiceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'managerEmail',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'reason',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'ruleToken',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'workspace',
      dartName: 'Workspace',
      schema: 'public',
      module: 'invoiceflow_sovereign',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'workspace_invite',
      dartName: 'WorkspaceInvite',
      schema: 'public',
      module: 'invoiceflow_sovereign',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'workspaceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'codeHash',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'role',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:AppRole',
        ),
        _isp.ColumnDefinition(
          name: 'createdByUserId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'expiresAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'usedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'usedByUserId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'revokedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'workspace_invite__codeHash__unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'codeHash',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'workspace_member',
      dartName: 'WorkspaceMember',
      schema: 'public',
      module: 'invoiceflow_sovereign',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'workspaceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'userId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'role',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:AppRole',
          columnDefault: '\'apOperator\'',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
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
    if (t == _is.getType<_iozummgq.ApiException?>()) {
      return (data != null ? _iozummgq.ApiException.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iiuiw5y4.AppRole?>()) {
      return (data != null ? _iiuiw5y4.AppRole.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i2j2xfrn.AppUser?>()) {
      return (data != null ? _i2j2xfrn.AppUser.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_igj3lg6u.ApprovalRequest?>()) {
      return (data != null ? _igj3lg6u.ApprovalRequest.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i9d535yr.ApprovalRule?>()) {
      return (data != null ? _i9d535yr.ApprovalRule.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iavug3by.ApprovalStatus?>()) {
      return (data != null ? _iavug3by.ApprovalStatus.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i8ororvc.Artifact?>()) {
      return (data != null ? _i8ororvc.Artifact.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i1613bfs.AuditEntry?>()) {
      return (data != null ? _i1613bfs.AuditEntry.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i1cqtl3u.AuthSession?>()) {
      return (data != null ? _i1cqtl3u.AuthSession.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ictgeqrg.BankBaselineStatus?>()) {
      return (data != null ? _ictgeqrg.BankBaselineStatus.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_in6kj6kk.ExportBundle?>()) {
      return (data != null ? _in6kj6kk.ExportBundle.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ifja8moh.Invoice?>()) {
      return (data != null ? _ifja8moh.Invoice.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iat4j3t6.InvoiceStatus?>()) {
      return (data != null ? _iat4j3t6.InvoiceStatus.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ioq0zm6f.KeyRegistry?>()) {
      return (data != null ? _ioq0zm6f.KeyRegistry.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ijuybtp4.LedgerCheckpoint?>()) {
      return (data != null ? _ijuybtp4.LedgerCheckpoint.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i4elpxu0.PurchaseOrder?>()) {
      return (data != null ? _i4elpxu0.PurchaseOrder.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ibixnps0.Vendor?>()) {
      return (data != null ? _ibixnps0.Vendor.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i1hmh36u.Waiver?>()) {
      return (data != null ? _i1hmh36u.Waiver.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_io6eoug6.Workspace?>()) {
      return (data != null ? _io6eoug6.Workspace.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iikji7re.WorkspaceInvite?>()) {
      return (data != null ? _iikji7re.WorkspaceInvite.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iidcmvkk.WorkspaceMember?>()) {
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
      } on _is.DeserializationTypeNotFoundException catch (_) {}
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
    className = _iais.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacs.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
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
      return _iais.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacs.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iais.Protocol().registerHostProtocol('invoiceflow_sovereign', this);
    _iacs.Protocol().registerHostProtocol('invoiceflow_sovereign', this);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _iais.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _iacs.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _i2j2xfrn.AppUser:
        return _i2j2xfrn.AppUser.t;
      case _igj3lg6u.ApprovalRequest:
        return _igj3lg6u.ApprovalRequest.t;
      case _i9d535yr.ApprovalRule:
        return _i9d535yr.ApprovalRule.t;
      case _i8ororvc.Artifact:
        return _i8ororvc.Artifact.t;
      case _i1613bfs.AuditEntry:
        return _i1613bfs.AuditEntry.t;
      case _i1cqtl3u.AuthSession:
        return _i1cqtl3u.AuthSession.t;
      case _in6kj6kk.ExportBundle:
        return _in6kj6kk.ExportBundle.t;
      case _ifja8moh.Invoice:
        return _ifja8moh.Invoice.t;
      case _ioq0zm6f.KeyRegistry:
        return _ioq0zm6f.KeyRegistry.t;
      case _ijuybtp4.LedgerCheckpoint:
        return _ijuybtp4.LedgerCheckpoint.t;
      case _i4elpxu0.PurchaseOrder:
        return _i4elpxu0.PurchaseOrder.t;
      case _ibixnps0.Vendor:
        return _ibixnps0.Vendor.t;
      case _i1hmh36u.Waiver:
        return _i1hmh36u.Waiver.t;
      case _io6eoug6.Workspace:
        return _io6eoug6.Workspace.t;
      case _iikji7re.WorkspaceInvite:
        return _iikji7re.WorkspaceInvite.t;
      case _iidcmvkk.WorkspaceMember:
        return _iidcmvkk.WorkspaceMember.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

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
      return _iais.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacs.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
