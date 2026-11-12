// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_paper_history_dto_entries_inner.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const CreatePaperHistoryDtoEntriesInnerKindEnum
_$createPaperHistoryDtoEntriesInnerKindEnum_JUZ =
    const CreatePaperHistoryDtoEntriesInnerKindEnum._('JUZ');
const CreatePaperHistoryDtoEntriesInnerKindEnum
_$createPaperHistoryDtoEntriesInnerKindEnum_SURAH =
    const CreatePaperHistoryDtoEntriesInnerKindEnum._('SURAH');

CreatePaperHistoryDtoEntriesInnerKindEnum
_$createPaperHistoryDtoEntriesInnerKindEnumValueOf(String name) {
  switch (name) {
    case 'JUZ':
      return _$createPaperHistoryDtoEntriesInnerKindEnum_JUZ;
    case 'SURAH':
      return _$createPaperHistoryDtoEntriesInnerKindEnum_SURAH;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<CreatePaperHistoryDtoEntriesInnerKindEnum>
_$createPaperHistoryDtoEntriesInnerKindEnumValues =
    BuiltSet<CreatePaperHistoryDtoEntriesInnerKindEnum>(
      const <CreatePaperHistoryDtoEntriesInnerKindEnum>[
        _$createPaperHistoryDtoEntriesInnerKindEnum_JUZ,
        _$createPaperHistoryDtoEntriesInnerKindEnum_SURAH,
      ],
    );

Serializer<CreatePaperHistoryDtoEntriesInnerKindEnum>
_$createPaperHistoryDtoEntriesInnerKindEnumSerializer =
    _$CreatePaperHistoryDtoEntriesInnerKindEnumSerializer();

class _$CreatePaperHistoryDtoEntriesInnerKindEnumSerializer
    implements PrimitiveSerializer<CreatePaperHistoryDtoEntriesInnerKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'JUZ': 'JUZ',
    'SURAH': 'SURAH',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'JUZ': 'JUZ',
    'SURAH': 'SURAH',
  };

  @override
  final Iterable<Type> types = const <Type>[
    CreatePaperHistoryDtoEntriesInnerKindEnum,
  ];
  @override
  final String wireName = 'CreatePaperHistoryDtoEntriesInnerKindEnum';

  @override
  Object serialize(
    Serializers serializers,
    CreatePaperHistoryDtoEntriesInnerKindEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  CreatePaperHistoryDtoEntriesInnerKindEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => CreatePaperHistoryDtoEntriesInnerKindEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$CreatePaperHistoryDtoEntriesInner
    extends CreatePaperHistoryDtoEntriesInner {
  @override
  final CreatePaperHistoryDtoEntriesInnerKindEnum kind;
  @override
  final int number;

  factory _$CreatePaperHistoryDtoEntriesInner([
    void Function(CreatePaperHistoryDtoEntriesInnerBuilder)? updates,
  ]) => (CreatePaperHistoryDtoEntriesInnerBuilder()..update(updates))._build();

  _$CreatePaperHistoryDtoEntriesInner._({
    required this.kind,
    required this.number,
  }) : super._();
  @override
  CreatePaperHistoryDtoEntriesInner rebuild(
    void Function(CreatePaperHistoryDtoEntriesInnerBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  CreatePaperHistoryDtoEntriesInnerBuilder toBuilder() =>
      CreatePaperHistoryDtoEntriesInnerBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CreatePaperHistoryDtoEntriesInner &&
        kind == other.kind &&
        number == other.number;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, number.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CreatePaperHistoryDtoEntriesInner')
          ..add('kind', kind)
          ..add('number', number))
        .toString();
  }
}

class CreatePaperHistoryDtoEntriesInnerBuilder
    implements
        Builder<
          CreatePaperHistoryDtoEntriesInner,
          CreatePaperHistoryDtoEntriesInnerBuilder
        > {
  _$CreatePaperHistoryDtoEntriesInner? _$v;

  CreatePaperHistoryDtoEntriesInnerKindEnum? _kind;
  CreatePaperHistoryDtoEntriesInnerKindEnum? get kind => _$this._kind;
  set kind(CreatePaperHistoryDtoEntriesInnerKindEnum? kind) =>
      _$this._kind = kind;

  int? _number;
  int? get number => _$this._number;
  set number(int? number) => _$this._number = number;

  CreatePaperHistoryDtoEntriesInnerBuilder() {
    CreatePaperHistoryDtoEntriesInner._defaults(this);
  }

  CreatePaperHistoryDtoEntriesInnerBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _kind = $v.kind;
      _number = $v.number;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CreatePaperHistoryDtoEntriesInner other) {
    _$v = other as _$CreatePaperHistoryDtoEntriesInner;
  }

  @override
  void update(
    void Function(CreatePaperHistoryDtoEntriesInnerBuilder)? updates,
  ) {
    if (updates != null) updates(this);
  }

  @override
  CreatePaperHistoryDtoEntriesInner build() => _build();

  _$CreatePaperHistoryDtoEntriesInner _build() {
    final _$result =
        _$v ??
        _$CreatePaperHistoryDtoEntriesInner._(
          kind: BuiltValueNullFieldError.checkNotNull(
            kind,
            r'CreatePaperHistoryDtoEntriesInner',
            'kind',
          ),
          number: BuiltValueNullFieldError.checkNotNull(
            number,
            r'CreatePaperHistoryDtoEntriesInner',
            'number',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
