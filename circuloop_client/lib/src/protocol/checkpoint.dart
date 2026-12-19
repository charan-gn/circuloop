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
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class Checkpoint
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Checkpoint._({
    this.id,
    required this.seq,
    required this.fromSeq,
    required this.merkleRoot,
    required this.headHash,
    required this.signedBytes,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Checkpoint({
    int? id,
    required int seq,
    required int fromSeq,
    required String merkleRoot,
    required String headHash,
    required String signedBytes,
    DateTime? createdAt,
  }) = _CheckpointImpl;

  factory Checkpoint.fromJson(Map<String, dynamic> jsonSerialization) {
    return Checkpoint(
      id: jsonSerialization['id'] as int?,
      seq: jsonSerialization['seq'] as int,
      fromSeq: jsonSerialization['fromSeq'] as int,
      merkleRoot: jsonSerialization['merkleRoot'] as String,
      headHash: jsonSerialization['headHash'] as String,
      signedBytes: jsonSerialization['signedBytes'] as String,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int seq;

  int fromSeq;

  String merkleRoot;

  String headHash;

  String signedBytes;

  DateTime createdAt;

  /// Returns a shallow copy of this [Checkpoint]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Checkpoint copyWith({
    int? id,
    int? seq,
    int? fromSeq,
    String? merkleRoot,
    String? headHash,
    String? signedBytes,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Checkpoint',
      if (id != null) 'id': id,
      'seq': seq,
      'fromSeq': fromSeq,
      'merkleRoot': merkleRoot,
      'headHash': headHash,
      'signedBytes': signedBytes,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Checkpoint',
      if (id != null) 'id': id,
      'seq': seq,
      'fromSeq': fromSeq,
      'merkleRoot': merkleRoot,
      'headHash': headHash,
      'signedBytes': signedBytes,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CheckpointImpl extends Checkpoint {
  _CheckpointImpl({
    int? id,
    required int seq,
    required int fromSeq,
    required String merkleRoot,
    required String headHash,
    required String signedBytes,
    DateTime? createdAt,
  }) : super._(
         id: id,
         seq: seq,
         fromSeq: fromSeq,
         merkleRoot: merkleRoot,
         headHash: headHash,
         signedBytes: signedBytes,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Checkpoint]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Checkpoint copyWith({
    Object? id = _Undefined,
    int? seq,
    int? fromSeq,
    String? merkleRoot,
    String? headHash,
    String? signedBytes,
    DateTime? createdAt,
  }) {
    return Checkpoint(
      id: id is int? ? id : this.id,
      seq: seq ?? this.seq,
      fromSeq: fromSeq ?? this.fromSeq,
      merkleRoot: merkleRoot ?? this.merkleRoot,
      headHash: headHash ?? this.headHash,
      signedBytes: signedBytes ?? this.signedBytes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
