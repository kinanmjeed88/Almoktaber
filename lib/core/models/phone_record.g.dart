// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'phone_record.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetPhoneRecordCollection on Isar {
  IsarCollection<PhoneRecord> get phoneRecords => this.collection();
}

const PhoneRecordSchema = CollectionSchema(
  name: r'PhoneRecord',
  id: 1786523594984015959,
  properties: {
    r'deviceId': PropertySchema(
      id: 0,
      name: r'deviceId',
      type: IsarType.long,
    ),
    r'labId': PropertySchema(
      id: 1,
      name: r'labId',
      type: IsarType.long,
    ),
    r'labName': PropertySchema(
      id: 2,
      name: r'labName',
      type: IsarType.string,
    ),
    r'orphaned': PropertySchema(
      id: 3,
      name: r'orphaned',
      type: IsarType.bool,
    ),
    r'phoneNumber': PropertySchema(
      id: 4,
      name: r'phoneNumber',
      type: IsarType.string,
    ),
    r'province': PropertySchema(
      id: 5,
      name: r'province',
      type: IsarType.string,
    ),
    r'source': PropertySchema(
      id: 6,
      name: r'source',
      type: IsarType.string,
    ),
    r'sourceKey': PropertySchema(
      id: 7,
      name: r'sourceKey',
      type: IsarType.string,
    )
  },
  estimateSize: _phoneRecordEstimateSize,
  serialize: _phoneRecordSerialize,
  deserialize: _phoneRecordDeserialize,
  deserializeProp: _phoneRecordDeserializeProp,
  idName: r'id',
  indexes: {
    r'labName': IndexSchema(
      id: 3249928662119343666,
      name: r'labName',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'labName',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'phoneNumber': IndexSchema(
      id: 5414128966131364535,
      name: r'phoneNumber',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'phoneNumber',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'province': IndexSchema(
      id: -6035047385865569949,
      name: r'province',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'province',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'deviceId': IndexSchema(
      id: 4442814072367132509,
      name: r'deviceId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'deviceId',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    ),
    r'labId': IndexSchema(
      id: 2704132542513379178,
      name: r'labId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'labId',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    ),
    r'source': IndexSchema(
      id: -836881197531269605,
      name: r'source',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'source',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'orphaned': IndexSchema(
      id: 6907391274945051414,
      name: r'orphaned',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'orphaned',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    ),
    r'sourceKey': IndexSchema(
      id: 5622660045965472999,
      name: r'sourceKey',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'sourceKey',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _phoneRecordGetId,
  getLinks: _phoneRecordGetLinks,
  attach: _phoneRecordAttach,
  version: '3.1.0+1',
);

int _phoneRecordEstimateSize(
  PhoneRecord object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.labName.length * 3;
  bytesCount += 3 + object.phoneNumber.length * 3;
  bytesCount += 3 + object.province.length * 3;
  bytesCount += 3 + object.source.length * 3;
  bytesCount += 3 + object.sourceKey.length * 3;
  return bytesCount;
}

void _phoneRecordSerialize(
  PhoneRecord object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.deviceId);
  writer.writeLong(offsets[1], object.labId);
  writer.writeString(offsets[2], object.labName);
  writer.writeBool(offsets[3], object.orphaned);
  writer.writeString(offsets[4], object.phoneNumber);
  writer.writeString(offsets[5], object.province);
  writer.writeString(offsets[6], object.source);
  writer.writeString(offsets[7], object.sourceKey);
}

PhoneRecord _phoneRecordDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = PhoneRecord(
    deviceId: reader.readLongOrNull(offsets[0]),
    labId: reader.readLongOrNull(offsets[1]),
    labName: reader.readString(offsets[2]),
    orphaned: reader.readBoolOrNull(offsets[3]) ?? false,
    phoneNumber: reader.readString(offsets[4]),
    province: reader.readString(offsets[5]),
    source: reader.readStringOrNull(offsets[6]) ?? 'manual',
    sourceKey: reader.readStringOrNull(offsets[7]) ?? '',
  );
  object.id = id;
  return object;
}

P _phoneRecordDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLongOrNull(offset)) as P;
    case 1:
      return (reader.readLongOrNull(offset)) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readBoolOrNull(offset) ?? false) as P;
    case 4:
      return (reader.readString(offset)) as P;
    case 5:
      return (reader.readString(offset)) as P;
    case 6:
      return (reader.readStringOrNull(offset) ?? 'manual') as P;
    case 7:
      return (reader.readStringOrNull(offset) ?? '') as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _phoneRecordGetId(PhoneRecord object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _phoneRecordGetLinks(PhoneRecord object) {
  return [];
}

void _phoneRecordAttach(
    IsarCollection<dynamic> col, Id id, PhoneRecord object) {
  object.id = id;
}

extension PhoneRecordQueryWhereSort
    on QueryBuilder<PhoneRecord, PhoneRecord, QWhere> {
  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhere> anyDeviceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'deviceId'),
      );
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhere> anyLabId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'labId'),
      );
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhere> anyOrphaned() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'orphaned'),
      );
    });
  }
}

extension PhoneRecordQueryWhere
    on QueryBuilder<PhoneRecord, PhoneRecord, QWhereClause> {
  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhereClause> idNotEqualTo(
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

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhereClause> idGreaterThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhereClause> idBetween(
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

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhereClause> labNameEqualTo(
      String labName) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'labName',
        value: [labName],
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhereClause> labNameNotEqualTo(
      String labName) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'labName',
              lower: [],
              upper: [labName],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'labName',
              lower: [labName],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'labName',
              lower: [labName],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'labName',
              lower: [],
              upper: [labName],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhereClause> phoneNumberEqualTo(
      String phoneNumber) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'phoneNumber',
        value: [phoneNumber],
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhereClause>
      phoneNumberNotEqualTo(String phoneNumber) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'phoneNumber',
              lower: [],
              upper: [phoneNumber],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'phoneNumber',
              lower: [phoneNumber],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'phoneNumber',
              lower: [phoneNumber],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'phoneNumber',
              lower: [],
              upper: [phoneNumber],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhereClause> provinceEqualTo(
      String province) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'province',
        value: [province],
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhereClause> provinceNotEqualTo(
      String province) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'province',
              lower: [],
              upper: [province],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'province',
              lower: [province],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'province',
              lower: [province],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'province',
              lower: [],
              upper: [province],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhereClause> deviceIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'deviceId',
        value: [null],
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhereClause>
      deviceIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'deviceId',
        lower: [null],
        includeLower: false,
        upper: [],
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhereClause> deviceIdEqualTo(
      int? deviceId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'deviceId',
        value: [deviceId],
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhereClause> deviceIdNotEqualTo(
      int? deviceId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'deviceId',
              lower: [],
              upper: [deviceId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'deviceId',
              lower: [deviceId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'deviceId',
              lower: [deviceId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'deviceId',
              lower: [],
              upper: [deviceId],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhereClause> deviceIdGreaterThan(
    int? deviceId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'deviceId',
        lower: [deviceId],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhereClause> deviceIdLessThan(
    int? deviceId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'deviceId',
        lower: [],
        upper: [deviceId],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhereClause> deviceIdBetween(
    int? lowerDeviceId,
    int? upperDeviceId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'deviceId',
        lower: [lowerDeviceId],
        includeLower: includeLower,
        upper: [upperDeviceId],
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhereClause> labIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'labId',
        value: [null],
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhereClause> labIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'labId',
        lower: [null],
        includeLower: false,
        upper: [],
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhereClause> labIdEqualTo(
      int? labId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'labId',
        value: [labId],
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhereClause> labIdNotEqualTo(
      int? labId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'labId',
              lower: [],
              upper: [labId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'labId',
              lower: [labId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'labId',
              lower: [labId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'labId',
              lower: [],
              upper: [labId],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhereClause> labIdGreaterThan(
    int? labId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'labId',
        lower: [labId],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhereClause> labIdLessThan(
    int? labId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'labId',
        lower: [],
        upper: [labId],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhereClause> labIdBetween(
    int? lowerLabId,
    int? upperLabId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'labId',
        lower: [lowerLabId],
        includeLower: includeLower,
        upper: [upperLabId],
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhereClause> sourceEqualTo(
      String source) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'source',
        value: [source],
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhereClause> sourceNotEqualTo(
      String source) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'source',
              lower: [],
              upper: [source],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'source',
              lower: [source],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'source',
              lower: [source],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'source',
              lower: [],
              upper: [source],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhereClause> orphanedEqualTo(
      bool orphaned) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'orphaned',
        value: [orphaned],
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhereClause> orphanedNotEqualTo(
      bool orphaned) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'orphaned',
              lower: [],
              upper: [orphaned],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'orphaned',
              lower: [orphaned],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'orphaned',
              lower: [orphaned],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'orphaned',
              lower: [],
              upper: [orphaned],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhereClause> sourceKeyEqualTo(
      String sourceKey) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'sourceKey',
        value: [sourceKey],
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterWhereClause> sourceKeyNotEqualTo(
      String sourceKey) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'sourceKey',
              lower: [],
              upper: [sourceKey],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'sourceKey',
              lower: [sourceKey],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'sourceKey',
              lower: [sourceKey],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'sourceKey',
              lower: [],
              upper: [sourceKey],
              includeUpper: false,
            ));
      }
    });
  }
}

extension PhoneRecordQueryFilter
    on QueryBuilder<PhoneRecord, PhoneRecord, QFilterCondition> {
  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      deviceIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'deviceId',
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      deviceIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'deviceId',
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition> deviceIdEqualTo(
      int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'deviceId',
        value: value,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      deviceIdGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'deviceId',
        value: value,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      deviceIdLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'deviceId',
        value: value,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition> deviceIdBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'deviceId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition> idBetween(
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

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition> labIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'labId',
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      labIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'labId',
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition> labIdEqualTo(
      int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'labId',
        value: value,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      labIdGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'labId',
        value: value,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition> labIdLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'labId',
        value: value,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition> labIdBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'labId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition> labNameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'labName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      labNameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'labName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition> labNameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'labName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition> labNameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'labName',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      labNameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'labName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition> labNameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'labName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition> labNameContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'labName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition> labNameMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'labName',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      labNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'labName',
        value: '',
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      labNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'labName',
        value: '',
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition> orphanedEqualTo(
      bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'orphaned',
        value: value,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      phoneNumberEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'phoneNumber',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      phoneNumberGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'phoneNumber',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      phoneNumberLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'phoneNumber',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      phoneNumberBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'phoneNumber',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      phoneNumberStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'phoneNumber',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      phoneNumberEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'phoneNumber',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      phoneNumberContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'phoneNumber',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      phoneNumberMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'phoneNumber',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      phoneNumberIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'phoneNumber',
        value: '',
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      phoneNumberIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'phoneNumber',
        value: '',
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition> provinceEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'province',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      provinceGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'province',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      provinceLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'province',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition> provinceBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'province',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      provinceStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'province',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      provinceEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'province',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      provinceContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'province',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition> provinceMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'province',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      provinceIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'province',
        value: '',
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      provinceIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'province',
        value: '',
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition> sourceEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'source',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      sourceGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'source',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition> sourceLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'source',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition> sourceBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'source',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      sourceStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'source',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition> sourceEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'source',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition> sourceContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'source',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition> sourceMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'source',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      sourceIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'source',
        value: '',
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      sourceIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'source',
        value: '',
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      sourceKeyEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sourceKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      sourceKeyGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'sourceKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      sourceKeyLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'sourceKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      sourceKeyBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'sourceKey',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      sourceKeyStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'sourceKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      sourceKeyEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'sourceKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      sourceKeyContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'sourceKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      sourceKeyMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'sourceKey',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      sourceKeyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sourceKey',
        value: '',
      ));
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterFilterCondition>
      sourceKeyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'sourceKey',
        value: '',
      ));
    });
  }
}

extension PhoneRecordQueryObject
    on QueryBuilder<PhoneRecord, PhoneRecord, QFilterCondition> {}

extension PhoneRecordQueryLinks
    on QueryBuilder<PhoneRecord, PhoneRecord, QFilterCondition> {}

extension PhoneRecordQuerySortBy
    on QueryBuilder<PhoneRecord, PhoneRecord, QSortBy> {
  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> sortByDeviceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceId', Sort.asc);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> sortByDeviceIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceId', Sort.desc);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> sortByLabId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'labId', Sort.asc);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> sortByLabIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'labId', Sort.desc);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> sortByLabName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'labName', Sort.asc);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> sortByLabNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'labName', Sort.desc);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> sortByOrphaned() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'orphaned', Sort.asc);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> sortByOrphanedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'orphaned', Sort.desc);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> sortByPhoneNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'phoneNumber', Sort.asc);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> sortByPhoneNumberDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'phoneNumber', Sort.desc);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> sortByProvince() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'province', Sort.asc);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> sortByProvinceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'province', Sort.desc);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> sortBySource() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'source', Sort.asc);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> sortBySourceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'source', Sort.desc);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> sortBySourceKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceKey', Sort.asc);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> sortBySourceKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceKey', Sort.desc);
    });
  }
}

extension PhoneRecordQuerySortThenBy
    on QueryBuilder<PhoneRecord, PhoneRecord, QSortThenBy> {
  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> thenByDeviceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceId', Sort.asc);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> thenByDeviceIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceId', Sort.desc);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> thenByLabId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'labId', Sort.asc);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> thenByLabIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'labId', Sort.desc);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> thenByLabName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'labName', Sort.asc);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> thenByLabNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'labName', Sort.desc);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> thenByOrphaned() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'orphaned', Sort.asc);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> thenByOrphanedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'orphaned', Sort.desc);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> thenByPhoneNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'phoneNumber', Sort.asc);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> thenByPhoneNumberDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'phoneNumber', Sort.desc);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> thenByProvince() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'province', Sort.asc);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> thenByProvinceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'province', Sort.desc);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> thenBySource() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'source', Sort.asc);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> thenBySourceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'source', Sort.desc);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> thenBySourceKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceKey', Sort.asc);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QAfterSortBy> thenBySourceKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceKey', Sort.desc);
    });
  }
}

extension PhoneRecordQueryWhereDistinct
    on QueryBuilder<PhoneRecord, PhoneRecord, QDistinct> {
  QueryBuilder<PhoneRecord, PhoneRecord, QDistinct> distinctByDeviceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'deviceId');
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QDistinct> distinctByLabId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'labId');
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QDistinct> distinctByLabName(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'labName', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QDistinct> distinctByOrphaned() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'orphaned');
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QDistinct> distinctByPhoneNumber(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'phoneNumber', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QDistinct> distinctByProvince(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'province', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QDistinct> distinctBySource(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'source', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PhoneRecord, PhoneRecord, QDistinct> distinctBySourceKey(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sourceKey', caseSensitive: caseSensitive);
    });
  }
}

extension PhoneRecordQueryProperty
    on QueryBuilder<PhoneRecord, PhoneRecord, QQueryProperty> {
  QueryBuilder<PhoneRecord, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<PhoneRecord, int?, QQueryOperations> deviceIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'deviceId');
    });
  }

  QueryBuilder<PhoneRecord, int?, QQueryOperations> labIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'labId');
    });
  }

  QueryBuilder<PhoneRecord, String, QQueryOperations> labNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'labName');
    });
  }

  QueryBuilder<PhoneRecord, bool, QQueryOperations> orphanedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'orphaned');
    });
  }

  QueryBuilder<PhoneRecord, String, QQueryOperations> phoneNumberProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'phoneNumber');
    });
  }

  QueryBuilder<PhoneRecord, String, QQueryOperations> provinceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'province');
    });
  }

  QueryBuilder<PhoneRecord, String, QQueryOperations> sourceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'source');
    });
  }

  QueryBuilder<PhoneRecord, String, QQueryOperations> sourceKeyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sourceKey');
    });
  }
}
