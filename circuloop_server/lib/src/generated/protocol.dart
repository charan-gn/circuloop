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
import 'dart:typed_data' as _idt;
import 'package:circuloop_server/src/generated/collection_holiday.dart'
    as _itvaqeod;
import 'package:circuloop_server/src/generated/collection_place.dart'
    as _iubqa9lf;
import 'package:circuloop_server/src/generated/lot.dart' as _iizrbehw;
import 'package:circuloop_server/src/generated/receipt.dart' as _i56mi65s;
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'actor.dart' as _i9blcxs9;
import 'checkpoint.dart' as _i39ryyqb;
import 'collection_holiday.dart' as _icdc0846;
import 'collection_place.dart' as _iy4ss4r8;
import 'collection_weather.dart' as _it987zet;
import 'future_calls_generated_models/retry_pending_future_call_retry_one_model.dart'
    as _ivqe5nhr;
import 'ledger_entry.dart' as _ivha9tke;
import 'ledger_exception.dart' as _ieg7yam7;
import 'ledger_head.dart' as _ig3ci86q;
import 'lineage_view.dart' as _is35wmms;
import 'lot.dart' as _iy82bve1;
import 'lot_event.dart' as _i3s4om1g;
import 'notice.dart' as _i8bpb14y;
import 'outbox_message.dart' as _iibogll3;
import 'pending_message.dart' as _itl2a3jk;
import 'receipt.dart' as _iycfxok2;
import 'sync_page.dart' as _i1jk8yqp;
export 'actor.dart';
export 'checkpoint.dart';
export 'collection_holiday.dart';
export 'collection_place.dart';
export 'collection_weather.dart';
export 'ledger_entry.dart';
export 'ledger_exception.dart';
export 'ledger_head.dart';
export 'lineage_view.dart';
export 'lot.dart';
export 'lot_event.dart';
export 'notice.dart';
export 'outbox_message.dart';
export 'pending_message.dart';
export 'receipt.dart';
export 'sync_page.dart';

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_i9blcxs9.Actor>,
          _is.getType<_i39ryyqb.Checkpoint>,
          _is.getType<_icdc0846.CollectionHoliday>,
          _is.getType<_iy4ss4r8.CollectionPlace>,
          _is.getType<_it987zet.CollectionWeather>,
          _is.getType<_ivqe5nhr.RetryPendingFutureCallRetryOneModel>,
          _is.getType<_ivha9tke.LedgerEntry>,
          _is.getType<_ieg7yam7.LedgerException>,
          _is.getType<_ig3ci86q.LedgerHead>,
          _is.getType<_is35wmms.LineageView>,
          _is.getType<_iy82bve1.Lot>,
          _is.getType<_i3s4om1g.LotEvent>,
          _is.getType<_i8bpb14y.Notice>,
          _is.getType<_iibogll3.OutboxMessage>,
          _is.getType<_itl2a3jk.PendingMessage>,
          _is.getType<_iycfxok2.Receipt>,
          _is.getType<_i1jk8yqp.SyncPage>,
          _is.getType<_i9blcxs9.Actor?>,
          _is.getType<_i39ryyqb.Checkpoint?>,
          _is.getType<_icdc0846.CollectionHoliday?>,
          _is.getType<_iy4ss4r8.CollectionPlace?>,
          _is.getType<_it987zet.CollectionWeather?>,
          _is.getType<_ivqe5nhr.RetryPendingFutureCallRetryOneModel?>,
          _is.getType<_ivha9tke.LedgerEntry?>,
          _is.getType<_ieg7yam7.LedgerException?>,
          _is.getType<_ig3ci86q.LedgerHead?>,
          _is.getType<_is35wmms.LineageView?>,
          _is.getType<_iy82bve1.Lot?>,
          _is.getType<_i3s4om1g.LotEvent?>,
          _is.getType<_i8bpb14y.Notice?>,
          _is.getType<_iibogll3.OutboxMessage?>,
          _is.getType<_itl2a3jk.PendingMessage?>,
          _is.getType<_iycfxok2.Receipt?>,
          _is.getType<_i1jk8yqp.SyncPage?>,
          _is.getType<List<_iy82bve1.Lot>>,
          _is.getType<List<_i3s4om1g.LotEvent>>,
          _is.getType<List<String>>,
          _is.getType<List<String>?>,
          _is.getType<List<_ivha9tke.LedgerEntry>>,
          _is.getType<List<_iubqa9lf.CollectionPlace>>,
          _is.getType<List<_itvaqeod.CollectionHoliday>>,
          _is.getType<List<_i56mi65s.Receipt>>,
          _is.getType<List<_idt.ByteData>>,
          _is.getType<List<_iizrbehw.Lot>>,
        ],
        modules: const [_isp.Protocol.new],
        classNames: const [
          'Actor',
          'Checkpoint',
          'CollectionHoliday',
          'CollectionPlace',
          'CollectionWeather',
          'RetryPendingFutureCallRetryOneModel',
          'LedgerEntry',
          'LedgerException',
          'LedgerHead',
          'LineageView',
          'Lot',
          'LotEvent',
          'Notice',
          'OutboxMessage',
          'PendingMessage',
          'Receipt',
          'SyncPage',
        ],
      );

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'actor',
      dartName: 'Actor',
      schema: 'public',
      module: 'circuloop',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'actorId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'pubkey',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'role',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
          columnDefault: '\'active\'',
        ),
        _isp.ColumnDefinition(
          name: 'registeredAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'actor__actorId__unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'actorId',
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
      name: 'checkpoint',
      dartName: 'Checkpoint',
      schema: 'public',
      module: 'circuloop',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'seq',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'fromSeq',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'merkleRoot',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'headHash',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'signedBytes',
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
      indexes: [
        _isp.IndexDefinition(
          indexName: 'checkpoint__seq__unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'seq',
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
      name: 'ledger_entry',
      dartName: 'LedgerEntry',
      schema: 'public',
      module: 'circuloop',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'seq',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'msgId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'type',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'actorId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'bytes',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'receivedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'statusCode',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'reasonCode',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'ledgerHash',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'ledger_entry__seq__unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'seq',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'ledger_entry__msgId__unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'msgId',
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
      name: 'ledger_head',
      dartName: 'LedgerHead',
      schema: 'public',
      module: 'circuloop',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'seq',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'headHash',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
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
      name: 'lot',
      dartName: 'Lot',
      schema: 'public',
      module: 'circuloop',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'lotId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'material',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'condition',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'grade',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'contaminationBps',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'weightG',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'ownerId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'pendingReceiverId',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'pendingSenderId',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'originMsgId',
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
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'lot__lotId__unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'lotId',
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
      name: 'lot_event',
      dartName: 'LotEvent',
      schema: 'public',
      module: 'circuloop',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'lotId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'eventType',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'actorId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'seq',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'msgId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'parentLotIds',
          columnType: _isp.ColumnType.json,
          isNullable: true,
          dartType: 'List<String>?',
        ),
        _isp.ColumnDefinition(
          name: 'childLotIds',
          columnType: _isp.ColumnType.json,
          isNullable: true,
          dartType: 'List<String>?',
        ),
        _isp.ColumnDefinition(
          name: 'weightG',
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
      name: 'notice',
      dartName: 'Notice',
      schema: 'public',
      module: 'circuloop',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'kind',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'refId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'seq',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'qtyG',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'detail',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'toActorId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'fromActorId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'signedBytes',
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
      name: 'outbox',
      dartName: 'OutboxMessage',
      schema: 'public',
      module: 'circuloop',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'noticeId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'actorId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'kind',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'payload',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'delivered',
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
      name: 'pending_message',
      dartName: 'PendingMessage',
      schema: 'public',
      module: 'circuloop',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'msgId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'missingDependency',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'retryCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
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
      indexes: [
        _isp.IndexDefinition(
          indexName: 'pending_message__msgId__unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'msgId',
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
      name: 'receipt',
      dartName: 'Receipt',
      schema: 'public',
      module: 'circuloop',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'msgId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'reason',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'seq',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'head8',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'type',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'actorId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'signedBytes',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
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
      indexes: [
        _isp.IndexDefinition(
          indexName: 'receipt__msgId__unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'msgId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(dynamic data, [Type? t]) {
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

    if (t == _i9blcxs9.Actor) {
      return _i9blcxs9.Actor.fromJson(data) as T;
    }
    if (t == _i39ryyqb.Checkpoint) {
      return _i39ryyqb.Checkpoint.fromJson(data) as T;
    }
    if (t == _icdc0846.CollectionHoliday) {
      return _icdc0846.CollectionHoliday.fromJson(data) as T;
    }
    if (t == _iy4ss4r8.CollectionPlace) {
      return _iy4ss4r8.CollectionPlace.fromJson(data) as T;
    }
    if (t == _it987zet.CollectionWeather) {
      return _it987zet.CollectionWeather.fromJson(data) as T;
    }
    if (t == _ivqe5nhr.RetryPendingFutureCallRetryOneModel) {
      return _ivqe5nhr.RetryPendingFutureCallRetryOneModel.fromJson(data) as T;
    }
    if (t == _ivha9tke.LedgerEntry) {
      return _ivha9tke.LedgerEntry.fromJson(data) as T;
    }
    if (t == _ieg7yam7.LedgerException) {
      return _ieg7yam7.LedgerException.fromJson(data) as T;
    }
    if (t == _ig3ci86q.LedgerHead) {
      return _ig3ci86q.LedgerHead.fromJson(data) as T;
    }
    if (t == _is35wmms.LineageView) {
      return _is35wmms.LineageView.fromJson(data) as T;
    }
    if (t == _iy82bve1.Lot) {
      return _iy82bve1.Lot.fromJson(data) as T;
    }
    if (t == _i3s4om1g.LotEvent) {
      return _i3s4om1g.LotEvent.fromJson(data) as T;
    }
    if (t == _i8bpb14y.Notice) {
      return _i8bpb14y.Notice.fromJson(data) as T;
    }
    if (t == _iibogll3.OutboxMessage) {
      return _iibogll3.OutboxMessage.fromJson(data) as T;
    }
    if (t == _itl2a3jk.PendingMessage) {
      return _itl2a3jk.PendingMessage.fromJson(data) as T;
    }
    if (t == _iycfxok2.Receipt) {
      return _iycfxok2.Receipt.fromJson(data) as T;
    }
    if (t == _i1jk8yqp.SyncPage) {
      return _i1jk8yqp.SyncPage.fromJson(data) as T;
    }
    if (t == _is.getType<_i9blcxs9.Actor?>()) {
      return (data != null ? _i9blcxs9.Actor.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i39ryyqb.Checkpoint?>()) {
      return (data != null ? _i39ryyqb.Checkpoint.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_icdc0846.CollectionHoliday?>()) {
      return (data != null ? _icdc0846.CollectionHoliday.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iy4ss4r8.CollectionPlace?>()) {
      return (data != null ? _iy4ss4r8.CollectionPlace.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_it987zet.CollectionWeather?>()) {
      return (data != null ? _it987zet.CollectionWeather.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ivqe5nhr.RetryPendingFutureCallRetryOneModel?>()) {
      return (data != null
              ? _ivqe5nhr.RetryPendingFutureCallRetryOneModel.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_ivha9tke.LedgerEntry?>()) {
      return (data != null ? _ivha9tke.LedgerEntry.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ieg7yam7.LedgerException?>()) {
      return (data != null ? _ieg7yam7.LedgerException.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ig3ci86q.LedgerHead?>()) {
      return (data != null ? _ig3ci86q.LedgerHead.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_is35wmms.LineageView?>()) {
      return (data != null ? _is35wmms.LineageView.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iy82bve1.Lot?>()) {
      return (data != null ? _iy82bve1.Lot.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i3s4om1g.LotEvent?>()) {
      return (data != null ? _i3s4om1g.LotEvent.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i8bpb14y.Notice?>()) {
      return (data != null ? _i8bpb14y.Notice.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iibogll3.OutboxMessage?>()) {
      return (data != null ? _iibogll3.OutboxMessage.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_itl2a3jk.PendingMessage?>()) {
      return (data != null ? _itl2a3jk.PendingMessage.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iycfxok2.Receipt?>()) {
      return (data != null ? _iycfxok2.Receipt.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i1jk8yqp.SyncPage?>()) {
      return (data != null ? _i1jk8yqp.SyncPage.fromJson(data) : null) as T;
    }
    if (t == List<_iy82bve1.Lot>) {
      return (data as List).map((e) => deserialize<_iy82bve1.Lot>(e)).toList()
          as T;
    }
    if (t == List<_i3s4om1g.LotEvent>) {
      return (data as List)
              .map((e) => deserialize<_i3s4om1g.LotEvent>(e))
              .toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == _is.getType<List<String>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<String>(e)).toList()
              : null)
          as T;
    }
    if (t == List<_ivha9tke.LedgerEntry>) {
      return (data as List)
              .map((e) => deserialize<_ivha9tke.LedgerEntry>(e))
              .toList()
          as T;
    }
    if (t == List<_iubqa9lf.CollectionPlace>) {
      return (data as List)
              .map((e) => deserialize<_iubqa9lf.CollectionPlace>(e))
              .toList()
          as T;
    }
    if (t == List<_itvaqeod.CollectionHoliday>) {
      return (data as List)
              .map((e) => deserialize<_itvaqeod.CollectionHoliday>(e))
              .toList()
          as T;
    }
    if (t == List<_i56mi65s.Receipt>) {
      return (data as List)
              .map((e) => deserialize<_i56mi65s.Receipt>(e))
              .toList()
          as T;
    }
    if (t == List<_idt.ByteData>) {
      return (data as List).map((e) => deserialize<_idt.ByteData>(e)).toList()
          as T;
    }
    if (t == List<_iizrbehw.Lot>) {
      return (data as List).map((e) => deserialize<_iizrbehw.Lot>(e)).toList()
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
      _i9blcxs9.Actor => 'Actor',
      _i39ryyqb.Checkpoint => 'Checkpoint',
      _icdc0846.CollectionHoliday => 'CollectionHoliday',
      _iy4ss4r8.CollectionPlace => 'CollectionPlace',
      _it987zet.CollectionWeather => 'CollectionWeather',
      _ivqe5nhr.RetryPendingFutureCallRetryOneModel =>
        'RetryPendingFutureCallRetryOneModel',
      _ivha9tke.LedgerEntry => 'LedgerEntry',
      _ieg7yam7.LedgerException => 'LedgerException',
      _ig3ci86q.LedgerHead => 'LedgerHead',
      _is35wmms.LineageView => 'LineageView',
      _iy82bve1.Lot => 'Lot',
      _i3s4om1g.LotEvent => 'LotEvent',
      _i8bpb14y.Notice => 'Notice',
      _iibogll3.OutboxMessage => 'OutboxMessage',
      _itl2a3jk.PendingMessage => 'PendingMessage',
      _iycfxok2.Receipt => 'Receipt',
      _i1jk8yqp.SyncPage => 'SyncPage',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('circuloop.', '');
    }

    switch (data) {
      case _i9blcxs9.Actor():
        return 'Actor';
      case _i39ryyqb.Checkpoint():
        return 'Checkpoint';
      case _icdc0846.CollectionHoliday():
        return 'CollectionHoliday';
      case _iy4ss4r8.CollectionPlace():
        return 'CollectionPlace';
      case _it987zet.CollectionWeather():
        return 'CollectionWeather';
      case _ivqe5nhr.RetryPendingFutureCallRetryOneModel():
        return 'RetryPendingFutureCallRetryOneModel';
      case _ivha9tke.LedgerEntry():
        return 'LedgerEntry';
      case _ieg7yam7.LedgerException():
        return 'LedgerException';
      case _ig3ci86q.LedgerHead():
        return 'LedgerHead';
      case _is35wmms.LineageView():
        return 'LineageView';
      case _iy82bve1.Lot():
        return 'Lot';
      case _i3s4om1g.LotEvent():
        return 'LotEvent';
      case _i8bpb14y.Notice():
        return 'Notice';
      case _iibogll3.OutboxMessage():
        return 'OutboxMessage';
      case _itl2a3jk.PendingMessage():
        return 'PendingMessage';
      case _iycfxok2.Receipt():
        return 'Receipt';
      case _i1jk8yqp.SyncPage():
        return 'SyncPage';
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
    if (dataClassName == 'Actor') {
      return deserialize<_i9blcxs9.Actor>(data['data']);
    }
    if (dataClassName == 'Checkpoint') {
      return deserialize<_i39ryyqb.Checkpoint>(data['data']);
    }
    if (dataClassName == 'CollectionHoliday') {
      return deserialize<_icdc0846.CollectionHoliday>(data['data']);
    }
    if (dataClassName == 'CollectionPlace') {
      return deserialize<_iy4ss4r8.CollectionPlace>(data['data']);
    }
    if (dataClassName == 'CollectionWeather') {
      return deserialize<_it987zet.CollectionWeather>(data['data']);
    }
    if (dataClassName == 'RetryPendingFutureCallRetryOneModel') {
      return deserialize<_ivqe5nhr.RetryPendingFutureCallRetryOneModel>(
        data['data'],
      );
    }
    if (dataClassName == 'LedgerEntry') {
      return deserialize<_ivha9tke.LedgerEntry>(data['data']);
    }
    if (dataClassName == 'LedgerException') {
      return deserialize<_ieg7yam7.LedgerException>(data['data']);
    }
    if (dataClassName == 'LedgerHead') {
      return deserialize<_ig3ci86q.LedgerHead>(data['data']);
    }
    if (dataClassName == 'LineageView') {
      return deserialize<_is35wmms.LineageView>(data['data']);
    }
    if (dataClassName == 'Lot') {
      return deserialize<_iy82bve1.Lot>(data['data']);
    }
    if (dataClassName == 'LotEvent') {
      return deserialize<_i3s4om1g.LotEvent>(data['data']);
    }
    if (dataClassName == 'Notice') {
      return deserialize<_i8bpb14y.Notice>(data['data']);
    }
    if (dataClassName == 'OutboxMessage') {
      return deserialize<_iibogll3.OutboxMessage>(data['data']);
    }
    if (dataClassName == 'PendingMessage') {
      return deserialize<_itl2a3jk.PendingMessage>(data['data']);
    }
    if (dataClassName == 'Receipt') {
      return deserialize<_iycfxok2.Receipt>(data['data']);
    }
    if (dataClassName == 'SyncPage') {
      return deserialize<_i1jk8yqp.SyncPage>(data['data']);
    }
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _i9blcxs9.Actor:
        return _i9blcxs9.Actor.t;
      case _i39ryyqb.Checkpoint:
        return _i39ryyqb.Checkpoint.t;
      case _ivha9tke.LedgerEntry:
        return _ivha9tke.LedgerEntry.t;
      case _ig3ci86q.LedgerHead:
        return _ig3ci86q.LedgerHead.t;
      case _iy82bve1.Lot:
        return _iy82bve1.Lot.t;
      case _i3s4om1g.LotEvent:
        return _i3s4om1g.LotEvent.t;
      case _i8bpb14y.Notice:
        return _i8bpb14y.Notice.t;
      case _iibogll3.OutboxMessage:
        return _iibogll3.OutboxMessage.t;
      case _itl2a3jk.PendingMessage:
        return _itl2a3jk.PendingMessage.t;
      case _iycfxok2.Receipt:
        return _iycfxok2.Receipt.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

  @override
  String getModuleName() => 'circuloop';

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
      return _isp.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
