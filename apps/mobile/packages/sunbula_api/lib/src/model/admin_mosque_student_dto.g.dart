// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_mosque_student_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AdminMosqueStudentDtoStatusEnum _$adminMosqueStudentDtoStatusEnum_ACTIVE =
    const AdminMosqueStudentDtoStatusEnum._('ACTIVE');
const AdminMosqueStudentDtoStatusEnum
_$adminMosqueStudentDtoStatusEnum_INACTIVE =
    const AdminMosqueStudentDtoStatusEnum._('INACTIVE');

AdminMosqueStudentDtoStatusEnum _$adminMosqueStudentDtoStatusEnumValueOf(
  String name,
) {
  switch (name) {
    case 'ACTIVE':
      return _$adminMosqueStudentDtoStatusEnum_ACTIVE;
    case 'INACTIVE':
      return _$adminMosqueStudentDtoStatusEnum_INACTIVE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AdminMosqueStudentDtoStatusEnum>
_$adminMosqueStudentDtoStatusEnumValues =
    BuiltSet<AdminMosqueStudentDtoStatusEnum>(
      const <AdminMosqueStudentDtoStatusEnum>[
        _$adminMosqueStudentDtoStatusEnum_ACTIVE,
        _$adminMosqueStudentDtoStatusEnum_INACTIVE,
      ],
    );

Serializer<AdminMosqueStudentDtoStatusEnum>
_$adminMosqueStudentDtoStatusEnumSerializer =
    _$AdminMosqueStudentDtoStatusEnumSerializer();

class _$AdminMosqueStudentDtoStatusEnumSerializer
    implements PrimitiveSerializer<AdminMosqueStudentDtoStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'ACTIVE': 'ACTIVE',
    'INACTIVE': 'INACTIVE',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'ACTIVE': 'ACTIVE',
    'INACTIVE': 'INACTIVE',
  };

  @override
  final Iterable<Type> types = const <Type>[AdminMosqueStudentDtoStatusEnum];
  @override
  final String wireName = 'AdminMosqueStudentDtoStatusEnum';

  @override
  Object serialize(
    Serializers serializers,
    AdminMosqueStudentDtoStatusEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  AdminMosqueStudentDtoStatusEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => AdminMosqueStudentDtoStatusEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$AdminMosqueStudentDto extends AdminMosqueStudentDto {
  @override
  final String id;
  @override
  final String fullName;
  @override
  final AdminMosqueStudentDtoStatusEnum status;

  factory _$AdminMosqueStudentDto([
    void Function(AdminMosqueStudentDtoBuilder)? updates,
  ]) => (AdminMosqueStudentDtoBuilder()..update(updates))._build();

  _$AdminMosqueStudentDto._({
    required this.id,
    required this.fullName,
    required this.status,
  }) : super._();
  @override
  AdminMosqueStudentDto rebuild(
    void Function(AdminMosqueStudentDtoBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  AdminMosqueStudentDtoBuilder toBuilder() =>
      AdminMosqueStudentDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AdminMosqueStudentDto &&
        id == other.id &&
        fullName == other.fullName &&
        status == other.status;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, fullName.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AdminMosqueStudentDto')
          ..add('id', id)
          ..add('fullName', fullName)
          ..add('status', status))
        .toString();
  }
}

class AdminMosqueStudentDtoBuilder
    implements Builder<AdminMosqueStudentDto, AdminMosqueStudentDtoBuilder> {
  _$AdminMosqueStudentDto? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _fullName;
  String? get fullName => _$this._fullName;
  set fullName(String? fullName) => _$this._fullName = fullName;

  AdminMosqueStudentDtoStatusEnum? _status;
  AdminMosqueStudentDtoStatusEnum? get status => _$this._status;
  set status(AdminMosqueStudentDtoStatusEnum? status) =>
      _$this._status = status;

  AdminMosqueStudentDtoBuilder() {
    AdminMosqueStudentDto._defaults(this);
  }

  AdminMosqueStudentDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _fullName = $v.fullName;
      _status = $v.status;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AdminMosqueStudentDto other) {
    _$v = other as _$AdminMosqueStudentDto;
  }

  @override
  void update(void Function(AdminMosqueStudentDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AdminMosqueStudentDto build() => _build();

  _$AdminMosqueStudentDto _build() {
    final _$result =
        _$v ??
        _$AdminMosqueStudentDto._(
          id: BuiltValueNullFieldError.checkNotNull(
            id,
            r'AdminMosqueStudentDto',
            'id',
          ),
          fullName: BuiltValueNullFieldError.checkNotNull(
            fullName,
            r'AdminMosqueStudentDto',
            'fullName',
          ),
          status: BuiltValueNullFieldError.checkNotNull(
            status,
            r'AdminMosqueStudentDto',
            'status',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
