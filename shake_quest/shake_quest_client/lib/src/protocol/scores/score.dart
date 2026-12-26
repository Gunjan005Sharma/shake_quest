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

/// A saved ShakeQuest round score.
abstract class Score
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Score._({
    this.id,
    required this.nickname,
    required this.score,
    required this.createdAt,
  });

  factory Score({
    int? id,
    required String nickname,
    required int score,
    required DateTime createdAt,
  }) = _ScoreImpl;

  factory Score.fromJson(Map<String, dynamic> jsonSerialization) {
    return Score(
      id: jsonSerialization['id'] as int?,
      nickname: jsonSerialization['nickname'] as String,
      score: jsonSerialization['score'] as int,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  /// Trimmed player nickname (2 to 20 characters).
  String nickname;

  /// Number of counted shakes in a 10-second round.
  int score;

  /// Server timestamp when the score was recorded (UTC).
  DateTime createdAt;

  /// Returns a shallow copy of this [Score]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Score copyWith({
    int? id,
    String? nickname,
    int? score,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Score',
      if (id != null) 'id': id,
      'nickname': nickname,
      'score': score,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Score',
      if (id != null) 'id': id,
      'nickname': nickname,
      'score': score,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ScoreImpl extends Score {
  _ScoreImpl({
    int? id,
    required String nickname,
    required int score,
    required DateTime createdAt,
  }) : super._(
         id: id,
         nickname: nickname,
         score: score,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Score]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Score copyWith({
    Object? id = _Undefined,
    String? nickname,
    int? score,
    DateTime? createdAt,
  }) {
    return Score(
      id: id is int? ? id : this.id,
      nickname: nickname ?? this.nickname,
      score: score ?? this.score,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
