// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $QuakesTable extends Quakes with TableInfo<$QuakesTable, Quake> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuakesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _placeMeta = const VerificationMeta('place');
  @override
  late final GeneratedColumn<String> place = GeneratedColumn<String>(
    'place',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<DateTime> occurredAt = GeneratedColumn<DateTime>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _magnitudeMeta = const VerificationMeta(
    'magnitude',
  );
  @override
  late final GeneratedColumn<double> magnitude = GeneratedColumn<double>(
    'magnitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _magTypeMeta = const VerificationMeta(
    'magType',
  );
  @override
  late final GeneratedColumn<String> magType = GeneratedColumn<String>(
    'mag_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _depthKmMeta = const VerificationMeta(
    'depthKm',
  );
  @override
  late final GeneratedColumn<double> depthKm = GeneratedColumn<double>(
    'depth_km',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _feltMeta = const VerificationMeta('felt');
  @override
  late final GeneratedColumn<int> felt = GeneratedColumn<int>(
    'felt',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cdiMeta = const VerificationMeta('cdi');
  @override
  late final GeneratedColumn<double> cdi = GeneratedColumn<double>(
    'cdi',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mmiMeta = const VerificationMeta('mmi');
  @override
  late final GeneratedColumn<double> mmi = GeneratedColumn<double>(
    'mmi',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _alertMeta = const VerificationMeta('alert');
  @override
  late final GeneratedColumn<String> alert = GeneratedColumn<String>(
    'alert',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tsunamiMeta = const VerificationMeta(
    'tsunami',
  );
  @override
  late final GeneratedColumn<int> tsunami = GeneratedColumn<int>(
    'tsunami',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _significanceMeta = const VerificationMeta(
    'significance',
  );
  @override
  late final GeneratedColumn<int> significance = GeneratedColumn<int>(
    'significance',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _detailUrlMeta = const VerificationMeta(
    'detailUrl',
  );
  @override
  late final GeneratedColumn<String> detailUrl = GeneratedColumn<String>(
    'detail_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _cachedAtMeta = const VerificationMeta(
    'cachedAt',
  );
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
    'cached_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    place,
    occurredAt,
    updatedAt,
    magnitude,
    magType,
    latitude,
    longitude,
    depthKm,
    felt,
    cdi,
    mmi,
    alert,
    tsunami,
    significance,
    status,
    url,
    detailUrl,
    cachedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'quakes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Quake> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('place')) {
      context.handle(
        _placeMeta,
        place.isAcceptableOrUnknown(data['place']!, _placeMeta),
      );
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('magnitude')) {
      context.handle(
        _magnitudeMeta,
        magnitude.isAcceptableOrUnknown(data['magnitude']!, _magnitudeMeta),
      );
    }
    if (data.containsKey('mag_type')) {
      context.handle(
        _magTypeMeta,
        magType.isAcceptableOrUnknown(data['mag_type']!, _magTypeMeta),
      );
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('depth_km')) {
      context.handle(
        _depthKmMeta,
        depthKm.isAcceptableOrUnknown(data['depth_km']!, _depthKmMeta),
      );
    }
    if (data.containsKey('felt')) {
      context.handle(
        _feltMeta,
        felt.isAcceptableOrUnknown(data['felt']!, _feltMeta),
      );
    }
    if (data.containsKey('cdi')) {
      context.handle(
        _cdiMeta,
        cdi.isAcceptableOrUnknown(data['cdi']!, _cdiMeta),
      );
    }
    if (data.containsKey('mmi')) {
      context.handle(
        _mmiMeta,
        mmi.isAcceptableOrUnknown(data['mmi']!, _mmiMeta),
      );
    }
    if (data.containsKey('alert')) {
      context.handle(
        _alertMeta,
        alert.isAcceptableOrUnknown(data['alert']!, _alertMeta),
      );
    }
    if (data.containsKey('tsunami')) {
      context.handle(
        _tsunamiMeta,
        tsunami.isAcceptableOrUnknown(data['tsunami']!, _tsunamiMeta),
      );
    }
    if (data.containsKey('significance')) {
      context.handle(
        _significanceMeta,
        significance.isAcceptableOrUnknown(
          data['significance']!,
          _significanceMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    }
    if (data.containsKey('detail_url')) {
      context.handle(
        _detailUrlMeta,
        detailUrl.isAcceptableOrUnknown(data['detail_url']!, _detailUrlMeta),
      );
    }
    if (data.containsKey('cached_at')) {
      context.handle(
        _cachedAtMeta,
        cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Quake map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Quake(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      place: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}place'],
      )!,
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}occurred_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      magnitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}magnitude'],
      ),
      magType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mag_type'],
      ),
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      depthKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}depth_km'],
      )!,
      felt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}felt'],
      ),
      cdi: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cdi'],
      ),
      mmi: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}mmi'],
      ),
      alert: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alert'],
      ),
      tsunami: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tsunami'],
      ),
      significance: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}significance'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      ),
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      detailUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail_url'],
      )!,
      cachedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cached_at'],
      )!,
    );
  }

  @override
  $QuakesTable createAlias(String alias) {
    return $QuakesTable(attachedDatabase, alias);
  }
}

class Quake extends DataClass implements Insertable<Quake> {
  /// USGS-идентификатор вида `nc75310267`, он же PK.
  final String id;
  final String place;

  /// `properties.time` — момент события (UTC).
  final DateTime occurredAt;

  /// `properties.updated` — когда запись пересчитали.
  final DateTime updatedAt;
  final double? magnitude;
  final String? magType;

  /// `geometry.coordinates` = [longitude, latitude, depth_km].
  final double latitude;
  final double longitude;
  final double depthKm;
  final int? felt;
  final double? cdi;
  final double? mmi;
  final String? alert;
  final int? tsunami;
  final int? significance;
  final String? status;
  final String url;
  final String detailUrl;

  /// Когда строка легла в кэш — по ней чистим старое.
  final DateTime cachedAt;
  const Quake({
    required this.id,
    required this.place,
    required this.occurredAt,
    required this.updatedAt,
    this.magnitude,
    this.magType,
    required this.latitude,
    required this.longitude,
    required this.depthKm,
    this.felt,
    this.cdi,
    this.mmi,
    this.alert,
    this.tsunami,
    this.significance,
    this.status,
    required this.url,
    required this.detailUrl,
    required this.cachedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['place'] = Variable<String>(place);
    map['occurred_at'] = Variable<DateTime>(occurredAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || magnitude != null) {
      map['magnitude'] = Variable<double>(magnitude);
    }
    if (!nullToAbsent || magType != null) {
      map['mag_type'] = Variable<String>(magType);
    }
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['depth_km'] = Variable<double>(depthKm);
    if (!nullToAbsent || felt != null) {
      map['felt'] = Variable<int>(felt);
    }
    if (!nullToAbsent || cdi != null) {
      map['cdi'] = Variable<double>(cdi);
    }
    if (!nullToAbsent || mmi != null) {
      map['mmi'] = Variable<double>(mmi);
    }
    if (!nullToAbsent || alert != null) {
      map['alert'] = Variable<String>(alert);
    }
    if (!nullToAbsent || tsunami != null) {
      map['tsunami'] = Variable<int>(tsunami);
    }
    if (!nullToAbsent || significance != null) {
      map['significance'] = Variable<int>(significance);
    }
    if (!nullToAbsent || status != null) {
      map['status'] = Variable<String>(status);
    }
    map['url'] = Variable<String>(url);
    map['detail_url'] = Variable<String>(detailUrl);
    map['cached_at'] = Variable<DateTime>(cachedAt);
    return map;
  }

  QuakesCompanion toCompanion(bool nullToAbsent) {
    return QuakesCompanion(
      id: Value(id),
      place: Value(place),
      occurredAt: Value(occurredAt),
      updatedAt: Value(updatedAt),
      magnitude: magnitude == null && nullToAbsent
          ? const Value.absent()
          : Value(magnitude),
      magType: magType == null && nullToAbsent
          ? const Value.absent()
          : Value(magType),
      latitude: Value(latitude),
      longitude: Value(longitude),
      depthKm: Value(depthKm),
      felt: felt == null && nullToAbsent ? const Value.absent() : Value(felt),
      cdi: cdi == null && nullToAbsent ? const Value.absent() : Value(cdi),
      mmi: mmi == null && nullToAbsent ? const Value.absent() : Value(mmi),
      alert: alert == null && nullToAbsent
          ? const Value.absent()
          : Value(alert),
      tsunami: tsunami == null && nullToAbsent
          ? const Value.absent()
          : Value(tsunami),
      significance: significance == null && nullToAbsent
          ? const Value.absent()
          : Value(significance),
      status: status == null && nullToAbsent
          ? const Value.absent()
          : Value(status),
      url: Value(url),
      detailUrl: Value(detailUrl),
      cachedAt: Value(cachedAt),
    );
  }

  factory Quake.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Quake(
      id: serializer.fromJson<String>(json['id']),
      place: serializer.fromJson<String>(json['place']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      magnitude: serializer.fromJson<double?>(json['magnitude']),
      magType: serializer.fromJson<String?>(json['magType']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      depthKm: serializer.fromJson<double>(json['depthKm']),
      felt: serializer.fromJson<int?>(json['felt']),
      cdi: serializer.fromJson<double?>(json['cdi']),
      mmi: serializer.fromJson<double?>(json['mmi']),
      alert: serializer.fromJson<String?>(json['alert']),
      tsunami: serializer.fromJson<int?>(json['tsunami']),
      significance: serializer.fromJson<int?>(json['significance']),
      status: serializer.fromJson<String?>(json['status']),
      url: serializer.fromJson<String>(json['url']),
      detailUrl: serializer.fromJson<String>(json['detailUrl']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'place': serializer.toJson<String>(place),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'magnitude': serializer.toJson<double?>(magnitude),
      'magType': serializer.toJson<String?>(magType),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'depthKm': serializer.toJson<double>(depthKm),
      'felt': serializer.toJson<int?>(felt),
      'cdi': serializer.toJson<double?>(cdi),
      'mmi': serializer.toJson<double?>(mmi),
      'alert': serializer.toJson<String?>(alert),
      'tsunami': serializer.toJson<int?>(tsunami),
      'significance': serializer.toJson<int?>(significance),
      'status': serializer.toJson<String?>(status),
      'url': serializer.toJson<String>(url),
      'detailUrl': serializer.toJson<String>(detailUrl),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
    };
  }

  Quake copyWith({
    String? id,
    String? place,
    DateTime? occurredAt,
    DateTime? updatedAt,
    Value<double?> magnitude = const Value.absent(),
    Value<String?> magType = const Value.absent(),
    double? latitude,
    double? longitude,
    double? depthKm,
    Value<int?> felt = const Value.absent(),
    Value<double?> cdi = const Value.absent(),
    Value<double?> mmi = const Value.absent(),
    Value<String?> alert = const Value.absent(),
    Value<int?> tsunami = const Value.absent(),
    Value<int?> significance = const Value.absent(),
    Value<String?> status = const Value.absent(),
    String? url,
    String? detailUrl,
    DateTime? cachedAt,
  }) => Quake(
    id: id ?? this.id,
    place: place ?? this.place,
    occurredAt: occurredAt ?? this.occurredAt,
    updatedAt: updatedAt ?? this.updatedAt,
    magnitude: magnitude.present ? magnitude.value : this.magnitude,
    magType: magType.present ? magType.value : this.magType,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    depthKm: depthKm ?? this.depthKm,
    felt: felt.present ? felt.value : this.felt,
    cdi: cdi.present ? cdi.value : this.cdi,
    mmi: mmi.present ? mmi.value : this.mmi,
    alert: alert.present ? alert.value : this.alert,
    tsunami: tsunami.present ? tsunami.value : this.tsunami,
    significance: significance.present ? significance.value : this.significance,
    status: status.present ? status.value : this.status,
    url: url ?? this.url,
    detailUrl: detailUrl ?? this.detailUrl,
    cachedAt: cachedAt ?? this.cachedAt,
  );
  Quake copyWithCompanion(QuakesCompanion data) {
    return Quake(
      id: data.id.present ? data.id.value : this.id,
      place: data.place.present ? data.place.value : this.place,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      magnitude: data.magnitude.present ? data.magnitude.value : this.magnitude,
      magType: data.magType.present ? data.magType.value : this.magType,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      depthKm: data.depthKm.present ? data.depthKm.value : this.depthKm,
      felt: data.felt.present ? data.felt.value : this.felt,
      cdi: data.cdi.present ? data.cdi.value : this.cdi,
      mmi: data.mmi.present ? data.mmi.value : this.mmi,
      alert: data.alert.present ? data.alert.value : this.alert,
      tsunami: data.tsunami.present ? data.tsunami.value : this.tsunami,
      significance: data.significance.present
          ? data.significance.value
          : this.significance,
      status: data.status.present ? data.status.value : this.status,
      url: data.url.present ? data.url.value : this.url,
      detailUrl: data.detailUrl.present ? data.detailUrl.value : this.detailUrl,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Quake(')
          ..write('id: $id, ')
          ..write('place: $place, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('magnitude: $magnitude, ')
          ..write('magType: $magType, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('depthKm: $depthKm, ')
          ..write('felt: $felt, ')
          ..write('cdi: $cdi, ')
          ..write('mmi: $mmi, ')
          ..write('alert: $alert, ')
          ..write('tsunami: $tsunami, ')
          ..write('significance: $significance, ')
          ..write('status: $status, ')
          ..write('url: $url, ')
          ..write('detailUrl: $detailUrl, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    place,
    occurredAt,
    updatedAt,
    magnitude,
    magType,
    latitude,
    longitude,
    depthKm,
    felt,
    cdi,
    mmi,
    alert,
    tsunami,
    significance,
    status,
    url,
    detailUrl,
    cachedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Quake &&
          other.id == this.id &&
          other.place == this.place &&
          other.occurredAt == this.occurredAt &&
          other.updatedAt == this.updatedAt &&
          other.magnitude == this.magnitude &&
          other.magType == this.magType &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.depthKm == this.depthKm &&
          other.felt == this.felt &&
          other.cdi == this.cdi &&
          other.mmi == this.mmi &&
          other.alert == this.alert &&
          other.tsunami == this.tsunami &&
          other.significance == this.significance &&
          other.status == this.status &&
          other.url == this.url &&
          other.detailUrl == this.detailUrl &&
          other.cachedAt == this.cachedAt);
}

class QuakesCompanion extends UpdateCompanion<Quake> {
  final Value<String> id;
  final Value<String> place;
  final Value<DateTime> occurredAt;
  final Value<DateTime> updatedAt;
  final Value<double?> magnitude;
  final Value<String?> magType;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<double> depthKm;
  final Value<int?> felt;
  final Value<double?> cdi;
  final Value<double?> mmi;
  final Value<String?> alert;
  final Value<int?> tsunami;
  final Value<int?> significance;
  final Value<String?> status;
  final Value<String> url;
  final Value<String> detailUrl;
  final Value<DateTime> cachedAt;
  final Value<int> rowid;
  const QuakesCompanion({
    this.id = const Value.absent(),
    this.place = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.magnitude = const Value.absent(),
    this.magType = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.depthKm = const Value.absent(),
    this.felt = const Value.absent(),
    this.cdi = const Value.absent(),
    this.mmi = const Value.absent(),
    this.alert = const Value.absent(),
    this.tsunami = const Value.absent(),
    this.significance = const Value.absent(),
    this.status = const Value.absent(),
    this.url = const Value.absent(),
    this.detailUrl = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QuakesCompanion.insert({
    required String id,
    this.place = const Value.absent(),
    required DateTime occurredAt,
    required DateTime updatedAt,
    this.magnitude = const Value.absent(),
    this.magType = const Value.absent(),
    required double latitude,
    required double longitude,
    this.depthKm = const Value.absent(),
    this.felt = const Value.absent(),
    this.cdi = const Value.absent(),
    this.mmi = const Value.absent(),
    this.alert = const Value.absent(),
    this.tsunami = const Value.absent(),
    this.significance = const Value.absent(),
    this.status = const Value.absent(),
    this.url = const Value.absent(),
    this.detailUrl = const Value.absent(),
    required DateTime cachedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       occurredAt = Value(occurredAt),
       updatedAt = Value(updatedAt),
       latitude = Value(latitude),
       longitude = Value(longitude),
       cachedAt = Value(cachedAt);
  static Insertable<Quake> custom({
    Expression<String>? id,
    Expression<String>? place,
    Expression<DateTime>? occurredAt,
    Expression<DateTime>? updatedAt,
    Expression<double>? magnitude,
    Expression<String>? magType,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<double>? depthKm,
    Expression<int>? felt,
    Expression<double>? cdi,
    Expression<double>? mmi,
    Expression<String>? alert,
    Expression<int>? tsunami,
    Expression<int>? significance,
    Expression<String>? status,
    Expression<String>? url,
    Expression<String>? detailUrl,
    Expression<DateTime>? cachedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (place != null) 'place': place,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (magnitude != null) 'magnitude': magnitude,
      if (magType != null) 'mag_type': magType,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (depthKm != null) 'depth_km': depthKm,
      if (felt != null) 'felt': felt,
      if (cdi != null) 'cdi': cdi,
      if (mmi != null) 'mmi': mmi,
      if (alert != null) 'alert': alert,
      if (tsunami != null) 'tsunami': tsunami,
      if (significance != null) 'significance': significance,
      if (status != null) 'status': status,
      if (url != null) 'url': url,
      if (detailUrl != null) 'detail_url': detailUrl,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QuakesCompanion copyWith({
    Value<String>? id,
    Value<String>? place,
    Value<DateTime>? occurredAt,
    Value<DateTime>? updatedAt,
    Value<double?>? magnitude,
    Value<String?>? magType,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<double>? depthKm,
    Value<int?>? felt,
    Value<double?>? cdi,
    Value<double?>? mmi,
    Value<String?>? alert,
    Value<int?>? tsunami,
    Value<int?>? significance,
    Value<String?>? status,
    Value<String>? url,
    Value<String>? detailUrl,
    Value<DateTime>? cachedAt,
    Value<int>? rowid,
  }) {
    return QuakesCompanion(
      id: id ?? this.id,
      place: place ?? this.place,
      occurredAt: occurredAt ?? this.occurredAt,
      updatedAt: updatedAt ?? this.updatedAt,
      magnitude: magnitude ?? this.magnitude,
      magType: magType ?? this.magType,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      depthKm: depthKm ?? this.depthKm,
      felt: felt ?? this.felt,
      cdi: cdi ?? this.cdi,
      mmi: mmi ?? this.mmi,
      alert: alert ?? this.alert,
      tsunami: tsunami ?? this.tsunami,
      significance: significance ?? this.significance,
      status: status ?? this.status,
      url: url ?? this.url,
      detailUrl: detailUrl ?? this.detailUrl,
      cachedAt: cachedAt ?? this.cachedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (place.present) {
      map['place'] = Variable<String>(place.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (magnitude.present) {
      map['magnitude'] = Variable<double>(magnitude.value);
    }
    if (magType.present) {
      map['mag_type'] = Variable<String>(magType.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (depthKm.present) {
      map['depth_km'] = Variable<double>(depthKm.value);
    }
    if (felt.present) {
      map['felt'] = Variable<int>(felt.value);
    }
    if (cdi.present) {
      map['cdi'] = Variable<double>(cdi.value);
    }
    if (mmi.present) {
      map['mmi'] = Variable<double>(mmi.value);
    }
    if (alert.present) {
      map['alert'] = Variable<String>(alert.value);
    }
    if (tsunami.present) {
      map['tsunami'] = Variable<int>(tsunami.value);
    }
    if (significance.present) {
      map['significance'] = Variable<int>(significance.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (detailUrl.present) {
      map['detail_url'] = Variable<String>(detailUrl.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuakesCompanion(')
          ..write('id: $id, ')
          ..write('place: $place, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('magnitude: $magnitude, ')
          ..write('magType: $magType, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('depthKm: $depthKm, ')
          ..write('felt: $felt, ')
          ..write('cdi: $cdi, ')
          ..write('mmi: $mmi, ')
          ..write('alert: $alert, ')
          ..write('tsunami: $tsunami, ')
          ..write('significance: $significance, ')
          ..write('status: $status, ')
          ..write('url: $url, ')
          ..write('detailUrl: $detailUrl, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsRowsTable extends AppSettingsRows
    with TableInfo<$AppSettingsRowsTable, AppSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _alertsEnabledMeta = const VerificationMeta(
    'alertsEnabled',
  );
  @override
  late final GeneratedColumn<bool> alertsEnabled = GeneratedColumn<bool>(
    'alerts_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("alerts_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _alertMinMagnitudeMeta = const VerificationMeta(
    'alertMinMagnitude',
  );
  @override
  late final GeneratedColumn<double> alertMinMagnitude =
      GeneratedColumn<double>(
        'alert_min_magnitude',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(4.5),
      );
  static const VerificationMeta _pollIntervalMinutesMeta =
      const VerificationMeta('pollIntervalMinutes');
  @override
  late final GeneratedColumn<int> pollIntervalMinutes = GeneratedColumn<int>(
    'poll_interval_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(30),
  );
  static const VerificationMeta _themeModeMeta = const VerificationMeta(
    'themeMode',
  );
  @override
  late final GeneratedColumn<int> themeMode = GeneratedColumn<int>(
    'theme_mode',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastNotifiedAtMeta = const VerificationMeta(
    'lastNotifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastNotifiedAt =
      GeneratedColumn<DateTime>(
        'last_notified_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    alertsEnabled,
    alertMinMagnitude,
    pollIntervalMinutes,
    themeMode,
    lastNotifiedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('alerts_enabled')) {
      context.handle(
        _alertsEnabledMeta,
        alertsEnabled.isAcceptableOrUnknown(
          data['alerts_enabled']!,
          _alertsEnabledMeta,
        ),
      );
    }
    if (data.containsKey('alert_min_magnitude')) {
      context.handle(
        _alertMinMagnitudeMeta,
        alertMinMagnitude.isAcceptableOrUnknown(
          data['alert_min_magnitude']!,
          _alertMinMagnitudeMeta,
        ),
      );
    }
    if (data.containsKey('poll_interval_minutes')) {
      context.handle(
        _pollIntervalMinutesMeta,
        pollIntervalMinutes.isAcceptableOrUnknown(
          data['poll_interval_minutes']!,
          _pollIntervalMinutesMeta,
        ),
      );
    }
    if (data.containsKey('theme_mode')) {
      context.handle(
        _themeModeMeta,
        themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta),
      );
    }
    if (data.containsKey('last_notified_at')) {
      context.handle(
        _lastNotifiedAtMeta,
        lastNotifiedAt.isAcceptableOrUnknown(
          data['last_notified_at']!,
          _lastNotifiedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      alertsEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}alerts_enabled'],
      )!,
      alertMinMagnitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}alert_min_magnitude'],
      )!,
      pollIntervalMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}poll_interval_minutes'],
      )!,
      themeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}theme_mode'],
      )!,
      lastNotifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_notified_at'],
      ),
    );
  }

  @override
  $AppSettingsRowsTable createAlias(String alias) {
    return $AppSettingsRowsTable(attachedDatabase, alias);
  }
}

class AppSettingsRow extends DataClass implements Insertable<AppSettingsRow> {
  final int id;
  final bool alertsEnabled;

  /// Порог магнитуды, начиная с которого шлём уведомление.
  final double alertMinMagnitude;

  /// Как часто фоновый воркер поллит USGS, в минутах.
  final int pollIntervalMinutes;

  /// 0 — системная тема, 1 — светлая, 2 — тёмная.
  final int themeMode;

  /// Когда фоновый поллинг последний раз показывал уведомление.
  ///
  /// Это состояние инфраструктуры, а не пользовательская настройка: по нему
  /// фон понимает, о каких событиях уже сказал, и не повторяет алерты про
  /// одно и то же землетрясение каждые полчаса. В доменную `AppSettings`
  /// поэтому не входит.
  final DateTime? lastNotifiedAt;
  const AppSettingsRow({
    required this.id,
    required this.alertsEnabled,
    required this.alertMinMagnitude,
    required this.pollIntervalMinutes,
    required this.themeMode,
    this.lastNotifiedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['alerts_enabled'] = Variable<bool>(alertsEnabled);
    map['alert_min_magnitude'] = Variable<double>(alertMinMagnitude);
    map['poll_interval_minutes'] = Variable<int>(pollIntervalMinutes);
    map['theme_mode'] = Variable<int>(themeMode);
    if (!nullToAbsent || lastNotifiedAt != null) {
      map['last_notified_at'] = Variable<DateTime>(lastNotifiedAt);
    }
    return map;
  }

  AppSettingsRowsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsRowsCompanion(
      id: Value(id),
      alertsEnabled: Value(alertsEnabled),
      alertMinMagnitude: Value(alertMinMagnitude),
      pollIntervalMinutes: Value(pollIntervalMinutes),
      themeMode: Value(themeMode),
      lastNotifiedAt: lastNotifiedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastNotifiedAt),
    );
  }

  factory AppSettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingsRow(
      id: serializer.fromJson<int>(json['id']),
      alertsEnabled: serializer.fromJson<bool>(json['alertsEnabled']),
      alertMinMagnitude: serializer.fromJson<double>(json['alertMinMagnitude']),
      pollIntervalMinutes: serializer.fromJson<int>(
        json['pollIntervalMinutes'],
      ),
      themeMode: serializer.fromJson<int>(json['themeMode']),
      lastNotifiedAt: serializer.fromJson<DateTime?>(json['lastNotifiedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'alertsEnabled': serializer.toJson<bool>(alertsEnabled),
      'alertMinMagnitude': serializer.toJson<double>(alertMinMagnitude),
      'pollIntervalMinutes': serializer.toJson<int>(pollIntervalMinutes),
      'themeMode': serializer.toJson<int>(themeMode),
      'lastNotifiedAt': serializer.toJson<DateTime?>(lastNotifiedAt),
    };
  }

  AppSettingsRow copyWith({
    int? id,
    bool? alertsEnabled,
    double? alertMinMagnitude,
    int? pollIntervalMinutes,
    int? themeMode,
    Value<DateTime?> lastNotifiedAt = const Value.absent(),
  }) => AppSettingsRow(
    id: id ?? this.id,
    alertsEnabled: alertsEnabled ?? this.alertsEnabled,
    alertMinMagnitude: alertMinMagnitude ?? this.alertMinMagnitude,
    pollIntervalMinutes: pollIntervalMinutes ?? this.pollIntervalMinutes,
    themeMode: themeMode ?? this.themeMode,
    lastNotifiedAt: lastNotifiedAt.present
        ? lastNotifiedAt.value
        : this.lastNotifiedAt,
  );
  AppSettingsRow copyWithCompanion(AppSettingsRowsCompanion data) {
    return AppSettingsRow(
      id: data.id.present ? data.id.value : this.id,
      alertsEnabled: data.alertsEnabled.present
          ? data.alertsEnabled.value
          : this.alertsEnabled,
      alertMinMagnitude: data.alertMinMagnitude.present
          ? data.alertMinMagnitude.value
          : this.alertMinMagnitude,
      pollIntervalMinutes: data.pollIntervalMinutes.present
          ? data.pollIntervalMinutes.value
          : this.pollIntervalMinutes,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      lastNotifiedAt: data.lastNotifiedAt.present
          ? data.lastNotifiedAt.value
          : this.lastNotifiedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsRow(')
          ..write('id: $id, ')
          ..write('alertsEnabled: $alertsEnabled, ')
          ..write('alertMinMagnitude: $alertMinMagnitude, ')
          ..write('pollIntervalMinutes: $pollIntervalMinutes, ')
          ..write('themeMode: $themeMode, ')
          ..write('lastNotifiedAt: $lastNotifiedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    alertsEnabled,
    alertMinMagnitude,
    pollIntervalMinutes,
    themeMode,
    lastNotifiedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingsRow &&
          other.id == this.id &&
          other.alertsEnabled == this.alertsEnabled &&
          other.alertMinMagnitude == this.alertMinMagnitude &&
          other.pollIntervalMinutes == this.pollIntervalMinutes &&
          other.themeMode == this.themeMode &&
          other.lastNotifiedAt == this.lastNotifiedAt);
}

class AppSettingsRowsCompanion extends UpdateCompanion<AppSettingsRow> {
  final Value<int> id;
  final Value<bool> alertsEnabled;
  final Value<double> alertMinMagnitude;
  final Value<int> pollIntervalMinutes;
  final Value<int> themeMode;
  final Value<DateTime?> lastNotifiedAt;
  const AppSettingsRowsCompanion({
    this.id = const Value.absent(),
    this.alertsEnabled = const Value.absent(),
    this.alertMinMagnitude = const Value.absent(),
    this.pollIntervalMinutes = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.lastNotifiedAt = const Value.absent(),
  });
  AppSettingsRowsCompanion.insert({
    this.id = const Value.absent(),
    this.alertsEnabled = const Value.absent(),
    this.alertMinMagnitude = const Value.absent(),
    this.pollIntervalMinutes = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.lastNotifiedAt = const Value.absent(),
  });
  static Insertable<AppSettingsRow> custom({
    Expression<int>? id,
    Expression<bool>? alertsEnabled,
    Expression<double>? alertMinMagnitude,
    Expression<int>? pollIntervalMinutes,
    Expression<int>? themeMode,
    Expression<DateTime>? lastNotifiedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (alertsEnabled != null) 'alerts_enabled': alertsEnabled,
      if (alertMinMagnitude != null) 'alert_min_magnitude': alertMinMagnitude,
      if (pollIntervalMinutes != null)
        'poll_interval_minutes': pollIntervalMinutes,
      if (themeMode != null) 'theme_mode': themeMode,
      if (lastNotifiedAt != null) 'last_notified_at': lastNotifiedAt,
    });
  }

  AppSettingsRowsCompanion copyWith({
    Value<int>? id,
    Value<bool>? alertsEnabled,
    Value<double>? alertMinMagnitude,
    Value<int>? pollIntervalMinutes,
    Value<int>? themeMode,
    Value<DateTime?>? lastNotifiedAt,
  }) {
    return AppSettingsRowsCompanion(
      id: id ?? this.id,
      alertsEnabled: alertsEnabled ?? this.alertsEnabled,
      alertMinMagnitude: alertMinMagnitude ?? this.alertMinMagnitude,
      pollIntervalMinutes: pollIntervalMinutes ?? this.pollIntervalMinutes,
      themeMode: themeMode ?? this.themeMode,
      lastNotifiedAt: lastNotifiedAt ?? this.lastNotifiedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (alertsEnabled.present) {
      map['alerts_enabled'] = Variable<bool>(alertsEnabled.value);
    }
    if (alertMinMagnitude.present) {
      map['alert_min_magnitude'] = Variable<double>(alertMinMagnitude.value);
    }
    if (pollIntervalMinutes.present) {
      map['poll_interval_minutes'] = Variable<int>(pollIntervalMinutes.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<int>(themeMode.value);
    }
    if (lastNotifiedAt.present) {
      map['last_notified_at'] = Variable<DateTime>(lastNotifiedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsRowsCompanion(')
          ..write('id: $id, ')
          ..write('alertsEnabled: $alertsEnabled, ')
          ..write('alertMinMagnitude: $alertMinMagnitude, ')
          ..write('pollIntervalMinutes: $pollIntervalMinutes, ')
          ..write('themeMode: $themeMode, ')
          ..write('lastNotifiedAt: $lastNotifiedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $QuakesTable quakes = $QuakesTable(this);
  late final $AppSettingsRowsTable appSettingsRows = $AppSettingsRowsTable(
    this,
  );
  late final Index idxQuakesOccurredAt = Index(
    'idx_quakes_occurred_at',
    'CREATE INDEX idx_quakes_occurred_at ON quakes (occurred_at)',
  );
  late final Index idxQuakesMagnitude = Index(
    'idx_quakes_magnitude',
    'CREATE INDEX idx_quakes_magnitude ON quakes (magnitude)',
  );
  late final QuakeDao quakeDao = QuakeDao(this as AppDatabase);
  late final SettingsDao settingsDao = SettingsDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    quakes,
    appSettingsRows,
    idxQuakesOccurredAt,
    idxQuakesMagnitude,
  ];
}

typedef $$QuakesTableCreateCompanionBuilder = QuakesCompanion Function({
  required String id,
  Value<String> place,
  required DateTime occurredAt,
  required DateTime updatedAt,
  Value<double?> magnitude,
  Value<String?> magType,
  required double latitude,
  required double longitude,
  Value<double> depthKm,
  Value<int?> felt,
  Value<double?> cdi,
  Value<double?> mmi,
  Value<String?> alert,
  Value<int?> tsunami,
  Value<int?> significance,
  Value<String?> status,
  Value<String> url,
  Value<String> detailUrl,
  required DateTime cachedAt,
  Value<int> rowid,
});
typedef $$QuakesTableUpdateCompanionBuilder = QuakesCompanion Function({
  Value<String> id,
  Value<String> place,
  Value<DateTime> occurredAt,
  Value<DateTime> updatedAt,
  Value<double?> magnitude,
  Value<String?> magType,
  Value<double> latitude,
  Value<double> longitude,
  Value<double> depthKm,
  Value<int?> felt,
  Value<double?> cdi,
  Value<double?> mmi,
  Value<String?> alert,
  Value<int?> tsunami,
  Value<int?> significance,
  Value<String?> status,
  Value<String> url,
  Value<String> detailUrl,
  Value<DateTime> cachedAt,
  Value<int> rowid,
});

class $$QuakesTableFilterComposer
    extends Composer<_$AppDatabase, $QuakesTable> {
  $$QuakesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get place => $composableBuilder(
    column: $table.place,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get magnitude => $composableBuilder(
    column: $table.magnitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get magType => $composableBuilder(
    column: $table.magType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get depthKm => $composableBuilder(
    column: $table.depthKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get felt => $composableBuilder(
    column: $table.felt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cdi => $composableBuilder(
    column: $table.cdi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get mmi => $composableBuilder(
    column: $table.mmi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alert => $composableBuilder(
    column: $table.alert,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tsunami => $composableBuilder(
    column: $table.tsunami,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get significance => $composableBuilder(
    column: $table.significance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detailUrl => $composableBuilder(
    column: $table.detailUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$QuakesTableOrderingComposer
    extends Composer<_$AppDatabase, $QuakesTable> {
  $$QuakesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get place => $composableBuilder(
    column: $table.place,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get magnitude => $composableBuilder(
    column: $table.magnitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get magType => $composableBuilder(
    column: $table.magType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get depthKm => $composableBuilder(
    column: $table.depthKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get felt => $composableBuilder(
    column: $table.felt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cdi => $composableBuilder(
    column: $table.cdi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get mmi => $composableBuilder(
    column: $table.mmi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alert => $composableBuilder(
    column: $table.alert,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tsunami => $composableBuilder(
    column: $table.tsunami,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get significance => $composableBuilder(
    column: $table.significance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detailUrl => $composableBuilder(
    column: $table.detailUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QuakesTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuakesTable> {
  $$QuakesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get place =>
      $composableBuilder(column: $table.place, builder: (column) => column);

  GeneratedColumn<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<double> get magnitude =>
      $composableBuilder(column: $table.magnitude, builder: (column) => column);

  GeneratedColumn<String> get magType =>
      $composableBuilder(column: $table.magType, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<double> get depthKm =>
      $composableBuilder(column: $table.depthKm, builder: (column) => column);

  GeneratedColumn<int> get felt =>
      $composableBuilder(column: $table.felt, builder: (column) => column);

  GeneratedColumn<double> get cdi =>
      $composableBuilder(column: $table.cdi, builder: (column) => column);

  GeneratedColumn<double> get mmi =>
      $composableBuilder(column: $table.mmi, builder: (column) => column);

  GeneratedColumn<String> get alert =>
      $composableBuilder(column: $table.alert, builder: (column) => column);

  GeneratedColumn<int> get tsunami =>
      $composableBuilder(column: $table.tsunami, builder: (column) => column);

  GeneratedColumn<int> get significance => $composableBuilder(
    column: $table.significance,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get detailUrl =>
      $composableBuilder(column: $table.detailUrl, builder: (column) => column);

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);
}

class $$QuakesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QuakesTable,
          Quake,
          $$QuakesTableFilterComposer,
          $$QuakesTableOrderingComposer,
          $$QuakesTableAnnotationComposer,
          $$QuakesTableCreateCompanionBuilder,
          $$QuakesTableUpdateCompanionBuilder,
          (Quake, BaseReferences<_$AppDatabase, $QuakesTable, Quake>),
          Quake,
          PrefetchHooks Function()
        > {
  $$QuakesTableTableManager(_$AppDatabase db, $QuakesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuakesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuakesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuakesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> place = const Value.absent(),
                Value<DateTime> occurredAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<double?> magnitude = const Value.absent(),
                Value<String?> magType = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<double> depthKm = const Value.absent(),
                Value<int?> felt = const Value.absent(),
                Value<double?> cdi = const Value.absent(),
                Value<double?> mmi = const Value.absent(),
                Value<String?> alert = const Value.absent(),
                Value<int?> tsunami = const Value.absent(),
                Value<int?> significance = const Value.absent(),
                Value<String?> status = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String> detailUrl = const Value.absent(),
                Value<DateTime> cachedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuakesCompanion(
                id: id,
                place: place,
                occurredAt: occurredAt,
                updatedAt: updatedAt,
                magnitude: magnitude,
                magType: magType,
                latitude: latitude,
                longitude: longitude,
                depthKm: depthKm,
                felt: felt,
                cdi: cdi,
                mmi: mmi,
                alert: alert,
                tsunami: tsunami,
                significance: significance,
                status: status,
                url: url,
                detailUrl: detailUrl,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String> place = const Value.absent(),
                required DateTime occurredAt,
                required DateTime updatedAt,
                Value<double?> magnitude = const Value.absent(),
                Value<String?> magType = const Value.absent(),
                required double latitude,
                required double longitude,
                Value<double> depthKm = const Value.absent(),
                Value<int?> felt = const Value.absent(),
                Value<double?> cdi = const Value.absent(),
                Value<double?> mmi = const Value.absent(),
                Value<String?> alert = const Value.absent(),
                Value<int?> tsunami = const Value.absent(),
                Value<int?> significance = const Value.absent(),
                Value<String?> status = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String> detailUrl = const Value.absent(),
                required DateTime cachedAt,
                Value<int> rowid = const Value.absent(),
              }) => QuakesCompanion.insert(
                id: id,
                place: place,
                occurredAt: occurredAt,
                updatedAt: updatedAt,
                magnitude: magnitude,
                magType: magType,
                latitude: latitude,
                longitude: longitude,
                depthKm: depthKm,
                felt: felt,
                cdi: cdi,
                mmi: mmi,
                alert: alert,
                tsunami: tsunami,
                significance: significance,
                status: status,
                url: url,
                detailUrl: detailUrl,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$QuakesTable, Quake>(table),
                  BaseReferences<_$AppDatabase, $QuakesTable, Quake>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$QuakesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QuakesTable,
      Quake,
      $$QuakesTableFilterComposer,
      $$QuakesTableOrderingComposer,
      $$QuakesTableAnnotationComposer,
      $$QuakesTableCreateCompanionBuilder,
      $$QuakesTableUpdateCompanionBuilder,
      (Quake, BaseReferences<_$AppDatabase, $QuakesTable, Quake>),
      Quake,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsRowsTableCreateCompanionBuilder =
    AppSettingsRowsCompanion Function({
      Value<int> id,
      Value<bool> alertsEnabled,
      Value<double> alertMinMagnitude,
      Value<int> pollIntervalMinutes,
      Value<int> themeMode,
      Value<DateTime?> lastNotifiedAt,
    });
typedef $$AppSettingsRowsTableUpdateCompanionBuilder =
    AppSettingsRowsCompanion Function({
      Value<int> id,
      Value<bool> alertsEnabled,
      Value<double> alertMinMagnitude,
      Value<int> pollIntervalMinutes,
      Value<int> themeMode,
      Value<DateTime?> lastNotifiedAt,
    });

class $$AppSettingsRowsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsRowsTable> {
  $$AppSettingsRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get alertsEnabled => $composableBuilder(
    column: $table.alertsEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get alertMinMagnitude => $composableBuilder(
    column: $table.alertMinMagnitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pollIntervalMinutes => $composableBuilder(
    column: $table.pollIntervalMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastNotifiedAt => $composableBuilder(
    column: $table.lastNotifiedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsRowsTable> {
  $$AppSettingsRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get alertsEnabled => $composableBuilder(
    column: $table.alertsEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get alertMinMagnitude => $composableBuilder(
    column: $table.alertMinMagnitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pollIntervalMinutes => $composableBuilder(
    column: $table.pollIntervalMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastNotifiedAt => $composableBuilder(
    column: $table.lastNotifiedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsRowsTable> {
  $$AppSettingsRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get alertsEnabled => $composableBuilder(
    column: $table.alertsEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<double> get alertMinMagnitude => $composableBuilder(
    column: $table.alertMinMagnitude,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pollIntervalMinutes => $composableBuilder(
    column: $table.pollIntervalMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<DateTime> get lastNotifiedAt => $composableBuilder(
    column: $table.lastNotifiedAt,
    builder: (column) => column,
  );
}

class $$AppSettingsRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsRowsTable,
          AppSettingsRow,
          $$AppSettingsRowsTableFilterComposer,
          $$AppSettingsRowsTableOrderingComposer,
          $$AppSettingsRowsTableAnnotationComposer,
          $$AppSettingsRowsTableCreateCompanionBuilder,
          $$AppSettingsRowsTableUpdateCompanionBuilder,
          (
            AppSettingsRow,
            BaseReferences<
              _$AppDatabase,
              $AppSettingsRowsTable,
              AppSettingsRow
            >,
          ),
          AppSettingsRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsRowsTableTableManager(
    _$AppDatabase db,
    $AppSettingsRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> alertsEnabled = const Value.absent(),
                Value<double> alertMinMagnitude = const Value.absent(),
                Value<int> pollIntervalMinutes = const Value.absent(),
                Value<int> themeMode = const Value.absent(),
                Value<DateTime?> lastNotifiedAt = const Value.absent(),
              }) => AppSettingsRowsCompanion(
                id: id,
                alertsEnabled: alertsEnabled,
                alertMinMagnitude: alertMinMagnitude,
                pollIntervalMinutes: pollIntervalMinutes,
                themeMode: themeMode,
                lastNotifiedAt: lastNotifiedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> alertsEnabled = const Value.absent(),
                Value<double> alertMinMagnitude = const Value.absent(),
                Value<int> pollIntervalMinutes = const Value.absent(),
                Value<int> themeMode = const Value.absent(),
                Value<DateTime?> lastNotifiedAt = const Value.absent(),
              }) => AppSettingsRowsCompanion.insert(
                id: id,
                alertsEnabled: alertsEnabled,
                alertMinMagnitude: alertMinMagnitude,
                pollIntervalMinutes: pollIntervalMinutes,
                themeMode: themeMode,
                lastNotifiedAt: lastNotifiedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsRowsTable, AppSettingsRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppSettingsRowsTable,
                    AppSettingsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsRowsTable,
      AppSettingsRow,
      $$AppSettingsRowsTableFilterComposer,
      $$AppSettingsRowsTableOrderingComposer,
      $$AppSettingsRowsTableAnnotationComposer,
      $$AppSettingsRowsTableCreateCompanionBuilder,
      $$AppSettingsRowsTableUpdateCompanionBuilder,
      (
        AppSettingsRow,
        BaseReferences<_$AppDatabase, $AppSettingsRowsTable, AppSettingsRow>,
      ),
      AppSettingsRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$QuakesTableTableManager get quakes =>
      $$QuakesTableTableManager(_db, _db.quakes);
  $$AppSettingsRowsTableTableManager get appSettingsRows =>
      $$AppSettingsRowsTableTableManager(_db, _db.appSettingsRows);
}
