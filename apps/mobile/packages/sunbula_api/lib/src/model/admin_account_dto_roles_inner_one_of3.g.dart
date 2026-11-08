// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_account_dto_roles_inner_one_of3.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AdminAccountDtoRolesInnerOneOf3RoleEnum
_$adminAccountDtoRolesInnerOneOf3RoleEnum_GUARDIAN =
    const AdminAccountDtoRolesInnerOneOf3RoleEnum._('GUARDIAN');

AdminAccountDtoRolesInnerOneOf3RoleEnum
_$adminAccountDtoRolesInnerOneOf3RoleEnumValueOf(String name) {
  switch (name) {
    case 'GUARDIAN':
      return _$adminAccountDtoRolesInnerOneOf3RoleEnum_GUARDIAN;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AdminAccountDtoRolesInnerOneOf3RoleEnum>
_$adminAccountDtoRolesInnerOneOf3RoleEnumValues =
    BuiltSet<AdminAccountDtoRolesInnerOneOf3RoleEnum>(
      const <AdminAccountDtoRolesInnerOneOf3RoleEnum>[
        _$adminAccountDtoRolesInnerOneOf3RoleEnum_GUARDIAN,
      ],
    );

Serializer<AdminAccountDtoRolesInnerOneOf3RoleEnum>
_$adminAccountDtoRolesInnerOneOf3RoleEnumSerializer =
    _$AdminAccountDtoRolesInnerOneOf3RoleEnumSerializer();

class _$AdminAccountDtoRolesInnerOneOf3RoleEnumSerializer
    implements PrimitiveSerializer<AdminAccountDtoRolesInnerOneOf3RoleEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'GUARDIAN': 'GUARDIAN',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'GUARDIAN': 'GUARDIAN',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AdminAccountDtoRolesInnerOneOf3RoleEnum,
  ];
  @override
  final String wireName = 'AdminAccountDtoRolesInnerOneOf3RoleEnum';

  @override
  Object serialize(
    Serializers serializers,
    AdminAccountDtoRolesInnerOneOf3RoleEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  AdminAccountDtoRolesInnerOneOf3RoleEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => AdminAccountDtoRolesInnerOneOf3RoleEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$AdminAccountDtoRolesInnerOneOf3
    extends AdminAccountDtoRolesInnerOneOf3 {
  @override
  final AdminAccountDtoRolesInnerOneOf3RoleEnum role;
  @override
  final String studentId;
  @override
  final String studentName;
  @override
  final String? mosqueName;

  factory _$AdminAccountDtoRolesInnerOneOf3([
    void Function(AdminAccountDtoRolesInnerOneOf3Builder)? updates,
  ]) => (AdminAccountDtoRolesInnerOneOf3Builder()..update(updates))._build();

  _$AdminAccountDtoRolesInnerOneOf3._({
    required this.role,
    required this.studentId,
    required this.studentName,
    this.mosqueName,
  }) : super._();
  @override
  AdminAccountDtoRolesInnerOneOf3 rebuild(
    void Function(AdminAccountDtoRolesInnerOneOf3Builder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  AdminAccountDtoRolesInnerOneOf3Builder toBuilder() =>
      AdminAccountDtoRolesInnerOneOf3Builder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AdminAccountDtoRolesInnerOneOf3 &&
        role == other.role &&
        studentId == other.studentId &&
        studentName == other.studentName &&
        mosqueName == other.mosqueName;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jc(_$hash, studentId.hashCode);
    _$hash = $jc(_$hash, studentName.hashCode);
    _$hash = $jc(_$hash, mosqueName.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AdminAccountDtoRolesInnerOneOf3')
          ..add('role', role)
          ..add('studentId', studentId)
          ..add('studentName', studentName)
          ..add('mosqueName', mosqueName))
        .toString();
  }
}

class AdminAccountDtoRolesInnerOneOf3Builder
    implements
        Builder<
          AdminAccountDtoRolesInnerOneOf3,
          AdminAccountDtoRolesInnerOneOf3Builder
        > {
  _$AdminAccountDtoRolesInnerOneOf3? _$v;

  AdminAccountDtoRolesInnerOneOf3RoleEnum? _role;
  AdminAccountDtoRolesInnerOneOf3RoleEnum? get role => _$this._role;
  set role(AdminAccountDtoRolesInnerOneOf3RoleEnum? role) =>
      _$this._role = role;

  String? _studentId;
  String? get studentId => _$this._studentId;
  set studentId(String? studentId) => _$this._studentId = studentId;

  String? _studentName;
  String? get studentName => _$this._studentName;
  set studentName(String? studentName) => _$this._studentName = studentName;

  String? _mosqueName;
  String? get mosqueName => _$this._mosqueName;
  set mosqueName(String? mosqueName) => _$this._mosqueName = mosqueName;

  AdminAccountDtoRolesInnerOneOf3Builder() {
    AdminAccountDtoRolesInnerOneOf3._defaults(this);
  }

  AdminAccountDtoRolesInnerOneOf3Builder get _$this {
    final $v = _$v;
    if ($v != null) {
      _role = $v.role;
      _studentId = $v.studentId;
      _studentName = $v.studentName;
      _mosqueName = $v.mosqueName;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AdminAccountDtoRolesInnerOneOf3 other) {
    _$v = other as _$AdminAccountDtoRolesInnerOneOf3;
  }

  @override
  void update(void Function(AdminAccountDtoRolesInnerOneOf3Builder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AdminAccountDtoRolesInnerOneOf3 build() => _build();

  _$AdminAccountDtoRolesInnerOneOf3 _build() {
    final _$result =
        _$v ??
        _$AdminAccountDtoRolesInnerOneOf3._(
          role: BuiltValueNullFieldError.checkNotNull(
            role,
            r'AdminAccountDtoRolesInnerOneOf3',
            'role',
          ),
          studentId: BuiltValueNullFieldError.checkNotNull(
            studentId,
            r'AdminAccountDtoRolesInnerOneOf3',
            'studentId',
          ),
          studentName: BuiltValueNullFieldError.checkNotNull(
            studentName,
            r'AdminAccountDtoRolesInnerOneOf3',
            'studentName',
          ),
          mosqueName: mosqueName,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
