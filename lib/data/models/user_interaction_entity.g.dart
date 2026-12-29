// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_interaction_entity.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetUserInteractionEntityCollection on Isar {
  IsarCollection<UserInteractionEntity> get userInteractionEntitys =>
      this.collection();
}

const UserInteractionEntitySchema = CollectionSchema(
  name: r'UserInteractionEntity',
  id: 1124241356846366097,
  properties: {
    r'flowId': PropertySchema(
      id: 0,
      name: r'flowId',
      type: IsarType.string,
    ),
    r'intent': PropertySchema(
      id: 1,
      name: r'intent',
      type: IsarType.string,
    ),
    r'isDownloaded': PropertySchema(
      id: 2,
      name: r'isDownloaded',
      type: IsarType.bool,
    ),
    r'isFollowedAuthor': PropertySchema(
      id: 3,
      name: r'isFollowedAuthor',
      type: IsarType.bool,
    ),
    r'isSynced': PropertySchema(
      id: 4,
      name: r'isSynced',
      type: IsarType.bool,
    ),
    r'sourceAuthorName': PropertySchema(
      id: 5,
      name: r'sourceAuthorName',
      type: IsarType.string,
    ),
    r'sourceProviderId': PropertySchema(
      id: 6,
      name: r'sourceProviderId',
      type: IsarType.string,
    ),
    r'sourceTags': PropertySchema(
      id: 7,
      name: r'sourceTags',
      type: IsarType.stringList,
    ),
    r'sourceWallpaperId': PropertySchema(
      id: 8,
      name: r'sourceWallpaperId',
      type: IsarType.string,
    ),
    r'targetAuthorName': PropertySchema(
      id: 9,
      name: r'targetAuthorName',
      type: IsarType.string,
    ),
    r'targetEntityId': PropertySchema(
      id: 10,
      name: r'targetEntityId',
      type: IsarType.string,
    ),
    r'timestamp': PropertySchema(
      id: 11,
      name: r'timestamp',
      type: IsarType.dateTime,
    ),
    r'viewDurationMillis': PropertySchema(
      id: 12,
      name: r'viewDurationMillis',
      type: IsarType.long,
    )
  },
  estimateSize: _userInteractionEntityEstimateSize,
  serialize: _userInteractionEntitySerialize,
  deserialize: _userInteractionEntityDeserialize,
  deserializeProp: _userInteractionEntityDeserializeProp,
  idName: r'id',
  indexes: {
    r'flowId': IndexSchema(
      id: 7112281625119617147,
      name: r'flowId',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'flowId',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'intent': IndexSchema(
      id: 4689646031692572416,
      name: r'intent',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'intent',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'isSynced': IndexSchema(
      id: -39763503327887510,
      name: r'isSynced',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'isSynced',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _userInteractionEntityGetId,
  getLinks: _userInteractionEntityGetLinks,
  attach: _userInteractionEntityAttach,
  version: '3.4.1',
);

int _userInteractionEntityEstimateSize(
  UserInteractionEntity object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.flowId.length * 3;
  bytesCount += 3 + object.intent.length * 3;
  {
    final value = object.sourceAuthorName;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.sourceProviderId.length * 3;
  bytesCount += 3 + object.sourceTags.length * 3;
  {
    for (var i = 0; i < object.sourceTags.length; i++) {
      final value = object.sourceTags[i];
      bytesCount += value.length * 3;
    }
  }
  bytesCount += 3 + object.sourceWallpaperId.length * 3;
  {
    final value = object.targetAuthorName;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.targetEntityId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _userInteractionEntitySerialize(
  UserInteractionEntity object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.flowId);
  writer.writeString(offsets[1], object.intent);
  writer.writeBool(offsets[2], object.isDownloaded);
  writer.writeBool(offsets[3], object.isFollowedAuthor);
  writer.writeBool(offsets[4], object.isSynced);
  writer.writeString(offsets[5], object.sourceAuthorName);
  writer.writeString(offsets[6], object.sourceProviderId);
  writer.writeStringList(offsets[7], object.sourceTags);
  writer.writeString(offsets[8], object.sourceWallpaperId);
  writer.writeString(offsets[9], object.targetAuthorName);
  writer.writeString(offsets[10], object.targetEntityId);
  writer.writeDateTime(offsets[11], object.timestamp);
  writer.writeLong(offsets[12], object.viewDurationMillis);
}

UserInteractionEntity _userInteractionEntityDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = UserInteractionEntity();
  object.flowId = reader.readString(offsets[0]);
  object.id = id;
  object.intent = reader.readString(offsets[1]);
  object.isDownloaded = reader.readBool(offsets[2]);
  object.isFollowedAuthor = reader.readBool(offsets[3]);
  object.isSynced = reader.readBool(offsets[4]);
  object.sourceAuthorName = reader.readStringOrNull(offsets[5]);
  object.sourceProviderId = reader.readString(offsets[6]);
  object.sourceTags = reader.readStringList(offsets[7]) ?? [];
  object.sourceWallpaperId = reader.readString(offsets[8]);
  object.targetAuthorName = reader.readStringOrNull(offsets[9]);
  object.targetEntityId = reader.readStringOrNull(offsets[10]);
  object.timestamp = reader.readDateTime(offsets[11]);
  object.viewDurationMillis = reader.readLong(offsets[12]);
  return object;
}

P _userInteractionEntityDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readBool(offset)) as P;
    case 3:
      return (reader.readBool(offset)) as P;
    case 4:
      return (reader.readBool(offset)) as P;
    case 5:
      return (reader.readStringOrNull(offset)) as P;
    case 6:
      return (reader.readString(offset)) as P;
    case 7:
      return (reader.readStringList(offset) ?? []) as P;
    case 8:
      return (reader.readString(offset)) as P;
    case 9:
      return (reader.readStringOrNull(offset)) as P;
    case 10:
      return (reader.readStringOrNull(offset)) as P;
    case 11:
      return (reader.readDateTime(offset)) as P;
    case 12:
      return (reader.readLong(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _userInteractionEntityGetId(UserInteractionEntity object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _userInteractionEntityGetLinks(
    UserInteractionEntity object) {
  return [];
}

void _userInteractionEntityAttach(
    IsarCollection<dynamic> col, Id id, UserInteractionEntity object) {
  object.id = id;
}

extension UserInteractionEntityByIndex
    on IsarCollection<UserInteractionEntity> {
  Future<UserInteractionEntity?> getByFlowId(String flowId) {
    return getByIndex(r'flowId', [flowId]);
  }

  UserInteractionEntity? getByFlowIdSync(String flowId) {
    return getByIndexSync(r'flowId', [flowId]);
  }

  Future<bool> deleteByFlowId(String flowId) {
    return deleteByIndex(r'flowId', [flowId]);
  }

  bool deleteByFlowIdSync(String flowId) {
    return deleteByIndexSync(r'flowId', [flowId]);
  }

  Future<List<UserInteractionEntity?>> getAllByFlowId(
      List<String> flowIdValues) {
    final values = flowIdValues.map((e) => [e]).toList();
    return getAllByIndex(r'flowId', values);
  }

  List<UserInteractionEntity?> getAllByFlowIdSync(List<String> flowIdValues) {
    final values = flowIdValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'flowId', values);
  }

  Future<int> deleteAllByFlowId(List<String> flowIdValues) {
    final values = flowIdValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'flowId', values);
  }

  int deleteAllByFlowIdSync(List<String> flowIdValues) {
    final values = flowIdValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'flowId', values);
  }

  Future<Id> putByFlowId(UserInteractionEntity object) {
    return putByIndex(r'flowId', object);
  }

  Id putByFlowIdSync(UserInteractionEntity object, {bool saveLinks = true}) {
    return putByIndexSync(r'flowId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByFlowId(List<UserInteractionEntity> objects) {
    return putAllByIndex(r'flowId', objects);
  }

  List<Id> putAllByFlowIdSync(List<UserInteractionEntity> objects,
      {bool saveLinks = true}) {
    return putAllByIndexSync(r'flowId', objects, saveLinks: saveLinks);
  }
}

extension UserInteractionEntityQueryWhereSort
    on QueryBuilder<UserInteractionEntity, UserInteractionEntity, QWhere> {
  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterWhere>
      anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterWhere>
      anyIsSynced() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'isSynced'),
      );
    });
  }
}

extension UserInteractionEntityQueryWhere on QueryBuilder<UserInteractionEntity,
    UserInteractionEntity, QWhereClause> {
  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterWhereClause>
      idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterWhereClause>
      idNotEqualTo(Id id) {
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

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterWhereClause>
      idBetween(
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

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterWhereClause>
      flowIdEqualTo(String flowId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'flowId',
        value: [flowId],
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterWhereClause>
      flowIdNotEqualTo(String flowId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'flowId',
              lower: [],
              upper: [flowId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'flowId',
              lower: [flowId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'flowId',
              lower: [flowId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'flowId',
              lower: [],
              upper: [flowId],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterWhereClause>
      intentEqualTo(String intent) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'intent',
        value: [intent],
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterWhereClause>
      intentNotEqualTo(String intent) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'intent',
              lower: [],
              upper: [intent],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'intent',
              lower: [intent],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'intent',
              lower: [intent],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'intent',
              lower: [],
              upper: [intent],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterWhereClause>
      isSyncedEqualTo(bool isSynced) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'isSynced',
        value: [isSynced],
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterWhereClause>
      isSyncedNotEqualTo(bool isSynced) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'isSynced',
              lower: [],
              upper: [isSynced],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'isSynced',
              lower: [isSynced],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'isSynced',
              lower: [isSynced],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'isSynced',
              lower: [],
              upper: [isSynced],
              includeUpper: false,
            ));
      }
    });
  }
}

extension UserInteractionEntityQueryFilter on QueryBuilder<
    UserInteractionEntity, UserInteractionEntity, QFilterCondition> {
  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> flowIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'flowId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> flowIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'flowId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> flowIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'flowId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> flowIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'flowId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> flowIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'flowId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> flowIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'flowId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
          QAfterFilterCondition>
      flowIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'flowId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
          QAfterFilterCondition>
      flowIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'flowId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> flowIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'flowId',
        value: '',
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> flowIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'flowId',
        value: '',
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> idLessThan(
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

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> idBetween(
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

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> intentEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'intent',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> intentGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'intent',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> intentLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'intent',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> intentBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'intent',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> intentStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'intent',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> intentEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'intent',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
          QAfterFilterCondition>
      intentContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'intent',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
          QAfterFilterCondition>
      intentMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'intent',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> intentIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'intent',
        value: '',
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> intentIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'intent',
        value: '',
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> isDownloadedEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isDownloaded',
        value: value,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> isFollowedAuthorEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isFollowedAuthor',
        value: value,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> isSyncedEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isSynced',
        value: value,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceAuthorNameIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'sourceAuthorName',
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceAuthorNameIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'sourceAuthorName',
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceAuthorNameEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sourceAuthorName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceAuthorNameGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'sourceAuthorName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceAuthorNameLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'sourceAuthorName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceAuthorNameBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'sourceAuthorName',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceAuthorNameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'sourceAuthorName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceAuthorNameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'sourceAuthorName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
          QAfterFilterCondition>
      sourceAuthorNameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'sourceAuthorName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
          QAfterFilterCondition>
      sourceAuthorNameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'sourceAuthorName',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceAuthorNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sourceAuthorName',
        value: '',
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceAuthorNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'sourceAuthorName',
        value: '',
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceProviderIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sourceProviderId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceProviderIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'sourceProviderId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceProviderIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'sourceProviderId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceProviderIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'sourceProviderId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceProviderIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'sourceProviderId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceProviderIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'sourceProviderId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
          QAfterFilterCondition>
      sourceProviderIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'sourceProviderId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
          QAfterFilterCondition>
      sourceProviderIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'sourceProviderId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceProviderIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sourceProviderId',
        value: '',
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceProviderIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'sourceProviderId',
        value: '',
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceTagsElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sourceTags',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceTagsElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'sourceTags',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceTagsElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'sourceTags',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceTagsElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'sourceTags',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceTagsElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'sourceTags',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceTagsElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'sourceTags',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
          QAfterFilterCondition>
      sourceTagsElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'sourceTags',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
          QAfterFilterCondition>
      sourceTagsElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'sourceTags',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceTagsElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sourceTags',
        value: '',
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceTagsElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'sourceTags',
        value: '',
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceTagsLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'sourceTags',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceTagsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'sourceTags',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceTagsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'sourceTags',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceTagsLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'sourceTags',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceTagsLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'sourceTags',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceTagsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'sourceTags',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceWallpaperIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sourceWallpaperId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceWallpaperIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'sourceWallpaperId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceWallpaperIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'sourceWallpaperId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceWallpaperIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'sourceWallpaperId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceWallpaperIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'sourceWallpaperId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceWallpaperIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'sourceWallpaperId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
          QAfterFilterCondition>
      sourceWallpaperIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'sourceWallpaperId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
          QAfterFilterCondition>
      sourceWallpaperIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'sourceWallpaperId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceWallpaperIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sourceWallpaperId',
        value: '',
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> sourceWallpaperIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'sourceWallpaperId',
        value: '',
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> targetAuthorNameIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'targetAuthorName',
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> targetAuthorNameIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'targetAuthorName',
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> targetAuthorNameEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'targetAuthorName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> targetAuthorNameGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'targetAuthorName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> targetAuthorNameLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'targetAuthorName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> targetAuthorNameBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'targetAuthorName',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> targetAuthorNameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'targetAuthorName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> targetAuthorNameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'targetAuthorName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
          QAfterFilterCondition>
      targetAuthorNameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'targetAuthorName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
          QAfterFilterCondition>
      targetAuthorNameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'targetAuthorName',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> targetAuthorNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'targetAuthorName',
        value: '',
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> targetAuthorNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'targetAuthorName',
        value: '',
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> targetEntityIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'targetEntityId',
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> targetEntityIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'targetEntityId',
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> targetEntityIdEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'targetEntityId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> targetEntityIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'targetEntityId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> targetEntityIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'targetEntityId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> targetEntityIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'targetEntityId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> targetEntityIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'targetEntityId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> targetEntityIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'targetEntityId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
          QAfterFilterCondition>
      targetEntityIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'targetEntityId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
          QAfterFilterCondition>
      targetEntityIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'targetEntityId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> targetEntityIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'targetEntityId',
        value: '',
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> targetEntityIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'targetEntityId',
        value: '',
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> timestampEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> timestampGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> timestampLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> timestampBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'timestamp',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> viewDurationMillisEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'viewDurationMillis',
        value: value,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> viewDurationMillisGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'viewDurationMillis',
        value: value,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> viewDurationMillisLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'viewDurationMillis',
        value: value,
      ));
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity,
      QAfterFilterCondition> viewDurationMillisBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'viewDurationMillis',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension UserInteractionEntityQueryObject on QueryBuilder<
    UserInteractionEntity, UserInteractionEntity, QFilterCondition> {}

extension UserInteractionEntityQueryLinks on QueryBuilder<UserInteractionEntity,
    UserInteractionEntity, QFilterCondition> {}

extension UserInteractionEntityQuerySortBy
    on QueryBuilder<UserInteractionEntity, UserInteractionEntity, QSortBy> {
  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      sortByFlowId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'flowId', Sort.asc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      sortByFlowIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'flowId', Sort.desc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      sortByIntent() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'intent', Sort.asc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      sortByIntentDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'intent', Sort.desc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      sortByIsDownloaded() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isDownloaded', Sort.asc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      sortByIsDownloadedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isDownloaded', Sort.desc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      sortByIsFollowedAuthor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isFollowedAuthor', Sort.asc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      sortByIsFollowedAuthorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isFollowedAuthor', Sort.desc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      sortByIsSynced() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSynced', Sort.asc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      sortByIsSyncedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSynced', Sort.desc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      sortBySourceAuthorName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceAuthorName', Sort.asc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      sortBySourceAuthorNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceAuthorName', Sort.desc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      sortBySourceProviderId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceProviderId', Sort.asc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      sortBySourceProviderIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceProviderId', Sort.desc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      sortBySourceWallpaperId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceWallpaperId', Sort.asc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      sortBySourceWallpaperIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceWallpaperId', Sort.desc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      sortByTargetAuthorName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetAuthorName', Sort.asc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      sortByTargetAuthorNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetAuthorName', Sort.desc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      sortByTargetEntityId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetEntityId', Sort.asc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      sortByTargetEntityIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetEntityId', Sort.desc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      sortByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.asc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      sortByTimestampDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.desc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      sortByViewDurationMillis() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'viewDurationMillis', Sort.asc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      sortByViewDurationMillisDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'viewDurationMillis', Sort.desc);
    });
  }
}

extension UserInteractionEntityQuerySortThenBy
    on QueryBuilder<UserInteractionEntity, UserInteractionEntity, QSortThenBy> {
  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      thenByFlowId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'flowId', Sort.asc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      thenByFlowIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'flowId', Sort.desc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      thenByIntent() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'intent', Sort.asc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      thenByIntentDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'intent', Sort.desc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      thenByIsDownloaded() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isDownloaded', Sort.asc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      thenByIsDownloadedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isDownloaded', Sort.desc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      thenByIsFollowedAuthor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isFollowedAuthor', Sort.asc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      thenByIsFollowedAuthorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isFollowedAuthor', Sort.desc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      thenByIsSynced() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSynced', Sort.asc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      thenByIsSyncedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSynced', Sort.desc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      thenBySourceAuthorName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceAuthorName', Sort.asc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      thenBySourceAuthorNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceAuthorName', Sort.desc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      thenBySourceProviderId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceProviderId', Sort.asc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      thenBySourceProviderIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceProviderId', Sort.desc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      thenBySourceWallpaperId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceWallpaperId', Sort.asc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      thenBySourceWallpaperIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceWallpaperId', Sort.desc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      thenByTargetAuthorName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetAuthorName', Sort.asc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      thenByTargetAuthorNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetAuthorName', Sort.desc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      thenByTargetEntityId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetEntityId', Sort.asc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      thenByTargetEntityIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetEntityId', Sort.desc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      thenByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.asc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      thenByTimestampDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.desc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      thenByViewDurationMillis() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'viewDurationMillis', Sort.asc);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QAfterSortBy>
      thenByViewDurationMillisDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'viewDurationMillis', Sort.desc);
    });
  }
}

extension UserInteractionEntityQueryWhereDistinct
    on QueryBuilder<UserInteractionEntity, UserInteractionEntity, QDistinct> {
  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QDistinct>
      distinctByFlowId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'flowId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QDistinct>
      distinctByIntent({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'intent', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QDistinct>
      distinctByIsDownloaded() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isDownloaded');
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QDistinct>
      distinctByIsFollowedAuthor() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isFollowedAuthor');
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QDistinct>
      distinctByIsSynced() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isSynced');
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QDistinct>
      distinctBySourceAuthorName({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sourceAuthorName',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QDistinct>
      distinctBySourceProviderId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sourceProviderId',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QDistinct>
      distinctBySourceTags() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sourceTags');
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QDistinct>
      distinctBySourceWallpaperId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sourceWallpaperId',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QDistinct>
      distinctByTargetAuthorName({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'targetAuthorName',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QDistinct>
      distinctByTargetEntityId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'targetEntityId',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QDistinct>
      distinctByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'timestamp');
    });
  }

  QueryBuilder<UserInteractionEntity, UserInteractionEntity, QDistinct>
      distinctByViewDurationMillis() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'viewDurationMillis');
    });
  }
}

extension UserInteractionEntityQueryProperty on QueryBuilder<
    UserInteractionEntity, UserInteractionEntity, QQueryProperty> {
  QueryBuilder<UserInteractionEntity, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<UserInteractionEntity, String, QQueryOperations>
      flowIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'flowId');
    });
  }

  QueryBuilder<UserInteractionEntity, String, QQueryOperations>
      intentProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'intent');
    });
  }

  QueryBuilder<UserInteractionEntity, bool, QQueryOperations>
      isDownloadedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isDownloaded');
    });
  }

  QueryBuilder<UserInteractionEntity, bool, QQueryOperations>
      isFollowedAuthorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isFollowedAuthor');
    });
  }

  QueryBuilder<UserInteractionEntity, bool, QQueryOperations>
      isSyncedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isSynced');
    });
  }

  QueryBuilder<UserInteractionEntity, String?, QQueryOperations>
      sourceAuthorNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sourceAuthorName');
    });
  }

  QueryBuilder<UserInteractionEntity, String, QQueryOperations>
      sourceProviderIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sourceProviderId');
    });
  }

  QueryBuilder<UserInteractionEntity, List<String>, QQueryOperations>
      sourceTagsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sourceTags');
    });
  }

  QueryBuilder<UserInteractionEntity, String, QQueryOperations>
      sourceWallpaperIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sourceWallpaperId');
    });
  }

  QueryBuilder<UserInteractionEntity, String?, QQueryOperations>
      targetAuthorNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'targetAuthorName');
    });
  }

  QueryBuilder<UserInteractionEntity, String?, QQueryOperations>
      targetEntityIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'targetEntityId');
    });
  }

  QueryBuilder<UserInteractionEntity, DateTime, QQueryOperations>
      timestampProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'timestamp');
    });
  }

  QueryBuilder<UserInteractionEntity, int, QQueryOperations>
      viewDurationMillisProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'viewDurationMillis');
    });
  }
}
