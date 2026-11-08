// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mosque_overview_dto_circles_inner.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MosqueOverviewDtoCirclesInner extends MosqueOverviewDtoCirclesInner {
  @override
  final String circleId;
  @override
  final String name;
  @override
  final String? teacherName;
  @override
  final String teacherPhone;
  @override
  final int studentCount;
  @override
  final num? attendanceRate;
  @override
  final int pagesRecited;

  factory _$MosqueOverviewDtoCirclesInner([
    void Function(MosqueOverviewDtoCirclesInnerBuilder)? updates,
  ]) => (MosqueOverviewDtoCirclesInnerBuilder()..update(updates))._build();

  _$MosqueOverviewDtoCirclesInner._({
    required this.circleId,
    required this.name,
    this.teacherName,
    required this.teacherPhone,
    required this.studentCount,
    this.attendanceRate,
    required this.pagesRecited,
  }) : super._();
  @override
  MosqueOverviewDtoCirclesInner rebuild(
    void Function(MosqueOverviewDtoCirclesInnerBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  MosqueOverviewDtoCirclesInnerBuilder toBuilder() =>
      MosqueOverviewDtoCirclesInnerBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MosqueOverviewDtoCirclesInner &&
        circleId == other.circleId &&
        name == other.name &&
        teacherName == other.teacherName &&
        teacherPhone == other.teacherPhone &&
        studentCount == other.studentCount &&
        attendanceRate == other.attendanceRate &&
        pagesRecited == other.pagesRecited;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, circleId.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, teacherName.hashCode);
    _$hash = $jc(_$hash, teacherPhone.hashCode);
    _$hash = $jc(_$hash, studentCount.hashCode);
    _$hash = $jc(_$hash, attendanceRate.hashCode);
    _$hash = $jc(_$hash, pagesRecited.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MosqueOverviewDtoCirclesInner')
          ..add('circleId', circleId)
          ..add('name', name)
          ..add('teacherName', teacherName)
          ..add('teacherPhone', teacherPhone)
          ..add('studentCount', studentCount)
          ..add('attendanceRate', attendanceRate)
          ..add('pagesRecited', pagesRecited))
        .toString();
  }
}

class MosqueOverviewDtoCirclesInnerBuilder
    implements
        Builder<
          MosqueOverviewDtoCirclesInner,
          MosqueOverviewDtoCirclesInnerBuilder
        > {
  _$MosqueOverviewDtoCirclesInner? _$v;

  String? _circleId;
  String? get circleId => _$this._circleId;
  set circleId(String? circleId) => _$this._circleId = circleId;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _teacherName;
  String? get teacherName => _$this._teacherName;
  set teacherName(String? teacherName) => _$this._teacherName = teacherName;

  String? _teacherPhone;
  String? get teacherPhone => _$this._teacherPhone;
  set teacherPhone(String? teacherPhone) => _$this._teacherPhone = teacherPhone;

  int? _studentCount;
  int? get studentCount => _$this._studentCount;
  set studentCount(int? studentCount) => _$this._studentCount = studentCount;

  num? _attendanceRate;
  num? get attendanceRate => _$this._attendanceRate;
  set attendanceRate(num? attendanceRate) =>
      _$this._attendanceRate = attendanceRate;

  int? _pagesRecited;
  int? get pagesRecited => _$this._pagesRecited;
  set pagesRecited(int? pagesRecited) => _$this._pagesRecited = pagesRecited;

  MosqueOverviewDtoCirclesInnerBuilder() {
    MosqueOverviewDtoCirclesInner._defaults(this);
  }

  MosqueOverviewDtoCirclesInnerBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _circleId = $v.circleId;
      _name = $v.name;
      _teacherName = $v.teacherName;
      _teacherPhone = $v.teacherPhone;
      _studentCount = $v.studentCount;
      _attendanceRate = $v.attendanceRate;
      _pagesRecited = $v.pagesRecited;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MosqueOverviewDtoCirclesInner other) {
    _$v = other as _$MosqueOverviewDtoCirclesInner;
  }

  @override
  void update(void Function(MosqueOverviewDtoCirclesInnerBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MosqueOverviewDtoCirclesInner build() => _build();

  _$MosqueOverviewDtoCirclesInner _build() {
    final _$result =
        _$v ??
        _$MosqueOverviewDtoCirclesInner._(
          circleId: BuiltValueNullFieldError.checkNotNull(
            circleId,
            r'MosqueOverviewDtoCirclesInner',
            'circleId',
          ),
          name: BuiltValueNullFieldError.checkNotNull(
            name,
            r'MosqueOverviewDtoCirclesInner',
            'name',
          ),
          teacherName: teacherName,
          teacherPhone: BuiltValueNullFieldError.checkNotNull(
            teacherPhone,
            r'MosqueOverviewDtoCirclesInner',
            'teacherPhone',
          ),
          studentCount: BuiltValueNullFieldError.checkNotNull(
            studentCount,
            r'MosqueOverviewDtoCirclesInner',
            'studentCount',
          ),
          attendanceRate: attendanceRate,
          pagesRecited: BuiltValueNullFieldError.checkNotNull(
            pagesRecited,
            r'MosqueOverviewDtoCirclesInner',
            'pagesRecited',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
