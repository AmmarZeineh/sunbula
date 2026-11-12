// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'student_progress_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const StudentProgressDtoPagesEnum _$studentProgressDtoPagesEnum_FULL =
    const StudentProgressDtoPagesEnum._('FULL');
const StudentProgressDtoPagesEnum _$studentProgressDtoPagesEnum_PARTIAL =
    const StudentProgressDtoPagesEnum._('PARTIAL');
const StudentProgressDtoPagesEnum _$studentProgressDtoPagesEnum_NONE =
    const StudentProgressDtoPagesEnum._('NONE');

StudentProgressDtoPagesEnum _$studentProgressDtoPagesEnumValueOf(String name) {
  switch (name) {
    case 'FULL':
      return _$studentProgressDtoPagesEnum_FULL;
    case 'PARTIAL':
      return _$studentProgressDtoPagesEnum_PARTIAL;
    case 'NONE':
      return _$studentProgressDtoPagesEnum_NONE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<StudentProgressDtoPagesEnum>
_$studentProgressDtoPagesEnumValues =
    BuiltSet<StudentProgressDtoPagesEnum>(const <StudentProgressDtoPagesEnum>[
      _$studentProgressDtoPagesEnum_FULL,
      _$studentProgressDtoPagesEnum_PARTIAL,
      _$studentProgressDtoPagesEnum_NONE,
    ]);

Serializer<StudentProgressDtoPagesEnum>
_$studentProgressDtoPagesEnumSerializer =
    _$StudentProgressDtoPagesEnumSerializer();

class _$StudentProgressDtoPagesEnumSerializer
    implements PrimitiveSerializer<StudentProgressDtoPagesEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'FULL': 'FULL',
    'PARTIAL': 'PARTIAL',
    'NONE': 'NONE',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'FULL': 'FULL',
    'PARTIAL': 'PARTIAL',
    'NONE': 'NONE',
  };

  @override
  final Iterable<Type> types = const <Type>[StudentProgressDtoPagesEnum];
  @override
  final String wireName = 'StudentProgressDtoPagesEnum';

  @override
  Object serialize(
    Serializers serializers,
    StudentProgressDtoPagesEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  StudentProgressDtoPagesEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => StudentProgressDtoPagesEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$StudentProgressDto extends StudentProgressDto {
  @override
  final int memorizedWords;
  @override
  final int totalWords;
  @override
  final num percent;
  @override
  final BuiltList<StudentProgressDtoPagesEnum> pages;
  @override
  final BuiltList<StudentProgressDtoSurahsInner> surahs;
  @override
  final StudentProgressDtoSources sources;

  factory _$StudentProgressDto([
    void Function(StudentProgressDtoBuilder)? updates,
  ]) => (StudentProgressDtoBuilder()..update(updates))._build();

  _$StudentProgressDto._({
    required this.memorizedWords,
    required this.totalWords,
    required this.percent,
    required this.pages,
    required this.surahs,
    required this.sources,
  }) : super._();
  @override
  StudentProgressDto rebuild(
    void Function(StudentProgressDtoBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  StudentProgressDtoBuilder toBuilder() =>
      StudentProgressDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is StudentProgressDto &&
        memorizedWords == other.memorizedWords &&
        totalWords == other.totalWords &&
        percent == other.percent &&
        pages == other.pages &&
        surahs == other.surahs &&
        sources == other.sources;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, memorizedWords.hashCode);
    _$hash = $jc(_$hash, totalWords.hashCode);
    _$hash = $jc(_$hash, percent.hashCode);
    _$hash = $jc(_$hash, pages.hashCode);
    _$hash = $jc(_$hash, surahs.hashCode);
    _$hash = $jc(_$hash, sources.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'StudentProgressDto')
          ..add('memorizedWords', memorizedWords)
          ..add('totalWords', totalWords)
          ..add('percent', percent)
          ..add('pages', pages)
          ..add('surahs', surahs)
          ..add('sources', sources))
        .toString();
  }
}

class StudentProgressDtoBuilder
    implements Builder<StudentProgressDto, StudentProgressDtoBuilder> {
  _$StudentProgressDto? _$v;

  int? _memorizedWords;
  int? get memorizedWords => _$this._memorizedWords;
  set memorizedWords(int? memorizedWords) =>
      _$this._memorizedWords = memorizedWords;

  int? _totalWords;
  int? get totalWords => _$this._totalWords;
  set totalWords(int? totalWords) => _$this._totalWords = totalWords;

  num? _percent;
  num? get percent => _$this._percent;
  set percent(num? percent) => _$this._percent = percent;

  ListBuilder<StudentProgressDtoPagesEnum>? _pages;
  ListBuilder<StudentProgressDtoPagesEnum> get pages =>
      _$this._pages ??= ListBuilder<StudentProgressDtoPagesEnum>();
  set pages(ListBuilder<StudentProgressDtoPagesEnum>? pages) =>
      _$this._pages = pages;

  ListBuilder<StudentProgressDtoSurahsInner>? _surahs;
  ListBuilder<StudentProgressDtoSurahsInner> get surahs =>
      _$this._surahs ??= ListBuilder<StudentProgressDtoSurahsInner>();
  set surahs(ListBuilder<StudentProgressDtoSurahsInner>? surahs) =>
      _$this._surahs = surahs;

  StudentProgressDtoSourcesBuilder? _sources;
  StudentProgressDtoSourcesBuilder get sources =>
      _$this._sources ??= StudentProgressDtoSourcesBuilder();
  set sources(StudentProgressDtoSourcesBuilder? sources) =>
      _$this._sources = sources;

  StudentProgressDtoBuilder() {
    StudentProgressDto._defaults(this);
  }

  StudentProgressDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _memorizedWords = $v.memorizedWords;
      _totalWords = $v.totalWords;
      _percent = $v.percent;
      _pages = $v.pages.toBuilder();
      _surahs = $v.surahs.toBuilder();
      _sources = $v.sources.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(StudentProgressDto other) {
    _$v = other as _$StudentProgressDto;
  }

  @override
  void update(void Function(StudentProgressDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  StudentProgressDto build() => _build();

  _$StudentProgressDto _build() {
    _$StudentProgressDto _$result;
    try {
      _$result =
          _$v ??
          _$StudentProgressDto._(
            memorizedWords: BuiltValueNullFieldError.checkNotNull(
              memorizedWords,
              r'StudentProgressDto',
              'memorizedWords',
            ),
            totalWords: BuiltValueNullFieldError.checkNotNull(
              totalWords,
              r'StudentProgressDto',
              'totalWords',
            ),
            percent: BuiltValueNullFieldError.checkNotNull(
              percent,
              r'StudentProgressDto',
              'percent',
            ),
            pages: pages.build(),
            surahs: surahs.build(),
            sources: sources.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'pages';
        pages.build();
        _$failedField = 'surahs';
        surahs.build();
        _$failedField = 'sources';
        sources.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'StudentProgressDto',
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
