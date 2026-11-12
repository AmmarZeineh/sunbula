// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_account_dto_roles_inner_one_of2.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AdminAccountDtoRolesInnerOneOf2RoleEnum
_$adminAccountDtoRolesInnerOneOf2RoleEnum_TEACHER =
    const AdminAccountDtoRolesInnerOneOf2RoleEnum._('TEACHER');

AdminAccountDtoRolesInnerOneOf2RoleEnum
_$adminAccountDtoRolesInnerOneOf2RoleEnumValueOf(String name) {
  switch (name) {
    case 'TEACHER':
      return _$adminAccountDtoRolesInnerOneOf2RoleEnum_TEACHER;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AdminAccountDtoRolesInnerOneOf2RoleEnum>
_$adminAccountDtoRolesInnerOneOf2RoleEnumValues =
    BuiltSet<AdminAccountDtoRolesInnerOneOf2RoleEnum>(
      const <AdminAccountDtoRolesInnerOneOf2RoleEnum>[
        _$adminAccountDtoRolesInnerOneOf2RoleEnum_TEACHER,
      ],
    );

Serializer<AdminAccountDtoRolesInnerOneOf2RoleEnum>
_$adminAccountDtoRolesInnerOneOf2RoleEnumSerializer =
    _$AdminAccountDtoRolesInnerOneOf2RoleEnumSerializer();

class _$AdminAccountDtoRolesInnerOneOf2RoleEnumSerializer
    implements PrimitiveSerializer<AdminAccountDtoRolesInnerOneOf2RoleEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'TEACHER': 'TEACHER',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'TEACHER': 'TEACHER',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AdminAccountDtoRolesInnerOneOf2RoleEnum,
  ];
  @override
  final String wireName = 'AdminAccountDtoRolesInnerOneOf2RoleEnum';

  @override
  Object serialize(
    Serializers serializers,
    AdminAccountDtoRolesInnerOneOf2RoleEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  AdminAccountDtoRolesInnerOneOf2RoleEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => AdminAccountDtoRolesInnerOneOf2RoleEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$AdminAccountDtoRolesInnerOneOf2
    extends AdminAccountDtoRolesInnerOneOf2 {
  @override
  final AdminAccountDtoRolesInnerOneOf2RoleEnum role;
  @override
  final String circleId;
  @override
  final String circleName;
  @override
  final String mosqueId;
  @override
  final String mosqueName;
  @override
  final BuiltList<int> scheduleDays;

  factory _$AdminAccountDtoRolesInnerOneOf2([
    void Function(AdminAccountDtoRolesInnerOneOf2Builder)? updates,
  ]) => (AdminAccountDtoRolesInnerOneOf2Builder()..update(updates))._build();

  _$AdminAccountDtoRolesInnerOneOf2._({
    required this.role,
    required this.circleId,
    required this.circleName,
    required this.mosqueId,
    required this.mosqueName,
    required this.scheduleDays,
  }) : super._();
  @override
  AdminAccountDtoRolesInnerOneOf2 rebuild(
    void Function(AdminAccountDtoRolesInnerOneOf2Builder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  AdminAccountDtoRolesInnerOneOf2Builder toBuilder() =>
      AdminAccountDtoRolesInnerOneOf2Builder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AdminAccountDtoRolesInnerOneOf2 &&
        role == other.role &&
        circleId == other.circleId &&
        circleName == other.circleName &&
        mosqueId == other.mosqueId &&
        mosqueName == other.mosqueName &&
        scheduleDays == other.scheduleDays;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jc(_$hash, circleId.hashCode);
    _$hash = $jc(_$hash, circleName.hashCode);
    _$hash = $jc(_$hash, mosqueId.hashCode);
    _$hash = $jc(_$hash, mosqueName.hashCode);
    _$hash = $jc(_$hash, scheduleDays.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AdminAccountDtoRolesInnerOneOf2')
          ..add('role', role)
          ..add('circleId', circleId)
          ..add('circleName', circleName)
          ..add('mosqueId', mosqueId)
          ..add('mosqueName', mosqueName)
          ..add('scheduleDays', scheduleDays))
        .toString();
  }
}

class AdminAccountDtoRolesInnerOneOf2Builder
    implements
        Builder<
          AdminAccountDtoRolesInnerOneOf2,
          AdminAccountDtoRolesInnerOneOf2Builder
        > {
  _$AdminAccountDtoRolesInnerOneOf2? _$v;

  AdminAccountDtoRolesInnerOneOf2RoleEnum? _role;
  AdminAccountDtoRolesInnerOneOf2RoleEnum? get role => _$this._role;
  set role(AdminAccountDtoRolesInnerOneOf2RoleEnum? role) =>
      _$this._role = role;

  String? _circleId;
  String? get circleId => _$this._circleId;
  set circleId(String? circleId) => _$this._circleId = circleId;

  String? _circleName;
  String? get circleName => _$this._circleName;
  set circleName(String? circleName) => _$this._circleName = circleName;

  String? _mosqueId;
  String? get mosqueId => _$this._mosqueId;
  set mosqueId(String? mosqueId) => _$this._mosqueId = mosqueId;

  String? _mosqueName;
  String? get mosqueName => _$this._mosqueName;
  set mosqueName(String? mosqueName) => _$this._mosqueName = mosqueName;

  ListBuilder<int>? _scheduleDays;
  ListBuilder<int> get scheduleDays =>
      _$this._scheduleDays ??= ListBuilder<int>();
  set scheduleDays(ListBuilder<int>? scheduleDays) =>
      _$this._scheduleDays = scheduleDays;

  AdminAccountDtoRolesInnerOneOf2Builder() {
    AdminAccountDtoRolesInnerOneOf2._defaults(this);
  }

  AdminAccountDtoRolesInnerOneOf2Builder get _$this {
    final $v = _$v;
    if ($v != null) {
      _role = $v.role;
      _circleId = $v.circleId;
      _circleName = $v.circleName;
      _mosqueId = $v.mosqueId;
      _mosqueName = $v.mosqueName;
      _scheduleDays = $v.scheduleDays.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AdminAccountDtoRolesInnerOneOf2 other) {
    _$v = other as _$AdminAccountDtoRolesInnerOneOf2;
  }

  @override
  void update(void Function(AdminAccountDtoRolesInnerOneOf2Builder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AdminAccountDtoRolesInnerOneOf2 build() => _build();

  _$AdminAccountDtoRolesInnerOneOf2 _build() {
    _$AdminAccountDtoRolesInnerOneOf2 _$result;
    try {
      _$result =
          _$v ??
          _$AdminAccountDtoRolesInnerOneOf2._(
            role: BuiltValueNullFieldError.checkNotNull(
              role,
              r'AdminAccountDtoRolesInnerOneOf2',
              'role',
            ),
            circleId: BuiltValueNullFieldError.checkNotNull(
              circleId,
              r'AdminAccountDtoRolesInnerOneOf2',
              'circleId',
            ),
            circleName: BuiltValueNullFieldError.checkNotNull(
              circleName,
              r'AdminAccountDtoRolesInnerOneOf2',
              'circleName',
            ),
            mosqueId: BuiltValueNullFieldError.checkNotNull(
              mosqueId,
              r'AdminAccountDtoRolesInnerOneOf2',
              'mosqueId',
            ),
            mosqueName: BuiltValueNullFieldError.checkNotNull(
              mosqueName,
              r'AdminAccountDtoRolesInnerOneOf2',
              'mosqueName',
            ),
            scheduleDays: scheduleDays.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'scheduleDays';
        scheduleDays.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'AdminAccountDtoRolesInnerOneOf2',
          _$failedField,
          e.toString(),
        );
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
