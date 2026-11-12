// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const SessionDtoKindEnum _$sessionDtoKindEnum_SCHEDULED =
    const SessionDtoKindEnum._('SCHEDULED');
const SessionDtoKindEnum _$sessionDtoKindEnum_EXTRA =
    const SessionDtoKindEnum._('EXTRA');

SessionDtoKindEnum _$sessionDtoKindEnumValueOf(String name) {
  switch (name) {
    case 'SCHEDULED':
      return _$sessionDtoKindEnum_SCHEDULED;
    case 'EXTRA':
      return _$sessionDtoKindEnum_EXTRA;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<SessionDtoKindEnum> _$sessionDtoKindEnumValues =
    BuiltSet<SessionDtoKindEnum>(const <SessionDtoKindEnum>[
      _$sessionDtoKindEnum_SCHEDULED,
      _$sessionDtoKindEnum_EXTRA,
    ]);

Serializer<SessionDtoKindEnum> _$sessionDtoKindEnumSerializer =
    _$SessionDtoKindEnumSerializer();

class _$SessionDtoKindEnumSerializer
    implements PrimitiveSerializer<SessionDtoKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'SCHEDULED': 'SCHEDULED',
    'EXTRA': 'EXTRA',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'SCHEDULED': 'SCHEDULED',
    'EXTRA': 'EXTRA',
  };

  @override
  final Iterable<Type> types = const <Type>[SessionDtoKindEnum];
  @override
  final String wireName = 'SessionDtoKindEnum';

  @override
  Object serialize(
    Serializers serializers,
    SessionDtoKindEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  SessionDtoKindEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => SessionDtoKindEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$SessionDto extends SessionDto {
  @override
  final String id;
  @override
  final String circleId;
  @override
  final String mosqueId;
  @override
  final String date;
  @override
  final SessionDtoKindEnum kind;
  @override
  final String openedBy;
  @override
  final String openedAt;

  factory _$SessionDto([void Function(SessionDtoBuilder)? updates]) =>
      (SessionDtoBuilder()..update(updates))._build();

  _$SessionDto._({
    required this.id,
    required this.circleId,
    required this.mosqueId,
    required this.date,
    required this.kind,
    required this.openedBy,
    required this.openedAt,
  }) : super._();
  @override
  SessionDto rebuild(void Function(SessionDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SessionDtoBuilder toBuilder() => SessionDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SessionDto &&
        id == other.id &&
        circleId == other.circleId &&
        mosqueId == other.mosqueId &&
        date == other.date &&
        kind == other.kind &&
        openedBy == other.openedBy &&
        openedAt == other.openedAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, circleId.hashCode);
    _$hash = $jc(_$hash, mosqueId.hashCode);
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, openedBy.hashCode);
    _$hash = $jc(_$hash, openedAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SessionDto')
          ..add('id', id)
          ..add('circleId', circleId)
          ..add('mosqueId', mosqueId)
          ..add('date', date)
          ..add('kind', kind)
          ..add('openedBy', openedBy)
          ..add('openedAt', openedAt))
        .toString();
  }
}

class SessionDtoBuilder implements Builder<SessionDto, SessionDtoBuilder> {
  _$SessionDto? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _circleId;
  String? get circleId => _$this._circleId;
  set circleId(String? circleId) => _$this._circleId = circleId;

  String? _mosqueId;
  String? get mosqueId => _$this._mosqueId;
  set mosqueId(String? mosqueId) => _$this._mosqueId = mosqueId;

  String? _date;
  String? get date => _$this._date;
  set date(String? date) => _$this._date = date;

  SessionDtoKindEnum? _kind;
  SessionDtoKindEnum? get kind => _$this._kind;
  set kind(SessionDtoKindEnum? kind) => _$this._kind = kind;

  String? _openedBy;
  String? get openedBy => _$this._openedBy;
  set openedBy(String? openedBy) => _$this._openedBy = openedBy;

  String? _openedAt;
  String? get openedAt => _$this._openedAt;
  set openedAt(String? openedAt) => _$this._openedAt = openedAt;

  SessionDtoBuilder() {
    SessionDto._defaults(this);
  }

  SessionDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _circleId = $v.circleId;
      _mosqueId = $v.mosqueId;
      _date = $v.date;
      _kind = $v.kind;
      _openedBy = $v.openedBy;
      _openedAt = $v.openedAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SessionDto other) {
    _$v = other as _$SessionDto;
  }

  @override
  void update(void Function(SessionDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SessionDto build() => _build();

  _$SessionDto _build() {
    final _$result =
        _$v ??
        _$SessionDto._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'SessionDto', 'id'),
          circleId: BuiltValueNullFieldError.checkNotNull(
            circleId,
            r'SessionDto',
            'circleId',
          ),
          mosqueId: BuiltValueNullFieldError.checkNotNull(
            mosqueId,
            r'SessionDto',
            'mosqueId',
          ),
          date: BuiltValueNullFieldError.checkNotNull(
            date,
            r'SessionDto',
            'date',
          ),
          kind: BuiltValueNullFieldError.checkNotNull(
            kind,
            r'SessionDto',
            'kind',
          ),
          openedBy: BuiltValueNullFieldError.checkNotNull(
            openedBy,
            r'SessionDto',
            'openedBy',
          ),
          openedAt: BuiltValueNullFieldError.checkNotNull(
            openedAt,
            r'SessionDto',
            'openedAt',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
