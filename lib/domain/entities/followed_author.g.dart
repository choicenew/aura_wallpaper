// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'followed_author.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetFollowedAuthorCollection on Isar {
  IsarCollection<FollowedAuthor> get followedAuthors => this.collection();
}

const FollowedAuthorSchema = CollectionSchema(
  name: r'FollowedAuthor',
  id: 3934024028338514297,
  properties: {
    r'authorName': PropertySchema(
      id: 0,
      name: r'authorName',
      type: IsarType.string,
    ),
    r'followedAt': PropertySchema(
      id: 1,
      name: r'followedAt',
      type: IsarType.dateTime,
    ),
    r'profileImageUrl': PropertySchema(
      id: 2,
      name: r'profileImageUrl',
      type: IsarType.string,
    ),
    r'profileUrl': PropertySchema(
      id: 3,
      name: r'profileUrl',
      type: IsarType.string,
    ),
    r'sampleImages': PropertySchema(
      id: 4,
      name: r'sampleImages',
      type: IsarType.stringList,
    ),
    r'sourceId': PropertySchema(
      id: 5,
      name: r'sourceId',
      type: IsarType.string,
    )
  },
  estimateSize: _followedAuthorEstimateSize,
  serialize: _followedAuthorSerialize,
  deserialize: _followedAuthorDeserialize,
  deserializeProp: _followedAuthorDeserializeProp,
  idName: r'id',
  indexes: {
    r'authorName': IndexSchema(
      id: -8957794046943539008,
      name: r'authorName',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'authorName',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _followedAuthorGetId,
  getLinks: _followedAuthorGetLinks,
  attach: _followedAuthorAttach,
  version: '3.4.1',
);

int _followedAuthorEstimateSize(
  FollowedAuthor object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.authorName.length * 3;
  {
    final value = object.profileImageUrl;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.profileUrl;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final list = object.sampleImages;
    if (list != null) {
      bytesCount += 3 + list.length * 3;
      {
        for (var i = 0; i < list.length; i++) {
          final value = list[i];
          bytesCount += value.length * 3;
        }
      }
    }
  }
  bytesCount += 3 + object.sourceId.length * 3;
  return bytesCount;
}

void _followedAuthorSerialize(
  FollowedAuthor object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.authorName);
  writer.writeDateTime(offsets[1], object.followedAt);
  writer.writeString(offsets[2], object.profileImageUrl);
  writer.writeString(offsets[3], object.profileUrl);
  writer.writeStringList(offsets[4], object.sampleImages);
  writer.writeString(offsets[5], object.sourceId);
}

FollowedAuthor _followedAuthorDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = FollowedAuthor();
  object.authorName = reader.readString(offsets[0]);
  object.followedAt = reader.readDateTime(offsets[1]);
  object.id = id;
  object.profileImageUrl = reader.readStringOrNull(offsets[2]);
  object.profileUrl = reader.readStringOrNull(offsets[3]);
  object.sampleImages = reader.readStringList(offsets[4]);
  object.sourceId = reader.readString(offsets[5]);
  return object;
}

P _followedAuthorDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readDateTime(offset)) as P;
    case 2:
      return (reader.readStringOrNull(offset)) as P;
    case 3:
      return (reader.readStringOrNull(offset)) as P;
    case 4:
      return (reader.readStringList(offset)) as P;
    case 5:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _followedAuthorGetId(FollowedAuthor object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _followedAuthorGetLinks(FollowedAuthor object) {
  return [];
}

void _followedAuthorAttach(
    IsarCollection<dynamic> col, Id id, FollowedAuthor object) {
  object.id = id;
}

extension FollowedAuthorByIndex on IsarCollection<FollowedAuthor> {
  Future<FollowedAuthor?> getByAuthorName(String authorName) {
    return getByIndex(r'authorName', [authorName]);
  }

  FollowedAuthor? getByAuthorNameSync(String authorName) {
    return getByIndexSync(r'authorName', [authorName]);
  }

  Future<bool> deleteByAuthorName(String authorName) {
    return deleteByIndex(r'authorName', [authorName]);
  }

  bool deleteByAuthorNameSync(String authorName) {
    return deleteByIndexSync(r'authorName', [authorName]);
  }

  Future<List<FollowedAuthor?>> getAllByAuthorName(
      List<String> authorNameValues) {
    final values = authorNameValues.map((e) => [e]).toList();
    return getAllByIndex(r'authorName', values);
  }

  List<FollowedAuthor?> getAllByAuthorNameSync(List<String> authorNameValues) {
    final values = authorNameValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'authorName', values);
  }

  Future<int> deleteAllByAuthorName(List<String> authorNameValues) {
    final values = authorNameValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'authorName', values);
  }

  int deleteAllByAuthorNameSync(List<String> authorNameValues) {
    final values = authorNameValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'authorName', values);
  }

  Future<Id> putByAuthorName(FollowedAuthor object) {
    return putByIndex(r'authorName', object);
  }

  Id putByAuthorNameSync(FollowedAuthor object, {bool saveLinks = true}) {
    return putByIndexSync(r'authorName', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByAuthorName(List<FollowedAuthor> objects) {
    return putAllByIndex(r'authorName', objects);
  }

  List<Id> putAllByAuthorNameSync(List<FollowedAuthor> objects,
      {bool saveLinks = true}) {
    return putAllByIndexSync(r'authorName', objects, saveLinks: saveLinks);
  }
}

extension FollowedAuthorQueryWhereSort
    on QueryBuilder<FollowedAuthor, FollowedAuthor, QWhere> {
  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension FollowedAuthorQueryWhere
    on QueryBuilder<FollowedAuthor, FollowedAuthor, QWhereClause> {
  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterWhereClause> idEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterWhereClause> idNotEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterWhereClause> idGreaterThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterWhereClause> idLessThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterWhereClause>
      authorNameEqualTo(String authorName) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'authorName',
        value: [authorName],
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterWhereClause>
      authorNameNotEqualTo(String authorName) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'authorName',
              lower: [],
              upper: [authorName],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'authorName',
              lower: [authorName],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'authorName',
              lower: [authorName],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'authorName',
              lower: [],
              upper: [authorName],
              includeUpper: false,
            ));
      }
    });
  }
}

extension FollowedAuthorQueryFilter
    on QueryBuilder<FollowedAuthor, FollowedAuthor, QFilterCondition> {
  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      authorNameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'authorName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      authorNameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'authorName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      authorNameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'authorName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      authorNameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'authorName',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      authorNameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'authorName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      authorNameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'authorName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      authorNameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'authorName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      authorNameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'authorName',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      authorNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'authorName',
        value: '',
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      authorNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'authorName',
        value: '',
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      followedAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'followedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      followedAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'followedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      followedAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'followedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      followedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'followedAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      profileImageUrlIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'profileImageUrl',
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      profileImageUrlIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'profileImageUrl',
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      profileImageUrlEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'profileImageUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      profileImageUrlGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'profileImageUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      profileImageUrlLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'profileImageUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      profileImageUrlBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'profileImageUrl',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      profileImageUrlStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'profileImageUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      profileImageUrlEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'profileImageUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      profileImageUrlContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'profileImageUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      profileImageUrlMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'profileImageUrl',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      profileImageUrlIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'profileImageUrl',
        value: '',
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      profileImageUrlIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'profileImageUrl',
        value: '',
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      profileUrlIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'profileUrl',
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      profileUrlIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'profileUrl',
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      profileUrlEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'profileUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      profileUrlGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'profileUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      profileUrlLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'profileUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      profileUrlBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'profileUrl',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      profileUrlStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'profileUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      profileUrlEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'profileUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      profileUrlContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'profileUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      profileUrlMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'profileUrl',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      profileUrlIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'profileUrl',
        value: '',
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      profileUrlIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'profileUrl',
        value: '',
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      sampleImagesIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'sampleImages',
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      sampleImagesIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'sampleImages',
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      sampleImagesElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sampleImages',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      sampleImagesElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'sampleImages',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      sampleImagesElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'sampleImages',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      sampleImagesElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'sampleImages',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      sampleImagesElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'sampleImages',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      sampleImagesElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'sampleImages',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      sampleImagesElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'sampleImages',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      sampleImagesElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'sampleImages',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      sampleImagesElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sampleImages',
        value: '',
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      sampleImagesElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'sampleImages',
        value: '',
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      sampleImagesLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'sampleImages',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      sampleImagesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'sampleImages',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      sampleImagesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'sampleImages',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      sampleImagesLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'sampleImages',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      sampleImagesLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'sampleImages',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      sampleImagesLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'sampleImages',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      sourceIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sourceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      sourceIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'sourceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      sourceIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'sourceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      sourceIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'sourceId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      sourceIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'sourceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      sourceIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'sourceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      sourceIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'sourceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      sourceIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'sourceId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      sourceIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sourceId',
        value: '',
      ));
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterFilterCondition>
      sourceIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'sourceId',
        value: '',
      ));
    });
  }
}

extension FollowedAuthorQueryObject
    on QueryBuilder<FollowedAuthor, FollowedAuthor, QFilterCondition> {}

extension FollowedAuthorQueryLinks
    on QueryBuilder<FollowedAuthor, FollowedAuthor, QFilterCondition> {}

extension FollowedAuthorQuerySortBy
    on QueryBuilder<FollowedAuthor, FollowedAuthor, QSortBy> {
  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterSortBy>
      sortByAuthorName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'authorName', Sort.asc);
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterSortBy>
      sortByAuthorNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'authorName', Sort.desc);
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterSortBy>
      sortByFollowedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'followedAt', Sort.asc);
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterSortBy>
      sortByFollowedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'followedAt', Sort.desc);
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterSortBy>
      sortByProfileImageUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'profileImageUrl', Sort.asc);
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterSortBy>
      sortByProfileImageUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'profileImageUrl', Sort.desc);
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterSortBy>
      sortByProfileUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'profileUrl', Sort.asc);
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterSortBy>
      sortByProfileUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'profileUrl', Sort.desc);
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterSortBy> sortBySourceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceId', Sort.asc);
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterSortBy>
      sortBySourceIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceId', Sort.desc);
    });
  }
}

extension FollowedAuthorQuerySortThenBy
    on QueryBuilder<FollowedAuthor, FollowedAuthor, QSortThenBy> {
  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterSortBy>
      thenByAuthorName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'authorName', Sort.asc);
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterSortBy>
      thenByAuthorNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'authorName', Sort.desc);
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterSortBy>
      thenByFollowedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'followedAt', Sort.asc);
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterSortBy>
      thenByFollowedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'followedAt', Sort.desc);
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterSortBy>
      thenByProfileImageUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'profileImageUrl', Sort.asc);
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterSortBy>
      thenByProfileImageUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'profileImageUrl', Sort.desc);
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterSortBy>
      thenByProfileUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'profileUrl', Sort.asc);
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterSortBy>
      thenByProfileUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'profileUrl', Sort.desc);
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterSortBy> thenBySourceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceId', Sort.asc);
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QAfterSortBy>
      thenBySourceIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceId', Sort.desc);
    });
  }
}

extension FollowedAuthorQueryWhereDistinct
    on QueryBuilder<FollowedAuthor, FollowedAuthor, QDistinct> {
  QueryBuilder<FollowedAuthor, FollowedAuthor, QDistinct> distinctByAuthorName(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'authorName', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QDistinct>
      distinctByFollowedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'followedAt');
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QDistinct>
      distinctByProfileImageUrl({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'profileImageUrl',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QDistinct> distinctByProfileUrl(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'profileUrl', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QDistinct>
      distinctBySampleImages() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sampleImages');
    });
  }

  QueryBuilder<FollowedAuthor, FollowedAuthor, QDistinct> distinctBySourceId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sourceId', caseSensitive: caseSensitive);
    });
  }
}

extension FollowedAuthorQueryProperty
    on QueryBuilder<FollowedAuthor, FollowedAuthor, QQueryProperty> {
  QueryBuilder<FollowedAuthor, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<FollowedAuthor, String, QQueryOperations> authorNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'authorName');
    });
  }

  QueryBuilder<FollowedAuthor, DateTime, QQueryOperations>
      followedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'followedAt');
    });
  }

  QueryBuilder<FollowedAuthor, String?, QQueryOperations>
      profileImageUrlProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'profileImageUrl');
    });
  }

  QueryBuilder<FollowedAuthor, String?, QQueryOperations> profileUrlProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'profileUrl');
    });
  }

  QueryBuilder<FollowedAuthor, List<String>?, QQueryOperations>
      sampleImagesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sampleImages');
    });
  }

  QueryBuilder<FollowedAuthor, String, QQueryOperations> sourceIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sourceId');
    });
  }
}
