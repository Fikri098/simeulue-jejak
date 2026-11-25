// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ProfilesTable extends Profiles with TableInfo<$ProfilesTable, Profile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pinHashMeta = const VerificationMeta(
    'pinHash',
  );
  @override
  late final GeneratedColumn<String> pinHash = GeneratedColumn<String>(
    'pin_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pinSaltMeta = const VerificationMeta(
    'pinSalt',
  );
  @override
  late final GeneratedColumn<String> pinSalt = GeneratedColumn<String>(
    'pin_salt',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    displayName,
    pinHash,
    pinSalt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<Profile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('pin_hash')) {
      context.handle(
        _pinHashMeta,
        pinHash.isAcceptableOrUnknown(data['pin_hash']!, _pinHashMeta),
      );
    }
    if (data.containsKey('pin_salt')) {
      context.handle(
        _pinSaltMeta,
        pinSalt.isAcceptableOrUnknown(data['pin_salt']!, _pinSaltMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Profile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Profile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      pinHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pin_hash'],
      ),
      pinSalt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pin_salt'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ProfilesTable createAlias(String alias) {
    return $ProfilesTable(attachedDatabase, alias);
  }
}

class Profile extends DataClass implements Insertable<Profile> {
  final String id;
  final String displayName;
  final String? pinHash;
  final String? pinSalt;
  final DateTime createdAt;
  const Profile({
    required this.id,
    required this.displayName,
    this.pinHash,
    this.pinSalt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['display_name'] = Variable<String>(displayName);
    if (!nullToAbsent || pinHash != null) {
      map['pin_hash'] = Variable<String>(pinHash);
    }
    if (!nullToAbsent || pinSalt != null) {
      map['pin_salt'] = Variable<String>(pinSalt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ProfilesCompanion toCompanion(bool nullToAbsent) {
    return ProfilesCompanion(
      id: Value(id),
      displayName: Value(displayName),
      pinHash: pinHash == null && nullToAbsent
          ? const Value.absent()
          : Value(pinHash),
      pinSalt: pinSalt == null && nullToAbsent
          ? const Value.absent()
          : Value(pinSalt),
      createdAt: Value(createdAt),
    );
  }

  factory Profile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Profile(
      id: serializer.fromJson<String>(json['id']),
      displayName: serializer.fromJson<String>(json['displayName']),
      pinHash: serializer.fromJson<String?>(json['pinHash']),
      pinSalt: serializer.fromJson<String?>(json['pinSalt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'displayName': serializer.toJson<String>(displayName),
      'pinHash': serializer.toJson<String?>(pinHash),
      'pinSalt': serializer.toJson<String?>(pinSalt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Profile copyWith({
    String? id,
    String? displayName,
    Value<String?> pinHash = const Value.absent(),
    Value<String?> pinSalt = const Value.absent(),
    DateTime? createdAt,
  }) => Profile(
    id: id ?? this.id,
    displayName: displayName ?? this.displayName,
    pinHash: pinHash.present ? pinHash.value : this.pinHash,
    pinSalt: pinSalt.present ? pinSalt.value : this.pinSalt,
    createdAt: createdAt ?? this.createdAt,
  );
  Profile copyWithCompanion(ProfilesCompanion data) {
    return Profile(
      id: data.id.present ? data.id.value : this.id,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      pinHash: data.pinHash.present ? data.pinHash.value : this.pinHash,
      pinSalt: data.pinSalt.present ? data.pinSalt.value : this.pinSalt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Profile(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('pinHash: $pinHash, ')
          ..write('pinSalt: $pinSalt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, displayName, pinHash, pinSalt, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Profile &&
          other.id == this.id &&
          other.displayName == this.displayName &&
          other.pinHash == this.pinHash &&
          other.pinSalt == this.pinSalt &&
          other.createdAt == this.createdAt);
}

class ProfilesCompanion extends UpdateCompanion<Profile> {
  final Value<String> id;
  final Value<String> displayName;
  final Value<String?> pinHash;
  final Value<String?> pinSalt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ProfilesCompanion({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    this.pinHash = const Value.absent(),
    this.pinSalt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProfilesCompanion.insert({
    required String id,
    required String displayName,
    this.pinHash = const Value.absent(),
    this.pinSalt = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       displayName = Value(displayName),
       createdAt = Value(createdAt);
  static Insertable<Profile> custom({
    Expression<String>? id,
    Expression<String>? displayName,
    Expression<String>? pinHash,
    Expression<String>? pinSalt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (displayName != null) 'display_name': displayName,
      if (pinHash != null) 'pin_hash': pinHash,
      if (pinSalt != null) 'pin_salt': pinSalt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProfilesCompanion copyWith({
    Value<String>? id,
    Value<String>? displayName,
    Value<String?>? pinHash,
    Value<String?>? pinSalt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ProfilesCompanion(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      pinHash: pinHash ?? this.pinHash,
      pinSalt: pinSalt ?? this.pinSalt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (pinHash.present) {
      map['pin_hash'] = Variable<String>(pinHash.value);
    }
    if (pinSalt.present) {
      map['pin_salt'] = Variable<String>(pinSalt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfilesCompanion(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('pinHash: $pinHash, ')
          ..write('pinSalt: $pinSalt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PreferencesTable extends Preferences
    with TableInfo<$PreferencesTable, Preference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _interestsJsonMeta = const VerificationMeta(
    'interestsJson',
  );
  @override
  late final GeneratedColumn<String> interestsJson = GeneratedColumn<String>(
    'interests_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _availableMinutesPerDayMeta =
      const VerificationMeta('availableMinutesPerDay');
  @override
  late final GeneratedColumn<int> availableMinutesPerDay = GeneratedColumn<int>(
    'available_minutes_per_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(480),
  );
  static const VerificationMeta _transportModeMeta = const VerificationMeta(
    'transportMode',
  );
  @override
  late final GeneratedColumn<String> transportMode = GeneratedColumn<String>(
    'transport_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('motor'),
  );
  static const VerificationMeta _needsAccessibilityMeta =
      const VerificationMeta('needsAccessibility');
  @override
  late final GeneratedColumn<bool> needsAccessibility = GeneratedColumn<bool>(
    'needs_accessibility',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("needs_accessibility" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _startLatitudeMeta = const VerificationMeta(
    'startLatitude',
  );
  @override
  late final GeneratedColumn<double> startLatitude = GeneratedColumn<double>(
    'start_latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _startLongitudeMeta = const VerificationMeta(
    'startLongitude',
  );
  @override
  late final GeneratedColumn<double> startLongitude = GeneratedColumn<double>(
    'start_longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _activeStartMinuteMeta = const VerificationMeta(
    'activeStartMinute',
  );
  @override
  late final GeneratedColumn<int> activeStartMinute = GeneratedColumn<int>(
    'active_start_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(480),
  );
  static const VerificationMeta _activeEndMinuteMeta = const VerificationMeta(
    'activeEndMinute',
  );
  @override
  late final GeneratedColumn<int> activeEndMinute = GeneratedColumn<int>(
    'active_end_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1020),
  );
  static const VerificationMeta _fontScaleMeta = const VerificationMeta(
    'fontScale',
  );
  @override
  late final GeneratedColumn<double> fontScale = GeneratedColumn<double>(
    'font_scale',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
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
  @override
  List<GeneratedColumn> get $columns => [
    profileId,
    interestsJson,
    availableMinutesPerDay,
    transportMode,
    needsAccessibility,
    startLatitude,
    startLongitude,
    activeStartMinute,
    activeEndMinute,
    fontScale,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<Preference> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('interests_json')) {
      context.handle(
        _interestsJsonMeta,
        interestsJson.isAcceptableOrUnknown(
          data['interests_json']!,
          _interestsJsonMeta,
        ),
      );
    }
    if (data.containsKey('available_minutes_per_day')) {
      context.handle(
        _availableMinutesPerDayMeta,
        availableMinutesPerDay.isAcceptableOrUnknown(
          data['available_minutes_per_day']!,
          _availableMinutesPerDayMeta,
        ),
      );
    }
    if (data.containsKey('transport_mode')) {
      context.handle(
        _transportModeMeta,
        transportMode.isAcceptableOrUnknown(
          data['transport_mode']!,
          _transportModeMeta,
        ),
      );
    }
    if (data.containsKey('needs_accessibility')) {
      context.handle(
        _needsAccessibilityMeta,
        needsAccessibility.isAcceptableOrUnknown(
          data['needs_accessibility']!,
          _needsAccessibilityMeta,
        ),
      );
    }
    if (data.containsKey('start_latitude')) {
      context.handle(
        _startLatitudeMeta,
        startLatitude.isAcceptableOrUnknown(
          data['start_latitude']!,
          _startLatitudeMeta,
        ),
      );
    }
    if (data.containsKey('start_longitude')) {
      context.handle(
        _startLongitudeMeta,
        startLongitude.isAcceptableOrUnknown(
          data['start_longitude']!,
          _startLongitudeMeta,
        ),
      );
    }
    if (data.containsKey('active_start_minute')) {
      context.handle(
        _activeStartMinuteMeta,
        activeStartMinute.isAcceptableOrUnknown(
          data['active_start_minute']!,
          _activeStartMinuteMeta,
        ),
      );
    }
    if (data.containsKey('active_end_minute')) {
      context.handle(
        _activeEndMinuteMeta,
        activeEndMinute.isAcceptableOrUnknown(
          data['active_end_minute']!,
          _activeEndMinuteMeta,
        ),
      );
    }
    if (data.containsKey('font_scale')) {
      context.handle(
        _fontScaleMeta,
        fontScale.isAcceptableOrUnknown(data['font_scale']!, _fontScaleMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {profileId};
  @override
  Preference map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Preference(
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      interestsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}interests_json'],
      )!,
      availableMinutesPerDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}available_minutes_per_day'],
      )!,
      transportMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transport_mode'],
      )!,
      needsAccessibility: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}needs_accessibility'],
      )!,
      startLatitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}start_latitude'],
      )!,
      startLongitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}start_longitude'],
      )!,
      activeStartMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}active_start_minute'],
      )!,
      activeEndMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}active_end_minute'],
      )!,
      fontScale: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}font_scale'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PreferencesTable createAlias(String alias) {
    return $PreferencesTable(attachedDatabase, alias);
  }
}

class Preference extends DataClass implements Insertable<Preference> {
  final String profileId;
  final String interestsJson;
  final int availableMinutesPerDay;
  final String transportMode;
  final bool needsAccessibility;
  final double startLatitude;
  final double startLongitude;
  final int activeStartMinute;
  final int activeEndMinute;
  final double fontScale;
  final DateTime updatedAt;
  const Preference({
    required this.profileId,
    required this.interestsJson,
    required this.availableMinutesPerDay,
    required this.transportMode,
    required this.needsAccessibility,
    required this.startLatitude,
    required this.startLongitude,
    required this.activeStartMinute,
    required this.activeEndMinute,
    required this.fontScale,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['profile_id'] = Variable<String>(profileId);
    map['interests_json'] = Variable<String>(interestsJson);
    map['available_minutes_per_day'] = Variable<int>(availableMinutesPerDay);
    map['transport_mode'] = Variable<String>(transportMode);
    map['needs_accessibility'] = Variable<bool>(needsAccessibility);
    map['start_latitude'] = Variable<double>(startLatitude);
    map['start_longitude'] = Variable<double>(startLongitude);
    map['active_start_minute'] = Variable<int>(activeStartMinute);
    map['active_end_minute'] = Variable<int>(activeEndMinute);
    map['font_scale'] = Variable<double>(fontScale);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PreferencesCompanion toCompanion(bool nullToAbsent) {
    return PreferencesCompanion(
      profileId: Value(profileId),
      interestsJson: Value(interestsJson),
      availableMinutesPerDay: Value(availableMinutesPerDay),
      transportMode: Value(transportMode),
      needsAccessibility: Value(needsAccessibility),
      startLatitude: Value(startLatitude),
      startLongitude: Value(startLongitude),
      activeStartMinute: Value(activeStartMinute),
      activeEndMinute: Value(activeEndMinute),
      fontScale: Value(fontScale),
      updatedAt: Value(updatedAt),
    );
  }

  factory Preference.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Preference(
      profileId: serializer.fromJson<String>(json['profileId']),
      interestsJson: serializer.fromJson<String>(json['interestsJson']),
      availableMinutesPerDay: serializer.fromJson<int>(
        json['availableMinutesPerDay'],
      ),
      transportMode: serializer.fromJson<String>(json['transportMode']),
      needsAccessibility: serializer.fromJson<bool>(json['needsAccessibility']),
      startLatitude: serializer.fromJson<double>(json['startLatitude']),
      startLongitude: serializer.fromJson<double>(json['startLongitude']),
      activeStartMinute: serializer.fromJson<int>(json['activeStartMinute']),
      activeEndMinute: serializer.fromJson<int>(json['activeEndMinute']),
      fontScale: serializer.fromJson<double>(json['fontScale']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'profileId': serializer.toJson<String>(profileId),
      'interestsJson': serializer.toJson<String>(interestsJson),
      'availableMinutesPerDay': serializer.toJson<int>(availableMinutesPerDay),
      'transportMode': serializer.toJson<String>(transportMode),
      'needsAccessibility': serializer.toJson<bool>(needsAccessibility),
      'startLatitude': serializer.toJson<double>(startLatitude),
      'startLongitude': serializer.toJson<double>(startLongitude),
      'activeStartMinute': serializer.toJson<int>(activeStartMinute),
      'activeEndMinute': serializer.toJson<int>(activeEndMinute),
      'fontScale': serializer.toJson<double>(fontScale),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Preference copyWith({
    String? profileId,
    String? interestsJson,
    int? availableMinutesPerDay,
    String? transportMode,
    bool? needsAccessibility,
    double? startLatitude,
    double? startLongitude,
    int? activeStartMinute,
    int? activeEndMinute,
    double? fontScale,
    DateTime? updatedAt,
  }) => Preference(
    profileId: profileId ?? this.profileId,
    interestsJson: interestsJson ?? this.interestsJson,
    availableMinutesPerDay:
        availableMinutesPerDay ?? this.availableMinutesPerDay,
    transportMode: transportMode ?? this.transportMode,
    needsAccessibility: needsAccessibility ?? this.needsAccessibility,
    startLatitude: startLatitude ?? this.startLatitude,
    startLongitude: startLongitude ?? this.startLongitude,
    activeStartMinute: activeStartMinute ?? this.activeStartMinute,
    activeEndMinute: activeEndMinute ?? this.activeEndMinute,
    fontScale: fontScale ?? this.fontScale,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Preference copyWithCompanion(PreferencesCompanion data) {
    return Preference(
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      interestsJson: data.interestsJson.present
          ? data.interestsJson.value
          : this.interestsJson,
      availableMinutesPerDay: data.availableMinutesPerDay.present
          ? data.availableMinutesPerDay.value
          : this.availableMinutesPerDay,
      transportMode: data.transportMode.present
          ? data.transportMode.value
          : this.transportMode,
      needsAccessibility: data.needsAccessibility.present
          ? data.needsAccessibility.value
          : this.needsAccessibility,
      startLatitude: data.startLatitude.present
          ? data.startLatitude.value
          : this.startLatitude,
      startLongitude: data.startLongitude.present
          ? data.startLongitude.value
          : this.startLongitude,
      activeStartMinute: data.activeStartMinute.present
          ? data.activeStartMinute.value
          : this.activeStartMinute,
      activeEndMinute: data.activeEndMinute.present
          ? data.activeEndMinute.value
          : this.activeEndMinute,
      fontScale: data.fontScale.present ? data.fontScale.value : this.fontScale,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Preference(')
          ..write('profileId: $profileId, ')
          ..write('interestsJson: $interestsJson, ')
          ..write('availableMinutesPerDay: $availableMinutesPerDay, ')
          ..write('transportMode: $transportMode, ')
          ..write('needsAccessibility: $needsAccessibility, ')
          ..write('startLatitude: $startLatitude, ')
          ..write('startLongitude: $startLongitude, ')
          ..write('activeStartMinute: $activeStartMinute, ')
          ..write('activeEndMinute: $activeEndMinute, ')
          ..write('fontScale: $fontScale, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    profileId,
    interestsJson,
    availableMinutesPerDay,
    transportMode,
    needsAccessibility,
    startLatitude,
    startLongitude,
    activeStartMinute,
    activeEndMinute,
    fontScale,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Preference &&
          other.profileId == this.profileId &&
          other.interestsJson == this.interestsJson &&
          other.availableMinutesPerDay == this.availableMinutesPerDay &&
          other.transportMode == this.transportMode &&
          other.needsAccessibility == this.needsAccessibility &&
          other.startLatitude == this.startLatitude &&
          other.startLongitude == this.startLongitude &&
          other.activeStartMinute == this.activeStartMinute &&
          other.activeEndMinute == this.activeEndMinute &&
          other.fontScale == this.fontScale &&
          other.updatedAt == this.updatedAt);
}

class PreferencesCompanion extends UpdateCompanion<Preference> {
  final Value<String> profileId;
  final Value<String> interestsJson;
  final Value<int> availableMinutesPerDay;
  final Value<String> transportMode;
  final Value<bool> needsAccessibility;
  final Value<double> startLatitude;
  final Value<double> startLongitude;
  final Value<int> activeStartMinute;
  final Value<int> activeEndMinute;
  final Value<double> fontScale;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const PreferencesCompanion({
    this.profileId = const Value.absent(),
    this.interestsJson = const Value.absent(),
    this.availableMinutesPerDay = const Value.absent(),
    this.transportMode = const Value.absent(),
    this.needsAccessibility = const Value.absent(),
    this.startLatitude = const Value.absent(),
    this.startLongitude = const Value.absent(),
    this.activeStartMinute = const Value.absent(),
    this.activeEndMinute = const Value.absent(),
    this.fontScale = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PreferencesCompanion.insert({
    required String profileId,
    this.interestsJson = const Value.absent(),
    this.availableMinutesPerDay = const Value.absent(),
    this.transportMode = const Value.absent(),
    this.needsAccessibility = const Value.absent(),
    this.startLatitude = const Value.absent(),
    this.startLongitude = const Value.absent(),
    this.activeStartMinute = const Value.absent(),
    this.activeEndMinute = const Value.absent(),
    this.fontScale = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : profileId = Value(profileId),
       updatedAt = Value(updatedAt);
  static Insertable<Preference> custom({
    Expression<String>? profileId,
    Expression<String>? interestsJson,
    Expression<int>? availableMinutesPerDay,
    Expression<String>? transportMode,
    Expression<bool>? needsAccessibility,
    Expression<double>? startLatitude,
    Expression<double>? startLongitude,
    Expression<int>? activeStartMinute,
    Expression<int>? activeEndMinute,
    Expression<double>? fontScale,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (profileId != null) 'profile_id': profileId,
      if (interestsJson != null) 'interests_json': interestsJson,
      if (availableMinutesPerDay != null)
        'available_minutes_per_day': availableMinutesPerDay,
      if (transportMode != null) 'transport_mode': transportMode,
      if (needsAccessibility != null) 'needs_accessibility': needsAccessibility,
      if (startLatitude != null) 'start_latitude': startLatitude,
      if (startLongitude != null) 'start_longitude': startLongitude,
      if (activeStartMinute != null) 'active_start_minute': activeStartMinute,
      if (activeEndMinute != null) 'active_end_minute': activeEndMinute,
      if (fontScale != null) 'font_scale': fontScale,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PreferencesCompanion copyWith({
    Value<String>? profileId,
    Value<String>? interestsJson,
    Value<int>? availableMinutesPerDay,
    Value<String>? transportMode,
    Value<bool>? needsAccessibility,
    Value<double>? startLatitude,
    Value<double>? startLongitude,
    Value<int>? activeStartMinute,
    Value<int>? activeEndMinute,
    Value<double>? fontScale,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return PreferencesCompanion(
      profileId: profileId ?? this.profileId,
      interestsJson: interestsJson ?? this.interestsJson,
      availableMinutesPerDay:
          availableMinutesPerDay ?? this.availableMinutesPerDay,
      transportMode: transportMode ?? this.transportMode,
      needsAccessibility: needsAccessibility ?? this.needsAccessibility,
      startLatitude: startLatitude ?? this.startLatitude,
      startLongitude: startLongitude ?? this.startLongitude,
      activeStartMinute: activeStartMinute ?? this.activeStartMinute,
      activeEndMinute: activeEndMinute ?? this.activeEndMinute,
      fontScale: fontScale ?? this.fontScale,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (interestsJson.present) {
      map['interests_json'] = Variable<String>(interestsJson.value);
    }
    if (availableMinutesPerDay.present) {
      map['available_minutes_per_day'] = Variable<int>(
        availableMinutesPerDay.value,
      );
    }
    if (transportMode.present) {
      map['transport_mode'] = Variable<String>(transportMode.value);
    }
    if (needsAccessibility.present) {
      map['needs_accessibility'] = Variable<bool>(needsAccessibility.value);
    }
    if (startLatitude.present) {
      map['start_latitude'] = Variable<double>(startLatitude.value);
    }
    if (startLongitude.present) {
      map['start_longitude'] = Variable<double>(startLongitude.value);
    }
    if (activeStartMinute.present) {
      map['active_start_minute'] = Variable<int>(activeStartMinute.value);
    }
    if (activeEndMinute.present) {
      map['active_end_minute'] = Variable<int>(activeEndMinute.value);
    }
    if (fontScale.present) {
      map['font_scale'] = Variable<double>(fontScale.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PreferencesCompanion(')
          ..write('profileId: $profileId, ')
          ..write('interestsJson: $interestsJson, ')
          ..write('availableMinutesPerDay: $availableMinutesPerDay, ')
          ..write('transportMode: $transportMode, ')
          ..write('needsAccessibility: $needsAccessibility, ')
          ..write('startLatitude: $startLatitude, ')
          ..write('startLongitude: $startLongitude, ')
          ..write('activeStartMinute: $activeStartMinute, ')
          ..write('activeEndMinute: $activeEndMinute, ')
          ..write('fontScale: $fontScale, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DestinationsTable extends Destinations
    with TableInfo<$DestinationsTable, Destination> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DestinationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  @override
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
    'slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _openingHoursJsonMeta = const VerificationMeta(
    'openingHoursJson',
  );
  @override
  late final GeneratedColumn<String> openingHoursJson = GeneratedColumn<String>(
    'opening_hours_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceRangeMeta = const VerificationMeta(
    'priceRange',
  );
  @override
  late final GeneratedColumn<String> priceRange = GeneratedColumn<String>(
    'price_range',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contactMeta = const VerificationMeta(
    'contact',
  );
  @override
  late final GeneratedColumn<String> contact = GeneratedColumn<String>(
    'contact',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accessStatusMeta = const VerificationMeta(
    'accessStatus',
  );
  @override
  late final GeneratedColumn<String> accessStatus = GeneratedColumn<String>(
    'access_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('terbuka'),
  );
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  @override
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceNoteMeta = const VerificationMeta(
    'sourceNote',
  );
  @override
  late final GeneratedColumn<String> sourceNote = GeneratedColumn<String>(
    'source_note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _verifiedAtMeta = const VerificationMeta(
    'verifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> verifiedAt = GeneratedColumn<DateTime>(
    'verified_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _typicalVisitMinutesMeta =
      const VerificationMeta('typicalVisitMinutes');
  @override
  late final GeneratedColumn<int> typicalVisitMinutes = GeneratedColumn<int>(
    'typical_visit_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(60),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    slug,
    name,
    description,
    category,
    latitude,
    longitude,
    openingHoursJson,
    priceRange,
    contact,
    accessStatus,
    sourceUrl,
    sourceNote,
    verifiedAt,
    typicalVisitMinutes,
    version,
    isActive,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'destinations';
  @override
  VerificationContext validateIntegrity(
    Insertable<Destination> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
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
    if (data.containsKey('opening_hours_json')) {
      context.handle(
        _openingHoursJsonMeta,
        openingHoursJson.isAcceptableOrUnknown(
          data['opening_hours_json']!,
          _openingHoursJsonMeta,
        ),
      );
    }
    if (data.containsKey('price_range')) {
      context.handle(
        _priceRangeMeta,
        priceRange.isAcceptableOrUnknown(data['price_range']!, _priceRangeMeta),
      );
    }
    if (data.containsKey('contact')) {
      context.handle(
        _contactMeta,
        contact.isAcceptableOrUnknown(data['contact']!, _contactMeta),
      );
    }
    if (data.containsKey('access_status')) {
      context.handle(
        _accessStatusMeta,
        accessStatus.isAcceptableOrUnknown(
          data['access_status']!,
          _accessStatusMeta,
        ),
      );
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    }
    if (data.containsKey('source_note')) {
      context.handle(
        _sourceNoteMeta,
        sourceNote.isAcceptableOrUnknown(data['source_note']!, _sourceNoteMeta),
      );
    }
    if (data.containsKey('verified_at')) {
      context.handle(
        _verifiedAtMeta,
        verifiedAt.isAcceptableOrUnknown(data['verified_at']!, _verifiedAtMeta),
      );
    }
    if (data.containsKey('typical_visit_minutes')) {
      context.handle(
        _typicalVisitMinutesMeta,
        typicalVisitMinutes.isAcceptableOrUnknown(
          data['typical_visit_minutes']!,
          _typicalVisitMinutesMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Destination map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Destination(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      openingHoursJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opening_hours_json'],
      ),
      priceRange: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}price_range'],
      ),
      contact: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contact'],
      ),
      accessStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}access_status'],
      )!,
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      ),
      sourceNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_note'],
      ),
      verifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}verified_at'],
      ),
      typicalVisitMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}typical_visit_minutes'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DestinationsTable createAlias(String alias) {
    return $DestinationsTable(attachedDatabase, alias);
  }
}

class Destination extends DataClass implements Insertable<Destination> {
  final String id;
  final String slug;
  final String name;
  final String description;
  final String category;
  final double latitude;
  final double longitude;
  final String? openingHoursJson;
  final String? priceRange;
  final String? contact;
  final String accessStatus;
  final String? sourceUrl;
  final String? sourceNote;
  final DateTime? verifiedAt;
  final int typicalVisitMinutes;
  final int version;
  final bool isActive;
  final DateTime updatedAt;
  const Destination({
    required this.id,
    required this.slug,
    required this.name,
    required this.description,
    required this.category,
    required this.latitude,
    required this.longitude,
    this.openingHoursJson,
    this.priceRange,
    this.contact,
    required this.accessStatus,
    this.sourceUrl,
    this.sourceNote,
    this.verifiedAt,
    required this.typicalVisitMinutes,
    required this.version,
    required this.isActive,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['slug'] = Variable<String>(slug);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    map['category'] = Variable<String>(category);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    if (!nullToAbsent || openingHoursJson != null) {
      map['opening_hours_json'] = Variable<String>(openingHoursJson);
    }
    if (!nullToAbsent || priceRange != null) {
      map['price_range'] = Variable<String>(priceRange);
    }
    if (!nullToAbsent || contact != null) {
      map['contact'] = Variable<String>(contact);
    }
    map['access_status'] = Variable<String>(accessStatus);
    if (!nullToAbsent || sourceUrl != null) {
      map['source_url'] = Variable<String>(sourceUrl);
    }
    if (!nullToAbsent || sourceNote != null) {
      map['source_note'] = Variable<String>(sourceNote);
    }
    if (!nullToAbsent || verifiedAt != null) {
      map['verified_at'] = Variable<DateTime>(verifiedAt);
    }
    map['typical_visit_minutes'] = Variable<int>(typicalVisitMinutes);
    map['version'] = Variable<int>(version);
    map['is_active'] = Variable<bool>(isActive);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  DestinationsCompanion toCompanion(bool nullToAbsent) {
    return DestinationsCompanion(
      id: Value(id),
      slug: Value(slug),
      name: Value(name),
      description: Value(description),
      category: Value(category),
      latitude: Value(latitude),
      longitude: Value(longitude),
      openingHoursJson: openingHoursJson == null && nullToAbsent
          ? const Value.absent()
          : Value(openingHoursJson),
      priceRange: priceRange == null && nullToAbsent
          ? const Value.absent()
          : Value(priceRange),
      contact: contact == null && nullToAbsent
          ? const Value.absent()
          : Value(contact),
      accessStatus: Value(accessStatus),
      sourceUrl: sourceUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceUrl),
      sourceNote: sourceNote == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceNote),
      verifiedAt: verifiedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(verifiedAt),
      typicalVisitMinutes: Value(typicalVisitMinutes),
      version: Value(version),
      isActive: Value(isActive),
      updatedAt: Value(updatedAt),
    );
  }

  factory Destination.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Destination(
      id: serializer.fromJson<String>(json['id']),
      slug: serializer.fromJson<String>(json['slug']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      category: serializer.fromJson<String>(json['category']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      openingHoursJson: serializer.fromJson<String?>(json['openingHoursJson']),
      priceRange: serializer.fromJson<String?>(json['priceRange']),
      contact: serializer.fromJson<String?>(json['contact']),
      accessStatus: serializer.fromJson<String>(json['accessStatus']),
      sourceUrl: serializer.fromJson<String?>(json['sourceUrl']),
      sourceNote: serializer.fromJson<String?>(json['sourceNote']),
      verifiedAt: serializer.fromJson<DateTime?>(json['verifiedAt']),
      typicalVisitMinutes: serializer.fromJson<int>(
        json['typicalVisitMinutes'],
      ),
      version: serializer.fromJson<int>(json['version']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'slug': serializer.toJson<String>(slug),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'category': serializer.toJson<String>(category),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'openingHoursJson': serializer.toJson<String?>(openingHoursJson),
      'priceRange': serializer.toJson<String?>(priceRange),
      'contact': serializer.toJson<String?>(contact),
      'accessStatus': serializer.toJson<String>(accessStatus),
      'sourceUrl': serializer.toJson<String?>(sourceUrl),
      'sourceNote': serializer.toJson<String?>(sourceNote),
      'verifiedAt': serializer.toJson<DateTime?>(verifiedAt),
      'typicalVisitMinutes': serializer.toJson<int>(typicalVisitMinutes),
      'version': serializer.toJson<int>(version),
      'isActive': serializer.toJson<bool>(isActive),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Destination copyWith({
    String? id,
    String? slug,
    String? name,
    String? description,
    String? category,
    double? latitude,
    double? longitude,
    Value<String?> openingHoursJson = const Value.absent(),
    Value<String?> priceRange = const Value.absent(),
    Value<String?> contact = const Value.absent(),
    String? accessStatus,
    Value<String?> sourceUrl = const Value.absent(),
    Value<String?> sourceNote = const Value.absent(),
    Value<DateTime?> verifiedAt = const Value.absent(),
    int? typicalVisitMinutes,
    int? version,
    bool? isActive,
    DateTime? updatedAt,
  }) => Destination(
    id: id ?? this.id,
    slug: slug ?? this.slug,
    name: name ?? this.name,
    description: description ?? this.description,
    category: category ?? this.category,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    openingHoursJson: openingHoursJson.present
        ? openingHoursJson.value
        : this.openingHoursJson,
    priceRange: priceRange.present ? priceRange.value : this.priceRange,
    contact: contact.present ? contact.value : this.contact,
    accessStatus: accessStatus ?? this.accessStatus,
    sourceUrl: sourceUrl.present ? sourceUrl.value : this.sourceUrl,
    sourceNote: sourceNote.present ? sourceNote.value : this.sourceNote,
    verifiedAt: verifiedAt.present ? verifiedAt.value : this.verifiedAt,
    typicalVisitMinutes: typicalVisitMinutes ?? this.typicalVisitMinutes,
    version: version ?? this.version,
    isActive: isActive ?? this.isActive,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Destination copyWithCompanion(DestinationsCompanion data) {
    return Destination(
      id: data.id.present ? data.id.value : this.id,
      slug: data.slug.present ? data.slug.value : this.slug,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      category: data.category.present ? data.category.value : this.category,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      openingHoursJson: data.openingHoursJson.present
          ? data.openingHoursJson.value
          : this.openingHoursJson,
      priceRange: data.priceRange.present
          ? data.priceRange.value
          : this.priceRange,
      contact: data.contact.present ? data.contact.value : this.contact,
      accessStatus: data.accessStatus.present
          ? data.accessStatus.value
          : this.accessStatus,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      sourceNote: data.sourceNote.present
          ? data.sourceNote.value
          : this.sourceNote,
      verifiedAt: data.verifiedAt.present
          ? data.verifiedAt.value
          : this.verifiedAt,
      typicalVisitMinutes: data.typicalVisitMinutes.present
          ? data.typicalVisitMinutes.value
          : this.typicalVisitMinutes,
      version: data.version.present ? data.version.value : this.version,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Destination(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('openingHoursJson: $openingHoursJson, ')
          ..write('priceRange: $priceRange, ')
          ..write('contact: $contact, ')
          ..write('accessStatus: $accessStatus, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('sourceNote: $sourceNote, ')
          ..write('verifiedAt: $verifiedAt, ')
          ..write('typicalVisitMinutes: $typicalVisitMinutes, ')
          ..write('version: $version, ')
          ..write('isActive: $isActive, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    slug,
    name,
    description,
    category,
    latitude,
    longitude,
    openingHoursJson,
    priceRange,
    contact,
    accessStatus,
    sourceUrl,
    sourceNote,
    verifiedAt,
    typicalVisitMinutes,
    version,
    isActive,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Destination &&
          other.id == this.id &&
          other.slug == this.slug &&
          other.name == this.name &&
          other.description == this.description &&
          other.category == this.category &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.openingHoursJson == this.openingHoursJson &&
          other.priceRange == this.priceRange &&
          other.contact == this.contact &&
          other.accessStatus == this.accessStatus &&
          other.sourceUrl == this.sourceUrl &&
          other.sourceNote == this.sourceNote &&
          other.verifiedAt == this.verifiedAt &&
          other.typicalVisitMinutes == this.typicalVisitMinutes &&
          other.version == this.version &&
          other.isActive == this.isActive &&
          other.updatedAt == this.updatedAt);
}

class DestinationsCompanion extends UpdateCompanion<Destination> {
  final Value<String> id;
  final Value<String> slug;
  final Value<String> name;
  final Value<String> description;
  final Value<String> category;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<String?> openingHoursJson;
  final Value<String?> priceRange;
  final Value<String?> contact;
  final Value<String> accessStatus;
  final Value<String?> sourceUrl;
  final Value<String?> sourceNote;
  final Value<DateTime?> verifiedAt;
  final Value<int> typicalVisitMinutes;
  final Value<int> version;
  final Value<bool> isActive;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const DestinationsCompanion({
    this.id = const Value.absent(),
    this.slug = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.category = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.openingHoursJson = const Value.absent(),
    this.priceRange = const Value.absent(),
    this.contact = const Value.absent(),
    this.accessStatus = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.sourceNote = const Value.absent(),
    this.verifiedAt = const Value.absent(),
    this.typicalVisitMinutes = const Value.absent(),
    this.version = const Value.absent(),
    this.isActive = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DestinationsCompanion.insert({
    required String id,
    required String slug,
    required String name,
    this.description = const Value.absent(),
    required String category,
    required double latitude,
    required double longitude,
    this.openingHoursJson = const Value.absent(),
    this.priceRange = const Value.absent(),
    this.contact = const Value.absent(),
    this.accessStatus = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.sourceNote = const Value.absent(),
    this.verifiedAt = const Value.absent(),
    this.typicalVisitMinutes = const Value.absent(),
    this.version = const Value.absent(),
    this.isActive = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       slug = Value(slug),
       name = Value(name),
       category = Value(category),
       latitude = Value(latitude),
       longitude = Value(longitude),
       updatedAt = Value(updatedAt);
  static Insertable<Destination> custom({
    Expression<String>? id,
    Expression<String>? slug,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? category,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<String>? openingHoursJson,
    Expression<String>? priceRange,
    Expression<String>? contact,
    Expression<String>? accessStatus,
    Expression<String>? sourceUrl,
    Expression<String>? sourceNote,
    Expression<DateTime>? verifiedAt,
    Expression<int>? typicalVisitMinutes,
    Expression<int>? version,
    Expression<bool>? isActive,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (slug != null) 'slug': slug,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (category != null) 'category': category,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (openingHoursJson != null) 'opening_hours_json': openingHoursJson,
      if (priceRange != null) 'price_range': priceRange,
      if (contact != null) 'contact': contact,
      if (accessStatus != null) 'access_status': accessStatus,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (sourceNote != null) 'source_note': sourceNote,
      if (verifiedAt != null) 'verified_at': verifiedAt,
      if (typicalVisitMinutes != null)
        'typical_visit_minutes': typicalVisitMinutes,
      if (version != null) 'version': version,
      if (isActive != null) 'is_active': isActive,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DestinationsCompanion copyWith({
    Value<String>? id,
    Value<String>? slug,
    Value<String>? name,
    Value<String>? description,
    Value<String>? category,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<String?>? openingHoursJson,
    Value<String?>? priceRange,
    Value<String?>? contact,
    Value<String>? accessStatus,
    Value<String?>? sourceUrl,
    Value<String?>? sourceNote,
    Value<DateTime?>? verifiedAt,
    Value<int>? typicalVisitMinutes,
    Value<int>? version,
    Value<bool>? isActive,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return DestinationsCompanion(
      id: id ?? this.id,
      slug: slug ?? this.slug,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      openingHoursJson: openingHoursJson ?? this.openingHoursJson,
      priceRange: priceRange ?? this.priceRange,
      contact: contact ?? this.contact,
      accessStatus: accessStatus ?? this.accessStatus,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      sourceNote: sourceNote ?? this.sourceNote,
      verifiedAt: verifiedAt ?? this.verifiedAt,
      typicalVisitMinutes: typicalVisitMinutes ?? this.typicalVisitMinutes,
      version: version ?? this.version,
      isActive: isActive ?? this.isActive,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (openingHoursJson.present) {
      map['opening_hours_json'] = Variable<String>(openingHoursJson.value);
    }
    if (priceRange.present) {
      map['price_range'] = Variable<String>(priceRange.value);
    }
    if (contact.present) {
      map['contact'] = Variable<String>(contact.value);
    }
    if (accessStatus.present) {
      map['access_status'] = Variable<String>(accessStatus.value);
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (sourceNote.present) {
      map['source_note'] = Variable<String>(sourceNote.value);
    }
    if (verifiedAt.present) {
      map['verified_at'] = Variable<DateTime>(verifiedAt.value);
    }
    if (typicalVisitMinutes.present) {
      map['typical_visit_minutes'] = Variable<int>(typicalVisitMinutes.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DestinationsCompanion(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('openingHoursJson: $openingHoursJson, ')
          ..write('priceRange: $priceRange, ')
          ..write('contact: $contact, ')
          ..write('accessStatus: $accessStatus, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('sourceNote: $sourceNote, ')
          ..write('verifiedAt: $verifiedAt, ')
          ..write('typicalVisitMinutes: $typicalVisitMinutes, ')
          ..write('version: $version, ')
          ..write('isActive: $isActive, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DestinationTagsTable extends DestinationTags
    with TableInfo<$DestinationTagsTable, DestinationTag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DestinationTagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _destinationIdMeta = const VerificationMeta(
    'destinationId',
  );
  @override
  late final GeneratedColumn<String> destinationId = GeneratedColumn<String>(
    'destination_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES destinations (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _tagMeta = const VerificationMeta('tag');
  @override
  late final GeneratedColumn<String> tag = GeneratedColumn<String>(
    'tag',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [destinationId, tag];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'destination_tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<DestinationTag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('destination_id')) {
      context.handle(
        _destinationIdMeta,
        destinationId.isAcceptableOrUnknown(
          data['destination_id']!,
          _destinationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_destinationIdMeta);
    }
    if (data.containsKey('tag')) {
      context.handle(
        _tagMeta,
        tag.isAcceptableOrUnknown(data['tag']!, _tagMeta),
      );
    } else if (isInserting) {
      context.missing(_tagMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {destinationId, tag};
  @override
  DestinationTag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DestinationTag(
      destinationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}destination_id'],
      )!,
      tag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag'],
      )!,
    );
  }

  @override
  $DestinationTagsTable createAlias(String alias) {
    return $DestinationTagsTable(attachedDatabase, alias);
  }
}

class DestinationTag extends DataClass implements Insertable<DestinationTag> {
  final String destinationId;
  final String tag;
  const DestinationTag({required this.destinationId, required this.tag});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['destination_id'] = Variable<String>(destinationId);
    map['tag'] = Variable<String>(tag);
    return map;
  }

  DestinationTagsCompanion toCompanion(bool nullToAbsent) {
    return DestinationTagsCompanion(
      destinationId: Value(destinationId),
      tag: Value(tag),
    );
  }

  factory DestinationTag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DestinationTag(
      destinationId: serializer.fromJson<String>(json['destinationId']),
      tag: serializer.fromJson<String>(json['tag']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'destinationId': serializer.toJson<String>(destinationId),
      'tag': serializer.toJson<String>(tag),
    };
  }

  DestinationTag copyWith({String? destinationId, String? tag}) =>
      DestinationTag(
        destinationId: destinationId ?? this.destinationId,
        tag: tag ?? this.tag,
      );
  DestinationTag copyWithCompanion(DestinationTagsCompanion data) {
    return DestinationTag(
      destinationId: data.destinationId.present
          ? data.destinationId.value
          : this.destinationId,
      tag: data.tag.present ? data.tag.value : this.tag,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DestinationTag(')
          ..write('destinationId: $destinationId, ')
          ..write('tag: $tag')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(destinationId, tag);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DestinationTag &&
          other.destinationId == this.destinationId &&
          other.tag == this.tag);
}

class DestinationTagsCompanion extends UpdateCompanion<DestinationTag> {
  final Value<String> destinationId;
  final Value<String> tag;
  final Value<int> rowid;
  const DestinationTagsCompanion({
    this.destinationId = const Value.absent(),
    this.tag = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DestinationTagsCompanion.insert({
    required String destinationId,
    required String tag,
    this.rowid = const Value.absent(),
  }) : destinationId = Value(destinationId),
       tag = Value(tag);
  static Insertable<DestinationTag> custom({
    Expression<String>? destinationId,
    Expression<String>? tag,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (destinationId != null) 'destination_id': destinationId,
      if (tag != null) 'tag': tag,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DestinationTagsCompanion copyWith({
    Value<String>? destinationId,
    Value<String>? tag,
    Value<int>? rowid,
  }) {
    return DestinationTagsCompanion(
      destinationId: destinationId ?? this.destinationId,
      tag: tag ?? this.tag,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (destinationId.present) {
      map['destination_id'] = Variable<String>(destinationId.value);
    }
    if (tag.present) {
      map['tag'] = Variable<String>(tag.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DestinationTagsCompanion(')
          ..write('destinationId: $destinationId, ')
          ..write('tag: $tag, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DestinationImagesTable extends DestinationImages
    with TableInfo<$DestinationImagesTable, DestinationImage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DestinationImagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _destinationIdMeta = const VerificationMeta(
    'destinationId',
  );
  @override
  late final GeneratedColumn<String> destinationId = GeneratedColumn<String>(
    'destination_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES destinations (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _pathOrUrlMeta = const VerificationMeta(
    'pathOrUrl',
  );
  @override
  late final GeneratedColumn<String> pathOrUrl = GeneratedColumn<String>(
    'path_or_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _captionMeta = const VerificationMeta(
    'caption',
  );
  @override
  late final GeneratedColumn<String> caption = GeneratedColumn<String>(
    'caption',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    destinationId,
    pathOrUrl,
    caption,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'destination_images';
  @override
  VerificationContext validateIntegrity(
    Insertable<DestinationImage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('destination_id')) {
      context.handle(
        _destinationIdMeta,
        destinationId.isAcceptableOrUnknown(
          data['destination_id']!,
          _destinationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_destinationIdMeta);
    }
    if (data.containsKey('path_or_url')) {
      context.handle(
        _pathOrUrlMeta,
        pathOrUrl.isAcceptableOrUnknown(data['path_or_url']!, _pathOrUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_pathOrUrlMeta);
    }
    if (data.containsKey('caption')) {
      context.handle(
        _captionMeta,
        caption.isAcceptableOrUnknown(data['caption']!, _captionMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DestinationImage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DestinationImage(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      destinationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}destination_id'],
      )!,
      pathOrUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path_or_url'],
      )!,
      caption: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}caption'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $DestinationImagesTable createAlias(String alias) {
    return $DestinationImagesTable(attachedDatabase, alias);
  }
}

class DestinationImage extends DataClass
    implements Insertable<DestinationImage> {
  final String id;
  final String destinationId;
  final String pathOrUrl;
  final String? caption;
  final int sortOrder;
  const DestinationImage({
    required this.id,
    required this.destinationId,
    required this.pathOrUrl,
    this.caption,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['destination_id'] = Variable<String>(destinationId);
    map['path_or_url'] = Variable<String>(pathOrUrl);
    if (!nullToAbsent || caption != null) {
      map['caption'] = Variable<String>(caption);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  DestinationImagesCompanion toCompanion(bool nullToAbsent) {
    return DestinationImagesCompanion(
      id: Value(id),
      destinationId: Value(destinationId),
      pathOrUrl: Value(pathOrUrl),
      caption: caption == null && nullToAbsent
          ? const Value.absent()
          : Value(caption),
      sortOrder: Value(sortOrder),
    );
  }

  factory DestinationImage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DestinationImage(
      id: serializer.fromJson<String>(json['id']),
      destinationId: serializer.fromJson<String>(json['destinationId']),
      pathOrUrl: serializer.fromJson<String>(json['pathOrUrl']),
      caption: serializer.fromJson<String?>(json['caption']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'destinationId': serializer.toJson<String>(destinationId),
      'pathOrUrl': serializer.toJson<String>(pathOrUrl),
      'caption': serializer.toJson<String?>(caption),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  DestinationImage copyWith({
    String? id,
    String? destinationId,
    String? pathOrUrl,
    Value<String?> caption = const Value.absent(),
    int? sortOrder,
  }) => DestinationImage(
    id: id ?? this.id,
    destinationId: destinationId ?? this.destinationId,
    pathOrUrl: pathOrUrl ?? this.pathOrUrl,
    caption: caption.present ? caption.value : this.caption,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  DestinationImage copyWithCompanion(DestinationImagesCompanion data) {
    return DestinationImage(
      id: data.id.present ? data.id.value : this.id,
      destinationId: data.destinationId.present
          ? data.destinationId.value
          : this.destinationId,
      pathOrUrl: data.pathOrUrl.present ? data.pathOrUrl.value : this.pathOrUrl,
      caption: data.caption.present ? data.caption.value : this.caption,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DestinationImage(')
          ..write('id: $id, ')
          ..write('destinationId: $destinationId, ')
          ..write('pathOrUrl: $pathOrUrl, ')
          ..write('caption: $caption, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, destinationId, pathOrUrl, caption, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DestinationImage &&
          other.id == this.id &&
          other.destinationId == this.destinationId &&
          other.pathOrUrl == this.pathOrUrl &&
          other.caption == this.caption &&
          other.sortOrder == this.sortOrder);
}

class DestinationImagesCompanion extends UpdateCompanion<DestinationImage> {
  final Value<String> id;
  final Value<String> destinationId;
  final Value<String> pathOrUrl;
  final Value<String?> caption;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const DestinationImagesCompanion({
    this.id = const Value.absent(),
    this.destinationId = const Value.absent(),
    this.pathOrUrl = const Value.absent(),
    this.caption = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DestinationImagesCompanion.insert({
    required String id,
    required String destinationId,
    required String pathOrUrl,
    this.caption = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       destinationId = Value(destinationId),
       pathOrUrl = Value(pathOrUrl);
  static Insertable<DestinationImage> custom({
    Expression<String>? id,
    Expression<String>? destinationId,
    Expression<String>? pathOrUrl,
    Expression<String>? caption,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (destinationId != null) 'destination_id': destinationId,
      if (pathOrUrl != null) 'path_or_url': pathOrUrl,
      if (caption != null) 'caption': caption,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DestinationImagesCompanion copyWith({
    Value<String>? id,
    Value<String>? destinationId,
    Value<String>? pathOrUrl,
    Value<String?>? caption,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return DestinationImagesCompanion(
      id: id ?? this.id,
      destinationId: destinationId ?? this.destinationId,
      pathOrUrl: pathOrUrl ?? this.pathOrUrl,
      caption: caption ?? this.caption,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (destinationId.present) {
      map['destination_id'] = Variable<String>(destinationId.value);
    }
    if (pathOrUrl.present) {
      map['path_or_url'] = Variable<String>(pathOrUrl.value);
    }
    if (caption.present) {
      map['caption'] = Variable<String>(caption.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DestinationImagesCompanion(')
          ..write('id: $id, ')
          ..write('destinationId: $destinationId, ')
          ..write('pathOrUrl: $pathOrUrl, ')
          ..write('caption: $caption, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TravelEdgesTable extends TravelEdges
    with TableInfo<$TravelEdgesTable, TravelEdge> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TravelEdgesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _fromIdMeta = const VerificationMeta('fromId');
  @override
  late final GeneratedColumn<String> fromId = GeneratedColumn<String>(
    'from_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES destinations (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _toIdMeta = const VerificationMeta('toId');
  @override
  late final GeneratedColumn<String> toId = GeneratedColumn<String>(
    'to_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES destinations (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMinMeta = const VerificationMeta(
    'durationMin',
  );
  @override
  late final GeneratedColumn<int> durationMin = GeneratedColumn<int>(
    'duration_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _distanceKmMeta = const VerificationMeta(
    'distanceKm',
  );
  @override
  late final GeneratedColumn<double> distanceKm = GeneratedColumn<double>(
    'distance_km',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _verifiedAtMeta = const VerificationMeta(
    'verifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> verifiedAt = GeneratedColumn<DateTime>(
    'verified_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    fromId,
    toId,
    mode,
    durationMin,
    distanceKm,
    verifiedAt,
    source,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'travel_edges';
  @override
  VerificationContext validateIntegrity(
    Insertable<TravelEdge> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('from_id')) {
      context.handle(
        _fromIdMeta,
        fromId.isAcceptableOrUnknown(data['from_id']!, _fromIdMeta),
      );
    } else if (isInserting) {
      context.missing(_fromIdMeta);
    }
    if (data.containsKey('to_id')) {
      context.handle(
        _toIdMeta,
        toId.isAcceptableOrUnknown(data['to_id']!, _toIdMeta),
      );
    } else if (isInserting) {
      context.missing(_toIdMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('duration_min')) {
      context.handle(
        _durationMinMeta,
        durationMin.isAcceptableOrUnknown(
          data['duration_min']!,
          _durationMinMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationMinMeta);
    }
    if (data.containsKey('distance_km')) {
      context.handle(
        _distanceKmMeta,
        distanceKm.isAcceptableOrUnknown(data['distance_km']!, _distanceKmMeta),
      );
    } else if (isInserting) {
      context.missing(_distanceKmMeta);
    }
    if (data.containsKey('verified_at')) {
      context.handle(
        _verifiedAtMeta,
        verifiedAt.isAcceptableOrUnknown(data['verified_at']!, _verifiedAtMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {fromId, toId, mode};
  @override
  TravelEdge map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TravelEdge(
      fromId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_id'],
      )!,
      toId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_id'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      durationMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_min'],
      )!,
      distanceKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_km'],
      )!,
      verifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}verified_at'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $TravelEdgesTable createAlias(String alias) {
    return $TravelEdgesTable(attachedDatabase, alias);
  }
}

class TravelEdge extends DataClass implements Insertable<TravelEdge> {
  final String fromId;
  final String toId;
  final String mode;
  final int durationMin;
  final double distanceKm;
  final DateTime? verifiedAt;
  final String? source;
  final String? notes;
  const TravelEdge({
    required this.fromId,
    required this.toId,
    required this.mode,
    required this.durationMin,
    required this.distanceKm,
    this.verifiedAt,
    this.source,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['from_id'] = Variable<String>(fromId);
    map['to_id'] = Variable<String>(toId);
    map['mode'] = Variable<String>(mode);
    map['duration_min'] = Variable<int>(durationMin);
    map['distance_km'] = Variable<double>(distanceKm);
    if (!nullToAbsent || verifiedAt != null) {
      map['verified_at'] = Variable<DateTime>(verifiedAt);
    }
    if (!nullToAbsent || source != null) {
      map['source'] = Variable<String>(source);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  TravelEdgesCompanion toCompanion(bool nullToAbsent) {
    return TravelEdgesCompanion(
      fromId: Value(fromId),
      toId: Value(toId),
      mode: Value(mode),
      durationMin: Value(durationMin),
      distanceKm: Value(distanceKm),
      verifiedAt: verifiedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(verifiedAt),
      source: source == null && nullToAbsent
          ? const Value.absent()
          : Value(source),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory TravelEdge.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TravelEdge(
      fromId: serializer.fromJson<String>(json['fromId']),
      toId: serializer.fromJson<String>(json['toId']),
      mode: serializer.fromJson<String>(json['mode']),
      durationMin: serializer.fromJson<int>(json['durationMin']),
      distanceKm: serializer.fromJson<double>(json['distanceKm']),
      verifiedAt: serializer.fromJson<DateTime?>(json['verifiedAt']),
      source: serializer.fromJson<String?>(json['source']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'fromId': serializer.toJson<String>(fromId),
      'toId': serializer.toJson<String>(toId),
      'mode': serializer.toJson<String>(mode),
      'durationMin': serializer.toJson<int>(durationMin),
      'distanceKm': serializer.toJson<double>(distanceKm),
      'verifiedAt': serializer.toJson<DateTime?>(verifiedAt),
      'source': serializer.toJson<String?>(source),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  TravelEdge copyWith({
    String? fromId,
    String? toId,
    String? mode,
    int? durationMin,
    double? distanceKm,
    Value<DateTime?> verifiedAt = const Value.absent(),
    Value<String?> source = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => TravelEdge(
    fromId: fromId ?? this.fromId,
    toId: toId ?? this.toId,
    mode: mode ?? this.mode,
    durationMin: durationMin ?? this.durationMin,
    distanceKm: distanceKm ?? this.distanceKm,
    verifiedAt: verifiedAt.present ? verifiedAt.value : this.verifiedAt,
    source: source.present ? source.value : this.source,
    notes: notes.present ? notes.value : this.notes,
  );
  TravelEdge copyWithCompanion(TravelEdgesCompanion data) {
    return TravelEdge(
      fromId: data.fromId.present ? data.fromId.value : this.fromId,
      toId: data.toId.present ? data.toId.value : this.toId,
      mode: data.mode.present ? data.mode.value : this.mode,
      durationMin: data.durationMin.present
          ? data.durationMin.value
          : this.durationMin,
      distanceKm: data.distanceKm.present
          ? data.distanceKm.value
          : this.distanceKm,
      verifiedAt: data.verifiedAt.present
          ? data.verifiedAt.value
          : this.verifiedAt,
      source: data.source.present ? data.source.value : this.source,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TravelEdge(')
          ..write('fromId: $fromId, ')
          ..write('toId: $toId, ')
          ..write('mode: $mode, ')
          ..write('durationMin: $durationMin, ')
          ..write('distanceKm: $distanceKm, ')
          ..write('verifiedAt: $verifiedAt, ')
          ..write('source: $source, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    fromId,
    toId,
    mode,
    durationMin,
    distanceKm,
    verifiedAt,
    source,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TravelEdge &&
          other.fromId == this.fromId &&
          other.toId == this.toId &&
          other.mode == this.mode &&
          other.durationMin == this.durationMin &&
          other.distanceKm == this.distanceKm &&
          other.verifiedAt == this.verifiedAt &&
          other.source == this.source &&
          other.notes == this.notes);
}

class TravelEdgesCompanion extends UpdateCompanion<TravelEdge> {
  final Value<String> fromId;
  final Value<String> toId;
  final Value<String> mode;
  final Value<int> durationMin;
  final Value<double> distanceKm;
  final Value<DateTime?> verifiedAt;
  final Value<String?> source;
  final Value<String?> notes;
  final Value<int> rowid;
  const TravelEdgesCompanion({
    this.fromId = const Value.absent(),
    this.toId = const Value.absent(),
    this.mode = const Value.absent(),
    this.durationMin = const Value.absent(),
    this.distanceKm = const Value.absent(),
    this.verifiedAt = const Value.absent(),
    this.source = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TravelEdgesCompanion.insert({
    required String fromId,
    required String toId,
    required String mode,
    required int durationMin,
    required double distanceKm,
    this.verifiedAt = const Value.absent(),
    this.source = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : fromId = Value(fromId),
       toId = Value(toId),
       mode = Value(mode),
       durationMin = Value(durationMin),
       distanceKm = Value(distanceKm);
  static Insertable<TravelEdge> custom({
    Expression<String>? fromId,
    Expression<String>? toId,
    Expression<String>? mode,
    Expression<int>? durationMin,
    Expression<double>? distanceKm,
    Expression<DateTime>? verifiedAt,
    Expression<String>? source,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (fromId != null) 'from_id': fromId,
      if (toId != null) 'to_id': toId,
      if (mode != null) 'mode': mode,
      if (durationMin != null) 'duration_min': durationMin,
      if (distanceKm != null) 'distance_km': distanceKm,
      if (verifiedAt != null) 'verified_at': verifiedAt,
      if (source != null) 'source': source,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TravelEdgesCompanion copyWith({
    Value<String>? fromId,
    Value<String>? toId,
    Value<String>? mode,
    Value<int>? durationMin,
    Value<double>? distanceKm,
    Value<DateTime?>? verifiedAt,
    Value<String?>? source,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return TravelEdgesCompanion(
      fromId: fromId ?? this.fromId,
      toId: toId ?? this.toId,
      mode: mode ?? this.mode,
      durationMin: durationMin ?? this.durationMin,
      distanceKm: distanceKm ?? this.distanceKm,
      verifiedAt: verifiedAt ?? this.verifiedAt,
      source: source ?? this.source,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (fromId.present) {
      map['from_id'] = Variable<String>(fromId.value);
    }
    if (toId.present) {
      map['to_id'] = Variable<String>(toId.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (durationMin.present) {
      map['duration_min'] = Variable<int>(durationMin.value);
    }
    if (distanceKm.present) {
      map['distance_km'] = Variable<double>(distanceKm.value);
    }
    if (verifiedAt.present) {
      map['verified_at'] = Variable<DateTime>(verifiedAt.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TravelEdgesCompanion(')
          ..write('fromId: $fromId, ')
          ..write('toId: $toId, ')
          ..write('mode: $mode, ')
          ..write('durationMin: $durationMin, ')
          ..write('distanceKm: $distanceKm, ')
          ..write('verifiedAt: $verifiedAt, ')
          ..write('source: $source, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ItinerariesTable extends Itineraries
    with TableInfo<$ItinerariesTable, Itinerary> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItinerariesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dayCountMeta = const VerificationMeta(
    'dayCount',
  );
  @override
  late final GeneratedColumn<int> dayCount = GeneratedColumn<int>(
    'day_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    title,
    startDate,
    dayCount,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'itineraries';
  @override
  VerificationContext validateIntegrity(
    Insertable<Itinerary> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    }
    if (data.containsKey('day_count')) {
      context.handle(
        _dayCountMeta,
        dayCount.isAcceptableOrUnknown(data['day_count']!, _dayCountMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Itinerary map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Itinerary(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      ),
      dayCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_count'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ItinerariesTable createAlias(String alias) {
    return $ItinerariesTable(attachedDatabase, alias);
  }
}

class Itinerary extends DataClass implements Insertable<Itinerary> {
  final String id;
  final String profileId;
  final String title;
  final DateTime? startDate;
  final int dayCount;
  final DateTime createdAt;
  const Itinerary({
    required this.id,
    required this.profileId,
    required this.title,
    this.startDate,
    required this.dayCount,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['profile_id'] = Variable<String>(profileId);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || startDate != null) {
      map['start_date'] = Variable<DateTime>(startDate);
    }
    map['day_count'] = Variable<int>(dayCount);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ItinerariesCompanion toCompanion(bool nullToAbsent) {
    return ItinerariesCompanion(
      id: Value(id),
      profileId: Value(profileId),
      title: Value(title),
      startDate: startDate == null && nullToAbsent
          ? const Value.absent()
          : Value(startDate),
      dayCount: Value(dayCount),
      createdAt: Value(createdAt),
    );
  }

  factory Itinerary.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Itinerary(
      id: serializer.fromJson<String>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      title: serializer.fromJson<String>(json['title']),
      startDate: serializer.fromJson<DateTime?>(json['startDate']),
      dayCount: serializer.fromJson<int>(json['dayCount']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'profileId': serializer.toJson<String>(profileId),
      'title': serializer.toJson<String>(title),
      'startDate': serializer.toJson<DateTime?>(startDate),
      'dayCount': serializer.toJson<int>(dayCount),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Itinerary copyWith({
    String? id,
    String? profileId,
    String? title,
    Value<DateTime?> startDate = const Value.absent(),
    int? dayCount,
    DateTime? createdAt,
  }) => Itinerary(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    title: title ?? this.title,
    startDate: startDate.present ? startDate.value : this.startDate,
    dayCount: dayCount ?? this.dayCount,
    createdAt: createdAt ?? this.createdAt,
  );
  Itinerary copyWithCompanion(ItinerariesCompanion data) {
    return Itinerary(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      title: data.title.present ? data.title.value : this.title,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      dayCount: data.dayCount.present ? data.dayCount.value : this.dayCount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Itinerary(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('title: $title, ')
          ..write('startDate: $startDate, ')
          ..write('dayCount: $dayCount, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, profileId, title, startDate, dayCount, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Itinerary &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.title == this.title &&
          other.startDate == this.startDate &&
          other.dayCount == this.dayCount &&
          other.createdAt == this.createdAt);
}

class ItinerariesCompanion extends UpdateCompanion<Itinerary> {
  final Value<String> id;
  final Value<String> profileId;
  final Value<String> title;
  final Value<DateTime?> startDate;
  final Value<int> dayCount;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ItinerariesCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.title = const Value.absent(),
    this.startDate = const Value.absent(),
    this.dayCount = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItinerariesCompanion.insert({
    required String id,
    required String profileId,
    required String title,
    this.startDate = const Value.absent(),
    this.dayCount = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       profileId = Value(profileId),
       title = Value(title),
       createdAt = Value(createdAt);
  static Insertable<Itinerary> custom({
    Expression<String>? id,
    Expression<String>? profileId,
    Expression<String>? title,
    Expression<DateTime>? startDate,
    Expression<int>? dayCount,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (title != null) 'title': title,
      if (startDate != null) 'start_date': startDate,
      if (dayCount != null) 'day_count': dayCount,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItinerariesCompanion copyWith({
    Value<String>? id,
    Value<String>? profileId,
    Value<String>? title,
    Value<DateTime?>? startDate,
    Value<int>? dayCount,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ItinerariesCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      title: title ?? this.title,
      startDate: startDate ?? this.startDate,
      dayCount: dayCount ?? this.dayCount,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (dayCount.present) {
      map['day_count'] = Variable<int>(dayCount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItinerariesCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('title: $title, ')
          ..write('startDate: $startDate, ')
          ..write('dayCount: $dayCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ItineraryItemsTable extends ItineraryItems
    with TableInfo<$ItineraryItemsTable, ItineraryItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItineraryItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itineraryIdMeta = const VerificationMeta(
    'itineraryId',
  );
  @override
  late final GeneratedColumn<String> itineraryId = GeneratedColumn<String>(
    'itinerary_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES itineraries (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _destinationIdMeta = const VerificationMeta(
    'destinationId',
  );
  @override
  late final GeneratedColumn<String> destinationId = GeneratedColumn<String>(
    'destination_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES destinations (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dayIndexMeta = const VerificationMeta(
    'dayIndex',
  );
  @override
  late final GeneratedColumn<int> dayIndex = GeneratedColumn<int>(
    'day_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _plannedStartMeta = const VerificationMeta(
    'plannedStart',
  );
  @override
  late final GeneratedColumn<int> plannedStart = GeneratedColumn<int>(
    'planned_start',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _plannedEndMeta = const VerificationMeta(
    'plannedEnd',
  );
  @override
  late final GeneratedColumn<int> plannedEnd = GeneratedColumn<int>(
    'planned_end',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lockedMeta = const VerificationMeta('locked');
  @override
  late final GeneratedColumn<bool> locked = GeneratedColumn<bool>(
    'locked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("locked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    itineraryId,
    destinationId,
    dayIndex,
    orderIndex,
    plannedStart,
    plannedEnd,
    locked,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'itinerary_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItineraryItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('itinerary_id')) {
      context.handle(
        _itineraryIdMeta,
        itineraryId.isAcceptableOrUnknown(
          data['itinerary_id']!,
          _itineraryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_itineraryIdMeta);
    }
    if (data.containsKey('destination_id')) {
      context.handle(
        _destinationIdMeta,
        destinationId.isAcceptableOrUnknown(
          data['destination_id']!,
          _destinationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_destinationIdMeta);
    }
    if (data.containsKey('day_index')) {
      context.handle(
        _dayIndexMeta,
        dayIndex.isAcceptableOrUnknown(data['day_index']!, _dayIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_dayIndexMeta);
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIndexMeta);
    }
    if (data.containsKey('planned_start')) {
      context.handle(
        _plannedStartMeta,
        plannedStart.isAcceptableOrUnknown(
          data['planned_start']!,
          _plannedStartMeta,
        ),
      );
    }
    if (data.containsKey('planned_end')) {
      context.handle(
        _plannedEndMeta,
        plannedEnd.isAcceptableOrUnknown(data['planned_end']!, _plannedEndMeta),
      );
    }
    if (data.containsKey('locked')) {
      context.handle(
        _lockedMeta,
        locked.isAcceptableOrUnknown(data['locked']!, _lockedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ItineraryItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItineraryItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      itineraryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}itinerary_id'],
      )!,
      destinationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}destination_id'],
      )!,
      dayIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_index'],
      )!,
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
      plannedStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}planned_start'],
      ),
      plannedEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}planned_end'],
      ),
      locked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}locked'],
      )!,
    );
  }

  @override
  $ItineraryItemsTable createAlias(String alias) {
    return $ItineraryItemsTable(attachedDatabase, alias);
  }
}

class ItineraryItem extends DataClass implements Insertable<ItineraryItem> {
  final String id;
  final String itineraryId;
  final String destinationId;
  final int dayIndex;
  final int orderIndex;
  final int? plannedStart;
  final int? plannedEnd;
  final bool locked;
  const ItineraryItem({
    required this.id,
    required this.itineraryId,
    required this.destinationId,
    required this.dayIndex,
    required this.orderIndex,
    this.plannedStart,
    this.plannedEnd,
    required this.locked,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['itinerary_id'] = Variable<String>(itineraryId);
    map['destination_id'] = Variable<String>(destinationId);
    map['day_index'] = Variable<int>(dayIndex);
    map['order_index'] = Variable<int>(orderIndex);
    if (!nullToAbsent || plannedStart != null) {
      map['planned_start'] = Variable<int>(plannedStart);
    }
    if (!nullToAbsent || plannedEnd != null) {
      map['planned_end'] = Variable<int>(plannedEnd);
    }
    map['locked'] = Variable<bool>(locked);
    return map;
  }

  ItineraryItemsCompanion toCompanion(bool nullToAbsent) {
    return ItineraryItemsCompanion(
      id: Value(id),
      itineraryId: Value(itineraryId),
      destinationId: Value(destinationId),
      dayIndex: Value(dayIndex),
      orderIndex: Value(orderIndex),
      plannedStart: plannedStart == null && nullToAbsent
          ? const Value.absent()
          : Value(plannedStart),
      plannedEnd: plannedEnd == null && nullToAbsent
          ? const Value.absent()
          : Value(plannedEnd),
      locked: Value(locked),
    );
  }

  factory ItineraryItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItineraryItem(
      id: serializer.fromJson<String>(json['id']),
      itineraryId: serializer.fromJson<String>(json['itineraryId']),
      destinationId: serializer.fromJson<String>(json['destinationId']),
      dayIndex: serializer.fromJson<int>(json['dayIndex']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
      plannedStart: serializer.fromJson<int?>(json['plannedStart']),
      plannedEnd: serializer.fromJson<int?>(json['plannedEnd']),
      locked: serializer.fromJson<bool>(json['locked']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'itineraryId': serializer.toJson<String>(itineraryId),
      'destinationId': serializer.toJson<String>(destinationId),
      'dayIndex': serializer.toJson<int>(dayIndex),
      'orderIndex': serializer.toJson<int>(orderIndex),
      'plannedStart': serializer.toJson<int?>(plannedStart),
      'plannedEnd': serializer.toJson<int?>(plannedEnd),
      'locked': serializer.toJson<bool>(locked),
    };
  }

  ItineraryItem copyWith({
    String? id,
    String? itineraryId,
    String? destinationId,
    int? dayIndex,
    int? orderIndex,
    Value<int?> plannedStart = const Value.absent(),
    Value<int?> plannedEnd = const Value.absent(),
    bool? locked,
  }) => ItineraryItem(
    id: id ?? this.id,
    itineraryId: itineraryId ?? this.itineraryId,
    destinationId: destinationId ?? this.destinationId,
    dayIndex: dayIndex ?? this.dayIndex,
    orderIndex: orderIndex ?? this.orderIndex,
    plannedStart: plannedStart.present ? plannedStart.value : this.plannedStart,
    plannedEnd: plannedEnd.present ? plannedEnd.value : this.plannedEnd,
    locked: locked ?? this.locked,
  );
  ItineraryItem copyWithCompanion(ItineraryItemsCompanion data) {
    return ItineraryItem(
      id: data.id.present ? data.id.value : this.id,
      itineraryId: data.itineraryId.present
          ? data.itineraryId.value
          : this.itineraryId,
      destinationId: data.destinationId.present
          ? data.destinationId.value
          : this.destinationId,
      dayIndex: data.dayIndex.present ? data.dayIndex.value : this.dayIndex,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
      plannedStart: data.plannedStart.present
          ? data.plannedStart.value
          : this.plannedStart,
      plannedEnd: data.plannedEnd.present
          ? data.plannedEnd.value
          : this.plannedEnd,
      locked: data.locked.present ? data.locked.value : this.locked,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItineraryItem(')
          ..write('id: $id, ')
          ..write('itineraryId: $itineraryId, ')
          ..write('destinationId: $destinationId, ')
          ..write('dayIndex: $dayIndex, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('plannedStart: $plannedStart, ')
          ..write('plannedEnd: $plannedEnd, ')
          ..write('locked: $locked')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    itineraryId,
    destinationId,
    dayIndex,
    orderIndex,
    plannedStart,
    plannedEnd,
    locked,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItineraryItem &&
          other.id == this.id &&
          other.itineraryId == this.itineraryId &&
          other.destinationId == this.destinationId &&
          other.dayIndex == this.dayIndex &&
          other.orderIndex == this.orderIndex &&
          other.plannedStart == this.plannedStart &&
          other.plannedEnd == this.plannedEnd &&
          other.locked == this.locked);
}

class ItineraryItemsCompanion extends UpdateCompanion<ItineraryItem> {
  final Value<String> id;
  final Value<String> itineraryId;
  final Value<String> destinationId;
  final Value<int> dayIndex;
  final Value<int> orderIndex;
  final Value<int?> plannedStart;
  final Value<int?> plannedEnd;
  final Value<bool> locked;
  final Value<int> rowid;
  const ItineraryItemsCompanion({
    this.id = const Value.absent(),
    this.itineraryId = const Value.absent(),
    this.destinationId = const Value.absent(),
    this.dayIndex = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.plannedStart = const Value.absent(),
    this.plannedEnd = const Value.absent(),
    this.locked = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItineraryItemsCompanion.insert({
    required String id,
    required String itineraryId,
    required String destinationId,
    required int dayIndex,
    required int orderIndex,
    this.plannedStart = const Value.absent(),
    this.plannedEnd = const Value.absent(),
    this.locked = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       itineraryId = Value(itineraryId),
       destinationId = Value(destinationId),
       dayIndex = Value(dayIndex),
       orderIndex = Value(orderIndex);
  static Insertable<ItineraryItem> custom({
    Expression<String>? id,
    Expression<String>? itineraryId,
    Expression<String>? destinationId,
    Expression<int>? dayIndex,
    Expression<int>? orderIndex,
    Expression<int>? plannedStart,
    Expression<int>? plannedEnd,
    Expression<bool>? locked,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itineraryId != null) 'itinerary_id': itineraryId,
      if (destinationId != null) 'destination_id': destinationId,
      if (dayIndex != null) 'day_index': dayIndex,
      if (orderIndex != null) 'order_index': orderIndex,
      if (plannedStart != null) 'planned_start': plannedStart,
      if (plannedEnd != null) 'planned_end': plannedEnd,
      if (locked != null) 'locked': locked,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItineraryItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? itineraryId,
    Value<String>? destinationId,
    Value<int>? dayIndex,
    Value<int>? orderIndex,
    Value<int?>? plannedStart,
    Value<int?>? plannedEnd,
    Value<bool>? locked,
    Value<int>? rowid,
  }) {
    return ItineraryItemsCompanion(
      id: id ?? this.id,
      itineraryId: itineraryId ?? this.itineraryId,
      destinationId: destinationId ?? this.destinationId,
      dayIndex: dayIndex ?? this.dayIndex,
      orderIndex: orderIndex ?? this.orderIndex,
      plannedStart: plannedStart ?? this.plannedStart,
      plannedEnd: plannedEnd ?? this.plannedEnd,
      locked: locked ?? this.locked,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (itineraryId.present) {
      map['itinerary_id'] = Variable<String>(itineraryId.value);
    }
    if (destinationId.present) {
      map['destination_id'] = Variable<String>(destinationId.value);
    }
    if (dayIndex.present) {
      map['day_index'] = Variable<int>(dayIndex.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (plannedStart.present) {
      map['planned_start'] = Variable<int>(plannedStart.value);
    }
    if (plannedEnd.present) {
      map['planned_end'] = Variable<int>(plannedEnd.value);
    }
    if (locked.present) {
      map['locked'] = Variable<bool>(locked.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItineraryItemsCompanion(')
          ..write('id: $id, ')
          ..write('itineraryId: $itineraryId, ')
          ..write('destinationId: $destinationId, ')
          ..write('dayIndex: $dayIndex, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('plannedStart: $plannedStart, ')
          ..write('plannedEnd: $plannedEnd, ')
          ..write('locked: $locked, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OfflineRegionsTable extends OfflineRegions
    with TableInfo<$OfflineRegionsTable, OfflineRegion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OfflineRegionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _boundsJsonMeta = const VerificationMeta(
    'boundsJson',
  );
  @override
  late final GeneratedColumn<String> boundsJson = GeneratedColumn<String>(
    'bounds_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _zoomMinMeta = const VerificationMeta(
    'zoomMin',
  );
  @override
  late final GeneratedColumn<int> zoomMin = GeneratedColumn<int>(
    'zoom_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _zoomMaxMeta = const VerificationMeta(
    'zoomMax',
  );
  @override
  late final GeneratedColumn<int> zoomMax = GeneratedColumn<int>(
    'zoom_max',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _estimatedSizeMbMeta = const VerificationMeta(
    'estimatedSizeMb',
  );
  @override
  late final GeneratedColumn<int> estimatedSizeMb = GeneratedColumn<int>(
    'estimated_size_mb',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _downloadedAtMeta = const VerificationMeta(
    'downloadedAt',
  );
  @override
  late final GeneratedColumn<DateTime> downloadedAt = GeneratedColumn<DateTime>(
    'downloaded_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    boundsJson,
    zoomMin,
    zoomMax,
    estimatedSizeMb,
    isActive,
    downloadedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'offline_regions';
  @override
  VerificationContext validateIntegrity(
    Insertable<OfflineRegion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('bounds_json')) {
      context.handle(
        _boundsJsonMeta,
        boundsJson.isAcceptableOrUnknown(data['bounds_json']!, _boundsJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_boundsJsonMeta);
    }
    if (data.containsKey('zoom_min')) {
      context.handle(
        _zoomMinMeta,
        zoomMin.isAcceptableOrUnknown(data['zoom_min']!, _zoomMinMeta),
      );
    } else if (isInserting) {
      context.missing(_zoomMinMeta);
    }
    if (data.containsKey('zoom_max')) {
      context.handle(
        _zoomMaxMeta,
        zoomMax.isAcceptableOrUnknown(data['zoom_max']!, _zoomMaxMeta),
      );
    } else if (isInserting) {
      context.missing(_zoomMaxMeta);
    }
    if (data.containsKey('estimated_size_mb')) {
      context.handle(
        _estimatedSizeMbMeta,
        estimatedSizeMb.isAcceptableOrUnknown(
          data['estimated_size_mb']!,
          _estimatedSizeMbMeta,
        ),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('downloaded_at')) {
      context.handle(
        _downloadedAtMeta,
        downloadedAt.isAcceptableOrUnknown(
          data['downloaded_at']!,
          _downloadedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OfflineRegion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OfflineRegion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      boundsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bounds_json'],
      )!,
      zoomMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}zoom_min'],
      )!,
      zoomMax: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}zoom_max'],
      )!,
      estimatedSizeMb: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}estimated_size_mb'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      downloadedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}downloaded_at'],
      ),
    );
  }

  @override
  $OfflineRegionsTable createAlias(String alias) {
    return $OfflineRegionsTable(attachedDatabase, alias);
  }
}

class OfflineRegion extends DataClass implements Insertable<OfflineRegion> {
  final String id;
  final String name;
  final String boundsJson;
  final int zoomMin;
  final int zoomMax;
  final int estimatedSizeMb;
  final bool isActive;
  final DateTime? downloadedAt;
  const OfflineRegion({
    required this.id,
    required this.name,
    required this.boundsJson,
    required this.zoomMin,
    required this.zoomMax,
    required this.estimatedSizeMb,
    required this.isActive,
    this.downloadedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['bounds_json'] = Variable<String>(boundsJson);
    map['zoom_min'] = Variable<int>(zoomMin);
    map['zoom_max'] = Variable<int>(zoomMax);
    map['estimated_size_mb'] = Variable<int>(estimatedSizeMb);
    map['is_active'] = Variable<bool>(isActive);
    if (!nullToAbsent || downloadedAt != null) {
      map['downloaded_at'] = Variable<DateTime>(downloadedAt);
    }
    return map;
  }

  OfflineRegionsCompanion toCompanion(bool nullToAbsent) {
    return OfflineRegionsCompanion(
      id: Value(id),
      name: Value(name),
      boundsJson: Value(boundsJson),
      zoomMin: Value(zoomMin),
      zoomMax: Value(zoomMax),
      estimatedSizeMb: Value(estimatedSizeMb),
      isActive: Value(isActive),
      downloadedAt: downloadedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(downloadedAt),
    );
  }

  factory OfflineRegion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OfflineRegion(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      boundsJson: serializer.fromJson<String>(json['boundsJson']),
      zoomMin: serializer.fromJson<int>(json['zoomMin']),
      zoomMax: serializer.fromJson<int>(json['zoomMax']),
      estimatedSizeMb: serializer.fromJson<int>(json['estimatedSizeMb']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      downloadedAt: serializer.fromJson<DateTime?>(json['downloadedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'boundsJson': serializer.toJson<String>(boundsJson),
      'zoomMin': serializer.toJson<int>(zoomMin),
      'zoomMax': serializer.toJson<int>(zoomMax),
      'estimatedSizeMb': serializer.toJson<int>(estimatedSizeMb),
      'isActive': serializer.toJson<bool>(isActive),
      'downloadedAt': serializer.toJson<DateTime?>(downloadedAt),
    };
  }

  OfflineRegion copyWith({
    String? id,
    String? name,
    String? boundsJson,
    int? zoomMin,
    int? zoomMax,
    int? estimatedSizeMb,
    bool? isActive,
    Value<DateTime?> downloadedAt = const Value.absent(),
  }) => OfflineRegion(
    id: id ?? this.id,
    name: name ?? this.name,
    boundsJson: boundsJson ?? this.boundsJson,
    zoomMin: zoomMin ?? this.zoomMin,
    zoomMax: zoomMax ?? this.zoomMax,
    estimatedSizeMb: estimatedSizeMb ?? this.estimatedSizeMb,
    isActive: isActive ?? this.isActive,
    downloadedAt: downloadedAt.present ? downloadedAt.value : this.downloadedAt,
  );
  OfflineRegion copyWithCompanion(OfflineRegionsCompanion data) {
    return OfflineRegion(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      boundsJson: data.boundsJson.present
          ? data.boundsJson.value
          : this.boundsJson,
      zoomMin: data.zoomMin.present ? data.zoomMin.value : this.zoomMin,
      zoomMax: data.zoomMax.present ? data.zoomMax.value : this.zoomMax,
      estimatedSizeMb: data.estimatedSizeMb.present
          ? data.estimatedSizeMb.value
          : this.estimatedSizeMb,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      downloadedAt: data.downloadedAt.present
          ? data.downloadedAt.value
          : this.downloadedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OfflineRegion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('boundsJson: $boundsJson, ')
          ..write('zoomMin: $zoomMin, ')
          ..write('zoomMax: $zoomMax, ')
          ..write('estimatedSizeMb: $estimatedSizeMb, ')
          ..write('isActive: $isActive, ')
          ..write('downloadedAt: $downloadedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    boundsJson,
    zoomMin,
    zoomMax,
    estimatedSizeMb,
    isActive,
    downloadedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OfflineRegion &&
          other.id == this.id &&
          other.name == this.name &&
          other.boundsJson == this.boundsJson &&
          other.zoomMin == this.zoomMin &&
          other.zoomMax == this.zoomMax &&
          other.estimatedSizeMb == this.estimatedSizeMb &&
          other.isActive == this.isActive &&
          other.downloadedAt == this.downloadedAt);
}

class OfflineRegionsCompanion extends UpdateCompanion<OfflineRegion> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> boundsJson;
  final Value<int> zoomMin;
  final Value<int> zoomMax;
  final Value<int> estimatedSizeMb;
  final Value<bool> isActive;
  final Value<DateTime?> downloadedAt;
  final Value<int> rowid;
  const OfflineRegionsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.boundsJson = const Value.absent(),
    this.zoomMin = const Value.absent(),
    this.zoomMax = const Value.absent(),
    this.estimatedSizeMb = const Value.absent(),
    this.isActive = const Value.absent(),
    this.downloadedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OfflineRegionsCompanion.insert({
    required String id,
    required String name,
    required String boundsJson,
    required int zoomMin,
    required int zoomMax,
    this.estimatedSizeMb = const Value.absent(),
    this.isActive = const Value.absent(),
    this.downloadedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       boundsJson = Value(boundsJson),
       zoomMin = Value(zoomMin),
       zoomMax = Value(zoomMax);
  static Insertable<OfflineRegion> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? boundsJson,
    Expression<int>? zoomMin,
    Expression<int>? zoomMax,
    Expression<int>? estimatedSizeMb,
    Expression<bool>? isActive,
    Expression<DateTime>? downloadedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (boundsJson != null) 'bounds_json': boundsJson,
      if (zoomMin != null) 'zoom_min': zoomMin,
      if (zoomMax != null) 'zoom_max': zoomMax,
      if (estimatedSizeMb != null) 'estimated_size_mb': estimatedSizeMb,
      if (isActive != null) 'is_active': isActive,
      if (downloadedAt != null) 'downloaded_at': downloadedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OfflineRegionsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? boundsJson,
    Value<int>? zoomMin,
    Value<int>? zoomMax,
    Value<int>? estimatedSizeMb,
    Value<bool>? isActive,
    Value<DateTime?>? downloadedAt,
    Value<int>? rowid,
  }) {
    return OfflineRegionsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      boundsJson: boundsJson ?? this.boundsJson,
      zoomMin: zoomMin ?? this.zoomMin,
      zoomMax: zoomMax ?? this.zoomMax,
      estimatedSizeMb: estimatedSizeMb ?? this.estimatedSizeMb,
      isActive: isActive ?? this.isActive,
      downloadedAt: downloadedAt ?? this.downloadedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (boundsJson.present) {
      map['bounds_json'] = Variable<String>(boundsJson.value);
    }
    if (zoomMin.present) {
      map['zoom_min'] = Variable<int>(zoomMin.value);
    }
    if (zoomMax.present) {
      map['zoom_max'] = Variable<int>(zoomMax.value);
    }
    if (estimatedSizeMb.present) {
      map['estimated_size_mb'] = Variable<int>(estimatedSizeMb.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (downloadedAt.present) {
      map['downloaded_at'] = Variable<DateTime>(downloadedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OfflineRegionsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('boundsJson: $boundsJson, ')
          ..write('zoomMin: $zoomMin, ')
          ..write('zoomMax: $zoomMax, ')
          ..write('estimatedSizeMb: $estimatedSizeMb, ')
          ..write('isActive: $isActive, ')
          ..write('downloadedAt: $downloadedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncMetadataTable extends SyncMetadata
    with TableInfo<$SyncMetadataTable, SyncMetadataData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncMetadataTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _entityMeta = const VerificationMeta('entity');
  @override
  late final GeneratedColumn<String> entity = GeneratedColumn<String>(
    'entity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSyncedAtMeta = const VerificationMeta(
    'lastSyncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSyncedAt = GeneratedColumn<DateTime>(
    'last_synced_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [entity, lastSyncedAt, version];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_metadata';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncMetadataData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('entity')) {
      context.handle(
        _entityMeta,
        entity.isAcceptableOrUnknown(data['entity']!, _entityMeta),
      );
    } else if (isInserting) {
      context.missing(_entityMeta);
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
        _lastSyncedAtMeta,
        lastSyncedAt.isAcceptableOrUnknown(
          data['last_synced_at']!,
          _lastSyncedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastSyncedAtMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entity};
  @override
  SyncMetadataData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncMetadataData(
      entity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity'],
      )!,
      lastSyncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_synced_at'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
    );
  }

  @override
  $SyncMetadataTable createAlias(String alias) {
    return $SyncMetadataTable(attachedDatabase, alias);
  }
}

class SyncMetadataData extends DataClass
    implements Insertable<SyncMetadataData> {
  final String entity;
  final DateTime lastSyncedAt;
  final int version;
  const SyncMetadataData({
    required this.entity,
    required this.lastSyncedAt,
    required this.version,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entity'] = Variable<String>(entity);
    map['last_synced_at'] = Variable<DateTime>(lastSyncedAt);
    map['version'] = Variable<int>(version);
    return map;
  }

  SyncMetadataCompanion toCompanion(bool nullToAbsent) {
    return SyncMetadataCompanion(
      entity: Value(entity),
      lastSyncedAt: Value(lastSyncedAt),
      version: Value(version),
    );
  }

  factory SyncMetadataData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncMetadataData(
      entity: serializer.fromJson<String>(json['entity']),
      lastSyncedAt: serializer.fromJson<DateTime>(json['lastSyncedAt']),
      version: serializer.fromJson<int>(json['version']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entity': serializer.toJson<String>(entity),
      'lastSyncedAt': serializer.toJson<DateTime>(lastSyncedAt),
      'version': serializer.toJson<int>(version),
    };
  }

  SyncMetadataData copyWith({
    String? entity,
    DateTime? lastSyncedAt,
    int? version,
  }) => SyncMetadataData(
    entity: entity ?? this.entity,
    lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    version: version ?? this.version,
  );
  SyncMetadataData copyWithCompanion(SyncMetadataCompanion data) {
    return SyncMetadataData(
      entity: data.entity.present ? data.entity.value : this.entity,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
      version: data.version.present ? data.version.value : this.version,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetadataData(')
          ..write('entity: $entity, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('version: $version')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(entity, lastSyncedAt, version);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncMetadataData &&
          other.entity == this.entity &&
          other.lastSyncedAt == this.lastSyncedAt &&
          other.version == this.version);
}

class SyncMetadataCompanion extends UpdateCompanion<SyncMetadataData> {
  final Value<String> entity;
  final Value<DateTime> lastSyncedAt;
  final Value<int> version;
  final Value<int> rowid;
  const SyncMetadataCompanion({
    this.entity = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncMetadataCompanion.insert({
    required String entity,
    required DateTime lastSyncedAt,
    this.version = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : entity = Value(entity),
       lastSyncedAt = Value(lastSyncedAt);
  static Insertable<SyncMetadataData> custom({
    Expression<String>? entity,
    Expression<DateTime>? lastSyncedAt,
    Expression<int>? version,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (entity != null) 'entity': entity,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (version != null) 'version': version,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncMetadataCompanion copyWith({
    Value<String>? entity,
    Value<DateTime>? lastSyncedAt,
    Value<int>? version,
    Value<int>? rowid,
  }) {
    return SyncMetadataCompanion(
      entity: entity ?? this.entity,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      version: version ?? this.version,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entity.present) {
      map['entity'] = Variable<String>(entity.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetadataCompanion(')
          ..write('entity: $entity, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('version: $version, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FeedbackTable extends Feedback
    with TableInfo<$FeedbackTable, FeedbackData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FeedbackTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _destinationIdMeta = const VerificationMeta(
    'destinationId',
  );
  @override
  late final GeneratedColumn<String> destinationId = GeneratedColumn<String>(
    'destination_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES destinations (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    destinationId,
    type,
    note,
    createdAt,
    synced,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'feedback';
  @override
  VerificationContext validateIntegrity(
    Insertable<FeedbackData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('destination_id')) {
      context.handle(
        _destinationIdMeta,
        destinationId.isAcceptableOrUnknown(
          data['destination_id']!,
          _destinationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_destinationIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FeedbackData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FeedbackData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      destinationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}destination_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
    );
  }

  @override
  $FeedbackTable createAlias(String alias) {
    return $FeedbackTable(attachedDatabase, alias);
  }
}

class FeedbackData extends DataClass implements Insertable<FeedbackData> {
  final String id;
  final String profileId;
  final String destinationId;
  final String type;
  final String? note;
  final DateTime createdAt;
  final bool synced;
  const FeedbackData({
    required this.id,
    required this.profileId,
    required this.destinationId,
    required this.type,
    this.note,
    required this.createdAt,
    required this.synced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['profile_id'] = Variable<String>(profileId);
    map['destination_id'] = Variable<String>(destinationId);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['synced'] = Variable<bool>(synced);
    return map;
  }

  FeedbackCompanion toCompanion(bool nullToAbsent) {
    return FeedbackCompanion(
      id: Value(id),
      profileId: Value(profileId),
      destinationId: Value(destinationId),
      type: Value(type),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
      synced: Value(synced),
    );
  }

  factory FeedbackData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FeedbackData(
      id: serializer.fromJson<String>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      destinationId: serializer.fromJson<String>(json['destinationId']),
      type: serializer.fromJson<String>(json['type']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      synced: serializer.fromJson<bool>(json['synced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'profileId': serializer.toJson<String>(profileId),
      'destinationId': serializer.toJson<String>(destinationId),
      'type': serializer.toJson<String>(type),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'synced': serializer.toJson<bool>(synced),
    };
  }

  FeedbackData copyWith({
    String? id,
    String? profileId,
    String? destinationId,
    String? type,
    Value<String?> note = const Value.absent(),
    DateTime? createdAt,
    bool? synced,
  }) => FeedbackData(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    destinationId: destinationId ?? this.destinationId,
    type: type ?? this.type,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
    synced: synced ?? this.synced,
  );
  FeedbackData copyWithCompanion(FeedbackCompanion data) {
    return FeedbackData(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      destinationId: data.destinationId.present
          ? data.destinationId.value
          : this.destinationId,
      type: data.type.present ? data.type.value : this.type,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      synced: data.synced.present ? data.synced.value : this.synced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FeedbackData(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('destinationId: $destinationId, ')
          ..write('type: $type, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('synced: $synced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, profileId, destinationId, type, note, createdAt, synced);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FeedbackData &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.destinationId == this.destinationId &&
          other.type == this.type &&
          other.note == this.note &&
          other.createdAt == this.createdAt &&
          other.synced == this.synced);
}

class FeedbackCompanion extends UpdateCompanion<FeedbackData> {
  final Value<String> id;
  final Value<String> profileId;
  final Value<String> destinationId;
  final Value<String> type;
  final Value<String?> note;
  final Value<DateTime> createdAt;
  final Value<bool> synced;
  final Value<int> rowid;
  const FeedbackCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.destinationId = const Value.absent(),
    this.type = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.synced = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FeedbackCompanion.insert({
    required String id,
    required String profileId,
    required String destinationId,
    required String type,
    this.note = const Value.absent(),
    required DateTime createdAt,
    this.synced = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       profileId = Value(profileId),
       destinationId = Value(destinationId),
       type = Value(type),
       createdAt = Value(createdAt);
  static Insertable<FeedbackData> custom({
    Expression<String>? id,
    Expression<String>? profileId,
    Expression<String>? destinationId,
    Expression<String>? type,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
    Expression<bool>? synced,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (destinationId != null) 'destination_id': destinationId,
      if (type != null) 'type': type,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (synced != null) 'synced': synced,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FeedbackCompanion copyWith({
    Value<String>? id,
    Value<String>? profileId,
    Value<String>? destinationId,
    Value<String>? type,
    Value<String?>? note,
    Value<DateTime>? createdAt,
    Value<bool>? synced,
    Value<int>? rowid,
  }) {
    return FeedbackCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      destinationId: destinationId ?? this.destinationId,
      type: type ?? this.type,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      synced: synced ?? this.synced,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (destinationId.present) {
      map['destination_id'] = Variable<String>(destinationId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FeedbackCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('destinationId: $destinationId, ')
          ..write('type: $type, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('synced: $synced, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ProfilesTable profiles = $ProfilesTable(this);
  late final $PreferencesTable preferences = $PreferencesTable(this);
  late final $DestinationsTable destinations = $DestinationsTable(this);
  late final $DestinationTagsTable destinationTags = $DestinationTagsTable(
    this,
  );
  late final $DestinationImagesTable destinationImages =
      $DestinationImagesTable(this);
  late final $TravelEdgesTable travelEdges = $TravelEdgesTable(this);
  late final $ItinerariesTable itineraries = $ItinerariesTable(this);
  late final $ItineraryItemsTable itineraryItems = $ItineraryItemsTable(this);
  late final $OfflineRegionsTable offlineRegions = $OfflineRegionsTable(this);
  late final $SyncMetadataTable syncMetadata = $SyncMetadataTable(this);
  late final $FeedbackTable feedback = $FeedbackTable(this);
  late final Index destinationsActiveUpdatedIdx = Index(
    'destinations_active_updated_idx',
    'CREATE INDEX destinations_active_updated_idx ON destinations (is_active, updated_at)',
  );
  late final Index destinationsCategoryIdx = Index(
    'destinations_category_idx',
    'CREATE INDEX destinations_category_idx ON destinations (category) WHERE is_active = 1',
  );
  late final Index itineraryItemsOrderIdx = Index(
    'itinerary_items_order_idx',
    'CREATE INDEX itinerary_items_order_idx ON itinerary_items (itinerary_id, day_index, order_index)',
  );
  late final Index feedbackSyncIdx = Index(
    'feedback_sync_idx',
    'CREATE INDEX feedback_sync_idx ON feedback (synced, created_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    profiles,
    preferences,
    destinations,
    destinationTags,
    destinationImages,
    travelEdges,
    itineraries,
    itineraryItems,
    offlineRegions,
    syncMetadata,
    feedback,
    destinationsActiveUpdatedIdx,
    destinationsCategoryIdx,
    itineraryItemsOrderIdx,
    feedbackSyncIdx,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('preferences', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'destinations',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('destination_tags', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'destinations',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('destination_images', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'destinations',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('travel_edges', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'destinations',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('travel_edges', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('itineraries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'itineraries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('itinerary_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'destinations',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('itinerary_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('feedback', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'destinations',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('feedback', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ProfilesTableCreateCompanionBuilder = ProfilesCompanion Function({
  required String id,
  required String displayName,
  Value<String?> pinHash,
  Value<String?> pinSalt,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$ProfilesTableUpdateCompanionBuilder = ProfilesCompanion Function({
  Value<String> id,
  Value<String> displayName,
  Value<String?> pinHash,
  Value<String?> pinSalt,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$ProfilesTableReferences
    extends BaseReferences<_$AppDatabase, $ProfilesTable, Profile> {
  $$ProfilesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PreferencesTable, List<Preference>>
  _preferencesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.preferences,
    aliasName: 'profiles__id__preferences__profile_id',
  );

  $$PreferencesTableProcessedTableManager get preferencesRefs {
    final manager = $$PreferencesTableTableManager(
      $_db,
      $_db.preferences,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_preferencesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ItinerariesTable, List<Itinerary>>
  _itinerariesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.itineraries,
    aliasName: 'profiles__id__itineraries__profile_id',
  );

  $$ItinerariesTableProcessedTableManager get itinerariesRefs {
    final manager = $$ItinerariesTableTableManager(
      $_db,
      $_db.itineraries,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_itinerariesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FeedbackTable, List<FeedbackData>>
  _feedbackRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.feedback,
    aliasName: 'profiles__id__feedback__profile_id',
  );

  $$FeedbackTableProcessedTableManager get feedbackRefs {
    final manager = $$FeedbackTableTableManager(
      $_db,
      $_db.feedback,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_feedbackRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableFilterComposer({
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

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pinHash => $composableBuilder(
    column: $table.pinHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pinSalt => $composableBuilder(
    column: $table.pinSalt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> preferencesRefs(
    Expression<bool> Function($$PreferencesTableFilterComposer f) f,
  ) {
    final $$PreferencesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.preferences,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PreferencesTableFilterComposer(
            $db: $db,
            $table: $db.preferences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> itinerariesRefs(
    Expression<bool> Function($$ItinerariesTableFilterComposer f) f,
  ) {
    final $$ItinerariesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itineraries,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItinerariesTableFilterComposer(
            $db: $db,
            $table: $db.itineraries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> feedbackRefs(
    Expression<bool> Function($$FeedbackTableFilterComposer f) f,
  ) {
    final $$FeedbackTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.feedback,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FeedbackTableFilterComposer(
            $db: $db,
            $table: $db.feedback,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableOrderingComposer({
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

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pinHash => $composableBuilder(
    column: $table.pinHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pinSalt => $composableBuilder(
    column: $table.pinSalt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pinHash =>
      $composableBuilder(column: $table.pinHash, builder: (column) => column);

  GeneratedColumn<String> get pinSalt =>
      $composableBuilder(column: $table.pinSalt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> preferencesRefs<T extends Object>(
    Expression<T> Function($$PreferencesTableAnnotationComposer a) f,
  ) {
    final $$PreferencesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.preferences,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PreferencesTableAnnotationComposer(
            $db: $db,
            $table: $db.preferences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> itinerariesRefs<T extends Object>(
    Expression<T> Function($$ItinerariesTableAnnotationComposer a) f,
  ) {
    final $$ItinerariesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itineraries,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItinerariesTableAnnotationComposer(
            $db: $db,
            $table: $db.itineraries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> feedbackRefs<T extends Object>(
    Expression<T> Function($$FeedbackTableAnnotationComposer a) f,
  ) {
    final $$FeedbackTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.feedback,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FeedbackTableAnnotationComposer(
            $db: $db,
            $table: $db.feedback,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProfilesTable,
          Profile,
          $$ProfilesTableFilterComposer,
          $$ProfilesTableOrderingComposer,
          $$ProfilesTableAnnotationComposer,
          $$ProfilesTableCreateCompanionBuilder,
          $$ProfilesTableUpdateCompanionBuilder,
          (Profile, $$ProfilesTableReferences),
          Profile,
          PrefetchHooks Function({
            bool preferencesRefs,
            bool itinerariesRefs,
            bool feedbackRefs,
          })
        > {
  $$ProfilesTableTableManager(_$AppDatabase db, $ProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String?> pinHash = const Value.absent(),
                Value<String?> pinSalt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProfilesCompanion(
                id: id,
                displayName: displayName,
                pinHash: pinHash,
                pinSalt: pinSalt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String displayName,
                Value<String?> pinHash = const Value.absent(),
                Value<String?> pinSalt = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ProfilesCompanion.insert(
                id: id,
                displayName: displayName,
                pinHash: pinHash,
                pinSalt: pinSalt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProfilesTable, Profile>(table),
                  $$ProfilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                preferencesRefs = false,
                itinerariesRefs = false,
                feedbackRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (preferencesRefs) db.preferences,
                    if (itinerariesRefs) db.itineraries,
                    if (feedbackRefs) db.feedback,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (preferencesRefs)
                        await $_getPrefetchedDataByColumns<
                          Profile,
                          $ProfilesTable,
                          Preference,
                          $PreferencesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._preferencesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).preferencesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (itinerariesRefs)
                        await $_getPrefetchedDataByColumns<
                          Profile,
                          $ProfilesTable,
                          Itinerary,
                          $ItinerariesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._itinerariesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).itinerariesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (feedbackRefs)
                        await $_getPrefetchedDataByColumns<
                          Profile,
                          $ProfilesTable,
                          FeedbackData,
                          $FeedbackTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._feedbackRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).feedbackRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProfilesTable,
      Profile,
      $$ProfilesTableFilterComposer,
      $$ProfilesTableOrderingComposer,
      $$ProfilesTableAnnotationComposer,
      $$ProfilesTableCreateCompanionBuilder,
      $$ProfilesTableUpdateCompanionBuilder,
      (Profile, $$ProfilesTableReferences),
      Profile,
      PrefetchHooks Function({
        bool preferencesRefs,
        bool itinerariesRefs,
        bool feedbackRefs,
      })
    >;
typedef $$PreferencesTableCreateCompanionBuilder =
    PreferencesCompanion Function({
      required String profileId,
      Value<String> interestsJson,
      Value<int> availableMinutesPerDay,
      Value<String> transportMode,
      Value<bool> needsAccessibility,
      Value<double> startLatitude,
      Value<double> startLongitude,
      Value<int> activeStartMinute,
      Value<int> activeEndMinute,
      Value<double> fontScale,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$PreferencesTableUpdateCompanionBuilder =
    PreferencesCompanion Function({
      Value<String> profileId,
      Value<String> interestsJson,
      Value<int> availableMinutesPerDay,
      Value<String> transportMode,
      Value<bool> needsAccessibility,
      Value<double> startLatitude,
      Value<double> startLongitude,
      Value<int> activeStartMinute,
      Value<int> activeEndMinute,
      Value<double> fontScale,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$PreferencesTableReferences
    extends BaseReferences<_$AppDatabase, $PreferencesTable, Preference> {
  $$PreferencesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('preferences__profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PreferencesTableFilterComposer
    extends Composer<_$AppDatabase, $PreferencesTable> {
  $$PreferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get interestsJson => $composableBuilder(
    column: $table.interestsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get availableMinutesPerDay => $composableBuilder(
    column: $table.availableMinutesPerDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transportMode => $composableBuilder(
    column: $table.transportMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get needsAccessibility => $composableBuilder(
    column: $table.needsAccessibility,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get startLatitude => $composableBuilder(
    column: $table.startLatitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get startLongitude => $composableBuilder(
    column: $table.startLongitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get activeStartMinute => $composableBuilder(
    column: $table.activeStartMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get activeEndMinute => $composableBuilder(
    column: $table.activeEndMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fontScale => $composableBuilder(
    column: $table.fontScale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PreferencesTableOrderingComposer
    extends Composer<_$AppDatabase, $PreferencesTable> {
  $$PreferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get interestsJson => $composableBuilder(
    column: $table.interestsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get availableMinutesPerDay => $composableBuilder(
    column: $table.availableMinutesPerDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transportMode => $composableBuilder(
    column: $table.transportMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get needsAccessibility => $composableBuilder(
    column: $table.needsAccessibility,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get startLatitude => $composableBuilder(
    column: $table.startLatitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get startLongitude => $composableBuilder(
    column: $table.startLongitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get activeStartMinute => $composableBuilder(
    column: $table.activeStartMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get activeEndMinute => $composableBuilder(
    column: $table.activeEndMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fontScale => $composableBuilder(
    column: $table.fontScale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PreferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PreferencesTable> {
  $$PreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get interestsJson => $composableBuilder(
    column: $table.interestsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get availableMinutesPerDay => $composableBuilder(
    column: $table.availableMinutesPerDay,
    builder: (column) => column,
  );

  GeneratedColumn<String> get transportMode => $composableBuilder(
    column: $table.transportMode,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get needsAccessibility => $composableBuilder(
    column: $table.needsAccessibility,
    builder: (column) => column,
  );

  GeneratedColumn<double> get startLatitude => $composableBuilder(
    column: $table.startLatitude,
    builder: (column) => column,
  );

  GeneratedColumn<double> get startLongitude => $composableBuilder(
    column: $table.startLongitude,
    builder: (column) => column,
  );

  GeneratedColumn<int> get activeStartMinute => $composableBuilder(
    column: $table.activeStartMinute,
    builder: (column) => column,
  );

  GeneratedColumn<int> get activeEndMinute => $composableBuilder(
    column: $table.activeEndMinute,
    builder: (column) => column,
  );

  GeneratedColumn<double> get fontScale =>
      $composableBuilder(column: $table.fontScale, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PreferencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PreferencesTable,
          Preference,
          $$PreferencesTableFilterComposer,
          $$PreferencesTableOrderingComposer,
          $$PreferencesTableAnnotationComposer,
          $$PreferencesTableCreateCompanionBuilder,
          $$PreferencesTableUpdateCompanionBuilder,
          (Preference, $$PreferencesTableReferences),
          Preference,
          PrefetchHooks Function({bool profileId})
        > {
  $$PreferencesTableTableManager(_$AppDatabase db, $PreferencesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> profileId = const Value.absent(),
                Value<String> interestsJson = const Value.absent(),
                Value<int> availableMinutesPerDay = const Value.absent(),
                Value<String> transportMode = const Value.absent(),
                Value<bool> needsAccessibility = const Value.absent(),
                Value<double> startLatitude = const Value.absent(),
                Value<double> startLongitude = const Value.absent(),
                Value<int> activeStartMinute = const Value.absent(),
                Value<int> activeEndMinute = const Value.absent(),
                Value<double> fontScale = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PreferencesCompanion(
                profileId: profileId,
                interestsJson: interestsJson,
                availableMinutesPerDay: availableMinutesPerDay,
                transportMode: transportMode,
                needsAccessibility: needsAccessibility,
                startLatitude: startLatitude,
                startLongitude: startLongitude,
                activeStartMinute: activeStartMinute,
                activeEndMinute: activeEndMinute,
                fontScale: fontScale,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String profileId,
                Value<String> interestsJson = const Value.absent(),
                Value<int> availableMinutesPerDay = const Value.absent(),
                Value<String> transportMode = const Value.absent(),
                Value<bool> needsAccessibility = const Value.absent(),
                Value<double> startLatitude = const Value.absent(),
                Value<double> startLongitude = const Value.absent(),
                Value<int> activeStartMinute = const Value.absent(),
                Value<int> activeEndMinute = const Value.absent(),
                Value<double> fontScale = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => PreferencesCompanion.insert(
                profileId: profileId,
                interestsJson: interestsJson,
                availableMinutesPerDay: availableMinutesPerDay,
                transportMode: transportMode,
                needsAccessibility: needsAccessibility,
                startLatitude: startLatitude,
                startLongitude: startLongitude,
                activeStartMinute: activeStartMinute,
                activeEndMinute: activeEndMinute,
                fontScale: fontScale,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PreferencesTable, Preference>(table),
                  $$PreferencesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({profileId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (profileId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.profileId,
                        referencedTable: $$PreferencesTableReferences
                            ._profileIdTable(db),
                        referencedColumn: $$PreferencesTableReferences
                            ._profileIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PreferencesTable,
      Preference,
      $$PreferencesTableFilterComposer,
      $$PreferencesTableOrderingComposer,
      $$PreferencesTableAnnotationComposer,
      $$PreferencesTableCreateCompanionBuilder,
      $$PreferencesTableUpdateCompanionBuilder,
      (Preference, $$PreferencesTableReferences),
      Preference,
      PrefetchHooks Function({bool profileId})
    >;
typedef $$DestinationsTableCreateCompanionBuilder =
    DestinationsCompanion Function({
      required String id,
      required String slug,
      required String name,
      Value<String> description,
      required String category,
      required double latitude,
      required double longitude,
      Value<String?> openingHoursJson,
      Value<String?> priceRange,
      Value<String?> contact,
      Value<String> accessStatus,
      Value<String?> sourceUrl,
      Value<String?> sourceNote,
      Value<DateTime?> verifiedAt,
      Value<int> typicalVisitMinutes,
      Value<int> version,
      Value<bool> isActive,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$DestinationsTableUpdateCompanionBuilder =
    DestinationsCompanion Function({
      Value<String> id,
      Value<String> slug,
      Value<String> name,
      Value<String> description,
      Value<String> category,
      Value<double> latitude,
      Value<double> longitude,
      Value<String?> openingHoursJson,
      Value<String?> priceRange,
      Value<String?> contact,
      Value<String> accessStatus,
      Value<String?> sourceUrl,
      Value<String?> sourceNote,
      Value<DateTime?> verifiedAt,
      Value<int> typicalVisitMinutes,
      Value<int> version,
      Value<bool> isActive,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$DestinationsTableReferences
    extends BaseReferences<_$AppDatabase, $DestinationsTable, Destination> {
  $$DestinationsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$DestinationTagsTable, List<DestinationTag>>
  _destinationTagsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.destinationTags,
    aliasName: 'destinations__id__destination_tags__destination_id',
  );

  $$DestinationTagsTableProcessedTableManager get destinationTagsRefs {
    final manager = $$DestinationTagsTableTableManager(
      $_db,
      $_db.destinationTags,
    ).filter((f) => f.destinationId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _destinationTagsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DestinationImagesTable, List<DestinationImage>>
  _destinationImagesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.destinationImages,
        aliasName: 'destinations__id__destination_images__destination_id',
      );

  $$DestinationImagesTableProcessedTableManager get destinationImagesRefs {
    final manager = $$DestinationImagesTableTableManager(
      $_db,
      $_db.destinationImages,
    ).filter((f) => f.destinationId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _destinationImagesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TravelEdgesTable, List<TravelEdge>>
  _outgoingEdgesTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.travelEdges,
    aliasName: 'destinations__id__travel_edges__from_id',
  );

  $$TravelEdgesTableProcessedTableManager get outgoingEdges {
    final manager = $$TravelEdgesTableTableManager(
      $_db,
      $_db.travelEdges,
    ).filter((f) => f.fromId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_outgoingEdgesTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TravelEdgesTable, List<TravelEdge>>
  _incomingEdgesTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.travelEdges,
    aliasName: 'destinations__id__travel_edges__to_id',
  );

  $$TravelEdgesTableProcessedTableManager get incomingEdges {
    final manager = $$TravelEdgesTableTableManager(
      $_db,
      $_db.travelEdges,
    ).filter((f) => f.toId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_incomingEdgesTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ItineraryItemsTable, List<ItineraryItem>>
  _itineraryItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.itineraryItems,
    aliasName: 'destinations__id__itinerary_items__destination_id',
  );

  $$ItineraryItemsTableProcessedTableManager get itineraryItemsRefs {
    final manager = $$ItineraryItemsTableTableManager(
      $_db,
      $_db.itineraryItems,
    ).filter((f) => f.destinationId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_itineraryItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FeedbackTable, List<FeedbackData>>
  _feedbackRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.feedback,
    aliasName: 'destinations__id__feedback__destination_id',
  );

  $$FeedbackTableProcessedTableManager get feedbackRefs {
    final manager = $$FeedbackTableTableManager(
      $_db,
      $_db.feedback,
    ).filter((f) => f.destinationId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_feedbackRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DestinationsTableFilterComposer
    extends Composer<_$AppDatabase, $DestinationsTable> {
  $$DestinationsTableFilterComposer({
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

  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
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

  ColumnFilters<String> get openingHoursJson => $composableBuilder(
    column: $table.openingHoursJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priceRange => $composableBuilder(
    column: $table.priceRange,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contact => $composableBuilder(
    column: $table.contact,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accessStatus => $composableBuilder(
    column: $table.accessStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceNote => $composableBuilder(
    column: $table.sourceNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get verifiedAt => $composableBuilder(
    column: $table.verifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get typicalVisitMinutes => $composableBuilder(
    column: $table.typicalVisitMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> destinationTagsRefs(
    Expression<bool> Function($$DestinationTagsTableFilterComposer f) f,
  ) {
    final $$DestinationTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.destinationTags,
      getReferencedColumn: (t) => t.destinationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DestinationTagsTableFilterComposer(
            $db: $db,
            $table: $db.destinationTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> destinationImagesRefs(
    Expression<bool> Function($$DestinationImagesTableFilterComposer f) f,
  ) {
    final $$DestinationImagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.destinationImages,
      getReferencedColumn: (t) => t.destinationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DestinationImagesTableFilterComposer(
            $db: $db,
            $table: $db.destinationImages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> outgoingEdges(
    Expression<bool> Function($$TravelEdgesTableFilterComposer f) f,
  ) {
    final $$TravelEdgesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.travelEdges,
      getReferencedColumn: (t) => t.fromId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TravelEdgesTableFilterComposer(
            $db: $db,
            $table: $db.travelEdges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> incomingEdges(
    Expression<bool> Function($$TravelEdgesTableFilterComposer f) f,
  ) {
    final $$TravelEdgesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.travelEdges,
      getReferencedColumn: (t) => t.toId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TravelEdgesTableFilterComposer(
            $db: $db,
            $table: $db.travelEdges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> itineraryItemsRefs(
    Expression<bool> Function($$ItineraryItemsTableFilterComposer f) f,
  ) {
    final $$ItineraryItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itineraryItems,
      getReferencedColumn: (t) => t.destinationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItineraryItemsTableFilterComposer(
            $db: $db,
            $table: $db.itineraryItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> feedbackRefs(
    Expression<bool> Function($$FeedbackTableFilterComposer f) f,
  ) {
    final $$FeedbackTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.feedback,
      getReferencedColumn: (t) => t.destinationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FeedbackTableFilterComposer(
            $db: $db,
            $table: $db.feedback,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DestinationsTableOrderingComposer
    extends Composer<_$AppDatabase, $DestinationsTable> {
  $$DestinationsTableOrderingComposer({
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

  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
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

  ColumnOrderings<String> get openingHoursJson => $composableBuilder(
    column: $table.openingHoursJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priceRange => $composableBuilder(
    column: $table.priceRange,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contact => $composableBuilder(
    column: $table.contact,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accessStatus => $composableBuilder(
    column: $table.accessStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceNote => $composableBuilder(
    column: $table.sourceNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get verifiedAt => $composableBuilder(
    column: $table.verifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get typicalVisitMinutes => $composableBuilder(
    column: $table.typicalVisitMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DestinationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DestinationsTable> {
  $$DestinationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<String> get openingHoursJson => $composableBuilder(
    column: $table.openingHoursJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get priceRange => $composableBuilder(
    column: $table.priceRange,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contact =>
      $composableBuilder(column: $table.contact, builder: (column) => column);

  GeneratedColumn<String> get accessStatus => $composableBuilder(
    column: $table.accessStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  GeneratedColumn<String> get sourceNote => $composableBuilder(
    column: $table.sourceNote,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get verifiedAt => $composableBuilder(
    column: $table.verifiedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get typicalVisitMinutes => $composableBuilder(
    column: $table.typicalVisitMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> destinationTagsRefs<T extends Object>(
    Expression<T> Function($$DestinationTagsTableAnnotationComposer a) f,
  ) {
    final $$DestinationTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.destinationTags,
      getReferencedColumn: (t) => t.destinationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DestinationTagsTableAnnotationComposer(
            $db: $db,
            $table: $db.destinationTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> destinationImagesRefs<T extends Object>(
    Expression<T> Function($$DestinationImagesTableAnnotationComposer a) f,
  ) {
    final $$DestinationImagesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.destinationImages,
          getReferencedColumn: (t) => t.destinationId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DestinationImagesTableAnnotationComposer(
                $db: $db,
                $table: $db.destinationImages,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> outgoingEdges<T extends Object>(
    Expression<T> Function($$TravelEdgesTableAnnotationComposer a) f,
  ) {
    final $$TravelEdgesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.travelEdges,
      getReferencedColumn: (t) => t.fromId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TravelEdgesTableAnnotationComposer(
            $db: $db,
            $table: $db.travelEdges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> incomingEdges<T extends Object>(
    Expression<T> Function($$TravelEdgesTableAnnotationComposer a) f,
  ) {
    final $$TravelEdgesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.travelEdges,
      getReferencedColumn: (t) => t.toId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TravelEdgesTableAnnotationComposer(
            $db: $db,
            $table: $db.travelEdges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> itineraryItemsRefs<T extends Object>(
    Expression<T> Function($$ItineraryItemsTableAnnotationComposer a) f,
  ) {
    final $$ItineraryItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itineraryItems,
      getReferencedColumn: (t) => t.destinationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItineraryItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.itineraryItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> feedbackRefs<T extends Object>(
    Expression<T> Function($$FeedbackTableAnnotationComposer a) f,
  ) {
    final $$FeedbackTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.feedback,
      getReferencedColumn: (t) => t.destinationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FeedbackTableAnnotationComposer(
            $db: $db,
            $table: $db.feedback,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DestinationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DestinationsTable,
          Destination,
          $$DestinationsTableFilterComposer,
          $$DestinationsTableOrderingComposer,
          $$DestinationsTableAnnotationComposer,
          $$DestinationsTableCreateCompanionBuilder,
          $$DestinationsTableUpdateCompanionBuilder,
          (Destination, $$DestinationsTableReferences),
          Destination,
          PrefetchHooks Function({
            bool destinationTagsRefs,
            bool destinationImagesRefs,
            bool outgoingEdges,
            bool incomingEdges,
            bool itineraryItemsRefs,
            bool feedbackRefs,
          })
        > {
  $$DestinationsTableTableManager(_$AppDatabase db, $DestinationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DestinationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DestinationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DestinationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> slug = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<String?> openingHoursJson = const Value.absent(),
                Value<String?> priceRange = const Value.absent(),
                Value<String?> contact = const Value.absent(),
                Value<String> accessStatus = const Value.absent(),
                Value<String?> sourceUrl = const Value.absent(),
                Value<String?> sourceNote = const Value.absent(),
                Value<DateTime?> verifiedAt = const Value.absent(),
                Value<int> typicalVisitMinutes = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DestinationsCompanion(
                id: id,
                slug: slug,
                name: name,
                description: description,
                category: category,
                latitude: latitude,
                longitude: longitude,
                openingHoursJson: openingHoursJson,
                priceRange: priceRange,
                contact: contact,
                accessStatus: accessStatus,
                sourceUrl: sourceUrl,
                sourceNote: sourceNote,
                verifiedAt: verifiedAt,
                typicalVisitMinutes: typicalVisitMinutes,
                version: version,
                isActive: isActive,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String slug,
                required String name,
                Value<String> description = const Value.absent(),
                required String category,
                required double latitude,
                required double longitude,
                Value<String?> openingHoursJson = const Value.absent(),
                Value<String?> priceRange = const Value.absent(),
                Value<String?> contact = const Value.absent(),
                Value<String> accessStatus = const Value.absent(),
                Value<String?> sourceUrl = const Value.absent(),
                Value<String?> sourceNote = const Value.absent(),
                Value<DateTime?> verifiedAt = const Value.absent(),
                Value<int> typicalVisitMinutes = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => DestinationsCompanion.insert(
                id: id,
                slug: slug,
                name: name,
                description: description,
                category: category,
                latitude: latitude,
                longitude: longitude,
                openingHoursJson: openingHoursJson,
                priceRange: priceRange,
                contact: contact,
                accessStatus: accessStatus,
                sourceUrl: sourceUrl,
                sourceNote: sourceNote,
                verifiedAt: verifiedAt,
                typicalVisitMinutes: typicalVisitMinutes,
                version: version,
                isActive: isActive,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DestinationsTable, Destination>(table),
                  $$DestinationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                destinationTagsRefs = false,
                destinationImagesRefs = false,
                outgoingEdges = false,
                incomingEdges = false,
                itineraryItemsRefs = false,
                feedbackRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (destinationTagsRefs) db.destinationTags,
                    if (destinationImagesRefs) db.destinationImages,
                    if (outgoingEdges) db.travelEdges,
                    if (incomingEdges) db.travelEdges,
                    if (itineraryItemsRefs) db.itineraryItems,
                    if (feedbackRefs) db.feedback,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (destinationTagsRefs)
                        await $_getPrefetchedDataByColumns<
                          Destination,
                          $DestinationsTable,
                          DestinationTag,
                          $DestinationTagsTable
                        >(
                          currentTable: table,
                          referencedTable: $$DestinationsTableReferences
                              ._destinationTagsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DestinationsTableReferences(
                                db,
                                table,
                                p0,
                              ).destinationTagsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'destination_id',
                          typedResults: items,
                        ),
                      if (destinationImagesRefs)
                        await $_getPrefetchedDataByColumns<
                          Destination,
                          $DestinationsTable,
                          DestinationImage,
                          $DestinationImagesTable
                        >(
                          currentTable: table,
                          referencedTable: $$DestinationsTableReferences
                              ._destinationImagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DestinationsTableReferences(
                                db,
                                table,
                                p0,
                              ).destinationImagesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'destination_id',
                          typedResults: items,
                        ),
                      if (outgoingEdges)
                        await $_getPrefetchedDataByColumns<
                          Destination,
                          $DestinationsTable,
                          TravelEdge,
                          $TravelEdgesTable
                        >(
                          currentTable: table,
                          referencedTable: $$DestinationsTableReferences
                              ._outgoingEdgesTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DestinationsTableReferences(
                                db,
                                table,
                                p0,
                              ).outgoingEdges,
                          currentColumn: 'id',
                          referencedColumn: 'from_id',
                          typedResults: items,
                        ),
                      if (incomingEdges)
                        await $_getPrefetchedDataByColumns<
                          Destination,
                          $DestinationsTable,
                          TravelEdge,
                          $TravelEdgesTable
                        >(
                          currentTable: table,
                          referencedTable: $$DestinationsTableReferences
                              ._incomingEdgesTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DestinationsTableReferences(
                                db,
                                table,
                                p0,
                              ).incomingEdges,
                          currentColumn: 'id',
                          referencedColumn: 'to_id',
                          typedResults: items,
                        ),
                      if (itineraryItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          Destination,
                          $DestinationsTable,
                          ItineraryItem,
                          $ItineraryItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$DestinationsTableReferences
                              ._itineraryItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DestinationsTableReferences(
                                db,
                                table,
                                p0,
                              ).itineraryItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'destination_id',
                          typedResults: items,
                        ),
                      if (feedbackRefs)
                        await $_getPrefetchedDataByColumns<
                          Destination,
                          $DestinationsTable,
                          FeedbackData,
                          $FeedbackTable
                        >(
                          currentTable: table,
                          referencedTable: $$DestinationsTableReferences
                              ._feedbackRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DestinationsTableReferences(
                                db,
                                table,
                                p0,
                              ).feedbackRefs,
                          currentColumn: 'id',
                          referencedColumn: 'destination_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$DestinationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DestinationsTable,
      Destination,
      $$DestinationsTableFilterComposer,
      $$DestinationsTableOrderingComposer,
      $$DestinationsTableAnnotationComposer,
      $$DestinationsTableCreateCompanionBuilder,
      $$DestinationsTableUpdateCompanionBuilder,
      (Destination, $$DestinationsTableReferences),
      Destination,
      PrefetchHooks Function({
        bool destinationTagsRefs,
        bool destinationImagesRefs,
        bool outgoingEdges,
        bool incomingEdges,
        bool itineraryItemsRefs,
        bool feedbackRefs,
      })
    >;
typedef $$DestinationTagsTableCreateCompanionBuilder =
    DestinationTagsCompanion Function({
      required String destinationId,
      required String tag,
      Value<int> rowid,
    });
typedef $$DestinationTagsTableUpdateCompanionBuilder =
    DestinationTagsCompanion Function({
      Value<String> destinationId,
      Value<String> tag,
      Value<int> rowid,
    });

final class $$DestinationTagsTableReferences
    extends
        BaseReferences<_$AppDatabase, $DestinationTagsTable, DestinationTag> {
  $$DestinationTagsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $DestinationsTable _destinationIdTable(_$AppDatabase db) => db
      .destinations
      .createAlias('destination_tags__destination_id__destinations__id');

  $$DestinationsTableProcessedTableManager get destinationId {
    final $_column = $_itemColumn<String>('destination_id')!;

    final manager = $$DestinationsTableTableManager(
      $_db,
      $_db.destinations,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_destinationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DestinationTagsTableFilterComposer
    extends Composer<_$AppDatabase, $DestinationTagsTable> {
  $$DestinationTagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnFilters(column),
  );

  $$DestinationsTableFilterComposer get destinationId {
    final $$DestinationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinationId,
      referencedTable: $db.destinations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DestinationsTableFilterComposer(
            $db: $db,
            $table: $db.destinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DestinationTagsTableOrderingComposer
    extends Composer<_$AppDatabase, $DestinationTagsTable> {
  $$DestinationTagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnOrderings(column),
  );

  $$DestinationsTableOrderingComposer get destinationId {
    final $$DestinationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinationId,
      referencedTable: $db.destinations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DestinationsTableOrderingComposer(
            $db: $db,
            $table: $db.destinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DestinationTagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DestinationTagsTable> {
  $$DestinationTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get tag =>
      $composableBuilder(column: $table.tag, builder: (column) => column);

  $$DestinationsTableAnnotationComposer get destinationId {
    final $$DestinationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinationId,
      referencedTable: $db.destinations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DestinationsTableAnnotationComposer(
            $db: $db,
            $table: $db.destinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DestinationTagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DestinationTagsTable,
          DestinationTag,
          $$DestinationTagsTableFilterComposer,
          $$DestinationTagsTableOrderingComposer,
          $$DestinationTagsTableAnnotationComposer,
          $$DestinationTagsTableCreateCompanionBuilder,
          $$DestinationTagsTableUpdateCompanionBuilder,
          (DestinationTag, $$DestinationTagsTableReferences),
          DestinationTag,
          PrefetchHooks Function({bool destinationId})
        > {
  $$DestinationTagsTableTableManager(
    _$AppDatabase db,
    $DestinationTagsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DestinationTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DestinationTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DestinationTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> destinationId = const Value.absent(),
                Value<String> tag = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DestinationTagsCompanion(
                destinationId: destinationId,
                tag: tag,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String destinationId,
                required String tag,
                Value<int> rowid = const Value.absent(),
              }) => DestinationTagsCompanion.insert(
                destinationId: destinationId,
                tag: tag,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DestinationTagsTable, DestinationTag>(table),
                  $$DestinationTagsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({destinationId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (destinationId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.destinationId,
                        referencedTable: $$DestinationTagsTableReferences
                            ._destinationIdTable(db),
                        referencedColumn: $$DestinationTagsTableReferences
                            ._destinationIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DestinationTagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DestinationTagsTable,
      DestinationTag,
      $$DestinationTagsTableFilterComposer,
      $$DestinationTagsTableOrderingComposer,
      $$DestinationTagsTableAnnotationComposer,
      $$DestinationTagsTableCreateCompanionBuilder,
      $$DestinationTagsTableUpdateCompanionBuilder,
      (DestinationTag, $$DestinationTagsTableReferences),
      DestinationTag,
      PrefetchHooks Function({bool destinationId})
    >;
typedef $$DestinationImagesTableCreateCompanionBuilder =
    DestinationImagesCompanion Function({
      required String id,
      required String destinationId,
      required String pathOrUrl,
      Value<String?> caption,
      Value<int> sortOrder,
      Value<int> rowid,
    });
typedef $$DestinationImagesTableUpdateCompanionBuilder =
    DestinationImagesCompanion Function({
      Value<String> id,
      Value<String> destinationId,
      Value<String> pathOrUrl,
      Value<String?> caption,
      Value<int> sortOrder,
      Value<int> rowid,
    });

final class $$DestinationImagesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $DestinationImagesTable,
          DestinationImage
        > {
  $$DestinationImagesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $DestinationsTable _destinationIdTable(_$AppDatabase db) => db
      .destinations
      .createAlias('destination_images__destination_id__destinations__id');

  $$DestinationsTableProcessedTableManager get destinationId {
    final $_column = $_itemColumn<String>('destination_id')!;

    final manager = $$DestinationsTableTableManager(
      $_db,
      $_db.destinations,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_destinationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DestinationImagesTableFilterComposer
    extends Composer<_$AppDatabase, $DestinationImagesTable> {
  $$DestinationImagesTableFilterComposer({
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

  ColumnFilters<String> get pathOrUrl => $composableBuilder(
    column: $table.pathOrUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get caption => $composableBuilder(
    column: $table.caption,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$DestinationsTableFilterComposer get destinationId {
    final $$DestinationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinationId,
      referencedTable: $db.destinations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DestinationsTableFilterComposer(
            $db: $db,
            $table: $db.destinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DestinationImagesTableOrderingComposer
    extends Composer<_$AppDatabase, $DestinationImagesTable> {
  $$DestinationImagesTableOrderingComposer({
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

  ColumnOrderings<String> get pathOrUrl => $composableBuilder(
    column: $table.pathOrUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get caption => $composableBuilder(
    column: $table.caption,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$DestinationsTableOrderingComposer get destinationId {
    final $$DestinationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinationId,
      referencedTable: $db.destinations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DestinationsTableOrderingComposer(
            $db: $db,
            $table: $db.destinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DestinationImagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DestinationImagesTable> {
  $$DestinationImagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get pathOrUrl =>
      $composableBuilder(column: $table.pathOrUrl, builder: (column) => column);

  GeneratedColumn<String> get caption =>
      $composableBuilder(column: $table.caption, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$DestinationsTableAnnotationComposer get destinationId {
    final $$DestinationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinationId,
      referencedTable: $db.destinations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DestinationsTableAnnotationComposer(
            $db: $db,
            $table: $db.destinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DestinationImagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DestinationImagesTable,
          DestinationImage,
          $$DestinationImagesTableFilterComposer,
          $$DestinationImagesTableOrderingComposer,
          $$DestinationImagesTableAnnotationComposer,
          $$DestinationImagesTableCreateCompanionBuilder,
          $$DestinationImagesTableUpdateCompanionBuilder,
          (DestinationImage, $$DestinationImagesTableReferences),
          DestinationImage,
          PrefetchHooks Function({bool destinationId})
        > {
  $$DestinationImagesTableTableManager(
    _$AppDatabase db,
    $DestinationImagesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DestinationImagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DestinationImagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DestinationImagesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> destinationId = const Value.absent(),
                Value<String> pathOrUrl = const Value.absent(),
                Value<String?> caption = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DestinationImagesCompanion(
                id: id,
                destinationId: destinationId,
                pathOrUrl: pathOrUrl,
                caption: caption,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String destinationId,
                required String pathOrUrl,
                Value<String?> caption = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DestinationImagesCompanion.insert(
                id: id,
                destinationId: destinationId,
                pathOrUrl: pathOrUrl,
                caption: caption,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DestinationImagesTable, DestinationImage>(table),
                  $$DestinationImagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({destinationId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (destinationId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.destinationId,
                        referencedTable: $$DestinationImagesTableReferences
                            ._destinationIdTable(db),
                        referencedColumn: $$DestinationImagesTableReferences
                            ._destinationIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DestinationImagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DestinationImagesTable,
      DestinationImage,
      $$DestinationImagesTableFilterComposer,
      $$DestinationImagesTableOrderingComposer,
      $$DestinationImagesTableAnnotationComposer,
      $$DestinationImagesTableCreateCompanionBuilder,
      $$DestinationImagesTableUpdateCompanionBuilder,
      (DestinationImage, $$DestinationImagesTableReferences),
      DestinationImage,
      PrefetchHooks Function({bool destinationId})
    >;
typedef $$TravelEdgesTableCreateCompanionBuilder =
    TravelEdgesCompanion Function({
      required String fromId,
      required String toId,
      required String mode,
      required int durationMin,
      required double distanceKm,
      Value<DateTime?> verifiedAt,
      Value<String?> source,
      Value<String?> notes,
      Value<int> rowid,
    });
typedef $$TravelEdgesTableUpdateCompanionBuilder =
    TravelEdgesCompanion Function({
      Value<String> fromId,
      Value<String> toId,
      Value<String> mode,
      Value<int> durationMin,
      Value<double> distanceKm,
      Value<DateTime?> verifiedAt,
      Value<String?> source,
      Value<String?> notes,
      Value<int> rowid,
    });

final class $$TravelEdgesTableReferences
    extends BaseReferences<_$AppDatabase, $TravelEdgesTable, TravelEdge> {
  $$TravelEdgesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DestinationsTable _fromIdTable(_$AppDatabase db) =>
      db.destinations.createAlias('travel_edges__from_id__destinations__id');

  $$DestinationsTableProcessedTableManager get fromId {
    final $_column = $_itemColumn<String>('from_id')!;

    final manager = $$DestinationsTableTableManager(
      $_db,
      $_db.destinations,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_fromIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DestinationsTable _toIdTable(_$AppDatabase db) =>
      db.destinations.createAlias('travel_edges__to_id__destinations__id');

  $$DestinationsTableProcessedTableManager get toId {
    final $_column = $_itemColumn<String>('to_id')!;

    final manager = $$DestinationsTableTableManager(
      $_db,
      $_db.destinations,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_toIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TravelEdgesTableFilterComposer
    extends Composer<_$AppDatabase, $TravelEdgesTable> {
  $$TravelEdgesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMin => $composableBuilder(
    column: $table.durationMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get distanceKm => $composableBuilder(
    column: $table.distanceKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get verifiedAt => $composableBuilder(
    column: $table.verifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  $$DestinationsTableFilterComposer get fromId {
    final $$DestinationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fromId,
      referencedTable: $db.destinations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DestinationsTableFilterComposer(
            $db: $db,
            $table: $db.destinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DestinationsTableFilterComposer get toId {
    final $$DestinationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toId,
      referencedTable: $db.destinations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DestinationsTableFilterComposer(
            $db: $db,
            $table: $db.destinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TravelEdgesTableOrderingComposer
    extends Composer<_$AppDatabase, $TravelEdgesTable> {
  $$TravelEdgesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMin => $composableBuilder(
    column: $table.durationMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get distanceKm => $composableBuilder(
    column: $table.distanceKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get verifiedAt => $composableBuilder(
    column: $table.verifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  $$DestinationsTableOrderingComposer get fromId {
    final $$DestinationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fromId,
      referencedTable: $db.destinations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DestinationsTableOrderingComposer(
            $db: $db,
            $table: $db.destinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DestinationsTableOrderingComposer get toId {
    final $$DestinationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toId,
      referencedTable: $db.destinations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DestinationsTableOrderingComposer(
            $db: $db,
            $table: $db.destinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TravelEdgesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TravelEdgesTable> {
  $$TravelEdgesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<int> get durationMin => $composableBuilder(
    column: $table.durationMin,
    builder: (column) => column,
  );

  GeneratedColumn<double> get distanceKm => $composableBuilder(
    column: $table.distanceKm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get verifiedAt => $composableBuilder(
    column: $table.verifiedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$DestinationsTableAnnotationComposer get fromId {
    final $$DestinationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fromId,
      referencedTable: $db.destinations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DestinationsTableAnnotationComposer(
            $db: $db,
            $table: $db.destinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DestinationsTableAnnotationComposer get toId {
    final $$DestinationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toId,
      referencedTable: $db.destinations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DestinationsTableAnnotationComposer(
            $db: $db,
            $table: $db.destinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TravelEdgesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TravelEdgesTable,
          TravelEdge,
          $$TravelEdgesTableFilterComposer,
          $$TravelEdgesTableOrderingComposer,
          $$TravelEdgesTableAnnotationComposer,
          $$TravelEdgesTableCreateCompanionBuilder,
          $$TravelEdgesTableUpdateCompanionBuilder,
          (TravelEdge, $$TravelEdgesTableReferences),
          TravelEdge,
          PrefetchHooks Function({bool fromId, bool toId})
        > {
  $$TravelEdgesTableTableManager(_$AppDatabase db, $TravelEdgesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TravelEdgesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TravelEdgesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TravelEdgesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> fromId = const Value.absent(),
                Value<String> toId = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<int> durationMin = const Value.absent(),
                Value<double> distanceKm = const Value.absent(),
                Value<DateTime?> verifiedAt = const Value.absent(),
                Value<String?> source = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TravelEdgesCompanion(
                fromId: fromId,
                toId: toId,
                mode: mode,
                durationMin: durationMin,
                distanceKm: distanceKm,
                verifiedAt: verifiedAt,
                source: source,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String fromId,
                required String toId,
                required String mode,
                required int durationMin,
                required double distanceKm,
                Value<DateTime?> verifiedAt = const Value.absent(),
                Value<String?> source = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TravelEdgesCompanion.insert(
                fromId: fromId,
                toId: toId,
                mode: mode,
                durationMin: durationMin,
                distanceKm: distanceKm,
                verifiedAt: verifiedAt,
                source: source,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TravelEdgesTable, TravelEdge>(table),
                  $$TravelEdgesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({fromId = false, toId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (fromId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.fromId,
                        referencedTable: $$TravelEdgesTableReferences
                            ._fromIdTable(db),
                        referencedColumn: $$TravelEdgesTableReferences
                            ._fromIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (toId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.toId,
                        referencedTable: $$TravelEdgesTableReferences
                            ._toIdTable(db),
                        referencedColumn: $$TravelEdgesTableReferences
                            ._toIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TravelEdgesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TravelEdgesTable,
      TravelEdge,
      $$TravelEdgesTableFilterComposer,
      $$TravelEdgesTableOrderingComposer,
      $$TravelEdgesTableAnnotationComposer,
      $$TravelEdgesTableCreateCompanionBuilder,
      $$TravelEdgesTableUpdateCompanionBuilder,
      (TravelEdge, $$TravelEdgesTableReferences),
      TravelEdge,
      PrefetchHooks Function({bool fromId, bool toId})
    >;
typedef $$ItinerariesTableCreateCompanionBuilder =
    ItinerariesCompanion Function({
      required String id,
      required String profileId,
      required String title,
      Value<DateTime?> startDate,
      Value<int> dayCount,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$ItinerariesTableUpdateCompanionBuilder =
    ItinerariesCompanion Function({
      Value<String> id,
      Value<String> profileId,
      Value<String> title,
      Value<DateTime?> startDate,
      Value<int> dayCount,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$ItinerariesTableReferences
    extends BaseReferences<_$AppDatabase, $ItinerariesTable, Itinerary> {
  $$ItinerariesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('itineraries__profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ItineraryItemsTable, List<ItineraryItem>>
  _itineraryItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.itineraryItems,
    aliasName: 'itineraries__id__itinerary_items__itinerary_id',
  );

  $$ItineraryItemsTableProcessedTableManager get itineraryItemsRefs {
    final manager = $$ItineraryItemsTableTableManager(
      $_db,
      $_db.itineraryItems,
    ).filter((f) => f.itineraryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_itineraryItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ItinerariesTableFilterComposer
    extends Composer<_$AppDatabase, $ItinerariesTable> {
  $$ItinerariesTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dayCount => $composableBuilder(
    column: $table.dayCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> itineraryItemsRefs(
    Expression<bool> Function($$ItineraryItemsTableFilterComposer f) f,
  ) {
    final $$ItineraryItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itineraryItems,
      getReferencedColumn: (t) => t.itineraryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItineraryItemsTableFilterComposer(
            $db: $db,
            $table: $db.itineraryItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ItinerariesTableOrderingComposer
    extends Composer<_$AppDatabase, $ItinerariesTable> {
  $$ItinerariesTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dayCount => $composableBuilder(
    column: $table.dayCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItinerariesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItinerariesTable> {
  $$ItinerariesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<int> get dayCount =>
      $composableBuilder(column: $table.dayCount, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> itineraryItemsRefs<T extends Object>(
    Expression<T> Function($$ItineraryItemsTableAnnotationComposer a) f,
  ) {
    final $$ItineraryItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itineraryItems,
      getReferencedColumn: (t) => t.itineraryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItineraryItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.itineraryItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ItinerariesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItinerariesTable,
          Itinerary,
          $$ItinerariesTableFilterComposer,
          $$ItinerariesTableOrderingComposer,
          $$ItinerariesTableAnnotationComposer,
          $$ItinerariesTableCreateCompanionBuilder,
          $$ItinerariesTableUpdateCompanionBuilder,
          (Itinerary, $$ItinerariesTableReferences),
          Itinerary,
          PrefetchHooks Function({bool profileId, bool itineraryItemsRefs})
        > {
  $$ItinerariesTableTableManager(_$AppDatabase db, $ItinerariesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItinerariesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItinerariesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItinerariesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime?> startDate = const Value.absent(),
                Value<int> dayCount = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItinerariesCompanion(
                id: id,
                profileId: profileId,
                title: title,
                startDate: startDate,
                dayCount: dayCount,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String profileId,
                required String title,
                Value<DateTime?> startDate = const Value.absent(),
                Value<int> dayCount = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ItinerariesCompanion.insert(
                id: id,
                profileId: profileId,
                title: title,
                startDate: startDate,
                dayCount: dayCount,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ItinerariesTable, Itinerary>(table),
                  $$ItinerariesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({profileId = false, itineraryItemsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (itineraryItemsRefs) db.itineraryItems,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (profileId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.profileId,
                            referencedTable: $$ItinerariesTableReferences
                                ._profileIdTable(db),
                            referencedColumn: $$ItinerariesTableReferences
                                ._profileIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (itineraryItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          Itinerary,
                          $ItinerariesTable,
                          ItineraryItem,
                          $ItineraryItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ItinerariesTableReferences
                              ._itineraryItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ItinerariesTableReferences(
                                db,
                                table,
                                p0,
                              ).itineraryItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'itinerary_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ItinerariesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItinerariesTable,
      Itinerary,
      $$ItinerariesTableFilterComposer,
      $$ItinerariesTableOrderingComposer,
      $$ItinerariesTableAnnotationComposer,
      $$ItinerariesTableCreateCompanionBuilder,
      $$ItinerariesTableUpdateCompanionBuilder,
      (Itinerary, $$ItinerariesTableReferences),
      Itinerary,
      PrefetchHooks Function({bool profileId, bool itineraryItemsRefs})
    >;
typedef $$ItineraryItemsTableCreateCompanionBuilder =
    ItineraryItemsCompanion Function({
      required String id,
      required String itineraryId,
      required String destinationId,
      required int dayIndex,
      required int orderIndex,
      Value<int?> plannedStart,
      Value<int?> plannedEnd,
      Value<bool> locked,
      Value<int> rowid,
    });
typedef $$ItineraryItemsTableUpdateCompanionBuilder =
    ItineraryItemsCompanion Function({
      Value<String> id,
      Value<String> itineraryId,
      Value<String> destinationId,
      Value<int> dayIndex,
      Value<int> orderIndex,
      Value<int?> plannedStart,
      Value<int?> plannedEnd,
      Value<bool> locked,
      Value<int> rowid,
    });

final class $$ItineraryItemsTableReferences
    extends BaseReferences<_$AppDatabase, $ItineraryItemsTable, ItineraryItem> {
  $$ItineraryItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ItinerariesTable _itineraryIdTable(_$AppDatabase db) => db.itineraries
      .createAlias('itinerary_items__itinerary_id__itineraries__id');

  $$ItinerariesTableProcessedTableManager get itineraryId {
    final $_column = $_itemColumn<String>('itinerary_id')!;

    final manager = $$ItinerariesTableTableManager(
      $_db,
      $_db.itineraries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_itineraryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DestinationsTable _destinationIdTable(_$AppDatabase db) => db
      .destinations
      .createAlias('itinerary_items__destination_id__destinations__id');

  $$DestinationsTableProcessedTableManager get destinationId {
    final $_column = $_itemColumn<String>('destination_id')!;

    final manager = $$DestinationsTableTableManager(
      $_db,
      $_db.destinations,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_destinationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ItineraryItemsTableFilterComposer
    extends Composer<_$AppDatabase, $ItineraryItemsTable> {
  $$ItineraryItemsTableFilterComposer({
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

  ColumnFilters<int> get dayIndex => $composableBuilder(
    column: $table.dayIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get plannedStart => $composableBuilder(
    column: $table.plannedStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get plannedEnd => $composableBuilder(
    column: $table.plannedEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get locked => $composableBuilder(
    column: $table.locked,
    builder: (column) => ColumnFilters(column),
  );

  $$ItinerariesTableFilterComposer get itineraryId {
    final $$ItinerariesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itineraryId,
      referencedTable: $db.itineraries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItinerariesTableFilterComposer(
            $db: $db,
            $table: $db.itineraries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DestinationsTableFilterComposer get destinationId {
    final $$DestinationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinationId,
      referencedTable: $db.destinations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DestinationsTableFilterComposer(
            $db: $db,
            $table: $db.destinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItineraryItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ItineraryItemsTable> {
  $$ItineraryItemsTableOrderingComposer({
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

  ColumnOrderings<int> get dayIndex => $composableBuilder(
    column: $table.dayIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get plannedStart => $composableBuilder(
    column: $table.plannedStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get plannedEnd => $composableBuilder(
    column: $table.plannedEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get locked => $composableBuilder(
    column: $table.locked,
    builder: (column) => ColumnOrderings(column),
  );

  $$ItinerariesTableOrderingComposer get itineraryId {
    final $$ItinerariesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itineraryId,
      referencedTable: $db.itineraries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItinerariesTableOrderingComposer(
            $db: $db,
            $table: $db.itineraries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DestinationsTableOrderingComposer get destinationId {
    final $$DestinationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinationId,
      referencedTable: $db.destinations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DestinationsTableOrderingComposer(
            $db: $db,
            $table: $db.destinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItineraryItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItineraryItemsTable> {
  $$ItineraryItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get dayIndex =>
      $composableBuilder(column: $table.dayIndex, builder: (column) => column);

  GeneratedColumn<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get plannedStart => $composableBuilder(
    column: $table.plannedStart,
    builder: (column) => column,
  );

  GeneratedColumn<int> get plannedEnd => $composableBuilder(
    column: $table.plannedEnd,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get locked =>
      $composableBuilder(column: $table.locked, builder: (column) => column);

  $$ItinerariesTableAnnotationComposer get itineraryId {
    final $$ItinerariesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itineraryId,
      referencedTable: $db.itineraries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItinerariesTableAnnotationComposer(
            $db: $db,
            $table: $db.itineraries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DestinationsTableAnnotationComposer get destinationId {
    final $$DestinationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinationId,
      referencedTable: $db.destinations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DestinationsTableAnnotationComposer(
            $db: $db,
            $table: $db.destinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItineraryItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItineraryItemsTable,
          ItineraryItem,
          $$ItineraryItemsTableFilterComposer,
          $$ItineraryItemsTableOrderingComposer,
          $$ItineraryItemsTableAnnotationComposer,
          $$ItineraryItemsTableCreateCompanionBuilder,
          $$ItineraryItemsTableUpdateCompanionBuilder,
          (ItineraryItem, $$ItineraryItemsTableReferences),
          ItineraryItem,
          PrefetchHooks Function({bool itineraryId, bool destinationId})
        > {
  $$ItineraryItemsTableTableManager(
    _$AppDatabase db,
    $ItineraryItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItineraryItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItineraryItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItineraryItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> itineraryId = const Value.absent(),
                Value<String> destinationId = const Value.absent(),
                Value<int> dayIndex = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
                Value<int?> plannedStart = const Value.absent(),
                Value<int?> plannedEnd = const Value.absent(),
                Value<bool> locked = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItineraryItemsCompanion(
                id: id,
                itineraryId: itineraryId,
                destinationId: destinationId,
                dayIndex: dayIndex,
                orderIndex: orderIndex,
                plannedStart: plannedStart,
                plannedEnd: plannedEnd,
                locked: locked,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String itineraryId,
                required String destinationId,
                required int dayIndex,
                required int orderIndex,
                Value<int?> plannedStart = const Value.absent(),
                Value<int?> plannedEnd = const Value.absent(),
                Value<bool> locked = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItineraryItemsCompanion.insert(
                id: id,
                itineraryId: itineraryId,
                destinationId: destinationId,
                dayIndex: dayIndex,
                orderIndex: orderIndex,
                plannedStart: plannedStart,
                plannedEnd: plannedEnd,
                locked: locked,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ItineraryItemsTable, ItineraryItem>(table),
                  $$ItineraryItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({itineraryId = false, destinationId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (itineraryId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.itineraryId,
                            referencedTable: $$ItineraryItemsTableReferences
                                ._itineraryIdTable(db),
                            referencedColumn: $$ItineraryItemsTableReferences
                                ._itineraryIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (destinationId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.destinationId,
                            referencedTable: $$ItineraryItemsTableReferences
                                ._destinationIdTable(db),
                            referencedColumn: $$ItineraryItemsTableReferences
                                ._destinationIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$ItineraryItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItineraryItemsTable,
      ItineraryItem,
      $$ItineraryItemsTableFilterComposer,
      $$ItineraryItemsTableOrderingComposer,
      $$ItineraryItemsTableAnnotationComposer,
      $$ItineraryItemsTableCreateCompanionBuilder,
      $$ItineraryItemsTableUpdateCompanionBuilder,
      (ItineraryItem, $$ItineraryItemsTableReferences),
      ItineraryItem,
      PrefetchHooks Function({bool itineraryId, bool destinationId})
    >;
typedef $$OfflineRegionsTableCreateCompanionBuilder =
    OfflineRegionsCompanion Function({
      required String id,
      required String name,
      required String boundsJson,
      required int zoomMin,
      required int zoomMax,
      Value<int> estimatedSizeMb,
      Value<bool> isActive,
      Value<DateTime?> downloadedAt,
      Value<int> rowid,
    });
typedef $$OfflineRegionsTableUpdateCompanionBuilder =
    OfflineRegionsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> boundsJson,
      Value<int> zoomMin,
      Value<int> zoomMax,
      Value<int> estimatedSizeMb,
      Value<bool> isActive,
      Value<DateTime?> downloadedAt,
      Value<int> rowid,
    });

class $$OfflineRegionsTableFilterComposer
    extends Composer<_$AppDatabase, $OfflineRegionsTable> {
  $$OfflineRegionsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get boundsJson => $composableBuilder(
    column: $table.boundsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get zoomMin => $composableBuilder(
    column: $table.zoomMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get zoomMax => $composableBuilder(
    column: $table.zoomMax,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get estimatedSizeMb => $composableBuilder(
    column: $table.estimatedSizeMb,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OfflineRegionsTableOrderingComposer
    extends Composer<_$AppDatabase, $OfflineRegionsTable> {
  $$OfflineRegionsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get boundsJson => $composableBuilder(
    column: $table.boundsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get zoomMin => $composableBuilder(
    column: $table.zoomMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get zoomMax => $composableBuilder(
    column: $table.zoomMax,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get estimatedSizeMb => $composableBuilder(
    column: $table.estimatedSizeMb,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OfflineRegionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OfflineRegionsTable> {
  $$OfflineRegionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get boundsJson => $composableBuilder(
    column: $table.boundsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get zoomMin =>
      $composableBuilder(column: $table.zoomMin, builder: (column) => column);

  GeneratedColumn<int> get zoomMax =>
      $composableBuilder(column: $table.zoomMax, builder: (column) => column);

  GeneratedColumn<int> get estimatedSizeMb => $composableBuilder(
    column: $table.estimatedSizeMb,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => column,
  );
}

class $$OfflineRegionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OfflineRegionsTable,
          OfflineRegion,
          $$OfflineRegionsTableFilterComposer,
          $$OfflineRegionsTableOrderingComposer,
          $$OfflineRegionsTableAnnotationComposer,
          $$OfflineRegionsTableCreateCompanionBuilder,
          $$OfflineRegionsTableUpdateCompanionBuilder,
          (
            OfflineRegion,
            BaseReferences<_$AppDatabase, $OfflineRegionsTable, OfflineRegion>,
          ),
          OfflineRegion,
          PrefetchHooks Function()
        > {
  $$OfflineRegionsTableTableManager(
    _$AppDatabase db,
    $OfflineRegionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OfflineRegionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OfflineRegionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OfflineRegionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> boundsJson = const Value.absent(),
                Value<int> zoomMin = const Value.absent(),
                Value<int> zoomMax = const Value.absent(),
                Value<int> estimatedSizeMb = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime?> downloadedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OfflineRegionsCompanion(
                id: id,
                name: name,
                boundsJson: boundsJson,
                zoomMin: zoomMin,
                zoomMax: zoomMax,
                estimatedSizeMb: estimatedSizeMb,
                isActive: isActive,
                downloadedAt: downloadedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String boundsJson,
                required int zoomMin,
                required int zoomMax,
                Value<int> estimatedSizeMb = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime?> downloadedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OfflineRegionsCompanion.insert(
                id: id,
                name: name,
                boundsJson: boundsJson,
                zoomMin: zoomMin,
                zoomMax: zoomMax,
                estimatedSizeMb: estimatedSizeMb,
                isActive: isActive,
                downloadedAt: downloadedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OfflineRegionsTable, OfflineRegion>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $OfflineRegionsTable,
                    OfflineRegion
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OfflineRegionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OfflineRegionsTable,
      OfflineRegion,
      $$OfflineRegionsTableFilterComposer,
      $$OfflineRegionsTableOrderingComposer,
      $$OfflineRegionsTableAnnotationComposer,
      $$OfflineRegionsTableCreateCompanionBuilder,
      $$OfflineRegionsTableUpdateCompanionBuilder,
      (
        OfflineRegion,
        BaseReferences<_$AppDatabase, $OfflineRegionsTable, OfflineRegion>,
      ),
      OfflineRegion,
      PrefetchHooks Function()
    >;
typedef $$SyncMetadataTableCreateCompanionBuilder =
    SyncMetadataCompanion Function({
      required String entity,
      required DateTime lastSyncedAt,
      Value<int> version,
      Value<int> rowid,
    });
typedef $$SyncMetadataTableUpdateCompanionBuilder =
    SyncMetadataCompanion Function({
      Value<String> entity,
      Value<DateTime> lastSyncedAt,
      Value<int> version,
      Value<int> rowid,
    });

class $$SyncMetadataTableFilterComposer
    extends Composer<_$AppDatabase, $SyncMetadataTable> {
  $$SyncMetadataTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncMetadataTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncMetadataTable> {
  $$SyncMetadataTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncMetadataTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncMetadataTable> {
  $$SyncMetadataTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);
}

class $$SyncMetadataTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncMetadataTable,
          SyncMetadataData,
          $$SyncMetadataTableFilterComposer,
          $$SyncMetadataTableOrderingComposer,
          $$SyncMetadataTableAnnotationComposer,
          $$SyncMetadataTableCreateCompanionBuilder,
          $$SyncMetadataTableUpdateCompanionBuilder,
          (
            SyncMetadataData,
            BaseReferences<_$AppDatabase, $SyncMetadataTable, SyncMetadataData>,
          ),
          SyncMetadataData,
          PrefetchHooks Function()
        > {
  $$SyncMetadataTableTableManager(_$AppDatabase db, $SyncMetadataTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncMetadataTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncMetadataTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncMetadataTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> entity = const Value.absent(),
                Value<DateTime> lastSyncedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncMetadataCompanion(
                entity: entity,
                lastSyncedAt: lastSyncedAt,
                version: version,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String entity,
                required DateTime lastSyncedAt,
                Value<int> version = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncMetadataCompanion.insert(
                entity: entity,
                lastSyncedAt: lastSyncedAt,
                version: version,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncMetadataTable, SyncMetadataData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncMetadataTable,
                    SyncMetadataData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncMetadataTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncMetadataTable,
      SyncMetadataData,
      $$SyncMetadataTableFilterComposer,
      $$SyncMetadataTableOrderingComposer,
      $$SyncMetadataTableAnnotationComposer,
      $$SyncMetadataTableCreateCompanionBuilder,
      $$SyncMetadataTableUpdateCompanionBuilder,
      (
        SyncMetadataData,
        BaseReferences<_$AppDatabase, $SyncMetadataTable, SyncMetadataData>,
      ),
      SyncMetadataData,
      PrefetchHooks Function()
    >;
typedef $$FeedbackTableCreateCompanionBuilder = FeedbackCompanion Function({
  required String id,
  required String profileId,
  required String destinationId,
  required String type,
  Value<String?> note,
  required DateTime createdAt,
  Value<bool> synced,
  Value<int> rowid,
});
typedef $$FeedbackTableUpdateCompanionBuilder = FeedbackCompanion Function({
  Value<String> id,
  Value<String> profileId,
  Value<String> destinationId,
  Value<String> type,
  Value<String?> note,
  Value<DateTime> createdAt,
  Value<bool> synced,
  Value<int> rowid,
});

final class $$FeedbackTableReferences
    extends BaseReferences<_$AppDatabase, $FeedbackTable, FeedbackData> {
  $$FeedbackTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('feedback__profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DestinationsTable _destinationIdTable(_$AppDatabase db) =>
      db.destinations.createAlias('feedback__destination_id__destinations__id');

  $$DestinationsTableProcessedTableManager get destinationId {
    final $_column = $_itemColumn<String>('destination_id')!;

    final manager = $$DestinationsTableTableManager(
      $_db,
      $_db.destinations,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_destinationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FeedbackTableFilterComposer
    extends Composer<_$AppDatabase, $FeedbackTable> {
  $$FeedbackTableFilterComposer({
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

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DestinationsTableFilterComposer get destinationId {
    final $$DestinationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinationId,
      referencedTable: $db.destinations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DestinationsTableFilterComposer(
            $db: $db,
            $table: $db.destinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FeedbackTableOrderingComposer
    extends Composer<_$AppDatabase, $FeedbackTable> {
  $$FeedbackTableOrderingComposer({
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

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DestinationsTableOrderingComposer get destinationId {
    final $$DestinationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinationId,
      referencedTable: $db.destinations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DestinationsTableOrderingComposer(
            $db: $db,
            $table: $db.destinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FeedbackTableAnnotationComposer
    extends Composer<_$AppDatabase, $FeedbackTable> {
  $$FeedbackTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DestinationsTableAnnotationComposer get destinationId {
    final $$DestinationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinationId,
      referencedTable: $db.destinations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DestinationsTableAnnotationComposer(
            $db: $db,
            $table: $db.destinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FeedbackTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FeedbackTable,
          FeedbackData,
          $$FeedbackTableFilterComposer,
          $$FeedbackTableOrderingComposer,
          $$FeedbackTableAnnotationComposer,
          $$FeedbackTableCreateCompanionBuilder,
          $$FeedbackTableUpdateCompanionBuilder,
          (FeedbackData, $$FeedbackTableReferences),
          FeedbackData,
          PrefetchHooks Function({bool profileId, bool destinationId})
        > {
  $$FeedbackTableTableManager(_$AppDatabase db, $FeedbackTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FeedbackTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FeedbackTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FeedbackTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<String> destinationId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FeedbackCompanion(
                id: id,
                profileId: profileId,
                destinationId: destinationId,
                type: type,
                note: note,
                createdAt: createdAt,
                synced: synced,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String profileId,
                required String destinationId,
                required String type,
                Value<String?> note = const Value.absent(),
                required DateTime createdAt,
                Value<bool> synced = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FeedbackCompanion.insert(
                id: id,
                profileId: profileId,
                destinationId: destinationId,
                type: type,
                note: note,
                createdAt: createdAt,
                synced: synced,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FeedbackTable, FeedbackData>(table),
                  $$FeedbackTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({profileId = false, destinationId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (profileId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.profileId,
                        referencedTable: $$FeedbackTableReferences
                            ._profileIdTable(db),
                        referencedColumn: $$FeedbackTableReferences
                            ._profileIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (destinationId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.destinationId,
                        referencedTable: $$FeedbackTableReferences
                            ._destinationIdTable(db),
                        referencedColumn: $$FeedbackTableReferences
                            ._destinationIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$FeedbackTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FeedbackTable,
      FeedbackData,
      $$FeedbackTableFilterComposer,
      $$FeedbackTableOrderingComposer,
      $$FeedbackTableAnnotationComposer,
      $$FeedbackTableCreateCompanionBuilder,
      $$FeedbackTableUpdateCompanionBuilder,
      (FeedbackData, $$FeedbackTableReferences),
      FeedbackData,
      PrefetchHooks Function({bool profileId, bool destinationId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db, _db.profiles);
  $$PreferencesTableTableManager get preferences =>
      $$PreferencesTableTableManager(_db, _db.preferences);
  $$DestinationsTableTableManager get destinations =>
      $$DestinationsTableTableManager(_db, _db.destinations);
  $$DestinationTagsTableTableManager get destinationTags =>
      $$DestinationTagsTableTableManager(_db, _db.destinationTags);
  $$DestinationImagesTableTableManager get destinationImages =>
      $$DestinationImagesTableTableManager(_db, _db.destinationImages);
  $$TravelEdgesTableTableManager get travelEdges =>
      $$TravelEdgesTableTableManager(_db, _db.travelEdges);
  $$ItinerariesTableTableManager get itineraries =>
      $$ItinerariesTableTableManager(_db, _db.itineraries);
  $$ItineraryItemsTableTableManager get itineraryItems =>
      $$ItineraryItemsTableTableManager(_db, _db.itineraryItems);
  $$OfflineRegionsTableTableManager get offlineRegions =>
      $$OfflineRegionsTableTableManager(_db, _db.offlineRegions);
  $$SyncMetadataTableTableManager get syncMetadata =>
      $$SyncMetadataTableTableManager(_db, _db.syncMetadata);
  $$FeedbackTableTableManager get feedback =>
      $$FeedbackTableTableManager(_db, _db.feedback);
}
