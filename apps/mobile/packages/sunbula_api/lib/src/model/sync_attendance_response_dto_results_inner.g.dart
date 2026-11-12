// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_attendance_response_dto_results_inner.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const SyncAttendanceResponseDtoResultsInnerOutcomeEnum
_$syncAttendanceResponseDtoResultsInnerOutcomeEnum_applied =
    const SyncAttendanceResponseDtoResultsInnerOutcomeEnum._('applied');
const SyncAttendanceResponseDtoResultsInnerOutcomeEnum
_$syncAttendanceResponseDtoResultsInnerOutcomeEnum_unchanged =
    const SyncAttendanceResponseDtoResultsInnerOutcomeEnum._('unchanged');
const SyncAttendanceResponseDtoResultsInnerOutcomeEnum
_$syncAttendanceResponseDtoResultsInnerOutcomeEnum_rejected =
    const SyncAttendanceResponseDtoResultsInnerOutcomeEnum._('rejected');

SyncAttendanceResponseDtoResultsInnerOutcomeEnum
_$syncAttendanceResponseDtoResultsInnerOutcomeEnumValueOf(String name) {
  switch (name) {
    case 'applied':
      return _$syncAttendanceResponseDtoResultsInnerOutcomeEnum_applied;
    case 'unchanged':
      return _$syncAttendanceResponseDtoResultsInnerOutcomeEnum_unchanged;
    case 'rejected':
      return _$syncAttendanceResponseDtoResultsInnerOutcomeEnum_rejected;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<SyncAttendanceResponseDtoResultsInnerOutcomeEnum>
_$syncAttendanceResponseDtoResultsInnerOutcomeEnumValues =
    BuiltSet<SyncAttendanceResponseDtoResultsInnerOutcomeEnum>(
      const <SyncAttendanceResponseDtoResultsInnerOutcomeEnum>[
        _$syncAttendanceResponseDtoResultsInnerOutcomeEnum_applied,
        _$syncAttendanceResponseDtoResultsInnerOutcomeEnum_unchanged,
        _$syncAttendanceResponseDtoResultsInnerOutcomeEnum_rejected,
      ],
    );

Serializer<SyncAttendanceResponseDtoResultsInnerOutcomeEnum>
_$syncAttendanceResponseDtoResultsInnerOutcomeEnumSerializer =
    _$SyncAttendanceResponseDtoResultsInnerOutcomeEnumSerializer();

class _$SyncAttendanceResponseDtoResultsInnerOutcomeEnumSerializer
    implements
        PrimitiveSerializer<SyncAttendanceResponseDtoResultsInnerOutcomeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'applied': 'applied',
    'unchanged': 'unchanged',
    'rejected': 'rejected',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'applied': 'applied',
    'unchanged': 'unchanged',
    'rejected': 'rejected',
  };

  @override
  final Iterable<Type> types = const <Type>[
    SyncAttendanceResponseDtoResultsInnerOutcomeEnum,
  ];
  @override
  final String wireName = 'SyncAttendanceResponseDtoResultsInnerOutcomeEnum';

  @override
  Object serialize(
    Serializers serializers,
    SyncAttendanceResponseDtoResultsInnerOutcomeEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  SyncAttendanceResponseDtoResultsInnerOutcomeEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => SyncAttendanceResponseDtoResultsInnerOutcomeEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$SyncAttendanceResponseDtoResultsInner
    extends SyncAttendanceResponseDtoResultsInner {
  @override
  final String clientRecordId;
  @override
  final SyncAttendanceResponseDtoResultsInnerOutcomeEnum outcome;
  @override
  final String? code;

  factory _$SyncAttendanceResponseDtoResultsInner([
    void Function(SyncAttendanceResponseDtoResultsInnerBuilder)? updates,
  ]) => (SyncAttendanceResponseDtoResultsInnerBuilder()..update(updates))
      ._build();

  _$SyncAttendanceResponseDtoResultsInner._({
    required this.clientRecordId,
    required this.outcome,
    this.code,
  }) : super._();
  @override
  SyncAttendanceResponseDtoResultsInner rebuild(
    void Function(SyncAttendanceResponseDtoResultsInnerBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  SyncAttendanceResponseDtoResultsInnerBuilder toBuilder() =>
      SyncAttendanceResponseDtoResultsInnerBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SyncAttendanceResponseDtoResultsInner &&
        clientRecordId == other.clientRecordId &&
        outcome == other.outcome &&
        code == other.code;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, clientRecordId.hashCode);
    _$hash = $jc(_$hash, outcome.hashCode);
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
            r'SyncAttendanceResponseDtoResultsInner',
          )
          ..add('clientRecordId', clientRecordId)
          ..add('outcome', outcome)
          ..add('code', code))
        .toString();
  }
}

class SyncAttendanceResponseDtoResultsInnerBuilder
    implements
        Builder<
          SyncAttendanceResponseDtoResultsInner,
          SyncAttendanceResponseDtoResultsInnerBuilder
        > {
  _$SyncAttendanceResponseDtoResultsInner? _$v;

  String? _clientRecordId;
  String? get clientRecordId => _$this._clientRecordId;
  set clientRecordId(String? clientRecordId) =>
      _$this._clientRecordId = clientRecordId;

  SyncAttendanceResponseDtoResultsInnerOutcomeEnum? _outcome;
  SyncAttendanceResponseDtoResultsInnerOutcomeEnum? get outcome =>
      _$this._outcome;
  set outcome(SyncAttendanceResponseDtoResultsInnerOutcomeEnum? outcome) =>
      _$this._outcome = outcome;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  SyncAttendanceResponseDtoResultsInnerBuilder() {
    SyncAttendanceResponseDtoResultsInner._defaults(this);
  }

  SyncAttendanceResponseDtoResultsInnerBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _clientRecordId = $v.clientRecordId;
      _outcome = $v.outcome;
      _code = $v.code;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SyncAttendanceResponseDtoResultsInner other) {
    _$v = other as _$SyncAttendanceResponseDtoResultsInner;
  }

  @override
  void update(
    void Function(SyncAttendanceResponseDtoResultsInnerBuilder)? updates,
  ) {
    if (updates != null) updates(this);
  }

  @override
  SyncAttendanceResponseDtoResultsInner build() => _build();

  _$SyncAttendanceResponseDtoResultsInner _build() {
    final _$result =
        _$v ??
        _$SyncAttendanceResponseDtoResultsInner._(
          clientRecordId: BuiltValueNullFieldError.checkNotNull(
            clientRecordId,
            r'SyncAttendanceResponseDtoResultsInner',
            'clientRecordId',
          ),
          outcome: BuiltValueNullFieldError.checkNotNull(
            outcome,
            r'SyncAttendanceResponseDtoResultsInner',
            'outcome',
          ),
          code: code,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
