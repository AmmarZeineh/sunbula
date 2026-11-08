// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'student_progress_dto_sources.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$StudentProgressDtoSources extends StudentProgressDtoSources {
  @override
  final int app;
  @override
  final int paper;

  factory _$StudentProgressDtoSources([
    void Function(StudentProgressDtoSourcesBuilder)? updates,
  ]) => (StudentProgressDtoSourcesBuilder()..update(updates))._build();

  _$StudentProgressDtoSources._({required this.app, required this.paper})
    : super._();
  @override
  StudentProgressDtoSources rebuild(
    void Function(StudentProgressDtoSourcesBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  StudentProgressDtoSourcesBuilder toBuilder() =>
      StudentProgressDtoSourcesBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is StudentProgressDtoSources &&
        app == other.app &&
        paper == other.paper;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, app.hashCode);
    _$hash = $jc(_$hash, paper.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'StudentProgressDtoSources')
          ..add('app', app)
          ..add('paper', paper))
        .toString();
  }
}

class StudentProgressDtoSourcesBuilder
    implements
        Builder<StudentProgressDtoSources, StudentProgressDtoSourcesBuilder> {
  _$StudentProgressDtoSources? _$v;

  int? _app;
  int? get app => _$this._app;
  set app(int? app) => _$this._app = app;

  int? _paper;
  int? get paper => _$this._paper;
  set paper(int? paper) => _$this._paper = paper;

  StudentProgressDtoSourcesBuilder() {
    StudentProgressDtoSources._defaults(this);
  }

  StudentProgressDtoSourcesBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _app = $v.app;
      _paper = $v.paper;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(StudentProgressDtoSources other) {
    _$v = other as _$StudentProgressDtoSources;
  }

  @override
  void update(void Function(StudentProgressDtoSourcesBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  StudentProgressDtoSources build() => _build();

  _$StudentProgressDtoSources _build() {
    final _$result =
        _$v ??
        _$StudentProgressDtoSources._(
          app: BuiltValueNullFieldError.checkNotNull(
            app,
            r'StudentProgressDtoSources',
            'app',
          ),
          paper: BuiltValueNullFieldError.checkNotNull(
            paper,
            r'StudentProgressDtoSources',
            'paper',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
