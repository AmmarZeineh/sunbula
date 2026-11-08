// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'student_history_view_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const StudentHistoryViewDtoStatusEnum _$studentHistoryViewDtoStatusEnum_ACTIVE =
    const StudentHistoryViewDtoStatusEnum._('ACTIVE');
const StudentHistoryViewDtoStatusEnum
_$studentHistoryViewDtoStatusEnum_INACTIVE =
    const StudentHistoryViewDtoStatusEnum._('INACTIVE');

StudentHistoryViewDtoStatusEnum _$studentHistoryViewDtoStatusEnumValueOf(
  String name,
) {
  switch (name) {
    case 'ACTIVE':
      return _$studentHistoryViewDtoStatusEnum_ACTIVE;
    case 'INACTIVE':
      return _$studentHistoryViewDtoStatusEnum_INACTIVE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<StudentHistoryViewDtoStatusEnum>
_$studentHistoryViewDtoStatusEnumValues =
    BuiltSet<StudentHistoryViewDtoStatusEnum>(
      const <StudentHistoryViewDtoStatusEnum>[
        _$studentHistoryViewDtoStatusEnum_ACTIVE,
        _$studentHistoryViewDtoStatusEnum_INACTIVE,
      ],
    );

const StudentHistoryViewDtoViewEnum _$studentHistoryViewDtoViewEnum_history =
    const StudentHistoryViewDtoViewEnum._('history');

StudentHistoryViewDtoViewEnum _$studentHistoryViewDtoViewEnumValueOf(
  String name,
) {
  switch (name) {
    case 'history':
      return _$studentHistoryViewDtoViewEnum_history;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<StudentHistoryViewDtoViewEnum>
_$studentHistoryViewDtoViewEnumValues = BuiltSet<StudentHistoryViewDtoViewEnum>(
  const <StudentHistoryViewDtoViewEnum>[
    _$studentHistoryViewDtoViewEnum_history,
  ],
);

Serializer<StudentHistoryViewDtoStatusEnum>
_$studentHistoryViewDtoStatusEnumSerializer =
    _$StudentHistoryViewDtoStatusEnumSerializer();
Serializer<StudentHistoryViewDtoViewEnum>
_$studentHistoryViewDtoViewEnumSerializer =
    _$StudentHistoryViewDtoViewEnumSerializer();

class _$StudentHistoryViewDtoStatusEnumSerializer
    implements PrimitiveSerializer<StudentHistoryViewDtoStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'ACTIVE': 'ACTIVE',
    'INACTIVE': 'INACTIVE',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'ACTIVE': 'ACTIVE',
    'INACTIVE': 'INACTIVE',
  };

  @override
  final Iterable<Type> types = const <Type>[StudentHistoryViewDtoStatusEnum];
  @override
  final String wireName = 'StudentHistoryViewDtoStatusEnum';

  @override
  Object serialize(
    Serializers serializers,
    StudentHistoryViewDtoStatusEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  StudentHistoryViewDtoStatusEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => StudentHistoryViewDtoStatusEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$StudentHistoryViewDtoViewEnumSerializer
    implements PrimitiveSerializer<StudentHistoryViewDtoViewEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'history': 'history',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'history': 'history',
  };

  @override
  final Iterable<Type> types = const <Type>[StudentHistoryViewDtoViewEnum];
  @override
  final String wireName = 'StudentHistoryViewDtoViewEnum';

  @override
  Object serialize(
    Serializers serializers,
    StudentHistoryViewDtoViewEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  StudentHistoryViewDtoViewEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => StudentHistoryViewDtoViewEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$StudentHistoryViewDto extends StudentHistoryViewDto {
  @override
  final String id;
  @override
  final String fullName;
  @override
  final StudentHistoryViewDtoStatusEnum status;
  @override
  final StudentHistoryViewDtoViewEnum view;

  factory _$StudentHistoryViewDto([
    void Function(StudentHistoryViewDtoBuilder)? updates,
  ]) => (StudentHistoryViewDtoBuilder()..update(updates))._build();

  _$StudentHistoryViewDto._({
    required this.id,
    required this.fullName,
    required this.status,
    required this.view,
  }) : super._();
  @override
  StudentHistoryViewDto rebuild(
    void Function(StudentHistoryViewDtoBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  StudentHistoryViewDtoBuilder toBuilder() =>
      StudentHistoryViewDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is StudentHistoryViewDto &&
        id == other.id &&
        fullName == other.fullName &&
        status == other.status &&
        view == other.view;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, fullName.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, view.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'StudentHistoryViewDto')
          ..add('id', id)
          ..add('fullName', fullName)
          ..add('status', status)
          ..add('view', view))
        .toString();
  }
}

class StudentHistoryViewDtoBuilder
    implements Builder<StudentHistoryViewDto, StudentHistoryViewDtoBuilder> {
  _$StudentHistoryViewDto? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _fullName;
  String? get fullName => _$this._fullName;
  set fullName(String? fullName) => _$this._fullName = fullName;

  StudentHistoryViewDtoStatusEnum? _status;
  StudentHistoryViewDtoStatusEnum? get status => _$this._status;
  set status(StudentHistoryViewDtoStatusEnum? status) =>
      _$this._status = status;

  StudentHistoryViewDtoViewEnum? _view;
  StudentHistoryViewDtoViewEnum? get view => _$this._view;
  set view(StudentHistoryViewDtoViewEnum? view) => _$this._view = view;

  StudentHistoryViewDtoBuilder() {
    StudentHistoryViewDto._defaults(this);
  }

  StudentHistoryViewDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _fullName = $v.fullName;
      _status = $v.status;
      _view = $v.view;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(StudentHistoryViewDto other) {
    _$v = other as _$StudentHistoryViewDto;
  }

  @override
  void update(void Function(StudentHistoryViewDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  StudentHistoryViewDto build() => _build();

  _$StudentHistoryViewDto _build() {
    final _$result =
        _$v ??
        _$StudentHistoryViewDto._(
          id: BuiltValueNullFieldError.checkNotNull(
            id,
            r'StudentHistoryViewDto',
            'id',
          ),
          fullName: BuiltValueNullFieldError.checkNotNull(
            fullName,
            r'StudentHistoryViewDto',
            'fullName',
          ),
          status: BuiltValueNullFieldError.checkNotNull(
            status,
            r'StudentHistoryViewDto',
            'status',
          ),
          view: BuiltValueNullFieldError.checkNotNull(
            view,
            r'StudentHistoryViewDto',
            'view',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
