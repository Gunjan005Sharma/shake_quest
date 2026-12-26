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

/// Thrown when a submitted score fails server-side validation.
abstract class ScoreValidationException
    implements
        _isc.SerializableException,
        _isc.SerializableModel,
        _isc.ProtocolSerialization {
  ScoreValidationException._({required this.message});

  factory ScoreValidationException({required String message}) =
      _ScoreValidationExceptionImpl;

  factory ScoreValidationException.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return ScoreValidationException(
      message: jsonSerialization['message'] as String,
    );
  }

  /// Human-readable explanation of what was invalid.
  String message;

  /// Returns a shallow copy of this [ScoreValidationException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ScoreValidationException copyWith({String? message});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ScoreValidationException',
      'message': message,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ScoreValidationException',
      'message': message,
    };
  }

  @override
  String toString() {
    return 'ScoreValidationException(message: $message)';
  }
}

class _ScoreValidationExceptionImpl extends ScoreValidationException {
  _ScoreValidationExceptionImpl({required String message})
    : super._(message: message);

  /// Returns a shallow copy of this [ScoreValidationException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ScoreValidationException copyWith({String? message}) {
    return ScoreValidationException(message: message ?? this.message);
  }
}
