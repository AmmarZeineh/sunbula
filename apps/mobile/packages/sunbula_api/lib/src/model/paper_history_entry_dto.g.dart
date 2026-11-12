// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'paper_history_entry_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const PaperHistoryEntryDtoKindEnum _$paperHistoryEntryDtoKindEnum_JUZ =
    const PaperHistoryEntryDtoKindEnum._('JUZ');
const PaperHistoryEntryDtoKindEnum _$paperHistoryEntryDtoKindEnum_SURAH =
    const PaperHistoryEntryDtoKindEnum._('SURAH');

PaperHistoryEntryDtoKindEnum _$paperHistoryEntryDtoKindEnumValueOf(
  String name,
) {
  switch (name) {
    case 'JUZ':
      return _$paperHistoryEntryDtoKindEnum_JUZ;
    case 'SURAH':
      return _$paperHistoryEntryDtoKindEnum_SURAH;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<PaperHistoryEntryDtoKindEnum>
_$paperHistoryEntryDtoKindEnumValues = BuiltSet<PaperHistoryEntryDtoKindEnum>(
  const <PaperHistoryEntryDtoKindEnum>[
    _$paperHistoryEntryDtoKindEnum_JUZ,
    _$paperHistoryEntryDtoKindEnum_SURAH,
  ],
);

const PaperHistoryEntryDtoStatusEnum _$paperHistoryEntryDtoStatusEnum_ACTIVE =
    const PaperHistoryEntryDtoStatusEnum._('ACTIVE');
const PaperHistoryEntryDtoStatusEnum _$paperHistoryEntryDtoStatusEnum_REVOKED =
    const PaperHistoryEntryDtoStatusEnum._('REVOKED');

PaperHistoryEntryDtoStatusEnum _$paperHistoryEntryDtoStatusEnumValueOf(
  String name,
) {
  switch (name) {
    case 'ACTIVE':
      return _$paperHistoryEntryDtoStatusEnum_ACTIVE;
    case 'REVOKED':
      return _$paperHistoryEntryDtoStatusEnum_REVOKED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<PaperHistoryEntryDtoStatusEnum>
_$paperHistoryEntryDtoStatusEnumValues =
    BuiltSet<PaperHistoryEntryDtoStatusEnum>(
      const <PaperHistoryEntryDtoStatusEnum>[
        _$paperHistoryEntryDtoStatusEnum_ACTIVE,
        _$paperHistoryEntryDtoStatusEnum_REVOKED,
      ],
    );

Serializer<PaperHistoryEntryDtoKindEnum>
_$paperHistoryEntryDtoKindEnumSerializer =
    _$PaperHistoryEntryDtoKindEnumSerializer();
Serializer<PaperHistoryEntryDtoStatusEnum>
_$paperHistoryEntryDtoStatusEnumSerializer =
    _$PaperHistoryEntryDtoStatusEnumSerializer();

class _$PaperHistoryEntryDtoKindEnumSerializer
    implements PrimitiveSerializer<PaperHistoryEntryDtoKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'JUZ': 'JUZ',
    'SURAH': 'SURAH',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'JUZ': 'JUZ',
    'SURAH': 'SURAH',
  };

  @override
  final Iterable<Type> types = const <Type>[PaperHistoryEntryDtoKindEnum];
  @override
  final String wireName = 'PaperHistoryEntryDtoKindEnum';

  @override
  Object serialize(
    Serializers serializers,
    PaperHistoryEntryDtoKindEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  PaperHistoryEntryDtoKindEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => PaperHistoryEntryDtoKindEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$PaperHistoryEntryDtoStatusEnumSerializer
    implements PrimitiveSerializer<PaperHistoryEntryDtoStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'ACTIVE': 'ACTIVE',
    'REVOKED': 'REVOKED',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'ACTIVE': 'ACTIVE',
    'REVOKED': 'REVOKED',
  };

  @override
  final Iterable<Type> types = const <Type>[PaperHistoryEntryDtoStatusEnum];
  @override
  final String wireName = 'PaperHistoryEntryDtoStatusEnum';

  @override
  Object serialize(
    Serializers serializers,
    PaperHistoryEntryDtoStatusEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  PaperHistoryEntryDtoStatusEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => PaperHistoryEntryDtoStatusEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$PaperHistoryEntryDto extends PaperHistoryEntryDto {
  @override
  final String id;
  @override
  final String studentId;
  @override
  final String mosqueId;
  @override
  final PaperHistoryEntryDtoKindEnum kind;
  @override
  final int number;
  @override
  final PaperHistoryEntryDtoStatusEnum status;
  @override
  final String enteredBy;
  @override
  final String enteredAt;
  @override
  final String? revokedAt;
  @override
  final String? revokedBy;

  factory _$PaperHistoryEntryDto([
    void Function(PaperHistoryEntryDtoBuilder)? updates,
  ]) => (PaperHistoryEntryDtoBuilder()..update(updates))._build();

  _$PaperHistoryEntryDto._({
    required this.id,
    required this.studentId,
    required this.mosqueId,
    required this.kind,
    required this.number,
    required this.status,
    required this.enteredBy,
    required this.enteredAt,
    this.revokedAt,
    this.revokedBy,
  }) : super._();
  @override
  PaperHistoryEntryDto rebuild(
    void Function(PaperHistoryEntryDtoBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  PaperHistoryEntryDtoBuilder toBuilder() =>
      PaperHistoryEntryDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PaperHistoryEntryDto &&
        id == other.id &&
        studentId == other.studentId &&
        mosqueId == other.mosqueId &&
        kind == other.kind &&
        number == other.number &&
        status == other.status &&
        enteredBy == other.enteredBy &&
        enteredAt == other.enteredAt &&
        revokedAt == other.revokedAt &&
        revokedBy == other.revokedBy;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, studentId.hashCode);
    _$hash = $jc(_$hash, mosqueId.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, number.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, enteredBy.hashCode);
    _$hash = $jc(_$hash, enteredAt.hashCode);
    _$hash = $jc(_$hash, revokedAt.hashCode);
    _$hash = $jc(_$hash, revokedBy.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PaperHistoryEntryDto')
          ..add('id', id)
          ..add('studentId', studentId)
          ..add('mosqueId', mosqueId)
          ..add('kind', kind)
          ..add('number', number)
          ..add('status', status)
          ..add('enteredBy', enteredBy)
          ..add('enteredAt', enteredAt)
          ..add('revokedAt', revokedAt)
          ..add('revokedBy', revokedBy))
        .toString();
  }
}

class PaperHistoryEntryDtoBuilder
    implements Builder<PaperHistoryEntryDto, PaperHistoryEntryDtoBuilder> {
  _$PaperHistoryEntryDto? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _studentId;
  String? get studentId => _$this._studentId;
  set studentId(String? studentId) => _$this._studentId = studentId;

  String? _mosqueId;
  String? get mosqueId => _$this._mosqueId;
  set mosqueId(String? mosqueId) => _$this._mosqueId = mosqueId;

  PaperHistoryEntryDtoKindEnum? _kind;
  PaperHistoryEntryDtoKindEnum? get kind => _$this._kind;
  set kind(PaperHistoryEntryDtoKindEnum? kind) => _$this._kind = kind;

  int? _number;
  int? get number => _$this._number;
  set number(int? number) => _$this._number = number;

  PaperHistoryEntryDtoStatusEnum? _status;
  PaperHistoryEntryDtoStatusEnum? get status => _$this._status;
  set status(PaperHistoryEntryDtoStatusEnum? status) => _$this._status = status;

  String? _enteredBy;
  String? get enteredBy => _$this._enteredBy;
  set enteredBy(String? enteredBy) => _$this._enteredBy = enteredBy;

  String? _enteredAt;
  String? get enteredAt => _$this._enteredAt;
  set enteredAt(String? enteredAt) => _$this._enteredAt = enteredAt;

  String? _revokedAt;
  String? get revokedAt => _$this._revokedAt;
  set revokedAt(String? revokedAt) => _$this._revokedAt = revokedAt;

  String? _revokedBy;
  String? get revokedBy => _$this._revokedBy;
  set revokedBy(String? revokedBy) => _$this._revokedBy = revokedBy;

  PaperHistoryEntryDtoBuilder() {
    PaperHistoryEntryDto._defaults(this);
  }

  PaperHistoryEntryDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _studentId = $v.studentId;
      _mosqueId = $v.mosqueId;
      _kind = $v.kind;
      _number = $v.number;
      _status = $v.status;
      _enteredBy = $v.enteredBy;
      _enteredAt = $v.enteredAt;
      _revokedAt = $v.revokedAt;
      _revokedBy = $v.revokedBy;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PaperHistoryEntryDto other) {
    _$v = other as _$PaperHistoryEntryDto;
  }

  @override
  void update(void Function(PaperHistoryEntryDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PaperHistoryEntryDto build() => _build();

  _$PaperHistoryEntryDto _build() {
    final _$result =
        _$v ??
        _$PaperHistoryEntryDto._(
          id: BuiltValueNullFieldError.checkNotNull(
            id,
            r'PaperHistoryEntryDto',
            'id',
          ),
          studentId: BuiltValueNullFieldError.checkNotNull(
            studentId,
            r'PaperHistoryEntryDto',
            'studentId',
          ),
          mosqueId: BuiltValueNullFieldError.checkNotNull(
            mosqueId,
            r'PaperHistoryEntryDto',
            'mosqueId',
          ),
          kind: BuiltValueNullFieldError.checkNotNull(
            kind,
            r'PaperHistoryEntryDto',
            'kind',
          ),
          number: BuiltValueNullFieldError.checkNotNull(
            number,
            r'PaperHistoryEntryDto',
            'number',
          ),
          status: BuiltValueNullFieldError.checkNotNull(
            status,
            r'PaperHistoryEntryDto',
            'status',
          ),
          enteredBy: BuiltValueNullFieldError.checkNotNull(
            enteredBy,
            r'PaperHistoryEntryDto',
            'enteredBy',
          ),
          enteredAt: BuiltValueNullFieldError.checkNotNull(
            enteredAt,
            r'PaperHistoryEntryDto',
            'enteredAt',
          ),
          revokedAt: revokedAt,
          revokedBy: revokedBy,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
