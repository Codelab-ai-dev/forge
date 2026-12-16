// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AthletesTable extends Athletes with TableInfo<$AthletesTable, Athlete> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AthletesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    requiredDuringInsert: false,
    clientDefault: nowUtc,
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
    requiredDuringInsert: false,
    clientDefault: nowUtc,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _birthYearMeta = const VerificationMeta(
    'birthYear',
  );
  @override
  late final GeneratedColumn<int> birthYear = GeneratedColumn<int>(
    'birth_year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heightCmMeta = const VerificationMeta(
    'heightCm',
  );
  @override
  late final GeneratedColumn<double> heightCm = GeneratedColumn<double>(
    'height_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ExperienceLevel, String>
  experienceLevel = GeneratedColumn<String>(
    'experience_level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<ExperienceLevel>($AthletesTable.$converterexperienceLevel);
  static const VerificationMeta _experienceNotesMeta = const VerificationMeta(
    'experienceNotes',
  );
  @override
  late final GeneratedColumn<String> experienceNotes = GeneratedColumn<String>(
    'experience_notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gymDaysPerWeekMeta = const VerificationMeta(
    'gymDaysPerWeek',
  );
  @override
  late final GeneratedColumn<int> gymDaysPerWeek = GeneratedColumn<int>(
    'gym_days_per_week',
    aliasedName,
    false,
    check: () => ComparableExpr(gymDaysPerWeek).isBetweenValues(1, 7),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CardioBaseline, String>
  cardioBaseline = GeneratedColumn<String>(
    'cardio_baseline',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<CardioBaseline>($AthletesTable.$convertercardioBaseline);
  static const VerificationMeta _currentSportMeta = const VerificationMeta(
    'currentSport',
  );
  @override
  late final GeneratedColumn<String> currentSport = GeneratedColumn<String>(
    'current_sport',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _injuryNotesMeta = const VerificationMeta(
    'injuryNotes',
  );
  @override
  late final GeneratedColumn<String> injuryNotes = GeneratedColumn<String>(
    'injury_notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> goals =
      GeneratedColumn<String>(
        'goals',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<String>>($AthletesTable.$convertergoals);
  @override
  late final GeneratedColumnWithTypeConverter<WeightUnit, String>
  preferredUnit = GeneratedColumn<String>(
    'preferred_unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('kg'),
  ).withConverter<WeightUnit>($AthletesTable.$converterpreferredUnit);
  static const VerificationMeta _barbellIncrementKgMeta =
      const VerificationMeta('barbellIncrementKg');
  @override
  late final GeneratedColumn<double> barbellIncrementKg =
      GeneratedColumn<double>(
        'barbell_increment_kg',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(2.5),
      );
  static const VerificationMeta _dumbbellIncrementKgMeta =
      const VerificationMeta('dumbbellIncrementKg');
  @override
  late final GeneratedColumn<double> dumbbellIncrementKg =
      GeneratedColumn<double>(
        'dumbbell_increment_kg',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(2.0),
      );
  static const VerificationMeta _machineIncrementKgMeta =
      const VerificationMeta('machineIncrementKg');
  @override
  late final GeneratedColumn<double> machineIncrementKg =
      GeneratedColumn<double>(
        'machine_increment_kg',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(5.0),
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    displayName,
    birthYear,
    heightCm,
    experienceLevel,
    experienceNotes,
    gymDaysPerWeek,
    cardioBaseline,
    currentSport,
    injuryNotes,
    goals,
    preferredUnit,
    barbellIncrementKg,
    dumbbellIncrementKg,
    machineIncrementKg,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'athletes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Athlete> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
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
    if (data.containsKey('birth_year')) {
      context.handle(
        _birthYearMeta,
        birthYear.isAcceptableOrUnknown(data['birth_year']!, _birthYearMeta),
      );
    }
    if (data.containsKey('height_cm')) {
      context.handle(
        _heightCmMeta,
        heightCm.isAcceptableOrUnknown(data['height_cm']!, _heightCmMeta),
      );
    }
    if (data.containsKey('experience_notes')) {
      context.handle(
        _experienceNotesMeta,
        experienceNotes.isAcceptableOrUnknown(
          data['experience_notes']!,
          _experienceNotesMeta,
        ),
      );
    }
    if (data.containsKey('gym_days_per_week')) {
      context.handle(
        _gymDaysPerWeekMeta,
        gymDaysPerWeek.isAcceptableOrUnknown(
          data['gym_days_per_week']!,
          _gymDaysPerWeekMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_gymDaysPerWeekMeta);
    }
    if (data.containsKey('current_sport')) {
      context.handle(
        _currentSportMeta,
        currentSport.isAcceptableOrUnknown(
          data['current_sport']!,
          _currentSportMeta,
        ),
      );
    }
    if (data.containsKey('injury_notes')) {
      context.handle(
        _injuryNotesMeta,
        injuryNotes.isAcceptableOrUnknown(
          data['injury_notes']!,
          _injuryNotesMeta,
        ),
      );
    }
    if (data.containsKey('barbell_increment_kg')) {
      context.handle(
        _barbellIncrementKgMeta,
        barbellIncrementKg.isAcceptableOrUnknown(
          data['barbell_increment_kg']!,
          _barbellIncrementKgMeta,
        ),
      );
    }
    if (data.containsKey('dumbbell_increment_kg')) {
      context.handle(
        _dumbbellIncrementKgMeta,
        dumbbellIncrementKg.isAcceptableOrUnknown(
          data['dumbbell_increment_kg']!,
          _dumbbellIncrementKgMeta,
        ),
      );
    }
    if (data.containsKey('machine_increment_kg')) {
      context.handle(
        _machineIncrementKgMeta,
        machineIncrementKg.isAcceptableOrUnknown(
          data['machine_increment_kg']!,
          _machineIncrementKgMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Athlete map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Athlete(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      birthYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}birth_year'],
      ),
      heightCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}height_cm'],
      ),
      experienceLevel: $AthletesTable.$converterexperienceLevel.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}experience_level'],
        )!,
      ),
      experienceNotes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}experience_notes'],
      ),
      gymDaysPerWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gym_days_per_week'],
      )!,
      cardioBaseline: $AthletesTable.$convertercardioBaseline.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}cardio_baseline'],
        )!,
      ),
      currentSport: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}current_sport'],
      ),
      injuryNotes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}injury_notes'],
      ),
      goals: $AthletesTable.$convertergoals.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}goals'],
        )!,
      ),
      preferredUnit: $AthletesTable.$converterpreferredUnit.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}preferred_unit'],
        )!,
      ),
      barbellIncrementKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}barbell_increment_kg'],
      )!,
      dumbbellIncrementKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}dumbbell_increment_kg'],
      )!,
      machineIncrementKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}machine_increment_kg'],
      )!,
    );
  }

  @override
  $AthletesTable createAlias(String alias) {
    return $AthletesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ExperienceLevel, String, String>
  $converterexperienceLevel = const EnumNameConverter<ExperienceLevel>(
    ExperienceLevel.values,
  );
  static JsonTypeConverter2<CardioBaseline, String, String>
  $convertercardioBaseline = const EnumNameConverter<CardioBaseline>(
    CardioBaseline.values,
  );
  static TypeConverter<List<String>, String> $convertergoals =
      const StringListConverter();
  static JsonTypeConverter2<WeightUnit, String, String>
  $converterpreferredUnit = const EnumNameConverter<WeightUnit>(
    WeightUnit.values,
  );
}

class Athlete extends DataClass implements Insertable<Athlete> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String displayName;

  /// Approximate year of birth; age is derived so it never goes stale.
  final int? birthYear;
  final double? heightCm;
  final ExperienceLevel experienceLevel;
  final String? experienceNotes;
  final int gymDaysPerWeek;
  final CardioBaseline cardioBaseline;
  final String? currentSport;
  final String? injuryNotes;
  final List<String> goals;
  final WeightUnit preferredUnit;

  /// Smallest load jump available, in kg, used to round recommendations.
  final double barbellIncrementKg;
  final double dumbbellIncrementKg;
  final double machineIncrementKg;
  const Athlete({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.displayName,
    this.birthYear,
    this.heightCm,
    required this.experienceLevel,
    this.experienceNotes,
    required this.gymDaysPerWeek,
    required this.cardioBaseline,
    this.currentSport,
    this.injuryNotes,
    required this.goals,
    required this.preferredUnit,
    required this.barbellIncrementKg,
    required this.dumbbellIncrementKg,
    required this.machineIncrementKg,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['display_name'] = Variable<String>(displayName);
    if (!nullToAbsent || birthYear != null) {
      map['birth_year'] = Variable<int>(birthYear);
    }
    if (!nullToAbsent || heightCm != null) {
      map['height_cm'] = Variable<double>(heightCm);
    }
    {
      map['experience_level'] = Variable<String>(
        $AthletesTable.$converterexperienceLevel.toSql(experienceLevel),
      );
    }
    if (!nullToAbsent || experienceNotes != null) {
      map['experience_notes'] = Variable<String>(experienceNotes);
    }
    map['gym_days_per_week'] = Variable<int>(gymDaysPerWeek);
    {
      map['cardio_baseline'] = Variable<String>(
        $AthletesTable.$convertercardioBaseline.toSql(cardioBaseline),
      );
    }
    if (!nullToAbsent || currentSport != null) {
      map['current_sport'] = Variable<String>(currentSport);
    }
    if (!nullToAbsent || injuryNotes != null) {
      map['injury_notes'] = Variable<String>(injuryNotes);
    }
    {
      map['goals'] = Variable<String>(
        $AthletesTable.$convertergoals.toSql(goals),
      );
    }
    {
      map['preferred_unit'] = Variable<String>(
        $AthletesTable.$converterpreferredUnit.toSql(preferredUnit),
      );
    }
    map['barbell_increment_kg'] = Variable<double>(barbellIncrementKg);
    map['dumbbell_increment_kg'] = Variable<double>(dumbbellIncrementKg);
    map['machine_increment_kg'] = Variable<double>(machineIncrementKg);
    return map;
  }

  AthletesCompanion toCompanion(bool nullToAbsent) {
    return AthletesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      displayName: Value(displayName),
      birthYear: birthYear == null && nullToAbsent
          ? const Value.absent()
          : Value(birthYear),
      heightCm: heightCm == null && nullToAbsent
          ? const Value.absent()
          : Value(heightCm),
      experienceLevel: Value(experienceLevel),
      experienceNotes: experienceNotes == null && nullToAbsent
          ? const Value.absent()
          : Value(experienceNotes),
      gymDaysPerWeek: Value(gymDaysPerWeek),
      cardioBaseline: Value(cardioBaseline),
      currentSport: currentSport == null && nullToAbsent
          ? const Value.absent()
          : Value(currentSport),
      injuryNotes: injuryNotes == null && nullToAbsent
          ? const Value.absent()
          : Value(injuryNotes),
      goals: Value(goals),
      preferredUnit: Value(preferredUnit),
      barbellIncrementKg: Value(barbellIncrementKg),
      dumbbellIncrementKg: Value(dumbbellIncrementKg),
      machineIncrementKg: Value(machineIncrementKg),
    );
  }

  factory Athlete.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Athlete(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      displayName: serializer.fromJson<String>(json['displayName']),
      birthYear: serializer.fromJson<int?>(json['birthYear']),
      heightCm: serializer.fromJson<double?>(json['heightCm']),
      experienceLevel: $AthletesTable.$converterexperienceLevel.fromJson(
        serializer.fromJson<String>(json['experienceLevel']),
      ),
      experienceNotes: serializer.fromJson<String?>(json['experienceNotes']),
      gymDaysPerWeek: serializer.fromJson<int>(json['gymDaysPerWeek']),
      cardioBaseline: $AthletesTable.$convertercardioBaseline.fromJson(
        serializer.fromJson<String>(json['cardioBaseline']),
      ),
      currentSport: serializer.fromJson<String?>(json['currentSport']),
      injuryNotes: serializer.fromJson<String?>(json['injuryNotes']),
      goals: serializer.fromJson<List<String>>(json['goals']),
      preferredUnit: $AthletesTable.$converterpreferredUnit.fromJson(
        serializer.fromJson<String>(json['preferredUnit']),
      ),
      barbellIncrementKg: serializer.fromJson<double>(
        json['barbellIncrementKg'],
      ),
      dumbbellIncrementKg: serializer.fromJson<double>(
        json['dumbbellIncrementKg'],
      ),
      machineIncrementKg: serializer.fromJson<double>(
        json['machineIncrementKg'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'displayName': serializer.toJson<String>(displayName),
      'birthYear': serializer.toJson<int?>(birthYear),
      'heightCm': serializer.toJson<double?>(heightCm),
      'experienceLevel': serializer.toJson<String>(
        $AthletesTable.$converterexperienceLevel.toJson(experienceLevel),
      ),
      'experienceNotes': serializer.toJson<String?>(experienceNotes),
      'gymDaysPerWeek': serializer.toJson<int>(gymDaysPerWeek),
      'cardioBaseline': serializer.toJson<String>(
        $AthletesTable.$convertercardioBaseline.toJson(cardioBaseline),
      ),
      'currentSport': serializer.toJson<String?>(currentSport),
      'injuryNotes': serializer.toJson<String?>(injuryNotes),
      'goals': serializer.toJson<List<String>>(goals),
      'preferredUnit': serializer.toJson<String>(
        $AthletesTable.$converterpreferredUnit.toJson(preferredUnit),
      ),
      'barbellIncrementKg': serializer.toJson<double>(barbellIncrementKg),
      'dumbbellIncrementKg': serializer.toJson<double>(dumbbellIncrementKg),
      'machineIncrementKg': serializer.toJson<double>(machineIncrementKg),
    };
  }

  Athlete copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? displayName,
    Value<int?> birthYear = const Value.absent(),
    Value<double?> heightCm = const Value.absent(),
    ExperienceLevel? experienceLevel,
    Value<String?> experienceNotes = const Value.absent(),
    int? gymDaysPerWeek,
    CardioBaseline? cardioBaseline,
    Value<String?> currentSport = const Value.absent(),
    Value<String?> injuryNotes = const Value.absent(),
    List<String>? goals,
    WeightUnit? preferredUnit,
    double? barbellIncrementKg,
    double? dumbbellIncrementKg,
    double? machineIncrementKg,
  }) => Athlete(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    displayName: displayName ?? this.displayName,
    birthYear: birthYear.present ? birthYear.value : this.birthYear,
    heightCm: heightCm.present ? heightCm.value : this.heightCm,
    experienceLevel: experienceLevel ?? this.experienceLevel,
    experienceNotes: experienceNotes.present
        ? experienceNotes.value
        : this.experienceNotes,
    gymDaysPerWeek: gymDaysPerWeek ?? this.gymDaysPerWeek,
    cardioBaseline: cardioBaseline ?? this.cardioBaseline,
    currentSport: currentSport.present ? currentSport.value : this.currentSport,
    injuryNotes: injuryNotes.present ? injuryNotes.value : this.injuryNotes,
    goals: goals ?? this.goals,
    preferredUnit: preferredUnit ?? this.preferredUnit,
    barbellIncrementKg: barbellIncrementKg ?? this.barbellIncrementKg,
    dumbbellIncrementKg: dumbbellIncrementKg ?? this.dumbbellIncrementKg,
    machineIncrementKg: machineIncrementKg ?? this.machineIncrementKg,
  );
  Athlete copyWithCompanion(AthletesCompanion data) {
    return Athlete(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      birthYear: data.birthYear.present ? data.birthYear.value : this.birthYear,
      heightCm: data.heightCm.present ? data.heightCm.value : this.heightCm,
      experienceLevel: data.experienceLevel.present
          ? data.experienceLevel.value
          : this.experienceLevel,
      experienceNotes: data.experienceNotes.present
          ? data.experienceNotes.value
          : this.experienceNotes,
      gymDaysPerWeek: data.gymDaysPerWeek.present
          ? data.gymDaysPerWeek.value
          : this.gymDaysPerWeek,
      cardioBaseline: data.cardioBaseline.present
          ? data.cardioBaseline.value
          : this.cardioBaseline,
      currentSport: data.currentSport.present
          ? data.currentSport.value
          : this.currentSport,
      injuryNotes: data.injuryNotes.present
          ? data.injuryNotes.value
          : this.injuryNotes,
      goals: data.goals.present ? data.goals.value : this.goals,
      preferredUnit: data.preferredUnit.present
          ? data.preferredUnit.value
          : this.preferredUnit,
      barbellIncrementKg: data.barbellIncrementKg.present
          ? data.barbellIncrementKg.value
          : this.barbellIncrementKg,
      dumbbellIncrementKg: data.dumbbellIncrementKg.present
          ? data.dumbbellIncrementKg.value
          : this.dumbbellIncrementKg,
      machineIncrementKg: data.machineIncrementKg.present
          ? data.machineIncrementKg.value
          : this.machineIncrementKg,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Athlete(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('displayName: $displayName, ')
          ..write('birthYear: $birthYear, ')
          ..write('heightCm: $heightCm, ')
          ..write('experienceLevel: $experienceLevel, ')
          ..write('experienceNotes: $experienceNotes, ')
          ..write('gymDaysPerWeek: $gymDaysPerWeek, ')
          ..write('cardioBaseline: $cardioBaseline, ')
          ..write('currentSport: $currentSport, ')
          ..write('injuryNotes: $injuryNotes, ')
          ..write('goals: $goals, ')
          ..write('preferredUnit: $preferredUnit, ')
          ..write('barbellIncrementKg: $barbellIncrementKg, ')
          ..write('dumbbellIncrementKg: $dumbbellIncrementKg, ')
          ..write('machineIncrementKg: $machineIncrementKg')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    displayName,
    birthYear,
    heightCm,
    experienceLevel,
    experienceNotes,
    gymDaysPerWeek,
    cardioBaseline,
    currentSport,
    injuryNotes,
    goals,
    preferredUnit,
    barbellIncrementKg,
    dumbbellIncrementKg,
    machineIncrementKg,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Athlete &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.displayName == this.displayName &&
          other.birthYear == this.birthYear &&
          other.heightCm == this.heightCm &&
          other.experienceLevel == this.experienceLevel &&
          other.experienceNotes == this.experienceNotes &&
          other.gymDaysPerWeek == this.gymDaysPerWeek &&
          other.cardioBaseline == this.cardioBaseline &&
          other.currentSport == this.currentSport &&
          other.injuryNotes == this.injuryNotes &&
          other.goals == this.goals &&
          other.preferredUnit == this.preferredUnit &&
          other.barbellIncrementKg == this.barbellIncrementKg &&
          other.dumbbellIncrementKg == this.dumbbellIncrementKg &&
          other.machineIncrementKg == this.machineIncrementKg);
}

class AthletesCompanion extends UpdateCompanion<Athlete> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> displayName;
  final Value<int?> birthYear;
  final Value<double?> heightCm;
  final Value<ExperienceLevel> experienceLevel;
  final Value<String?> experienceNotes;
  final Value<int> gymDaysPerWeek;
  final Value<CardioBaseline> cardioBaseline;
  final Value<String?> currentSport;
  final Value<String?> injuryNotes;
  final Value<List<String>> goals;
  final Value<WeightUnit> preferredUnit;
  final Value<double> barbellIncrementKg;
  final Value<double> dumbbellIncrementKg;
  final Value<double> machineIncrementKg;
  final Value<int> rowid;
  const AthletesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.displayName = const Value.absent(),
    this.birthYear = const Value.absent(),
    this.heightCm = const Value.absent(),
    this.experienceLevel = const Value.absent(),
    this.experienceNotes = const Value.absent(),
    this.gymDaysPerWeek = const Value.absent(),
    this.cardioBaseline = const Value.absent(),
    this.currentSport = const Value.absent(),
    this.injuryNotes = const Value.absent(),
    this.goals = const Value.absent(),
    this.preferredUnit = const Value.absent(),
    this.barbellIncrementKg = const Value.absent(),
    this.dumbbellIncrementKg = const Value.absent(),
    this.machineIncrementKg = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AthletesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String displayName,
    this.birthYear = const Value.absent(),
    this.heightCm = const Value.absent(),
    required ExperienceLevel experienceLevel,
    this.experienceNotes = const Value.absent(),
    required int gymDaysPerWeek,
    required CardioBaseline cardioBaseline,
    this.currentSport = const Value.absent(),
    this.injuryNotes = const Value.absent(),
    this.goals = const Value.absent(),
    this.preferredUnit = const Value.absent(),
    this.barbellIncrementKg = const Value.absent(),
    this.dumbbellIncrementKg = const Value.absent(),
    this.machineIncrementKg = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : displayName = Value(displayName),
       experienceLevel = Value(experienceLevel),
       gymDaysPerWeek = Value(gymDaysPerWeek),
       cardioBaseline = Value(cardioBaseline);
  static Insertable<Athlete> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? displayName,
    Expression<int>? birthYear,
    Expression<double>? heightCm,
    Expression<String>? experienceLevel,
    Expression<String>? experienceNotes,
    Expression<int>? gymDaysPerWeek,
    Expression<String>? cardioBaseline,
    Expression<String>? currentSport,
    Expression<String>? injuryNotes,
    Expression<String>? goals,
    Expression<String>? preferredUnit,
    Expression<double>? barbellIncrementKg,
    Expression<double>? dumbbellIncrementKg,
    Expression<double>? machineIncrementKg,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (displayName != null) 'display_name': displayName,
      if (birthYear != null) 'birth_year': birthYear,
      if (heightCm != null) 'height_cm': heightCm,
      if (experienceLevel != null) 'experience_level': experienceLevel,
      if (experienceNotes != null) 'experience_notes': experienceNotes,
      if (gymDaysPerWeek != null) 'gym_days_per_week': gymDaysPerWeek,
      if (cardioBaseline != null) 'cardio_baseline': cardioBaseline,
      if (currentSport != null) 'current_sport': currentSport,
      if (injuryNotes != null) 'injury_notes': injuryNotes,
      if (goals != null) 'goals': goals,
      if (preferredUnit != null) 'preferred_unit': preferredUnit,
      if (barbellIncrementKg != null)
        'barbell_increment_kg': barbellIncrementKg,
      if (dumbbellIncrementKg != null)
        'dumbbell_increment_kg': dumbbellIncrementKg,
      if (machineIncrementKg != null)
        'machine_increment_kg': machineIncrementKg,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AthletesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? displayName,
    Value<int?>? birthYear,
    Value<double?>? heightCm,
    Value<ExperienceLevel>? experienceLevel,
    Value<String?>? experienceNotes,
    Value<int>? gymDaysPerWeek,
    Value<CardioBaseline>? cardioBaseline,
    Value<String?>? currentSport,
    Value<String?>? injuryNotes,
    Value<List<String>>? goals,
    Value<WeightUnit>? preferredUnit,
    Value<double>? barbellIncrementKg,
    Value<double>? dumbbellIncrementKg,
    Value<double>? machineIncrementKg,
    Value<int>? rowid,
  }) {
    return AthletesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      displayName: displayName ?? this.displayName,
      birthYear: birthYear ?? this.birthYear,
      heightCm: heightCm ?? this.heightCm,
      experienceLevel: experienceLevel ?? this.experienceLevel,
      experienceNotes: experienceNotes ?? this.experienceNotes,
      gymDaysPerWeek: gymDaysPerWeek ?? this.gymDaysPerWeek,
      cardioBaseline: cardioBaseline ?? this.cardioBaseline,
      currentSport: currentSport ?? this.currentSport,
      injuryNotes: injuryNotes ?? this.injuryNotes,
      goals: goals ?? this.goals,
      preferredUnit: preferredUnit ?? this.preferredUnit,
      barbellIncrementKg: barbellIncrementKg ?? this.barbellIncrementKg,
      dumbbellIncrementKg: dumbbellIncrementKg ?? this.dumbbellIncrementKg,
      machineIncrementKg: machineIncrementKg ?? this.machineIncrementKg,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (birthYear.present) {
      map['birth_year'] = Variable<int>(birthYear.value);
    }
    if (heightCm.present) {
      map['height_cm'] = Variable<double>(heightCm.value);
    }
    if (experienceLevel.present) {
      map['experience_level'] = Variable<String>(
        $AthletesTable.$converterexperienceLevel.toSql(experienceLevel.value),
      );
    }
    if (experienceNotes.present) {
      map['experience_notes'] = Variable<String>(experienceNotes.value);
    }
    if (gymDaysPerWeek.present) {
      map['gym_days_per_week'] = Variable<int>(gymDaysPerWeek.value);
    }
    if (cardioBaseline.present) {
      map['cardio_baseline'] = Variable<String>(
        $AthletesTable.$convertercardioBaseline.toSql(cardioBaseline.value),
      );
    }
    if (currentSport.present) {
      map['current_sport'] = Variable<String>(currentSport.value);
    }
    if (injuryNotes.present) {
      map['injury_notes'] = Variable<String>(injuryNotes.value);
    }
    if (goals.present) {
      map['goals'] = Variable<String>(
        $AthletesTable.$convertergoals.toSql(goals.value),
      );
    }
    if (preferredUnit.present) {
      map['preferred_unit'] = Variable<String>(
        $AthletesTable.$converterpreferredUnit.toSql(preferredUnit.value),
      );
    }
    if (barbellIncrementKg.present) {
      map['barbell_increment_kg'] = Variable<double>(barbellIncrementKg.value);
    }
    if (dumbbellIncrementKg.present) {
      map['dumbbell_increment_kg'] = Variable<double>(
        dumbbellIncrementKg.value,
      );
    }
    if (machineIncrementKg.present) {
      map['machine_increment_kg'] = Variable<double>(machineIncrementKg.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AthletesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('displayName: $displayName, ')
          ..write('birthYear: $birthYear, ')
          ..write('heightCm: $heightCm, ')
          ..write('experienceLevel: $experienceLevel, ')
          ..write('experienceNotes: $experienceNotes, ')
          ..write('gymDaysPerWeek: $gymDaysPerWeek, ')
          ..write('cardioBaseline: $cardioBaseline, ')
          ..write('currentSport: $currentSport, ')
          ..write('injuryNotes: $injuryNotes, ')
          ..write('goals: $goals, ')
          ..write('preferredUnit: $preferredUnit, ')
          ..write('barbellIncrementKg: $barbellIncrementKg, ')
          ..write('dumbbellIncrementKg: $dumbbellIncrementKg, ')
          ..write('machineIncrementKg: $machineIncrementKg, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AthleteMeasurementsTable extends AthleteMeasurements
    with TableInfo<$AthleteMeasurementsTable, AthleteMeasurement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AthleteMeasurementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    requiredDuringInsert: false,
    clientDefault: nowUtc,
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
    requiredDuringInsert: false,
    clientDefault: nowUtc,
  );
  static const VerificationMeta _editedAtMeta = const VerificationMeta(
    'editedAt',
  );
  @override
  late final GeneratedColumn<DateTime> editedAt = GeneratedColumn<DateTime>(
    'edited_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _athleteIdMeta = const VerificationMeta(
    'athleteId',
  );
  @override
  late final GeneratedColumn<String> athleteId = GeneratedColumn<String>(
    'athlete_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES athletes (id) ON DELETE RESTRICT',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, String> measuredOn =
      GeneratedColumn<String>(
        'measured_on',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>(
        $AthleteMeasurementsTable.$convertermeasuredOn,
      );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    true,
    check: () => ComparableExpr(weightKg).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _waistCmMeta = const VerificationMeta(
    'waistCm',
  );
  @override
  late final GeneratedColumn<double> waistCm = GeneratedColumn<double>(
    'waist_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hipCmMeta = const VerificationMeta('hipCm');
  @override
  late final GeneratedColumn<double> hipCm = GeneratedColumn<double>(
    'hip_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chestCmMeta = const VerificationMeta(
    'chestCm',
  );
  @override
  late final GeneratedColumn<double> chestCm = GeneratedColumn<double>(
    'chest_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _armCmMeta = const VerificationMeta('armCm');
  @override
  late final GeneratedColumn<double> armCm = GeneratedColumn<double>(
    'arm_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thighCmMeta = const VerificationMeta(
    'thighCm',
  );
  @override
  late final GeneratedColumn<double> thighCm = GeneratedColumn<double>(
    'thigh_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bodyFatPercentMeta = const VerificationMeta(
    'bodyFatPercent',
  );
  @override
  late final GeneratedColumn<double> bodyFatPercent = GeneratedColumn<double>(
    'body_fat_percent',
    aliasedName,
    true,
    check: () => ComparableExpr(bodyFatPercent).isBetweenValues(1, 70),
    type: DriftSqlType.double,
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
    id,
    createdAt,
    updatedAt,
    editedAt,
    athleteId,
    measuredOn,
    weightKg,
    waistCm,
    hipCm,
    chestCm,
    armCm,
    thighCm,
    bodyFatPercent,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'athlete_measurements';
  @override
  VerificationContext validateIntegrity(
    Insertable<AthleteMeasurement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('edited_at')) {
      context.handle(
        _editedAtMeta,
        editedAt.isAcceptableOrUnknown(data['edited_at']!, _editedAtMeta),
      );
    }
    if (data.containsKey('athlete_id')) {
      context.handle(
        _athleteIdMeta,
        athleteId.isAcceptableOrUnknown(data['athlete_id']!, _athleteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_athleteIdMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    }
    if (data.containsKey('waist_cm')) {
      context.handle(
        _waistCmMeta,
        waistCm.isAcceptableOrUnknown(data['waist_cm']!, _waistCmMeta),
      );
    }
    if (data.containsKey('hip_cm')) {
      context.handle(
        _hipCmMeta,
        hipCm.isAcceptableOrUnknown(data['hip_cm']!, _hipCmMeta),
      );
    }
    if (data.containsKey('chest_cm')) {
      context.handle(
        _chestCmMeta,
        chestCm.isAcceptableOrUnknown(data['chest_cm']!, _chestCmMeta),
      );
    }
    if (data.containsKey('arm_cm')) {
      context.handle(
        _armCmMeta,
        armCm.isAcceptableOrUnknown(data['arm_cm']!, _armCmMeta),
      );
    }
    if (data.containsKey('thigh_cm')) {
      context.handle(
        _thighCmMeta,
        thighCm.isAcceptableOrUnknown(data['thigh_cm']!, _thighCmMeta),
      );
    }
    if (data.containsKey('body_fat_percent')) {
      context.handle(
        _bodyFatPercentMeta,
        bodyFatPercent.isAcceptableOrUnknown(
          data['body_fat_percent']!,
          _bodyFatPercentMeta,
        ),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AthleteMeasurement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AthleteMeasurement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      editedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}edited_at'],
      ),
      athleteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}athlete_id'],
      )!,
      measuredOn: $AthleteMeasurementsTable.$convertermeasuredOn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}measured_on'],
        )!,
      ),
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      ),
      waistCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}waist_cm'],
      ),
      hipCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}hip_cm'],
      ),
      chestCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}chest_cm'],
      ),
      armCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}arm_cm'],
      ),
      thighCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}thigh_cm'],
      ),
      bodyFatPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}body_fat_percent'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $AthleteMeasurementsTable createAlias(String alias) {
    return $AthleteMeasurementsTable(attachedDatabase, alias);
  }

  static TypeConverter<LocalDate, String> $convertermeasuredOn =
      const LocalDateConverter();
}

class AthleteMeasurement extends DataClass
    implements Insertable<AthleteMeasurement> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? editedAt;
  final String athleteId;
  final LocalDate measuredOn;
  final double? weightKg;
  final double? waistCm;
  final double? hipCm;
  final double? chestCm;
  final double? armCm;
  final double? thighCm;
  final double? bodyFatPercent;
  final String? notes;
  const AthleteMeasurement({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.editedAt,
    required this.athleteId,
    required this.measuredOn,
    this.weightKg,
    this.waistCm,
    this.hipCm,
    this.chestCm,
    this.armCm,
    this.thighCm,
    this.bodyFatPercent,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || editedAt != null) {
      map['edited_at'] = Variable<DateTime>(editedAt);
    }
    map['athlete_id'] = Variable<String>(athleteId);
    {
      map['measured_on'] = Variable<String>(
        $AthleteMeasurementsTable.$convertermeasuredOn.toSql(measuredOn),
      );
    }
    if (!nullToAbsent || weightKg != null) {
      map['weight_kg'] = Variable<double>(weightKg);
    }
    if (!nullToAbsent || waistCm != null) {
      map['waist_cm'] = Variable<double>(waistCm);
    }
    if (!nullToAbsent || hipCm != null) {
      map['hip_cm'] = Variable<double>(hipCm);
    }
    if (!nullToAbsent || chestCm != null) {
      map['chest_cm'] = Variable<double>(chestCm);
    }
    if (!nullToAbsent || armCm != null) {
      map['arm_cm'] = Variable<double>(armCm);
    }
    if (!nullToAbsent || thighCm != null) {
      map['thigh_cm'] = Variable<double>(thighCm);
    }
    if (!nullToAbsent || bodyFatPercent != null) {
      map['body_fat_percent'] = Variable<double>(bodyFatPercent);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  AthleteMeasurementsCompanion toCompanion(bool nullToAbsent) {
    return AthleteMeasurementsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      editedAt: editedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(editedAt),
      athleteId: Value(athleteId),
      measuredOn: Value(measuredOn),
      weightKg: weightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(weightKg),
      waistCm: waistCm == null && nullToAbsent
          ? const Value.absent()
          : Value(waistCm),
      hipCm: hipCm == null && nullToAbsent
          ? const Value.absent()
          : Value(hipCm),
      chestCm: chestCm == null && nullToAbsent
          ? const Value.absent()
          : Value(chestCm),
      armCm: armCm == null && nullToAbsent
          ? const Value.absent()
          : Value(armCm),
      thighCm: thighCm == null && nullToAbsent
          ? const Value.absent()
          : Value(thighCm),
      bodyFatPercent: bodyFatPercent == null && nullToAbsent
          ? const Value.absent()
          : Value(bodyFatPercent),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory AthleteMeasurement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AthleteMeasurement(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      editedAt: serializer.fromJson<DateTime?>(json['editedAt']),
      athleteId: serializer.fromJson<String>(json['athleteId']),
      measuredOn: serializer.fromJson<LocalDate>(json['measuredOn']),
      weightKg: serializer.fromJson<double?>(json['weightKg']),
      waistCm: serializer.fromJson<double?>(json['waistCm']),
      hipCm: serializer.fromJson<double?>(json['hipCm']),
      chestCm: serializer.fromJson<double?>(json['chestCm']),
      armCm: serializer.fromJson<double?>(json['armCm']),
      thighCm: serializer.fromJson<double?>(json['thighCm']),
      bodyFatPercent: serializer.fromJson<double?>(json['bodyFatPercent']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'editedAt': serializer.toJson<DateTime?>(editedAt),
      'athleteId': serializer.toJson<String>(athleteId),
      'measuredOn': serializer.toJson<LocalDate>(measuredOn),
      'weightKg': serializer.toJson<double?>(weightKg),
      'waistCm': serializer.toJson<double?>(waistCm),
      'hipCm': serializer.toJson<double?>(hipCm),
      'chestCm': serializer.toJson<double?>(chestCm),
      'armCm': serializer.toJson<double?>(armCm),
      'thighCm': serializer.toJson<double?>(thighCm),
      'bodyFatPercent': serializer.toJson<double?>(bodyFatPercent),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  AthleteMeasurement copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> editedAt = const Value.absent(),
    String? athleteId,
    LocalDate? measuredOn,
    Value<double?> weightKg = const Value.absent(),
    Value<double?> waistCm = const Value.absent(),
    Value<double?> hipCm = const Value.absent(),
    Value<double?> chestCm = const Value.absent(),
    Value<double?> armCm = const Value.absent(),
    Value<double?> thighCm = const Value.absent(),
    Value<double?> bodyFatPercent = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => AthleteMeasurement(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    editedAt: editedAt.present ? editedAt.value : this.editedAt,
    athleteId: athleteId ?? this.athleteId,
    measuredOn: measuredOn ?? this.measuredOn,
    weightKg: weightKg.present ? weightKg.value : this.weightKg,
    waistCm: waistCm.present ? waistCm.value : this.waistCm,
    hipCm: hipCm.present ? hipCm.value : this.hipCm,
    chestCm: chestCm.present ? chestCm.value : this.chestCm,
    armCm: armCm.present ? armCm.value : this.armCm,
    thighCm: thighCm.present ? thighCm.value : this.thighCm,
    bodyFatPercent: bodyFatPercent.present
        ? bodyFatPercent.value
        : this.bodyFatPercent,
    notes: notes.present ? notes.value : this.notes,
  );
  AthleteMeasurement copyWithCompanion(AthleteMeasurementsCompanion data) {
    return AthleteMeasurement(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      athleteId: data.athleteId.present ? data.athleteId.value : this.athleteId,
      measuredOn: data.measuredOn.present
          ? data.measuredOn.value
          : this.measuredOn,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      waistCm: data.waistCm.present ? data.waistCm.value : this.waistCm,
      hipCm: data.hipCm.present ? data.hipCm.value : this.hipCm,
      chestCm: data.chestCm.present ? data.chestCm.value : this.chestCm,
      armCm: data.armCm.present ? data.armCm.value : this.armCm,
      thighCm: data.thighCm.present ? data.thighCm.value : this.thighCm,
      bodyFatPercent: data.bodyFatPercent.present
          ? data.bodyFatPercent.value
          : this.bodyFatPercent,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AthleteMeasurement(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('editedAt: $editedAt, ')
          ..write('athleteId: $athleteId, ')
          ..write('measuredOn: $measuredOn, ')
          ..write('weightKg: $weightKg, ')
          ..write('waistCm: $waistCm, ')
          ..write('hipCm: $hipCm, ')
          ..write('chestCm: $chestCm, ')
          ..write('armCm: $armCm, ')
          ..write('thighCm: $thighCm, ')
          ..write('bodyFatPercent: $bodyFatPercent, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    editedAt,
    athleteId,
    measuredOn,
    weightKg,
    waistCm,
    hipCm,
    chestCm,
    armCm,
    thighCm,
    bodyFatPercent,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AthleteMeasurement &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.editedAt == this.editedAt &&
          other.athleteId == this.athleteId &&
          other.measuredOn == this.measuredOn &&
          other.weightKg == this.weightKg &&
          other.waistCm == this.waistCm &&
          other.hipCm == this.hipCm &&
          other.chestCm == this.chestCm &&
          other.armCm == this.armCm &&
          other.thighCm == this.thighCm &&
          other.bodyFatPercent == this.bodyFatPercent &&
          other.notes == this.notes);
}

class AthleteMeasurementsCompanion extends UpdateCompanion<AthleteMeasurement> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> editedAt;
  final Value<String> athleteId;
  final Value<LocalDate> measuredOn;
  final Value<double?> weightKg;
  final Value<double?> waistCm;
  final Value<double?> hipCm;
  final Value<double?> chestCm;
  final Value<double?> armCm;
  final Value<double?> thighCm;
  final Value<double?> bodyFatPercent;
  final Value<String?> notes;
  final Value<int> rowid;
  const AthleteMeasurementsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.athleteId = const Value.absent(),
    this.measuredOn = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.waistCm = const Value.absent(),
    this.hipCm = const Value.absent(),
    this.chestCm = const Value.absent(),
    this.armCm = const Value.absent(),
    this.thighCm = const Value.absent(),
    this.bodyFatPercent = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AthleteMeasurementsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.editedAt = const Value.absent(),
    required String athleteId,
    required LocalDate measuredOn,
    this.weightKg = const Value.absent(),
    this.waistCm = const Value.absent(),
    this.hipCm = const Value.absent(),
    this.chestCm = const Value.absent(),
    this.armCm = const Value.absent(),
    this.thighCm = const Value.absent(),
    this.bodyFatPercent = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : athleteId = Value(athleteId),
       measuredOn = Value(measuredOn);
  static Insertable<AthleteMeasurement> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? editedAt,
    Expression<String>? athleteId,
    Expression<String>? measuredOn,
    Expression<double>? weightKg,
    Expression<double>? waistCm,
    Expression<double>? hipCm,
    Expression<double>? chestCm,
    Expression<double>? armCm,
    Expression<double>? thighCm,
    Expression<double>? bodyFatPercent,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (editedAt != null) 'edited_at': editedAt,
      if (athleteId != null) 'athlete_id': athleteId,
      if (measuredOn != null) 'measured_on': measuredOn,
      if (weightKg != null) 'weight_kg': weightKg,
      if (waistCm != null) 'waist_cm': waistCm,
      if (hipCm != null) 'hip_cm': hipCm,
      if (chestCm != null) 'chest_cm': chestCm,
      if (armCm != null) 'arm_cm': armCm,
      if (thighCm != null) 'thigh_cm': thighCm,
      if (bodyFatPercent != null) 'body_fat_percent': bodyFatPercent,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AthleteMeasurementsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? editedAt,
    Value<String>? athleteId,
    Value<LocalDate>? measuredOn,
    Value<double?>? weightKg,
    Value<double?>? waistCm,
    Value<double?>? hipCm,
    Value<double?>? chestCm,
    Value<double?>? armCm,
    Value<double?>? thighCm,
    Value<double?>? bodyFatPercent,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return AthleteMeasurementsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      editedAt: editedAt ?? this.editedAt,
      athleteId: athleteId ?? this.athleteId,
      measuredOn: measuredOn ?? this.measuredOn,
      weightKg: weightKg ?? this.weightKg,
      waistCm: waistCm ?? this.waistCm,
      hipCm: hipCm ?? this.hipCm,
      chestCm: chestCm ?? this.chestCm,
      armCm: armCm ?? this.armCm,
      thighCm: thighCm ?? this.thighCm,
      bodyFatPercent: bodyFatPercent ?? this.bodyFatPercent,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (editedAt.present) {
      map['edited_at'] = Variable<DateTime>(editedAt.value);
    }
    if (athleteId.present) {
      map['athlete_id'] = Variable<String>(athleteId.value);
    }
    if (measuredOn.present) {
      map['measured_on'] = Variable<String>(
        $AthleteMeasurementsTable.$convertermeasuredOn.toSql(measuredOn.value),
      );
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (waistCm.present) {
      map['waist_cm'] = Variable<double>(waistCm.value);
    }
    if (hipCm.present) {
      map['hip_cm'] = Variable<double>(hipCm.value);
    }
    if (chestCm.present) {
      map['chest_cm'] = Variable<double>(chestCm.value);
    }
    if (armCm.present) {
      map['arm_cm'] = Variable<double>(armCm.value);
    }
    if (thighCm.present) {
      map['thigh_cm'] = Variable<double>(thighCm.value);
    }
    if (bodyFatPercent.present) {
      map['body_fat_percent'] = Variable<double>(bodyFatPercent.value);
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
    return (StringBuffer('AthleteMeasurementsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('editedAt: $editedAt, ')
          ..write('athleteId: $athleteId, ')
          ..write('measuredOn: $measuredOn, ')
          ..write('weightKg: $weightKg, ')
          ..write('waistCm: $waistCm, ')
          ..write('hipCm: $hipCm, ')
          ..write('chestCm: $chestCm, ')
          ..write('armCm: $armCm, ')
          ..write('thighCm: $thighCm, ')
          ..write('bodyFatPercent: $bodyFatPercent, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MeasurementPhotosTable extends MeasurementPhotos
    with TableInfo<$MeasurementPhotosTable, MeasurementPhoto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MeasurementPhotosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _measurementIdMeta = const VerificationMeta(
    'measurementId',
  );
  @override
  late final GeneratedColumn<String> measurementId = GeneratedColumn<String>(
    'measurement_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES athlete_measurements (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _relativePathMeta = const VerificationMeta(
    'relativePath',
  );
  @override
  late final GeneratedColumn<String> relativePath = GeneratedColumn<String>(
    'relative_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _poseMeta = const VerificationMeta('pose');
  @override
  late final GeneratedColumn<String> pose = GeneratedColumn<String>(
    'pose',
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
    requiredDuringInsert: false,
    clientDefault: nowUtc,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    measurementId,
    relativePath,
    pose,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'measurement_photos';
  @override
  VerificationContext validateIntegrity(
    Insertable<MeasurementPhoto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('measurement_id')) {
      context.handle(
        _measurementIdMeta,
        measurementId.isAcceptableOrUnknown(
          data['measurement_id']!,
          _measurementIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_measurementIdMeta);
    }
    if (data.containsKey('relative_path')) {
      context.handle(
        _relativePathMeta,
        relativePath.isAcceptableOrUnknown(
          data['relative_path']!,
          _relativePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_relativePathMeta);
    }
    if (data.containsKey('pose')) {
      context.handle(
        _poseMeta,
        pose.isAcceptableOrUnknown(data['pose']!, _poseMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MeasurementPhoto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MeasurementPhoto(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      measurementId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}measurement_id'],
      )!,
      relativePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relative_path'],
      )!,
      pose: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pose'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MeasurementPhotosTable createAlias(String alias) {
    return $MeasurementPhotosTable(attachedDatabase, alias);
  }
}

class MeasurementPhoto extends DataClass
    implements Insertable<MeasurementPhoto> {
  final String id;
  final String measurementId;

  /// Path relative to the app's private photo directory.
  final String relativePath;
  final String? pose;
  final DateTime createdAt;
  const MeasurementPhoto({
    required this.id,
    required this.measurementId,
    required this.relativePath,
    this.pose,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['measurement_id'] = Variable<String>(measurementId);
    map['relative_path'] = Variable<String>(relativePath);
    if (!nullToAbsent || pose != null) {
      map['pose'] = Variable<String>(pose);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  MeasurementPhotosCompanion toCompanion(bool nullToAbsent) {
    return MeasurementPhotosCompanion(
      id: Value(id),
      measurementId: Value(measurementId),
      relativePath: Value(relativePath),
      pose: pose == null && nullToAbsent ? const Value.absent() : Value(pose),
      createdAt: Value(createdAt),
    );
  }

  factory MeasurementPhoto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MeasurementPhoto(
      id: serializer.fromJson<String>(json['id']),
      measurementId: serializer.fromJson<String>(json['measurementId']),
      relativePath: serializer.fromJson<String>(json['relativePath']),
      pose: serializer.fromJson<String?>(json['pose']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'measurementId': serializer.toJson<String>(measurementId),
      'relativePath': serializer.toJson<String>(relativePath),
      'pose': serializer.toJson<String?>(pose),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  MeasurementPhoto copyWith({
    String? id,
    String? measurementId,
    String? relativePath,
    Value<String?> pose = const Value.absent(),
    DateTime? createdAt,
  }) => MeasurementPhoto(
    id: id ?? this.id,
    measurementId: measurementId ?? this.measurementId,
    relativePath: relativePath ?? this.relativePath,
    pose: pose.present ? pose.value : this.pose,
    createdAt: createdAt ?? this.createdAt,
  );
  MeasurementPhoto copyWithCompanion(MeasurementPhotosCompanion data) {
    return MeasurementPhoto(
      id: data.id.present ? data.id.value : this.id,
      measurementId: data.measurementId.present
          ? data.measurementId.value
          : this.measurementId,
      relativePath: data.relativePath.present
          ? data.relativePath.value
          : this.relativePath,
      pose: data.pose.present ? data.pose.value : this.pose,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MeasurementPhoto(')
          ..write('id: $id, ')
          ..write('measurementId: $measurementId, ')
          ..write('relativePath: $relativePath, ')
          ..write('pose: $pose, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, measurementId, relativePath, pose, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MeasurementPhoto &&
          other.id == this.id &&
          other.measurementId == this.measurementId &&
          other.relativePath == this.relativePath &&
          other.pose == this.pose &&
          other.createdAt == this.createdAt);
}

class MeasurementPhotosCompanion extends UpdateCompanion<MeasurementPhoto> {
  final Value<String> id;
  final Value<String> measurementId;
  final Value<String> relativePath;
  final Value<String?> pose;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const MeasurementPhotosCompanion({
    this.id = const Value.absent(),
    this.measurementId = const Value.absent(),
    this.relativePath = const Value.absent(),
    this.pose = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MeasurementPhotosCompanion.insert({
    this.id = const Value.absent(),
    required String measurementId,
    required String relativePath,
    this.pose = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : measurementId = Value(measurementId),
       relativePath = Value(relativePath);
  static Insertable<MeasurementPhoto> custom({
    Expression<String>? id,
    Expression<String>? measurementId,
    Expression<String>? relativePath,
    Expression<String>? pose,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (measurementId != null) 'measurement_id': measurementId,
      if (relativePath != null) 'relative_path': relativePath,
      if (pose != null) 'pose': pose,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MeasurementPhotosCompanion copyWith({
    Value<String>? id,
    Value<String>? measurementId,
    Value<String>? relativePath,
    Value<String?>? pose,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return MeasurementPhotosCompanion(
      id: id ?? this.id,
      measurementId: measurementId ?? this.measurementId,
      relativePath: relativePath ?? this.relativePath,
      pose: pose ?? this.pose,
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
    if (measurementId.present) {
      map['measurement_id'] = Variable<String>(measurementId.value);
    }
    if (relativePath.present) {
      map['relative_path'] = Variable<String>(relativePath.value);
    }
    if (pose.present) {
      map['pose'] = Variable<String>(pose.value);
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
    return (StringBuffer('MeasurementPhotosCompanion(')
          ..write('id: $id, ')
          ..write('measurementId: $measurementId, ')
          ..write('relativePath: $relativePath, ')
          ..write('pose: $pose, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
    requiredDuringInsert: false,
    clientDefault: nowUtc,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final String key;
  final String value;
  final DateTime updatedAt;
  const AppSetting({
    required this.key,
    required this.value,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      key: Value(key),
      value: Value(value),
      updatedAt: Value(updatedAt),
    );
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AppSetting copyWith({String? key, String? value, DateTime? updatedAt}) =>
      AppSetting(
        key: key ?? this.key,
        value: value ?? this.value,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.key == this.key &&
          other.value == this.value &&
          other.updatedAt == this.updatedAt);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<String> key;
  final Value<String> value;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppSetting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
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
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExercisesTable extends Exercises
    with TableInfo<$ExercisesTable, Exercise> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    requiredDuringInsert: false,
    clientDefault: nowUtc,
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
    requiredDuringInsert: false,
    clientDefault: nowUtc,
  );
  static const VerificationMeta _seedKeyMeta = const VerificationMeta(
    'seedKey',
  );
  @override
  late final GeneratedColumn<String> seedKey = GeneratedColumn<String>(
    'seed_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ExerciseCategory, String>
  category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<ExerciseCategory>($ExercisesTable.$convertercategory);
  @override
  late final GeneratedColumnWithTypeConverter<BodyRegion, String> bodyRegion =
      GeneratedColumn<String>(
        'body_region',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<BodyRegion>($ExercisesTable.$converterbodyRegion);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  primaryMuscles = GeneratedColumn<String>(
    'primary_muscles',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  ).withConverter<List<String>>($ExercisesTable.$converterprimaryMuscles);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  secondaryMuscles = GeneratedColumn<String>(
    'secondary_muscles',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  ).withConverter<List<String>>($ExercisesTable.$convertersecondaryMuscles);
  @override
  late final GeneratedColumnWithTypeConverter<LoadType, String> loadType =
      GeneratedColumn<String>(
        'load_type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LoadType>($ExercisesTable.$converterloadType);
  static const VerificationMeta _isUnilateralMeta = const VerificationMeta(
    'isUnilateral',
  );
  @override
  late final GeneratedColumn<bool> isUnilateral = GeneratedColumn<bool>(
    'is_unilateral',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_unilateral" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _allowsOneRepMaxEstimateMeta =
      const VerificationMeta('allowsOneRepMaxEstimate');
  @override
  late final GeneratedColumn<bool> allowsOneRepMaxEstimate =
      GeneratedColumn<bool>(
        'allows_one_rep_max_estimate',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("allows_one_rep_max_estimate" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _instructionsMeta = const VerificationMeta(
    'instructions',
  );
  @override
  late final GeneratedColumn<String> instructions = GeneratedColumn<String>(
    'instructions',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isCustomMeta = const VerificationMeta(
    'isCustom',
  );
  @override
  late final GeneratedColumn<bool> isCustom = GeneratedColumn<bool>(
    'is_custom',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_custom" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _archivedAtMeta = const VerificationMeta(
    'archivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> archivedAt = GeneratedColumn<DateTime>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    seedKey,
    name,
    category,
    bodyRegion,
    primaryMuscles,
    secondaryMuscles,
    loadType,
    isUnilateral,
    allowsOneRepMaxEstimate,
    description,
    instructions,
    isCustom,
    archivedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<Exercise> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('seed_key')) {
      context.handle(
        _seedKeyMeta,
        seedKey.isAcceptableOrUnknown(data['seed_key']!, _seedKeyMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('is_unilateral')) {
      context.handle(
        _isUnilateralMeta,
        isUnilateral.isAcceptableOrUnknown(
          data['is_unilateral']!,
          _isUnilateralMeta,
        ),
      );
    }
    if (data.containsKey('allows_one_rep_max_estimate')) {
      context.handle(
        _allowsOneRepMaxEstimateMeta,
        allowsOneRepMaxEstimate.isAcceptableOrUnknown(
          data['allows_one_rep_max_estimate']!,
          _allowsOneRepMaxEstimateMeta,
        ),
      );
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
    if (data.containsKey('instructions')) {
      context.handle(
        _instructionsMeta,
        instructions.isAcceptableOrUnknown(
          data['instructions']!,
          _instructionsMeta,
        ),
      );
    }
    if (data.containsKey('is_custom')) {
      context.handle(
        _isCustomMeta,
        isCustom.isAcceptableOrUnknown(data['is_custom']!, _isCustomMeta),
      );
    }
    if (data.containsKey('archived_at')) {
      context.handle(
        _archivedAtMeta,
        archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Exercise map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Exercise(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      seedKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}seed_key'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      category: $ExercisesTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
      ),
      bodyRegion: $ExercisesTable.$converterbodyRegion.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}body_region'],
        )!,
      ),
      primaryMuscles: $ExercisesTable.$converterprimaryMuscles.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}primary_muscles'],
        )!,
      ),
      secondaryMuscles: $ExercisesTable.$convertersecondaryMuscles.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}secondary_muscles'],
        )!,
      ),
      loadType: $ExercisesTable.$converterloadType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}load_type'],
        )!,
      ),
      isUnilateral: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_unilateral'],
      )!,
      allowsOneRepMaxEstimate: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}allows_one_rep_max_estimate'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      instructions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}instructions'],
      ),
      isCustom: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_custom'],
      )!,
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}archived_at'],
      ),
    );
  }

  @override
  $ExercisesTable createAlias(String alias) {
    return $ExercisesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ExerciseCategory, String, String>
  $convertercategory = const EnumNameConverter<ExerciseCategory>(
    ExerciseCategory.values,
  );
  static JsonTypeConverter2<BodyRegion, String, String> $converterbodyRegion =
      const EnumNameConverter<BodyRegion>(BodyRegion.values);
  static TypeConverter<List<String>, String> $converterprimaryMuscles =
      const StringListConverter();
  static TypeConverter<List<String>, String> $convertersecondaryMuscles =
      const StringListConverter();
  static JsonTypeConverter2<LoadType, String, String> $converterloadType =
      const EnumNameConverter<LoadType>(LoadType.values);
}

class Exercise extends DataClass implements Insertable<Exercise> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Stable key for seeded exercises (e.g. `back_squat`); null for custom ones.
  final String? seedKey;
  final String name;
  final ExerciseCategory category;
  final BodyRegion bodyRegion;
  final List<String> primaryMuscles;
  final List<String> secondaryMuscles;
  final LoadType loadType;
  final bool isUnilateral;

  /// Whether an estimated 1RM is meaningful (clear load equivalence).
  final bool allowsOneRepMaxEstimate;
  final String? description;
  final String? instructions;
  final bool isCustom;
  final DateTime? archivedAt;
  const Exercise({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.seedKey,
    required this.name,
    required this.category,
    required this.bodyRegion,
    required this.primaryMuscles,
    required this.secondaryMuscles,
    required this.loadType,
    required this.isUnilateral,
    required this.allowsOneRepMaxEstimate,
    this.description,
    this.instructions,
    required this.isCustom,
    this.archivedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || seedKey != null) {
      map['seed_key'] = Variable<String>(seedKey);
    }
    map['name'] = Variable<String>(name);
    {
      map['category'] = Variable<String>(
        $ExercisesTable.$convertercategory.toSql(category),
      );
    }
    {
      map['body_region'] = Variable<String>(
        $ExercisesTable.$converterbodyRegion.toSql(bodyRegion),
      );
    }
    {
      map['primary_muscles'] = Variable<String>(
        $ExercisesTable.$converterprimaryMuscles.toSql(primaryMuscles),
      );
    }
    {
      map['secondary_muscles'] = Variable<String>(
        $ExercisesTable.$convertersecondaryMuscles.toSql(secondaryMuscles),
      );
    }
    {
      map['load_type'] = Variable<String>(
        $ExercisesTable.$converterloadType.toSql(loadType),
      );
    }
    map['is_unilateral'] = Variable<bool>(isUnilateral);
    map['allows_one_rep_max_estimate'] = Variable<bool>(
      allowsOneRepMaxEstimate,
    );
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || instructions != null) {
      map['instructions'] = Variable<String>(instructions);
    }
    map['is_custom'] = Variable<bool>(isCustom);
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<DateTime>(archivedAt);
    }
    return map;
  }

  ExercisesCompanion toCompanion(bool nullToAbsent) {
    return ExercisesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      seedKey: seedKey == null && nullToAbsent
          ? const Value.absent()
          : Value(seedKey),
      name: Value(name),
      category: Value(category),
      bodyRegion: Value(bodyRegion),
      primaryMuscles: Value(primaryMuscles),
      secondaryMuscles: Value(secondaryMuscles),
      loadType: Value(loadType),
      isUnilateral: Value(isUnilateral),
      allowsOneRepMaxEstimate: Value(allowsOneRepMaxEstimate),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      instructions: instructions == null && nullToAbsent
          ? const Value.absent()
          : Value(instructions),
      isCustom: Value(isCustom),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
    );
  }

  factory Exercise.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Exercise(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      seedKey: serializer.fromJson<String?>(json['seedKey']),
      name: serializer.fromJson<String>(json['name']),
      category: $ExercisesTable.$convertercategory.fromJson(
        serializer.fromJson<String>(json['category']),
      ),
      bodyRegion: $ExercisesTable.$converterbodyRegion.fromJson(
        serializer.fromJson<String>(json['bodyRegion']),
      ),
      primaryMuscles: serializer.fromJson<List<String>>(json['primaryMuscles']),
      secondaryMuscles: serializer.fromJson<List<String>>(
        json['secondaryMuscles'],
      ),
      loadType: $ExercisesTable.$converterloadType.fromJson(
        serializer.fromJson<String>(json['loadType']),
      ),
      isUnilateral: serializer.fromJson<bool>(json['isUnilateral']),
      allowsOneRepMaxEstimate: serializer.fromJson<bool>(
        json['allowsOneRepMaxEstimate'],
      ),
      description: serializer.fromJson<String?>(json['description']),
      instructions: serializer.fromJson<String?>(json['instructions']),
      isCustom: serializer.fromJson<bool>(json['isCustom']),
      archivedAt: serializer.fromJson<DateTime?>(json['archivedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'seedKey': serializer.toJson<String?>(seedKey),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<String>(
        $ExercisesTable.$convertercategory.toJson(category),
      ),
      'bodyRegion': serializer.toJson<String>(
        $ExercisesTable.$converterbodyRegion.toJson(bodyRegion),
      ),
      'primaryMuscles': serializer.toJson<List<String>>(primaryMuscles),
      'secondaryMuscles': serializer.toJson<List<String>>(secondaryMuscles),
      'loadType': serializer.toJson<String>(
        $ExercisesTable.$converterloadType.toJson(loadType),
      ),
      'isUnilateral': serializer.toJson<bool>(isUnilateral),
      'allowsOneRepMaxEstimate': serializer.toJson<bool>(
        allowsOneRepMaxEstimate,
      ),
      'description': serializer.toJson<String?>(description),
      'instructions': serializer.toJson<String?>(instructions),
      'isCustom': serializer.toJson<bool>(isCustom),
      'archivedAt': serializer.toJson<DateTime?>(archivedAt),
    };
  }

  Exercise copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<String?> seedKey = const Value.absent(),
    String? name,
    ExerciseCategory? category,
    BodyRegion? bodyRegion,
    List<String>? primaryMuscles,
    List<String>? secondaryMuscles,
    LoadType? loadType,
    bool? isUnilateral,
    bool? allowsOneRepMaxEstimate,
    Value<String?> description = const Value.absent(),
    Value<String?> instructions = const Value.absent(),
    bool? isCustom,
    Value<DateTime?> archivedAt = const Value.absent(),
  }) => Exercise(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    seedKey: seedKey.present ? seedKey.value : this.seedKey,
    name: name ?? this.name,
    category: category ?? this.category,
    bodyRegion: bodyRegion ?? this.bodyRegion,
    primaryMuscles: primaryMuscles ?? this.primaryMuscles,
    secondaryMuscles: secondaryMuscles ?? this.secondaryMuscles,
    loadType: loadType ?? this.loadType,
    isUnilateral: isUnilateral ?? this.isUnilateral,
    allowsOneRepMaxEstimate:
        allowsOneRepMaxEstimate ?? this.allowsOneRepMaxEstimate,
    description: description.present ? description.value : this.description,
    instructions: instructions.present ? instructions.value : this.instructions,
    isCustom: isCustom ?? this.isCustom,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
  );
  Exercise copyWithCompanion(ExercisesCompanion data) {
    return Exercise(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      seedKey: data.seedKey.present ? data.seedKey.value : this.seedKey,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      bodyRegion: data.bodyRegion.present
          ? data.bodyRegion.value
          : this.bodyRegion,
      primaryMuscles: data.primaryMuscles.present
          ? data.primaryMuscles.value
          : this.primaryMuscles,
      secondaryMuscles: data.secondaryMuscles.present
          ? data.secondaryMuscles.value
          : this.secondaryMuscles,
      loadType: data.loadType.present ? data.loadType.value : this.loadType,
      isUnilateral: data.isUnilateral.present
          ? data.isUnilateral.value
          : this.isUnilateral,
      allowsOneRepMaxEstimate: data.allowsOneRepMaxEstimate.present
          ? data.allowsOneRepMaxEstimate.value
          : this.allowsOneRepMaxEstimate,
      description: data.description.present
          ? data.description.value
          : this.description,
      instructions: data.instructions.present
          ? data.instructions.value
          : this.instructions,
      isCustom: data.isCustom.present ? data.isCustom.value : this.isCustom,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Exercise(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('seedKey: $seedKey, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('bodyRegion: $bodyRegion, ')
          ..write('primaryMuscles: $primaryMuscles, ')
          ..write('secondaryMuscles: $secondaryMuscles, ')
          ..write('loadType: $loadType, ')
          ..write('isUnilateral: $isUnilateral, ')
          ..write('allowsOneRepMaxEstimate: $allowsOneRepMaxEstimate, ')
          ..write('description: $description, ')
          ..write('instructions: $instructions, ')
          ..write('isCustom: $isCustom, ')
          ..write('archivedAt: $archivedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    seedKey,
    name,
    category,
    bodyRegion,
    primaryMuscles,
    secondaryMuscles,
    loadType,
    isUnilateral,
    allowsOneRepMaxEstimate,
    description,
    instructions,
    isCustom,
    archivedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Exercise &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.seedKey == this.seedKey &&
          other.name == this.name &&
          other.category == this.category &&
          other.bodyRegion == this.bodyRegion &&
          other.primaryMuscles == this.primaryMuscles &&
          other.secondaryMuscles == this.secondaryMuscles &&
          other.loadType == this.loadType &&
          other.isUnilateral == this.isUnilateral &&
          other.allowsOneRepMaxEstimate == this.allowsOneRepMaxEstimate &&
          other.description == this.description &&
          other.instructions == this.instructions &&
          other.isCustom == this.isCustom &&
          other.archivedAt == this.archivedAt);
}

class ExercisesCompanion extends UpdateCompanion<Exercise> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String?> seedKey;
  final Value<String> name;
  final Value<ExerciseCategory> category;
  final Value<BodyRegion> bodyRegion;
  final Value<List<String>> primaryMuscles;
  final Value<List<String>> secondaryMuscles;
  final Value<LoadType> loadType;
  final Value<bool> isUnilateral;
  final Value<bool> allowsOneRepMaxEstimate;
  final Value<String?> description;
  final Value<String?> instructions;
  final Value<bool> isCustom;
  final Value<DateTime?> archivedAt;
  final Value<int> rowid;
  const ExercisesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.seedKey = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.bodyRegion = const Value.absent(),
    this.primaryMuscles = const Value.absent(),
    this.secondaryMuscles = const Value.absent(),
    this.loadType = const Value.absent(),
    this.isUnilateral = const Value.absent(),
    this.allowsOneRepMaxEstimate = const Value.absent(),
    this.description = const Value.absent(),
    this.instructions = const Value.absent(),
    this.isCustom = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExercisesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.seedKey = const Value.absent(),
    required String name,
    required ExerciseCategory category,
    required BodyRegion bodyRegion,
    this.primaryMuscles = const Value.absent(),
    this.secondaryMuscles = const Value.absent(),
    required LoadType loadType,
    this.isUnilateral = const Value.absent(),
    this.allowsOneRepMaxEstimate = const Value.absent(),
    this.description = const Value.absent(),
    this.instructions = const Value.absent(),
    this.isCustom = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       category = Value(category),
       bodyRegion = Value(bodyRegion),
       loadType = Value(loadType);
  static Insertable<Exercise> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? seedKey,
    Expression<String>? name,
    Expression<String>? category,
    Expression<String>? bodyRegion,
    Expression<String>? primaryMuscles,
    Expression<String>? secondaryMuscles,
    Expression<String>? loadType,
    Expression<bool>? isUnilateral,
    Expression<bool>? allowsOneRepMaxEstimate,
    Expression<String>? description,
    Expression<String>? instructions,
    Expression<bool>? isCustom,
    Expression<DateTime>? archivedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (seedKey != null) 'seed_key': seedKey,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (bodyRegion != null) 'body_region': bodyRegion,
      if (primaryMuscles != null) 'primary_muscles': primaryMuscles,
      if (secondaryMuscles != null) 'secondary_muscles': secondaryMuscles,
      if (loadType != null) 'load_type': loadType,
      if (isUnilateral != null) 'is_unilateral': isUnilateral,
      if (allowsOneRepMaxEstimate != null)
        'allows_one_rep_max_estimate': allowsOneRepMaxEstimate,
      if (description != null) 'description': description,
      if (instructions != null) 'instructions': instructions,
      if (isCustom != null) 'is_custom': isCustom,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExercisesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String?>? seedKey,
    Value<String>? name,
    Value<ExerciseCategory>? category,
    Value<BodyRegion>? bodyRegion,
    Value<List<String>>? primaryMuscles,
    Value<List<String>>? secondaryMuscles,
    Value<LoadType>? loadType,
    Value<bool>? isUnilateral,
    Value<bool>? allowsOneRepMaxEstimate,
    Value<String?>? description,
    Value<String?>? instructions,
    Value<bool>? isCustom,
    Value<DateTime?>? archivedAt,
    Value<int>? rowid,
  }) {
    return ExercisesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      seedKey: seedKey ?? this.seedKey,
      name: name ?? this.name,
      category: category ?? this.category,
      bodyRegion: bodyRegion ?? this.bodyRegion,
      primaryMuscles: primaryMuscles ?? this.primaryMuscles,
      secondaryMuscles: secondaryMuscles ?? this.secondaryMuscles,
      loadType: loadType ?? this.loadType,
      isUnilateral: isUnilateral ?? this.isUnilateral,
      allowsOneRepMaxEstimate:
          allowsOneRepMaxEstimate ?? this.allowsOneRepMaxEstimate,
      description: description ?? this.description,
      instructions: instructions ?? this.instructions,
      isCustom: isCustom ?? this.isCustom,
      archivedAt: archivedAt ?? this.archivedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (seedKey.present) {
      map['seed_key'] = Variable<String>(seedKey.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(
        $ExercisesTable.$convertercategory.toSql(category.value),
      );
    }
    if (bodyRegion.present) {
      map['body_region'] = Variable<String>(
        $ExercisesTable.$converterbodyRegion.toSql(bodyRegion.value),
      );
    }
    if (primaryMuscles.present) {
      map['primary_muscles'] = Variable<String>(
        $ExercisesTable.$converterprimaryMuscles.toSql(primaryMuscles.value),
      );
    }
    if (secondaryMuscles.present) {
      map['secondary_muscles'] = Variable<String>(
        $ExercisesTable.$convertersecondaryMuscles.toSql(
          secondaryMuscles.value,
        ),
      );
    }
    if (loadType.present) {
      map['load_type'] = Variable<String>(
        $ExercisesTable.$converterloadType.toSql(loadType.value),
      );
    }
    if (isUnilateral.present) {
      map['is_unilateral'] = Variable<bool>(isUnilateral.value);
    }
    if (allowsOneRepMaxEstimate.present) {
      map['allows_one_rep_max_estimate'] = Variable<bool>(
        allowsOneRepMaxEstimate.value,
      );
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (instructions.present) {
      map['instructions'] = Variable<String>(instructions.value);
    }
    if (isCustom.present) {
      map['is_custom'] = Variable<bool>(isCustom.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<DateTime>(archivedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExercisesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('seedKey: $seedKey, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('bodyRegion: $bodyRegion, ')
          ..write('primaryMuscles: $primaryMuscles, ')
          ..write('secondaryMuscles: $secondaryMuscles, ')
          ..write('loadType: $loadType, ')
          ..write('isUnilateral: $isUnilateral, ')
          ..write('allowsOneRepMaxEstimate: $allowsOneRepMaxEstimate, ')
          ..write('description: $description, ')
          ..write('instructions: $instructions, ')
          ..write('isCustom: $isCustom, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExerciseAlternativesTable extends ExerciseAlternatives
    with TableInfo<$ExerciseAlternativesTable, ExerciseAlternative> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExerciseAlternativesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exercises (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _alternativeIdMeta = const VerificationMeta(
    'alternativeId',
  );
  @override
  late final GeneratedColumn<String> alternativeId = GeneratedColumn<String>(
    'alternative_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exercises (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [exerciseId, alternativeId, reason];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercise_alternatives';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExerciseAlternative> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('alternative_id')) {
      context.handle(
        _alternativeIdMeta,
        alternativeId.isAcceptableOrUnknown(
          data['alternative_id']!,
          _alternativeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_alternativeIdMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {exerciseId, alternativeId};
  @override
  ExerciseAlternative map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExerciseAlternative(
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      alternativeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alternative_id'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
    );
  }

  @override
  $ExerciseAlternativesTable createAlias(String alias) {
    return $ExerciseAlternativesTable(attachedDatabase, alias);
  }
}

class ExerciseAlternative extends DataClass
    implements Insertable<ExerciseAlternative> {
  final String exerciseId;
  final String alternativeId;
  final String? reason;
  const ExerciseAlternative({
    required this.exerciseId,
    required this.alternativeId,
    this.reason,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['exercise_id'] = Variable<String>(exerciseId);
    map['alternative_id'] = Variable<String>(alternativeId);
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    return map;
  }

  ExerciseAlternativesCompanion toCompanion(bool nullToAbsent) {
    return ExerciseAlternativesCompanion(
      exerciseId: Value(exerciseId),
      alternativeId: Value(alternativeId),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
    );
  }

  factory ExerciseAlternative.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExerciseAlternative(
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      alternativeId: serializer.fromJson<String>(json['alternativeId']),
      reason: serializer.fromJson<String?>(json['reason']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'exerciseId': serializer.toJson<String>(exerciseId),
      'alternativeId': serializer.toJson<String>(alternativeId),
      'reason': serializer.toJson<String?>(reason),
    };
  }

  ExerciseAlternative copyWith({
    String? exerciseId,
    String? alternativeId,
    Value<String?> reason = const Value.absent(),
  }) => ExerciseAlternative(
    exerciseId: exerciseId ?? this.exerciseId,
    alternativeId: alternativeId ?? this.alternativeId,
    reason: reason.present ? reason.value : this.reason,
  );
  ExerciseAlternative copyWithCompanion(ExerciseAlternativesCompanion data) {
    return ExerciseAlternative(
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      alternativeId: data.alternativeId.present
          ? data.alternativeId.value
          : this.alternativeId,
      reason: data.reason.present ? data.reason.value : this.reason,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseAlternative(')
          ..write('exerciseId: $exerciseId, ')
          ..write('alternativeId: $alternativeId, ')
          ..write('reason: $reason')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(exerciseId, alternativeId, reason);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExerciseAlternative &&
          other.exerciseId == this.exerciseId &&
          other.alternativeId == this.alternativeId &&
          other.reason == this.reason);
}

class ExerciseAlternativesCompanion
    extends UpdateCompanion<ExerciseAlternative> {
  final Value<String> exerciseId;
  final Value<String> alternativeId;
  final Value<String?> reason;
  final Value<int> rowid;
  const ExerciseAlternativesCompanion({
    this.exerciseId = const Value.absent(),
    this.alternativeId = const Value.absent(),
    this.reason = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExerciseAlternativesCompanion.insert({
    required String exerciseId,
    required String alternativeId,
    this.reason = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : exerciseId = Value(exerciseId),
       alternativeId = Value(alternativeId);
  static Insertable<ExerciseAlternative> custom({
    Expression<String>? exerciseId,
    Expression<String>? alternativeId,
    Expression<String>? reason,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (alternativeId != null) 'alternative_id': alternativeId,
      if (reason != null) 'reason': reason,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExerciseAlternativesCompanion copyWith({
    Value<String>? exerciseId,
    Value<String>? alternativeId,
    Value<String?>? reason,
    Value<int>? rowid,
  }) {
    return ExerciseAlternativesCompanion(
      exerciseId: exerciseId ?? this.exerciseId,
      alternativeId: alternativeId ?? this.alternativeId,
      reason: reason ?? this.reason,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (alternativeId.present) {
      map['alternative_id'] = Variable<String>(alternativeId.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseAlternativesCompanion(')
          ..write('exerciseId: $exerciseId, ')
          ..write('alternativeId: $alternativeId, ')
          ..write('reason: $reason, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MobilityExercisesTable extends MobilityExercises
    with TableInfo<$MobilityExercisesTable, MobilityExercise> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MobilityExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    requiredDuringInsert: false,
    clientDefault: nowUtc,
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
    requiredDuringInsert: false,
    clientDefault: nowUtc,
  );
  static const VerificationMeta _seedKeyMeta = const VerificationMeta(
    'seedKey',
  );
  @override
  late final GeneratedColumn<String> seedKey = GeneratedColumn<String>(
    'seed_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _zoneMeta = const VerificationMeta('zone');
  @override
  late final GeneratedColumn<String> zone = GeneratedColumn<String>(
    'zone',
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _instructionsMeta = const VerificationMeta(
    'instructions',
  );
  @override
  late final GeneratedColumn<String> instructions = GeneratedColumn<String>(
    'instructions',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _initialDosageMeta = const VerificationMeta(
    'initialDosage',
  );
  @override
  late final GeneratedColumn<String> initialDosage = GeneratedColumn<String>(
    'initial_dosage',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _commonErrorsMeta = const VerificationMeta(
    'commonErrors',
  );
  @override
  late final GeneratedColumn<String> commonErrors = GeneratedColumn<String>(
    'common_errors',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _variantsMeta = const VerificationMeta(
    'variants',
  );
  @override
  late final GeneratedColumn<String> variants = GeneratedColumn<String>(
    'variants',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<MobilityLevel, String> level =
      GeneratedColumn<String>(
        'level',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<MobilityLevel>($MobilityExercisesTable.$converterlevel);
  static const VerificationMeta _sourceReferenceMeta = const VerificationMeta(
    'sourceReference',
  );
  @override
  late final GeneratedColumn<String> sourceReference = GeneratedColumn<String>(
    'source_reference',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isCustomMeta = const VerificationMeta(
    'isCustom',
  );
  @override
  late final GeneratedColumn<bool> isCustom = GeneratedColumn<bool>(
    'is_custom',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_custom" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _archivedAtMeta = const VerificationMeta(
    'archivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> archivedAt = GeneratedColumn<DateTime>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    seedKey,
    name,
    zone,
    description,
    instructions,
    initialDosage,
    commonErrors,
    variants,
    level,
    sourceReference,
    isCustom,
    archivedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mobility_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<MobilityExercise> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('seed_key')) {
      context.handle(
        _seedKeyMeta,
        seedKey.isAcceptableOrUnknown(data['seed_key']!, _seedKeyMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('zone')) {
      context.handle(
        _zoneMeta,
        zone.isAcceptableOrUnknown(data['zone']!, _zoneMeta),
      );
    } else if (isInserting) {
      context.missing(_zoneMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('instructions')) {
      context.handle(
        _instructionsMeta,
        instructions.isAcceptableOrUnknown(
          data['instructions']!,
          _instructionsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_instructionsMeta);
    }
    if (data.containsKey('initial_dosage')) {
      context.handle(
        _initialDosageMeta,
        initialDosage.isAcceptableOrUnknown(
          data['initial_dosage']!,
          _initialDosageMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_initialDosageMeta);
    }
    if (data.containsKey('common_errors')) {
      context.handle(
        _commonErrorsMeta,
        commonErrors.isAcceptableOrUnknown(
          data['common_errors']!,
          _commonErrorsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_commonErrorsMeta);
    }
    if (data.containsKey('variants')) {
      context.handle(
        _variantsMeta,
        variants.isAcceptableOrUnknown(data['variants']!, _variantsMeta),
      );
    } else if (isInserting) {
      context.missing(_variantsMeta);
    }
    if (data.containsKey('source_reference')) {
      context.handle(
        _sourceReferenceMeta,
        sourceReference.isAcceptableOrUnknown(
          data['source_reference']!,
          _sourceReferenceMeta,
        ),
      );
    }
    if (data.containsKey('is_custom')) {
      context.handle(
        _isCustomMeta,
        isCustom.isAcceptableOrUnknown(data['is_custom']!, _isCustomMeta),
      );
    }
    if (data.containsKey('archived_at')) {
      context.handle(
        _archivedAtMeta,
        archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MobilityExercise map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MobilityExercise(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      seedKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}seed_key'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      zone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}zone'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      instructions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}instructions'],
      )!,
      initialDosage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}initial_dosage'],
      )!,
      commonErrors: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}common_errors'],
      )!,
      variants: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variants'],
      )!,
      level: $MobilityExercisesTable.$converterlevel.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}level'],
        )!,
      ),
      sourceReference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_reference'],
      ),
      isCustom: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_custom'],
      )!,
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}archived_at'],
      ),
    );
  }

  @override
  $MobilityExercisesTable createAlias(String alias) {
    return $MobilityExercisesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MobilityLevel, String, String> $converterlevel =
      const EnumNameConverter<MobilityLevel>(MobilityLevel.values);
}

class MobilityExercise extends DataClass
    implements Insertable<MobilityExercise> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? seedKey;
  final String name;
  final String zone;
  final String description;
  final String instructions;
  final String initialDosage;
  final String commonErrors;
  final String variants;
  final MobilityLevel level;

  /// Where the guidance comes from, when it follows a published protocol.
  final String? sourceReference;
  final bool isCustom;
  final DateTime? archivedAt;
  const MobilityExercise({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.seedKey,
    required this.name,
    required this.zone,
    required this.description,
    required this.instructions,
    required this.initialDosage,
    required this.commonErrors,
    required this.variants,
    required this.level,
    this.sourceReference,
    required this.isCustom,
    this.archivedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || seedKey != null) {
      map['seed_key'] = Variable<String>(seedKey);
    }
    map['name'] = Variable<String>(name);
    map['zone'] = Variable<String>(zone);
    map['description'] = Variable<String>(description);
    map['instructions'] = Variable<String>(instructions);
    map['initial_dosage'] = Variable<String>(initialDosage);
    map['common_errors'] = Variable<String>(commonErrors);
    map['variants'] = Variable<String>(variants);
    {
      map['level'] = Variable<String>(
        $MobilityExercisesTable.$converterlevel.toSql(level),
      );
    }
    if (!nullToAbsent || sourceReference != null) {
      map['source_reference'] = Variable<String>(sourceReference);
    }
    map['is_custom'] = Variable<bool>(isCustom);
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<DateTime>(archivedAt);
    }
    return map;
  }

  MobilityExercisesCompanion toCompanion(bool nullToAbsent) {
    return MobilityExercisesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      seedKey: seedKey == null && nullToAbsent
          ? const Value.absent()
          : Value(seedKey),
      name: Value(name),
      zone: Value(zone),
      description: Value(description),
      instructions: Value(instructions),
      initialDosage: Value(initialDosage),
      commonErrors: Value(commonErrors),
      variants: Value(variants),
      level: Value(level),
      sourceReference: sourceReference == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceReference),
      isCustom: Value(isCustom),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
    );
  }

  factory MobilityExercise.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MobilityExercise(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      seedKey: serializer.fromJson<String?>(json['seedKey']),
      name: serializer.fromJson<String>(json['name']),
      zone: serializer.fromJson<String>(json['zone']),
      description: serializer.fromJson<String>(json['description']),
      instructions: serializer.fromJson<String>(json['instructions']),
      initialDosage: serializer.fromJson<String>(json['initialDosage']),
      commonErrors: serializer.fromJson<String>(json['commonErrors']),
      variants: serializer.fromJson<String>(json['variants']),
      level: $MobilityExercisesTable.$converterlevel.fromJson(
        serializer.fromJson<String>(json['level']),
      ),
      sourceReference: serializer.fromJson<String?>(json['sourceReference']),
      isCustom: serializer.fromJson<bool>(json['isCustom']),
      archivedAt: serializer.fromJson<DateTime?>(json['archivedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'seedKey': serializer.toJson<String?>(seedKey),
      'name': serializer.toJson<String>(name),
      'zone': serializer.toJson<String>(zone),
      'description': serializer.toJson<String>(description),
      'instructions': serializer.toJson<String>(instructions),
      'initialDosage': serializer.toJson<String>(initialDosage),
      'commonErrors': serializer.toJson<String>(commonErrors),
      'variants': serializer.toJson<String>(variants),
      'level': serializer.toJson<String>(
        $MobilityExercisesTable.$converterlevel.toJson(level),
      ),
      'sourceReference': serializer.toJson<String?>(sourceReference),
      'isCustom': serializer.toJson<bool>(isCustom),
      'archivedAt': serializer.toJson<DateTime?>(archivedAt),
    };
  }

  MobilityExercise copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<String?> seedKey = const Value.absent(),
    String? name,
    String? zone,
    String? description,
    String? instructions,
    String? initialDosage,
    String? commonErrors,
    String? variants,
    MobilityLevel? level,
    Value<String?> sourceReference = const Value.absent(),
    bool? isCustom,
    Value<DateTime?> archivedAt = const Value.absent(),
  }) => MobilityExercise(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    seedKey: seedKey.present ? seedKey.value : this.seedKey,
    name: name ?? this.name,
    zone: zone ?? this.zone,
    description: description ?? this.description,
    instructions: instructions ?? this.instructions,
    initialDosage: initialDosage ?? this.initialDosage,
    commonErrors: commonErrors ?? this.commonErrors,
    variants: variants ?? this.variants,
    level: level ?? this.level,
    sourceReference: sourceReference.present
        ? sourceReference.value
        : this.sourceReference,
    isCustom: isCustom ?? this.isCustom,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
  );
  MobilityExercise copyWithCompanion(MobilityExercisesCompanion data) {
    return MobilityExercise(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      seedKey: data.seedKey.present ? data.seedKey.value : this.seedKey,
      name: data.name.present ? data.name.value : this.name,
      zone: data.zone.present ? data.zone.value : this.zone,
      description: data.description.present
          ? data.description.value
          : this.description,
      instructions: data.instructions.present
          ? data.instructions.value
          : this.instructions,
      initialDosage: data.initialDosage.present
          ? data.initialDosage.value
          : this.initialDosage,
      commonErrors: data.commonErrors.present
          ? data.commonErrors.value
          : this.commonErrors,
      variants: data.variants.present ? data.variants.value : this.variants,
      level: data.level.present ? data.level.value : this.level,
      sourceReference: data.sourceReference.present
          ? data.sourceReference.value
          : this.sourceReference,
      isCustom: data.isCustom.present ? data.isCustom.value : this.isCustom,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MobilityExercise(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('seedKey: $seedKey, ')
          ..write('name: $name, ')
          ..write('zone: $zone, ')
          ..write('description: $description, ')
          ..write('instructions: $instructions, ')
          ..write('initialDosage: $initialDosage, ')
          ..write('commonErrors: $commonErrors, ')
          ..write('variants: $variants, ')
          ..write('level: $level, ')
          ..write('sourceReference: $sourceReference, ')
          ..write('isCustom: $isCustom, ')
          ..write('archivedAt: $archivedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    seedKey,
    name,
    zone,
    description,
    instructions,
    initialDosage,
    commonErrors,
    variants,
    level,
    sourceReference,
    isCustom,
    archivedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MobilityExercise &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.seedKey == this.seedKey &&
          other.name == this.name &&
          other.zone == this.zone &&
          other.description == this.description &&
          other.instructions == this.instructions &&
          other.initialDosage == this.initialDosage &&
          other.commonErrors == this.commonErrors &&
          other.variants == this.variants &&
          other.level == this.level &&
          other.sourceReference == this.sourceReference &&
          other.isCustom == this.isCustom &&
          other.archivedAt == this.archivedAt);
}

class MobilityExercisesCompanion extends UpdateCompanion<MobilityExercise> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String?> seedKey;
  final Value<String> name;
  final Value<String> zone;
  final Value<String> description;
  final Value<String> instructions;
  final Value<String> initialDosage;
  final Value<String> commonErrors;
  final Value<String> variants;
  final Value<MobilityLevel> level;
  final Value<String?> sourceReference;
  final Value<bool> isCustom;
  final Value<DateTime?> archivedAt;
  final Value<int> rowid;
  const MobilityExercisesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.seedKey = const Value.absent(),
    this.name = const Value.absent(),
    this.zone = const Value.absent(),
    this.description = const Value.absent(),
    this.instructions = const Value.absent(),
    this.initialDosage = const Value.absent(),
    this.commonErrors = const Value.absent(),
    this.variants = const Value.absent(),
    this.level = const Value.absent(),
    this.sourceReference = const Value.absent(),
    this.isCustom = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MobilityExercisesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.seedKey = const Value.absent(),
    required String name,
    required String zone,
    required String description,
    required String instructions,
    required String initialDosage,
    required String commonErrors,
    required String variants,
    required MobilityLevel level,
    this.sourceReference = const Value.absent(),
    this.isCustom = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       zone = Value(zone),
       description = Value(description),
       instructions = Value(instructions),
       initialDosage = Value(initialDosage),
       commonErrors = Value(commonErrors),
       variants = Value(variants),
       level = Value(level);
  static Insertable<MobilityExercise> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? seedKey,
    Expression<String>? name,
    Expression<String>? zone,
    Expression<String>? description,
    Expression<String>? instructions,
    Expression<String>? initialDosage,
    Expression<String>? commonErrors,
    Expression<String>? variants,
    Expression<String>? level,
    Expression<String>? sourceReference,
    Expression<bool>? isCustom,
    Expression<DateTime>? archivedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (seedKey != null) 'seed_key': seedKey,
      if (name != null) 'name': name,
      if (zone != null) 'zone': zone,
      if (description != null) 'description': description,
      if (instructions != null) 'instructions': instructions,
      if (initialDosage != null) 'initial_dosage': initialDosage,
      if (commonErrors != null) 'common_errors': commonErrors,
      if (variants != null) 'variants': variants,
      if (level != null) 'level': level,
      if (sourceReference != null) 'source_reference': sourceReference,
      if (isCustom != null) 'is_custom': isCustom,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MobilityExercisesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String?>? seedKey,
    Value<String>? name,
    Value<String>? zone,
    Value<String>? description,
    Value<String>? instructions,
    Value<String>? initialDosage,
    Value<String>? commonErrors,
    Value<String>? variants,
    Value<MobilityLevel>? level,
    Value<String?>? sourceReference,
    Value<bool>? isCustom,
    Value<DateTime?>? archivedAt,
    Value<int>? rowid,
  }) {
    return MobilityExercisesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      seedKey: seedKey ?? this.seedKey,
      name: name ?? this.name,
      zone: zone ?? this.zone,
      description: description ?? this.description,
      instructions: instructions ?? this.instructions,
      initialDosage: initialDosage ?? this.initialDosage,
      commonErrors: commonErrors ?? this.commonErrors,
      variants: variants ?? this.variants,
      level: level ?? this.level,
      sourceReference: sourceReference ?? this.sourceReference,
      isCustom: isCustom ?? this.isCustom,
      archivedAt: archivedAt ?? this.archivedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (seedKey.present) {
      map['seed_key'] = Variable<String>(seedKey.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (zone.present) {
      map['zone'] = Variable<String>(zone.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (instructions.present) {
      map['instructions'] = Variable<String>(instructions.value);
    }
    if (initialDosage.present) {
      map['initial_dosage'] = Variable<String>(initialDosage.value);
    }
    if (commonErrors.present) {
      map['common_errors'] = Variable<String>(commonErrors.value);
    }
    if (variants.present) {
      map['variants'] = Variable<String>(variants.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(
        $MobilityExercisesTable.$converterlevel.toSql(level.value),
      );
    }
    if (sourceReference.present) {
      map['source_reference'] = Variable<String>(sourceReference.value);
    }
    if (isCustom.present) {
      map['is_custom'] = Variable<bool>(isCustom.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<DateTime>(archivedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MobilityExercisesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('seedKey: $seedKey, ')
          ..write('name: $name, ')
          ..write('zone: $zone, ')
          ..write('description: $description, ')
          ..write('instructions: $instructions, ')
          ..write('initialDosage: $initialDosage, ')
          ..write('commonErrors: $commonErrors, ')
          ..write('variants: $variants, ')
          ..write('level: $level, ')
          ..write('sourceReference: $sourceReference, ')
          ..write('isCustom: $isCustom, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TrainingProgramsTable extends TrainingPrograms
    with TableInfo<$TrainingProgramsTable, TrainingProgram> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrainingProgramsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    requiredDuringInsert: false,
    clientDefault: nowUtc,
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
    requiredDuringInsert: false,
    clientDefault: nowUtc,
  );
  static const VerificationMeta _athleteIdMeta = const VerificationMeta(
    'athleteId',
  );
  @override
  late final GeneratedColumn<String> athleteId = GeneratedColumn<String>(
    'athlete_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES athletes (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _sourceProgramIdMeta = const VerificationMeta(
    'sourceProgramId',
  );
  @override
  late final GeneratedColumn<String> sourceProgramId = GeneratedColumn<String>(
    'source_program_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seedKeyMeta = const VerificationMeta(
    'seedKey',
  );
  @override
  late final GeneratedColumn<String> seedKey = GeneratedColumn<String>(
    'seed_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> goals =
      GeneratedColumn<String>(
        'goals',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<String>>($TrainingProgramsTable.$convertergoals);
  static const VerificationMeta _durationWeeksMeta = const VerificationMeta(
    'durationWeeks',
  );
  @override
  late final GeneratedColumn<int> durationWeeks = GeneratedColumn<int>(
    'duration_weeks',
    aliasedName,
    false,
    check: () => ComparableExpr(durationWeeks).isBetweenValues(1, 104),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate?, String> startDate =
      GeneratedColumn<String>(
        'start_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<LocalDate?>($TrainingProgramsTable.$converterstartDaten);
  @override
  late final GeneratedColumnWithTypeConverter<ProgramStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ProgramStatus>($TrainingProgramsTable.$converterstatus);
  static const VerificationMeta _cycleMeta = const VerificationMeta('cycle');
  @override
  late final GeneratedColumn<int> cycle = GeneratedColumn<int>(
    'cycle',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _pausedAtMeta = const VerificationMeta(
    'pausedAt',
  );
  @override
  late final GeneratedColumn<DateTime> pausedAt = GeneratedColumn<DateTime>(
    'paused_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    athleteId,
    sourceProgramId,
    seedKey,
    name,
    description,
    goals,
    durationWeeks,
    startDate,
    status,
    cycle,
    pausedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'training_programs';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrainingProgram> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('athlete_id')) {
      context.handle(
        _athleteIdMeta,
        athleteId.isAcceptableOrUnknown(data['athlete_id']!, _athleteIdMeta),
      );
    }
    if (data.containsKey('source_program_id')) {
      context.handle(
        _sourceProgramIdMeta,
        sourceProgramId.isAcceptableOrUnknown(
          data['source_program_id']!,
          _sourceProgramIdMeta,
        ),
      );
    }
    if (data.containsKey('seed_key')) {
      context.handle(
        _seedKeyMeta,
        seedKey.isAcceptableOrUnknown(data['seed_key']!, _seedKeyMeta),
      );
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
    if (data.containsKey('duration_weeks')) {
      context.handle(
        _durationWeeksMeta,
        durationWeeks.isAcceptableOrUnknown(
          data['duration_weeks']!,
          _durationWeeksMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationWeeksMeta);
    }
    if (data.containsKey('cycle')) {
      context.handle(
        _cycleMeta,
        cycle.isAcceptableOrUnknown(data['cycle']!, _cycleMeta),
      );
    }
    if (data.containsKey('paused_at')) {
      context.handle(
        _pausedAtMeta,
        pausedAt.isAcceptableOrUnknown(data['paused_at']!, _pausedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TrainingProgram map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrainingProgram(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      athleteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}athlete_id'],
      ),
      sourceProgramId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_program_id'],
      ),
      seedKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}seed_key'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      goals: $TrainingProgramsTable.$convertergoals.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}goals'],
        )!,
      ),
      durationWeeks: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_weeks'],
      )!,
      startDate: $TrainingProgramsTable.$converterstartDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}start_date'],
        ),
      ),
      status: $TrainingProgramsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      cycle: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cycle'],
      )!,
      pausedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}paused_at'],
      ),
    );
  }

  @override
  $TrainingProgramsTable createAlias(String alias) {
    return $TrainingProgramsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $convertergoals =
      const StringListConverter();
  static TypeConverter<LocalDate, String> $converterstartDate =
      const LocalDateConverter();
  static TypeConverter<LocalDate?, String?> $converterstartDaten =
      NullAwareTypeConverter.wrap($converterstartDate);
  static JsonTypeConverter2<ProgramStatus, String, String> $converterstatus =
      const EnumNameConverter<ProgramStatus>(ProgramStatus.values);
}

class TrainingProgram extends DataClass implements Insertable<TrainingProgram> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? athleteId;

  /// Program this one was duplicated from, if any.
  final String? sourceProgramId;
  final String? seedKey;
  final String name;
  final String? description;
  final List<String> goals;
  final int durationWeeks;
  final LocalDate? startDate;
  final ProgramStatus status;

  /// Incremented on restart; earlier cycles keep their scheduled history.
  final int cycle;
  final DateTime? pausedAt;
  const TrainingProgram({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.athleteId,
    this.sourceProgramId,
    this.seedKey,
    required this.name,
    this.description,
    required this.goals,
    required this.durationWeeks,
    this.startDate,
    required this.status,
    required this.cycle,
    this.pausedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || athleteId != null) {
      map['athlete_id'] = Variable<String>(athleteId);
    }
    if (!nullToAbsent || sourceProgramId != null) {
      map['source_program_id'] = Variable<String>(sourceProgramId);
    }
    if (!nullToAbsent || seedKey != null) {
      map['seed_key'] = Variable<String>(seedKey);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    {
      map['goals'] = Variable<String>(
        $TrainingProgramsTable.$convertergoals.toSql(goals),
      );
    }
    map['duration_weeks'] = Variable<int>(durationWeeks);
    if (!nullToAbsent || startDate != null) {
      map['start_date'] = Variable<String>(
        $TrainingProgramsTable.$converterstartDaten.toSql(startDate),
      );
    }
    {
      map['status'] = Variable<String>(
        $TrainingProgramsTable.$converterstatus.toSql(status),
      );
    }
    map['cycle'] = Variable<int>(cycle);
    if (!nullToAbsent || pausedAt != null) {
      map['paused_at'] = Variable<DateTime>(pausedAt);
    }
    return map;
  }

  TrainingProgramsCompanion toCompanion(bool nullToAbsent) {
    return TrainingProgramsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      athleteId: athleteId == null && nullToAbsent
          ? const Value.absent()
          : Value(athleteId),
      sourceProgramId: sourceProgramId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceProgramId),
      seedKey: seedKey == null && nullToAbsent
          ? const Value.absent()
          : Value(seedKey),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      goals: Value(goals),
      durationWeeks: Value(durationWeeks),
      startDate: startDate == null && nullToAbsent
          ? const Value.absent()
          : Value(startDate),
      status: Value(status),
      cycle: Value(cycle),
      pausedAt: pausedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(pausedAt),
    );
  }

  factory TrainingProgram.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrainingProgram(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      athleteId: serializer.fromJson<String?>(json['athleteId']),
      sourceProgramId: serializer.fromJson<String?>(json['sourceProgramId']),
      seedKey: serializer.fromJson<String?>(json['seedKey']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      goals: serializer.fromJson<List<String>>(json['goals']),
      durationWeeks: serializer.fromJson<int>(json['durationWeeks']),
      startDate: serializer.fromJson<LocalDate?>(json['startDate']),
      status: $TrainingProgramsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      cycle: serializer.fromJson<int>(json['cycle']),
      pausedAt: serializer.fromJson<DateTime?>(json['pausedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'athleteId': serializer.toJson<String?>(athleteId),
      'sourceProgramId': serializer.toJson<String?>(sourceProgramId),
      'seedKey': serializer.toJson<String?>(seedKey),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'goals': serializer.toJson<List<String>>(goals),
      'durationWeeks': serializer.toJson<int>(durationWeeks),
      'startDate': serializer.toJson<LocalDate?>(startDate),
      'status': serializer.toJson<String>(
        $TrainingProgramsTable.$converterstatus.toJson(status),
      ),
      'cycle': serializer.toJson<int>(cycle),
      'pausedAt': serializer.toJson<DateTime?>(pausedAt),
    };
  }

  TrainingProgram copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<String?> athleteId = const Value.absent(),
    Value<String?> sourceProgramId = const Value.absent(),
    Value<String?> seedKey = const Value.absent(),
    String? name,
    Value<String?> description = const Value.absent(),
    List<String>? goals,
    int? durationWeeks,
    Value<LocalDate?> startDate = const Value.absent(),
    ProgramStatus? status,
    int? cycle,
    Value<DateTime?> pausedAt = const Value.absent(),
  }) => TrainingProgram(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    athleteId: athleteId.present ? athleteId.value : this.athleteId,
    sourceProgramId: sourceProgramId.present
        ? sourceProgramId.value
        : this.sourceProgramId,
    seedKey: seedKey.present ? seedKey.value : this.seedKey,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    goals: goals ?? this.goals,
    durationWeeks: durationWeeks ?? this.durationWeeks,
    startDate: startDate.present ? startDate.value : this.startDate,
    status: status ?? this.status,
    cycle: cycle ?? this.cycle,
    pausedAt: pausedAt.present ? pausedAt.value : this.pausedAt,
  );
  TrainingProgram copyWithCompanion(TrainingProgramsCompanion data) {
    return TrainingProgram(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      athleteId: data.athleteId.present ? data.athleteId.value : this.athleteId,
      sourceProgramId: data.sourceProgramId.present
          ? data.sourceProgramId.value
          : this.sourceProgramId,
      seedKey: data.seedKey.present ? data.seedKey.value : this.seedKey,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      goals: data.goals.present ? data.goals.value : this.goals,
      durationWeeks: data.durationWeeks.present
          ? data.durationWeeks.value
          : this.durationWeeks,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      status: data.status.present ? data.status.value : this.status,
      cycle: data.cycle.present ? data.cycle.value : this.cycle,
      pausedAt: data.pausedAt.present ? data.pausedAt.value : this.pausedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrainingProgram(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('athleteId: $athleteId, ')
          ..write('sourceProgramId: $sourceProgramId, ')
          ..write('seedKey: $seedKey, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('goals: $goals, ')
          ..write('durationWeeks: $durationWeeks, ')
          ..write('startDate: $startDate, ')
          ..write('status: $status, ')
          ..write('cycle: $cycle, ')
          ..write('pausedAt: $pausedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    athleteId,
    sourceProgramId,
    seedKey,
    name,
    description,
    goals,
    durationWeeks,
    startDate,
    status,
    cycle,
    pausedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrainingProgram &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.athleteId == this.athleteId &&
          other.sourceProgramId == this.sourceProgramId &&
          other.seedKey == this.seedKey &&
          other.name == this.name &&
          other.description == this.description &&
          other.goals == this.goals &&
          other.durationWeeks == this.durationWeeks &&
          other.startDate == this.startDate &&
          other.status == this.status &&
          other.cycle == this.cycle &&
          other.pausedAt == this.pausedAt);
}

class TrainingProgramsCompanion extends UpdateCompanion<TrainingProgram> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String?> athleteId;
  final Value<String?> sourceProgramId;
  final Value<String?> seedKey;
  final Value<String> name;
  final Value<String?> description;
  final Value<List<String>> goals;
  final Value<int> durationWeeks;
  final Value<LocalDate?> startDate;
  final Value<ProgramStatus> status;
  final Value<int> cycle;
  final Value<DateTime?> pausedAt;
  final Value<int> rowid;
  const TrainingProgramsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.athleteId = const Value.absent(),
    this.sourceProgramId = const Value.absent(),
    this.seedKey = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.goals = const Value.absent(),
    this.durationWeeks = const Value.absent(),
    this.startDate = const Value.absent(),
    this.status = const Value.absent(),
    this.cycle = const Value.absent(),
    this.pausedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrainingProgramsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.athleteId = const Value.absent(),
    this.sourceProgramId = const Value.absent(),
    this.seedKey = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
    this.goals = const Value.absent(),
    required int durationWeeks,
    this.startDate = const Value.absent(),
    required ProgramStatus status,
    this.cycle = const Value.absent(),
    this.pausedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       durationWeeks = Value(durationWeeks),
       status = Value(status);
  static Insertable<TrainingProgram> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? athleteId,
    Expression<String>? sourceProgramId,
    Expression<String>? seedKey,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? goals,
    Expression<int>? durationWeeks,
    Expression<String>? startDate,
    Expression<String>? status,
    Expression<int>? cycle,
    Expression<DateTime>? pausedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (athleteId != null) 'athlete_id': athleteId,
      if (sourceProgramId != null) 'source_program_id': sourceProgramId,
      if (seedKey != null) 'seed_key': seedKey,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (goals != null) 'goals': goals,
      if (durationWeeks != null) 'duration_weeks': durationWeeks,
      if (startDate != null) 'start_date': startDate,
      if (status != null) 'status': status,
      if (cycle != null) 'cycle': cycle,
      if (pausedAt != null) 'paused_at': pausedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrainingProgramsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String?>? athleteId,
    Value<String?>? sourceProgramId,
    Value<String?>? seedKey,
    Value<String>? name,
    Value<String?>? description,
    Value<List<String>>? goals,
    Value<int>? durationWeeks,
    Value<LocalDate?>? startDate,
    Value<ProgramStatus>? status,
    Value<int>? cycle,
    Value<DateTime?>? pausedAt,
    Value<int>? rowid,
  }) {
    return TrainingProgramsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      athleteId: athleteId ?? this.athleteId,
      sourceProgramId: sourceProgramId ?? this.sourceProgramId,
      seedKey: seedKey ?? this.seedKey,
      name: name ?? this.name,
      description: description ?? this.description,
      goals: goals ?? this.goals,
      durationWeeks: durationWeeks ?? this.durationWeeks,
      startDate: startDate ?? this.startDate,
      status: status ?? this.status,
      cycle: cycle ?? this.cycle,
      pausedAt: pausedAt ?? this.pausedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (athleteId.present) {
      map['athlete_id'] = Variable<String>(athleteId.value);
    }
    if (sourceProgramId.present) {
      map['source_program_id'] = Variable<String>(sourceProgramId.value);
    }
    if (seedKey.present) {
      map['seed_key'] = Variable<String>(seedKey.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (goals.present) {
      map['goals'] = Variable<String>(
        $TrainingProgramsTable.$convertergoals.toSql(goals.value),
      );
    }
    if (durationWeeks.present) {
      map['duration_weeks'] = Variable<int>(durationWeeks.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(
        $TrainingProgramsTable.$converterstartDaten.toSql(startDate.value),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $TrainingProgramsTable.$converterstatus.toSql(status.value),
      );
    }
    if (cycle.present) {
      map['cycle'] = Variable<int>(cycle.value);
    }
    if (pausedAt.present) {
      map['paused_at'] = Variable<DateTime>(pausedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrainingProgramsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('athleteId: $athleteId, ')
          ..write('sourceProgramId: $sourceProgramId, ')
          ..write('seedKey: $seedKey, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('goals: $goals, ')
          ..write('durationWeeks: $durationWeeks, ')
          ..write('startDate: $startDate, ')
          ..write('status: $status, ')
          ..write('cycle: $cycle, ')
          ..write('pausedAt: $pausedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TrainingPhasesTable extends TrainingPhases
    with TableInfo<$TrainingPhasesTable, TrainingPhase> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrainingPhasesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _programIdMeta = const VerificationMeta(
    'programId',
  );
  @override
  late final GeneratedColumn<String> programId = GeneratedColumn<String>(
    'program_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES training_programs (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _phaseNumberMeta = const VerificationMeta(
    'phaseNumber',
  );
  @override
  late final GeneratedColumn<int> phaseNumber = GeneratedColumn<int>(
    'phase_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> goals =
      GeneratedColumn<String>(
        'goals',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<String>>($TrainingPhasesTable.$convertergoals);
  static const VerificationMeta _startWeekMeta = const VerificationMeta(
    'startWeek',
  );
  @override
  late final GeneratedColumn<int> startWeek = GeneratedColumn<int>(
    'start_week',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endWeekMeta = const VerificationMeta(
    'endWeek',
  );
  @override
  late final GeneratedColumn<int> endWeek = GeneratedColumn<int>(
    'end_week',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    programId,
    phaseNumber,
    name,
    goals,
    startWeek,
    endWeek,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'training_phases';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrainingPhase> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('program_id')) {
      context.handle(
        _programIdMeta,
        programId.isAcceptableOrUnknown(data['program_id']!, _programIdMeta),
      );
    } else if (isInserting) {
      context.missing(_programIdMeta);
    }
    if (data.containsKey('phase_number')) {
      context.handle(
        _phaseNumberMeta,
        phaseNumber.isAcceptableOrUnknown(
          data['phase_number']!,
          _phaseNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_phaseNumberMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('start_week')) {
      context.handle(
        _startWeekMeta,
        startWeek.isAcceptableOrUnknown(data['start_week']!, _startWeekMeta),
      );
    } else if (isInserting) {
      context.missing(_startWeekMeta);
    }
    if (data.containsKey('end_week')) {
      context.handle(
        _endWeekMeta,
        endWeek.isAcceptableOrUnknown(data['end_week']!, _endWeekMeta),
      );
    } else if (isInserting) {
      context.missing(_endWeekMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {programId, phaseNumber},
  ];
  @override
  TrainingPhase map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrainingPhase(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      programId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}program_id'],
      )!,
      phaseNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}phase_number'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      goals: $TrainingPhasesTable.$convertergoals.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}goals'],
        )!,
      ),
      startWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_week'],
      )!,
      endWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_week'],
      )!,
    );
  }

  @override
  $TrainingPhasesTable createAlias(String alias) {
    return $TrainingPhasesTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $convertergoals =
      const StringListConverter();
}

class TrainingPhase extends DataClass implements Insertable<TrainingPhase> {
  final String id;
  final String programId;
  final int phaseNumber;
  final String name;
  final List<String> goals;
  final int startWeek;
  final int endWeek;
  const TrainingPhase({
    required this.id,
    required this.programId,
    required this.phaseNumber,
    required this.name,
    required this.goals,
    required this.startWeek,
    required this.endWeek,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['program_id'] = Variable<String>(programId);
    map['phase_number'] = Variable<int>(phaseNumber);
    map['name'] = Variable<String>(name);
    {
      map['goals'] = Variable<String>(
        $TrainingPhasesTable.$convertergoals.toSql(goals),
      );
    }
    map['start_week'] = Variable<int>(startWeek);
    map['end_week'] = Variable<int>(endWeek);
    return map;
  }

  TrainingPhasesCompanion toCompanion(bool nullToAbsent) {
    return TrainingPhasesCompanion(
      id: Value(id),
      programId: Value(programId),
      phaseNumber: Value(phaseNumber),
      name: Value(name),
      goals: Value(goals),
      startWeek: Value(startWeek),
      endWeek: Value(endWeek),
    );
  }

  factory TrainingPhase.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrainingPhase(
      id: serializer.fromJson<String>(json['id']),
      programId: serializer.fromJson<String>(json['programId']),
      phaseNumber: serializer.fromJson<int>(json['phaseNumber']),
      name: serializer.fromJson<String>(json['name']),
      goals: serializer.fromJson<List<String>>(json['goals']),
      startWeek: serializer.fromJson<int>(json['startWeek']),
      endWeek: serializer.fromJson<int>(json['endWeek']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'programId': serializer.toJson<String>(programId),
      'phaseNumber': serializer.toJson<int>(phaseNumber),
      'name': serializer.toJson<String>(name),
      'goals': serializer.toJson<List<String>>(goals),
      'startWeek': serializer.toJson<int>(startWeek),
      'endWeek': serializer.toJson<int>(endWeek),
    };
  }

  TrainingPhase copyWith({
    String? id,
    String? programId,
    int? phaseNumber,
    String? name,
    List<String>? goals,
    int? startWeek,
    int? endWeek,
  }) => TrainingPhase(
    id: id ?? this.id,
    programId: programId ?? this.programId,
    phaseNumber: phaseNumber ?? this.phaseNumber,
    name: name ?? this.name,
    goals: goals ?? this.goals,
    startWeek: startWeek ?? this.startWeek,
    endWeek: endWeek ?? this.endWeek,
  );
  TrainingPhase copyWithCompanion(TrainingPhasesCompanion data) {
    return TrainingPhase(
      id: data.id.present ? data.id.value : this.id,
      programId: data.programId.present ? data.programId.value : this.programId,
      phaseNumber: data.phaseNumber.present
          ? data.phaseNumber.value
          : this.phaseNumber,
      name: data.name.present ? data.name.value : this.name,
      goals: data.goals.present ? data.goals.value : this.goals,
      startWeek: data.startWeek.present ? data.startWeek.value : this.startWeek,
      endWeek: data.endWeek.present ? data.endWeek.value : this.endWeek,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrainingPhase(')
          ..write('id: $id, ')
          ..write('programId: $programId, ')
          ..write('phaseNumber: $phaseNumber, ')
          ..write('name: $name, ')
          ..write('goals: $goals, ')
          ..write('startWeek: $startWeek, ')
          ..write('endWeek: $endWeek')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, programId, phaseNumber, name, goals, startWeek, endWeek);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrainingPhase &&
          other.id == this.id &&
          other.programId == this.programId &&
          other.phaseNumber == this.phaseNumber &&
          other.name == this.name &&
          other.goals == this.goals &&
          other.startWeek == this.startWeek &&
          other.endWeek == this.endWeek);
}

class TrainingPhasesCompanion extends UpdateCompanion<TrainingPhase> {
  final Value<String> id;
  final Value<String> programId;
  final Value<int> phaseNumber;
  final Value<String> name;
  final Value<List<String>> goals;
  final Value<int> startWeek;
  final Value<int> endWeek;
  final Value<int> rowid;
  const TrainingPhasesCompanion({
    this.id = const Value.absent(),
    this.programId = const Value.absent(),
    this.phaseNumber = const Value.absent(),
    this.name = const Value.absent(),
    this.goals = const Value.absent(),
    this.startWeek = const Value.absent(),
    this.endWeek = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrainingPhasesCompanion.insert({
    this.id = const Value.absent(),
    required String programId,
    required int phaseNumber,
    required String name,
    this.goals = const Value.absent(),
    required int startWeek,
    required int endWeek,
    this.rowid = const Value.absent(),
  }) : programId = Value(programId),
       phaseNumber = Value(phaseNumber),
       name = Value(name),
       startWeek = Value(startWeek),
       endWeek = Value(endWeek);
  static Insertable<TrainingPhase> custom({
    Expression<String>? id,
    Expression<String>? programId,
    Expression<int>? phaseNumber,
    Expression<String>? name,
    Expression<String>? goals,
    Expression<int>? startWeek,
    Expression<int>? endWeek,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (programId != null) 'program_id': programId,
      if (phaseNumber != null) 'phase_number': phaseNumber,
      if (name != null) 'name': name,
      if (goals != null) 'goals': goals,
      if (startWeek != null) 'start_week': startWeek,
      if (endWeek != null) 'end_week': endWeek,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrainingPhasesCompanion copyWith({
    Value<String>? id,
    Value<String>? programId,
    Value<int>? phaseNumber,
    Value<String>? name,
    Value<List<String>>? goals,
    Value<int>? startWeek,
    Value<int>? endWeek,
    Value<int>? rowid,
  }) {
    return TrainingPhasesCompanion(
      id: id ?? this.id,
      programId: programId ?? this.programId,
      phaseNumber: phaseNumber ?? this.phaseNumber,
      name: name ?? this.name,
      goals: goals ?? this.goals,
      startWeek: startWeek ?? this.startWeek,
      endWeek: endWeek ?? this.endWeek,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (programId.present) {
      map['program_id'] = Variable<String>(programId.value);
    }
    if (phaseNumber.present) {
      map['phase_number'] = Variable<int>(phaseNumber.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (goals.present) {
      map['goals'] = Variable<String>(
        $TrainingPhasesTable.$convertergoals.toSql(goals.value),
      );
    }
    if (startWeek.present) {
      map['start_week'] = Variable<int>(startWeek.value);
    }
    if (endWeek.present) {
      map['end_week'] = Variable<int>(endWeek.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrainingPhasesCompanion(')
          ..write('id: $id, ')
          ..write('programId: $programId, ')
          ..write('phaseNumber: $phaseNumber, ')
          ..write('name: $name, ')
          ..write('goals: $goals, ')
          ..write('startWeek: $startWeek, ')
          ..write('endWeek: $endWeek, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TrainingWeeksTable extends TrainingWeeks
    with TableInfo<$TrainingWeeksTable, TrainingWeek> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrainingWeeksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _programIdMeta = const VerificationMeta(
    'programId',
  );
  @override
  late final GeneratedColumn<String> programId = GeneratedColumn<String>(
    'program_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES training_programs (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _phaseIdMeta = const VerificationMeta(
    'phaseId',
  );
  @override
  late final GeneratedColumn<String> phaseId = GeneratedColumn<String>(
    'phase_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES training_phases (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _weekNumberMeta = const VerificationMeta(
    'weekNumber',
  );
  @override
  late final GeneratedColumn<int> weekNumber = GeneratedColumn<int>(
    'week_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDeloadMeta = const VerificationMeta(
    'isDeload',
  );
  @override
  late final GeneratedColumn<bool> isDeload = GeneratedColumn<bool>(
    'is_deload',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deload" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _mainSetsMinMeta = const VerificationMeta(
    'mainSetsMin',
  );
  @override
  late final GeneratedColumn<int> mainSetsMin = GeneratedColumn<int>(
    'main_sets_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mainSetsMaxMeta = const VerificationMeta(
    'mainSetsMax',
  );
  @override
  late final GeneratedColumn<int> mainSetsMax = GeneratedColumn<int>(
    'main_sets_max',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mainRepsMinMeta = const VerificationMeta(
    'mainRepsMin',
  );
  @override
  late final GeneratedColumn<int> mainRepsMin = GeneratedColumn<int>(
    'main_reps_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mainRepsMaxMeta = const VerificationMeta(
    'mainRepsMax',
  );
  @override
  late final GeneratedColumn<int> mainRepsMax = GeneratedColumn<int>(
    'main_reps_max',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rirMinMeta = const VerificationMeta('rirMin');
  @override
  late final GeneratedColumn<int> rirMin = GeneratedColumn<int>(
    'rir_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rirMaxMeta = const VerificationMeta('rirMax');
  @override
  late final GeneratedColumn<int> rirMax = GeneratedColumn<int>(
    'rir_max',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accessorySetsCapMeta = const VerificationMeta(
    'accessorySetsCap',
  );
  @override
  late final GeneratedColumn<int> accessorySetsCap = GeneratedColumn<int>(
    'accessory_sets_cap',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cardioTargetMinutesMeta =
      const VerificationMeta('cardioTargetMinutes');
  @override
  late final GeneratedColumn<int> cardioTargetMinutes = GeneratedColumn<int>(
    'cardio_target_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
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
    id,
    programId,
    phaseId,
    weekNumber,
    isDeload,
    mainSetsMin,
    mainSetsMax,
    mainRepsMin,
    mainRepsMax,
    rirMin,
    rirMax,
    accessorySetsCap,
    cardioTargetMinutes,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'training_weeks';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrainingWeek> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('program_id')) {
      context.handle(
        _programIdMeta,
        programId.isAcceptableOrUnknown(data['program_id']!, _programIdMeta),
      );
    } else if (isInserting) {
      context.missing(_programIdMeta);
    }
    if (data.containsKey('phase_id')) {
      context.handle(
        _phaseIdMeta,
        phaseId.isAcceptableOrUnknown(data['phase_id']!, _phaseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_phaseIdMeta);
    }
    if (data.containsKey('week_number')) {
      context.handle(
        _weekNumberMeta,
        weekNumber.isAcceptableOrUnknown(data['week_number']!, _weekNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_weekNumberMeta);
    }
    if (data.containsKey('is_deload')) {
      context.handle(
        _isDeloadMeta,
        isDeload.isAcceptableOrUnknown(data['is_deload']!, _isDeloadMeta),
      );
    }
    if (data.containsKey('main_sets_min')) {
      context.handle(
        _mainSetsMinMeta,
        mainSetsMin.isAcceptableOrUnknown(
          data['main_sets_min']!,
          _mainSetsMinMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_mainSetsMinMeta);
    }
    if (data.containsKey('main_sets_max')) {
      context.handle(
        _mainSetsMaxMeta,
        mainSetsMax.isAcceptableOrUnknown(
          data['main_sets_max']!,
          _mainSetsMaxMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_mainSetsMaxMeta);
    }
    if (data.containsKey('main_reps_min')) {
      context.handle(
        _mainRepsMinMeta,
        mainRepsMin.isAcceptableOrUnknown(
          data['main_reps_min']!,
          _mainRepsMinMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_mainRepsMinMeta);
    }
    if (data.containsKey('main_reps_max')) {
      context.handle(
        _mainRepsMaxMeta,
        mainRepsMax.isAcceptableOrUnknown(
          data['main_reps_max']!,
          _mainRepsMaxMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_mainRepsMaxMeta);
    }
    if (data.containsKey('rir_min')) {
      context.handle(
        _rirMinMeta,
        rirMin.isAcceptableOrUnknown(data['rir_min']!, _rirMinMeta),
      );
    } else if (isInserting) {
      context.missing(_rirMinMeta);
    }
    if (data.containsKey('rir_max')) {
      context.handle(
        _rirMaxMeta,
        rirMax.isAcceptableOrUnknown(data['rir_max']!, _rirMaxMeta),
      );
    } else if (isInserting) {
      context.missing(_rirMaxMeta);
    }
    if (data.containsKey('accessory_sets_cap')) {
      context.handle(
        _accessorySetsCapMeta,
        accessorySetsCap.isAcceptableOrUnknown(
          data['accessory_sets_cap']!,
          _accessorySetsCapMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_accessorySetsCapMeta);
    }
    if (data.containsKey('cardio_target_minutes')) {
      context.handle(
        _cardioTargetMinutesMeta,
        cardioTargetMinutes.isAcceptableOrUnknown(
          data['cardio_target_minutes']!,
          _cardioTargetMinutesMeta,
        ),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {programId, weekNumber},
  ];
  @override
  TrainingWeek map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrainingWeek(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      programId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}program_id'],
      )!,
      phaseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phase_id'],
      )!,
      weekNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}week_number'],
      )!,
      isDeload: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deload'],
      )!,
      mainSetsMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}main_sets_min'],
      )!,
      mainSetsMax: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}main_sets_max'],
      )!,
      mainRepsMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}main_reps_min'],
      )!,
      mainRepsMax: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}main_reps_max'],
      )!,
      rirMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rir_min'],
      )!,
      rirMax: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rir_max'],
      )!,
      accessorySetsCap: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}accessory_sets_cap'],
      )!,
      cardioTargetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cardio_target_minutes'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $TrainingWeeksTable createAlias(String alias) {
    return $TrainingWeeksTable(attachedDatabase, alias);
  }
}

class TrainingWeek extends DataClass implements Insertable<TrainingWeek> {
  final String id;
  final String programId;
  final String phaseId;
  final int weekNumber;
  final bool isDeload;
  final int mainSetsMin;
  final int mainSetsMax;
  final int mainRepsMin;
  final int mainRepsMax;
  final int rirMin;
  final int rirMax;
  final int accessorySetsCap;
  final int? cardioTargetMinutes;
  final String? notes;
  const TrainingWeek({
    required this.id,
    required this.programId,
    required this.phaseId,
    required this.weekNumber,
    required this.isDeload,
    required this.mainSetsMin,
    required this.mainSetsMax,
    required this.mainRepsMin,
    required this.mainRepsMax,
    required this.rirMin,
    required this.rirMax,
    required this.accessorySetsCap,
    this.cardioTargetMinutes,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['program_id'] = Variable<String>(programId);
    map['phase_id'] = Variable<String>(phaseId);
    map['week_number'] = Variable<int>(weekNumber);
    map['is_deload'] = Variable<bool>(isDeload);
    map['main_sets_min'] = Variable<int>(mainSetsMin);
    map['main_sets_max'] = Variable<int>(mainSetsMax);
    map['main_reps_min'] = Variable<int>(mainRepsMin);
    map['main_reps_max'] = Variable<int>(mainRepsMax);
    map['rir_min'] = Variable<int>(rirMin);
    map['rir_max'] = Variable<int>(rirMax);
    map['accessory_sets_cap'] = Variable<int>(accessorySetsCap);
    if (!nullToAbsent || cardioTargetMinutes != null) {
      map['cardio_target_minutes'] = Variable<int>(cardioTargetMinutes);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  TrainingWeeksCompanion toCompanion(bool nullToAbsent) {
    return TrainingWeeksCompanion(
      id: Value(id),
      programId: Value(programId),
      phaseId: Value(phaseId),
      weekNumber: Value(weekNumber),
      isDeload: Value(isDeload),
      mainSetsMin: Value(mainSetsMin),
      mainSetsMax: Value(mainSetsMax),
      mainRepsMin: Value(mainRepsMin),
      mainRepsMax: Value(mainRepsMax),
      rirMin: Value(rirMin),
      rirMax: Value(rirMax),
      accessorySetsCap: Value(accessorySetsCap),
      cardioTargetMinutes: cardioTargetMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(cardioTargetMinutes),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory TrainingWeek.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrainingWeek(
      id: serializer.fromJson<String>(json['id']),
      programId: serializer.fromJson<String>(json['programId']),
      phaseId: serializer.fromJson<String>(json['phaseId']),
      weekNumber: serializer.fromJson<int>(json['weekNumber']),
      isDeload: serializer.fromJson<bool>(json['isDeload']),
      mainSetsMin: serializer.fromJson<int>(json['mainSetsMin']),
      mainSetsMax: serializer.fromJson<int>(json['mainSetsMax']),
      mainRepsMin: serializer.fromJson<int>(json['mainRepsMin']),
      mainRepsMax: serializer.fromJson<int>(json['mainRepsMax']),
      rirMin: serializer.fromJson<int>(json['rirMin']),
      rirMax: serializer.fromJson<int>(json['rirMax']),
      accessorySetsCap: serializer.fromJson<int>(json['accessorySetsCap']),
      cardioTargetMinutes: serializer.fromJson<int?>(
        json['cardioTargetMinutes'],
      ),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'programId': serializer.toJson<String>(programId),
      'phaseId': serializer.toJson<String>(phaseId),
      'weekNumber': serializer.toJson<int>(weekNumber),
      'isDeload': serializer.toJson<bool>(isDeload),
      'mainSetsMin': serializer.toJson<int>(mainSetsMin),
      'mainSetsMax': serializer.toJson<int>(mainSetsMax),
      'mainRepsMin': serializer.toJson<int>(mainRepsMin),
      'mainRepsMax': serializer.toJson<int>(mainRepsMax),
      'rirMin': serializer.toJson<int>(rirMin),
      'rirMax': serializer.toJson<int>(rirMax),
      'accessorySetsCap': serializer.toJson<int>(accessorySetsCap),
      'cardioTargetMinutes': serializer.toJson<int?>(cardioTargetMinutes),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  TrainingWeek copyWith({
    String? id,
    String? programId,
    String? phaseId,
    int? weekNumber,
    bool? isDeload,
    int? mainSetsMin,
    int? mainSetsMax,
    int? mainRepsMin,
    int? mainRepsMax,
    int? rirMin,
    int? rirMax,
    int? accessorySetsCap,
    Value<int?> cardioTargetMinutes = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => TrainingWeek(
    id: id ?? this.id,
    programId: programId ?? this.programId,
    phaseId: phaseId ?? this.phaseId,
    weekNumber: weekNumber ?? this.weekNumber,
    isDeload: isDeload ?? this.isDeload,
    mainSetsMin: mainSetsMin ?? this.mainSetsMin,
    mainSetsMax: mainSetsMax ?? this.mainSetsMax,
    mainRepsMin: mainRepsMin ?? this.mainRepsMin,
    mainRepsMax: mainRepsMax ?? this.mainRepsMax,
    rirMin: rirMin ?? this.rirMin,
    rirMax: rirMax ?? this.rirMax,
    accessorySetsCap: accessorySetsCap ?? this.accessorySetsCap,
    cardioTargetMinutes: cardioTargetMinutes.present
        ? cardioTargetMinutes.value
        : this.cardioTargetMinutes,
    notes: notes.present ? notes.value : this.notes,
  );
  TrainingWeek copyWithCompanion(TrainingWeeksCompanion data) {
    return TrainingWeek(
      id: data.id.present ? data.id.value : this.id,
      programId: data.programId.present ? data.programId.value : this.programId,
      phaseId: data.phaseId.present ? data.phaseId.value : this.phaseId,
      weekNumber: data.weekNumber.present
          ? data.weekNumber.value
          : this.weekNumber,
      isDeload: data.isDeload.present ? data.isDeload.value : this.isDeload,
      mainSetsMin: data.mainSetsMin.present
          ? data.mainSetsMin.value
          : this.mainSetsMin,
      mainSetsMax: data.mainSetsMax.present
          ? data.mainSetsMax.value
          : this.mainSetsMax,
      mainRepsMin: data.mainRepsMin.present
          ? data.mainRepsMin.value
          : this.mainRepsMin,
      mainRepsMax: data.mainRepsMax.present
          ? data.mainRepsMax.value
          : this.mainRepsMax,
      rirMin: data.rirMin.present ? data.rirMin.value : this.rirMin,
      rirMax: data.rirMax.present ? data.rirMax.value : this.rirMax,
      accessorySetsCap: data.accessorySetsCap.present
          ? data.accessorySetsCap.value
          : this.accessorySetsCap,
      cardioTargetMinutes: data.cardioTargetMinutes.present
          ? data.cardioTargetMinutes.value
          : this.cardioTargetMinutes,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrainingWeek(')
          ..write('id: $id, ')
          ..write('programId: $programId, ')
          ..write('phaseId: $phaseId, ')
          ..write('weekNumber: $weekNumber, ')
          ..write('isDeload: $isDeload, ')
          ..write('mainSetsMin: $mainSetsMin, ')
          ..write('mainSetsMax: $mainSetsMax, ')
          ..write('mainRepsMin: $mainRepsMin, ')
          ..write('mainRepsMax: $mainRepsMax, ')
          ..write('rirMin: $rirMin, ')
          ..write('rirMax: $rirMax, ')
          ..write('accessorySetsCap: $accessorySetsCap, ')
          ..write('cardioTargetMinutes: $cardioTargetMinutes, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    programId,
    phaseId,
    weekNumber,
    isDeload,
    mainSetsMin,
    mainSetsMax,
    mainRepsMin,
    mainRepsMax,
    rirMin,
    rirMax,
    accessorySetsCap,
    cardioTargetMinutes,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrainingWeek &&
          other.id == this.id &&
          other.programId == this.programId &&
          other.phaseId == this.phaseId &&
          other.weekNumber == this.weekNumber &&
          other.isDeload == this.isDeload &&
          other.mainSetsMin == this.mainSetsMin &&
          other.mainSetsMax == this.mainSetsMax &&
          other.mainRepsMin == this.mainRepsMin &&
          other.mainRepsMax == this.mainRepsMax &&
          other.rirMin == this.rirMin &&
          other.rirMax == this.rirMax &&
          other.accessorySetsCap == this.accessorySetsCap &&
          other.cardioTargetMinutes == this.cardioTargetMinutes &&
          other.notes == this.notes);
}

class TrainingWeeksCompanion extends UpdateCompanion<TrainingWeek> {
  final Value<String> id;
  final Value<String> programId;
  final Value<String> phaseId;
  final Value<int> weekNumber;
  final Value<bool> isDeload;
  final Value<int> mainSetsMin;
  final Value<int> mainSetsMax;
  final Value<int> mainRepsMin;
  final Value<int> mainRepsMax;
  final Value<int> rirMin;
  final Value<int> rirMax;
  final Value<int> accessorySetsCap;
  final Value<int?> cardioTargetMinutes;
  final Value<String?> notes;
  final Value<int> rowid;
  const TrainingWeeksCompanion({
    this.id = const Value.absent(),
    this.programId = const Value.absent(),
    this.phaseId = const Value.absent(),
    this.weekNumber = const Value.absent(),
    this.isDeload = const Value.absent(),
    this.mainSetsMin = const Value.absent(),
    this.mainSetsMax = const Value.absent(),
    this.mainRepsMin = const Value.absent(),
    this.mainRepsMax = const Value.absent(),
    this.rirMin = const Value.absent(),
    this.rirMax = const Value.absent(),
    this.accessorySetsCap = const Value.absent(),
    this.cardioTargetMinutes = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrainingWeeksCompanion.insert({
    this.id = const Value.absent(),
    required String programId,
    required String phaseId,
    required int weekNumber,
    this.isDeload = const Value.absent(),
    required int mainSetsMin,
    required int mainSetsMax,
    required int mainRepsMin,
    required int mainRepsMax,
    required int rirMin,
    required int rirMax,
    required int accessorySetsCap,
    this.cardioTargetMinutes = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : programId = Value(programId),
       phaseId = Value(phaseId),
       weekNumber = Value(weekNumber),
       mainSetsMin = Value(mainSetsMin),
       mainSetsMax = Value(mainSetsMax),
       mainRepsMin = Value(mainRepsMin),
       mainRepsMax = Value(mainRepsMax),
       rirMin = Value(rirMin),
       rirMax = Value(rirMax),
       accessorySetsCap = Value(accessorySetsCap);
  static Insertable<TrainingWeek> custom({
    Expression<String>? id,
    Expression<String>? programId,
    Expression<String>? phaseId,
    Expression<int>? weekNumber,
    Expression<bool>? isDeload,
    Expression<int>? mainSetsMin,
    Expression<int>? mainSetsMax,
    Expression<int>? mainRepsMin,
    Expression<int>? mainRepsMax,
    Expression<int>? rirMin,
    Expression<int>? rirMax,
    Expression<int>? accessorySetsCap,
    Expression<int>? cardioTargetMinutes,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (programId != null) 'program_id': programId,
      if (phaseId != null) 'phase_id': phaseId,
      if (weekNumber != null) 'week_number': weekNumber,
      if (isDeload != null) 'is_deload': isDeload,
      if (mainSetsMin != null) 'main_sets_min': mainSetsMin,
      if (mainSetsMax != null) 'main_sets_max': mainSetsMax,
      if (mainRepsMin != null) 'main_reps_min': mainRepsMin,
      if (mainRepsMax != null) 'main_reps_max': mainRepsMax,
      if (rirMin != null) 'rir_min': rirMin,
      if (rirMax != null) 'rir_max': rirMax,
      if (accessorySetsCap != null) 'accessory_sets_cap': accessorySetsCap,
      if (cardioTargetMinutes != null)
        'cardio_target_minutes': cardioTargetMinutes,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrainingWeeksCompanion copyWith({
    Value<String>? id,
    Value<String>? programId,
    Value<String>? phaseId,
    Value<int>? weekNumber,
    Value<bool>? isDeload,
    Value<int>? mainSetsMin,
    Value<int>? mainSetsMax,
    Value<int>? mainRepsMin,
    Value<int>? mainRepsMax,
    Value<int>? rirMin,
    Value<int>? rirMax,
    Value<int>? accessorySetsCap,
    Value<int?>? cardioTargetMinutes,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return TrainingWeeksCompanion(
      id: id ?? this.id,
      programId: programId ?? this.programId,
      phaseId: phaseId ?? this.phaseId,
      weekNumber: weekNumber ?? this.weekNumber,
      isDeload: isDeload ?? this.isDeload,
      mainSetsMin: mainSetsMin ?? this.mainSetsMin,
      mainSetsMax: mainSetsMax ?? this.mainSetsMax,
      mainRepsMin: mainRepsMin ?? this.mainRepsMin,
      mainRepsMax: mainRepsMax ?? this.mainRepsMax,
      rirMin: rirMin ?? this.rirMin,
      rirMax: rirMax ?? this.rirMax,
      accessorySetsCap: accessorySetsCap ?? this.accessorySetsCap,
      cardioTargetMinutes: cardioTargetMinutes ?? this.cardioTargetMinutes,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (programId.present) {
      map['program_id'] = Variable<String>(programId.value);
    }
    if (phaseId.present) {
      map['phase_id'] = Variable<String>(phaseId.value);
    }
    if (weekNumber.present) {
      map['week_number'] = Variable<int>(weekNumber.value);
    }
    if (isDeload.present) {
      map['is_deload'] = Variable<bool>(isDeload.value);
    }
    if (mainSetsMin.present) {
      map['main_sets_min'] = Variable<int>(mainSetsMin.value);
    }
    if (mainSetsMax.present) {
      map['main_sets_max'] = Variable<int>(mainSetsMax.value);
    }
    if (mainRepsMin.present) {
      map['main_reps_min'] = Variable<int>(mainRepsMin.value);
    }
    if (mainRepsMax.present) {
      map['main_reps_max'] = Variable<int>(mainRepsMax.value);
    }
    if (rirMin.present) {
      map['rir_min'] = Variable<int>(rirMin.value);
    }
    if (rirMax.present) {
      map['rir_max'] = Variable<int>(rirMax.value);
    }
    if (accessorySetsCap.present) {
      map['accessory_sets_cap'] = Variable<int>(accessorySetsCap.value);
    }
    if (cardioTargetMinutes.present) {
      map['cardio_target_minutes'] = Variable<int>(cardioTargetMinutes.value);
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
    return (StringBuffer('TrainingWeeksCompanion(')
          ..write('id: $id, ')
          ..write('programId: $programId, ')
          ..write('phaseId: $phaseId, ')
          ..write('weekNumber: $weekNumber, ')
          ..write('isDeload: $isDeload, ')
          ..write('mainSetsMin: $mainSetsMin, ')
          ..write('mainSetsMax: $mainSetsMax, ')
          ..write('mainRepsMin: $mainRepsMin, ')
          ..write('mainRepsMax: $mainRepsMax, ')
          ..write('rirMin: $rirMin, ')
          ..write('rirMax: $rirMax, ')
          ..write('accessorySetsCap: $accessorySetsCap, ')
          ..write('cardioTargetMinutes: $cardioTargetMinutes, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutTemplatesTable extends WorkoutTemplates
    with TableInfo<$WorkoutTemplatesTable, WorkoutTemplate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutTemplatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    requiredDuringInsert: false,
    clientDefault: nowUtc,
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
    requiredDuringInsert: false,
    clientDefault: nowUtc,
  );
  static const VerificationMeta _programIdMeta = const VerificationMeta(
    'programId',
  );
  @override
  late final GeneratedColumn<String> programId = GeneratedColumn<String>(
    'program_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES training_programs (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _seedKeyMeta = const VerificationMeta(
    'seedKey',
  );
  @override
  late final GeneratedColumn<String> seedKey = GeneratedColumn<String>(
    'seed_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _focusMeta = const VerificationMeta('focus');
  @override
  late final GeneratedColumn<String> focus = GeneratedColumn<String>(
    'focus',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SessionType, String> sessionType =
      GeneratedColumn<String>(
        'session_type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<SessionType>(
        $WorkoutTemplatesTable.$convertersessionType,
      );
  static const VerificationMeta _weekdayMeta = const VerificationMeta(
    'weekday',
  );
  @override
  late final GeneratedColumn<int> weekday = GeneratedColumn<int>(
    'weekday',
    aliasedName,
    false,
    check: () => ComparableExpr(weekday).isBetweenValues(1, 7),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
  static const VerificationMeta _estimatedMinutesMeta = const VerificationMeta(
    'estimatedMinutes',
  );
  @override
  late final GeneratedColumn<int> estimatedMinutes = GeneratedColumn<int>(
    'estimated_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isLegDemandingMeta = const VerificationMeta(
    'isLegDemanding',
  );
  @override
  late final GeneratedColumn<bool> isLegDemanding = GeneratedColumn<bool>(
    'is_leg_demanding',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_leg_demanding" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    id,
    createdAt,
    updatedAt,
    programId,
    seedKey,
    name,
    focus,
    sessionType,
    weekday,
    sortOrder,
    estimatedMinutes,
    isLegDemanding,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_templates';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutTemplate> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('program_id')) {
      context.handle(
        _programIdMeta,
        programId.isAcceptableOrUnknown(data['program_id']!, _programIdMeta),
      );
    } else if (isInserting) {
      context.missing(_programIdMeta);
    }
    if (data.containsKey('seed_key')) {
      context.handle(
        _seedKeyMeta,
        seedKey.isAcceptableOrUnknown(data['seed_key']!, _seedKeyMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('focus')) {
      context.handle(
        _focusMeta,
        focus.isAcceptableOrUnknown(data['focus']!, _focusMeta),
      );
    }
    if (data.containsKey('weekday')) {
      context.handle(
        _weekdayMeta,
        weekday.isAcceptableOrUnknown(data['weekday']!, _weekdayMeta),
      );
    } else if (isInserting) {
      context.missing(_weekdayMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('estimated_minutes')) {
      context.handle(
        _estimatedMinutesMeta,
        estimatedMinutes.isAcceptableOrUnknown(
          data['estimated_minutes']!,
          _estimatedMinutesMeta,
        ),
      );
    }
    if (data.containsKey('is_leg_demanding')) {
      context.handle(
        _isLegDemandingMeta,
        isLegDemanding.isAcceptableOrUnknown(
          data['is_leg_demanding']!,
          _isLegDemandingMeta,
        ),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutTemplate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutTemplate(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      programId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}program_id'],
      )!,
      seedKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}seed_key'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      focus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}focus'],
      ),
      sessionType: $WorkoutTemplatesTable.$convertersessionType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}session_type'],
        )!,
      ),
      weekday: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekday'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      estimatedMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}estimated_minutes'],
      ),
      isLegDemanding: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_leg_demanding'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $WorkoutTemplatesTable createAlias(String alias) {
    return $WorkoutTemplatesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SessionType, String, String> $convertersessionType =
      const EnumNameConverter<SessionType>(SessionType.values);
}

class WorkoutTemplate extends DataClass implements Insertable<WorkoutTemplate> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String programId;
  final String? seedKey;
  final String name;
  final String? focus;
  final SessionType sessionType;

  /// ISO weekday 1 (Monday) … 7 (Sunday).
  final int weekday;
  final int sortOrder;
  final int? estimatedMinutes;

  /// Demanding lower-body sessions must not land on consecutive days.
  final bool isLegDemanding;
  final String? notes;
  const WorkoutTemplate({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.programId,
    this.seedKey,
    required this.name,
    this.focus,
    required this.sessionType,
    required this.weekday,
    required this.sortOrder,
    this.estimatedMinutes,
    required this.isLegDemanding,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['program_id'] = Variable<String>(programId);
    if (!nullToAbsent || seedKey != null) {
      map['seed_key'] = Variable<String>(seedKey);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || focus != null) {
      map['focus'] = Variable<String>(focus);
    }
    {
      map['session_type'] = Variable<String>(
        $WorkoutTemplatesTable.$convertersessionType.toSql(sessionType),
      );
    }
    map['weekday'] = Variable<int>(weekday);
    map['sort_order'] = Variable<int>(sortOrder);
    if (!nullToAbsent || estimatedMinutes != null) {
      map['estimated_minutes'] = Variable<int>(estimatedMinutes);
    }
    map['is_leg_demanding'] = Variable<bool>(isLegDemanding);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  WorkoutTemplatesCompanion toCompanion(bool nullToAbsent) {
    return WorkoutTemplatesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      programId: Value(programId),
      seedKey: seedKey == null && nullToAbsent
          ? const Value.absent()
          : Value(seedKey),
      name: Value(name),
      focus: focus == null && nullToAbsent
          ? const Value.absent()
          : Value(focus),
      sessionType: Value(sessionType),
      weekday: Value(weekday),
      sortOrder: Value(sortOrder),
      estimatedMinutes: estimatedMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(estimatedMinutes),
      isLegDemanding: Value(isLegDemanding),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory WorkoutTemplate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutTemplate(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      programId: serializer.fromJson<String>(json['programId']),
      seedKey: serializer.fromJson<String?>(json['seedKey']),
      name: serializer.fromJson<String>(json['name']),
      focus: serializer.fromJson<String?>(json['focus']),
      sessionType: $WorkoutTemplatesTable.$convertersessionType.fromJson(
        serializer.fromJson<String>(json['sessionType']),
      ),
      weekday: serializer.fromJson<int>(json['weekday']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      estimatedMinutes: serializer.fromJson<int?>(json['estimatedMinutes']),
      isLegDemanding: serializer.fromJson<bool>(json['isLegDemanding']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'programId': serializer.toJson<String>(programId),
      'seedKey': serializer.toJson<String?>(seedKey),
      'name': serializer.toJson<String>(name),
      'focus': serializer.toJson<String?>(focus),
      'sessionType': serializer.toJson<String>(
        $WorkoutTemplatesTable.$convertersessionType.toJson(sessionType),
      ),
      'weekday': serializer.toJson<int>(weekday),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'estimatedMinutes': serializer.toJson<int?>(estimatedMinutes),
      'isLegDemanding': serializer.toJson<bool>(isLegDemanding),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  WorkoutTemplate copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? programId,
    Value<String?> seedKey = const Value.absent(),
    String? name,
    Value<String?> focus = const Value.absent(),
    SessionType? sessionType,
    int? weekday,
    int? sortOrder,
    Value<int?> estimatedMinutes = const Value.absent(),
    bool? isLegDemanding,
    Value<String?> notes = const Value.absent(),
  }) => WorkoutTemplate(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    programId: programId ?? this.programId,
    seedKey: seedKey.present ? seedKey.value : this.seedKey,
    name: name ?? this.name,
    focus: focus.present ? focus.value : this.focus,
    sessionType: sessionType ?? this.sessionType,
    weekday: weekday ?? this.weekday,
    sortOrder: sortOrder ?? this.sortOrder,
    estimatedMinutes: estimatedMinutes.present
        ? estimatedMinutes.value
        : this.estimatedMinutes,
    isLegDemanding: isLegDemanding ?? this.isLegDemanding,
    notes: notes.present ? notes.value : this.notes,
  );
  WorkoutTemplate copyWithCompanion(WorkoutTemplatesCompanion data) {
    return WorkoutTemplate(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      programId: data.programId.present ? data.programId.value : this.programId,
      seedKey: data.seedKey.present ? data.seedKey.value : this.seedKey,
      name: data.name.present ? data.name.value : this.name,
      focus: data.focus.present ? data.focus.value : this.focus,
      sessionType: data.sessionType.present
          ? data.sessionType.value
          : this.sessionType,
      weekday: data.weekday.present ? data.weekday.value : this.weekday,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      estimatedMinutes: data.estimatedMinutes.present
          ? data.estimatedMinutes.value
          : this.estimatedMinutes,
      isLegDemanding: data.isLegDemanding.present
          ? data.isLegDemanding.value
          : this.isLegDemanding,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutTemplate(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('programId: $programId, ')
          ..write('seedKey: $seedKey, ')
          ..write('name: $name, ')
          ..write('focus: $focus, ')
          ..write('sessionType: $sessionType, ')
          ..write('weekday: $weekday, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('estimatedMinutes: $estimatedMinutes, ')
          ..write('isLegDemanding: $isLegDemanding, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    programId,
    seedKey,
    name,
    focus,
    sessionType,
    weekday,
    sortOrder,
    estimatedMinutes,
    isLegDemanding,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutTemplate &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.programId == this.programId &&
          other.seedKey == this.seedKey &&
          other.name == this.name &&
          other.focus == this.focus &&
          other.sessionType == this.sessionType &&
          other.weekday == this.weekday &&
          other.sortOrder == this.sortOrder &&
          other.estimatedMinutes == this.estimatedMinutes &&
          other.isLegDemanding == this.isLegDemanding &&
          other.notes == this.notes);
}

class WorkoutTemplatesCompanion extends UpdateCompanion<WorkoutTemplate> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> programId;
  final Value<String?> seedKey;
  final Value<String> name;
  final Value<String?> focus;
  final Value<SessionType> sessionType;
  final Value<int> weekday;
  final Value<int> sortOrder;
  final Value<int?> estimatedMinutes;
  final Value<bool> isLegDemanding;
  final Value<String?> notes;
  final Value<int> rowid;
  const WorkoutTemplatesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.programId = const Value.absent(),
    this.seedKey = const Value.absent(),
    this.name = const Value.absent(),
    this.focus = const Value.absent(),
    this.sessionType = const Value.absent(),
    this.weekday = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.estimatedMinutes = const Value.absent(),
    this.isLegDemanding = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutTemplatesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String programId,
    this.seedKey = const Value.absent(),
    required String name,
    this.focus = const Value.absent(),
    required SessionType sessionType,
    required int weekday,
    this.sortOrder = const Value.absent(),
    this.estimatedMinutes = const Value.absent(),
    this.isLegDemanding = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : programId = Value(programId),
       name = Value(name),
       sessionType = Value(sessionType),
       weekday = Value(weekday);
  static Insertable<WorkoutTemplate> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? programId,
    Expression<String>? seedKey,
    Expression<String>? name,
    Expression<String>? focus,
    Expression<String>? sessionType,
    Expression<int>? weekday,
    Expression<int>? sortOrder,
    Expression<int>? estimatedMinutes,
    Expression<bool>? isLegDemanding,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (programId != null) 'program_id': programId,
      if (seedKey != null) 'seed_key': seedKey,
      if (name != null) 'name': name,
      if (focus != null) 'focus': focus,
      if (sessionType != null) 'session_type': sessionType,
      if (weekday != null) 'weekday': weekday,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (estimatedMinutes != null) 'estimated_minutes': estimatedMinutes,
      if (isLegDemanding != null) 'is_leg_demanding': isLegDemanding,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutTemplatesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? programId,
    Value<String?>? seedKey,
    Value<String>? name,
    Value<String?>? focus,
    Value<SessionType>? sessionType,
    Value<int>? weekday,
    Value<int>? sortOrder,
    Value<int?>? estimatedMinutes,
    Value<bool>? isLegDemanding,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return WorkoutTemplatesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      programId: programId ?? this.programId,
      seedKey: seedKey ?? this.seedKey,
      name: name ?? this.name,
      focus: focus ?? this.focus,
      sessionType: sessionType ?? this.sessionType,
      weekday: weekday ?? this.weekday,
      sortOrder: sortOrder ?? this.sortOrder,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      isLegDemanding: isLegDemanding ?? this.isLegDemanding,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (programId.present) {
      map['program_id'] = Variable<String>(programId.value);
    }
    if (seedKey.present) {
      map['seed_key'] = Variable<String>(seedKey.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (focus.present) {
      map['focus'] = Variable<String>(focus.value);
    }
    if (sessionType.present) {
      map['session_type'] = Variable<String>(
        $WorkoutTemplatesTable.$convertersessionType.toSql(sessionType.value),
      );
    }
    if (weekday.present) {
      map['weekday'] = Variable<int>(weekday.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (estimatedMinutes.present) {
      map['estimated_minutes'] = Variable<int>(estimatedMinutes.value);
    }
    if (isLegDemanding.present) {
      map['is_leg_demanding'] = Variable<bool>(isLegDemanding.value);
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
    return (StringBuffer('WorkoutTemplatesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('programId: $programId, ')
          ..write('seedKey: $seedKey, ')
          ..write('name: $name, ')
          ..write('focus: $focus, ')
          ..write('sessionType: $sessionType, ')
          ..write('weekday: $weekday, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('estimatedMinutes: $estimatedMinutes, ')
          ..write('isLegDemanding: $isLegDemanding, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutTemplateExercisesTable extends WorkoutTemplateExercises
    with TableInfo<$WorkoutTemplateExercisesTable, WorkoutTemplateExercise> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutTemplateExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<String> templateId = GeneratedColumn<String>(
    'template_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_templates (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exercises (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _mobilityExerciseIdMeta =
      const VerificationMeta('mobilityExerciseId');
  @override
  late final GeneratedColumn<String> mobilityExerciseId =
      GeneratedColumn<String>(
        'mobility_exercise_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES mobility_exercises (id) ON DELETE RESTRICT',
        ),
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
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PrescriptionRole, String> role =
      GeneratedColumn<String>(
        'role',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PrescriptionRole>(
        $WorkoutTemplateExercisesTable.$converterrole,
      );
  static const VerificationMeta _baseSetsMeta = const VerificationMeta(
    'baseSets',
  );
  @override
  late final GeneratedColumn<int> baseSets = GeneratedColumn<int>(
    'base_sets',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baseRepsMinMeta = const VerificationMeta(
    'baseRepsMin',
  );
  @override
  late final GeneratedColumn<int> baseRepsMin = GeneratedColumn<int>(
    'base_reps_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _baseRepsMaxMeta = const VerificationMeta(
    'baseRepsMax',
  );
  @override
  late final GeneratedColumn<int> baseRepsMax = GeneratedColumn<int>(
    'base_reps_max',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _distanceMetersMeta = const VerificationMeta(
    'distanceMeters',
  );
  @override
  late final GeneratedColumn<int> distanceMeters = GeneratedColumn<int>(
    'distance_meters',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _restSecondsMeta = const VerificationMeta(
    'restSeconds',
  );
  @override
  late final GeneratedColumn<int> restSeconds = GeneratedColumn<int>(
    'rest_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _perSideMeta = const VerificationMeta(
    'perSide',
  );
  @override
  late final GeneratedColumn<bool> perSide = GeneratedColumn<bool>(
    'per_side',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("per_side" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _fromWeekMeta = const VerificationMeta(
    'fromWeek',
  );
  @override
  late final GeneratedColumn<int> fromWeek = GeneratedColumn<int>(
    'from_week',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _toWeekMeta = const VerificationMeta('toWeek');
  @override
  late final GeneratedColumn<int> toWeek = GeneratedColumn<int>(
    'to_week',
    aliasedName,
    true,
    type: DriftSqlType.int,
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
    id,
    templateId,
    exerciseId,
    mobilityExerciseId,
    sortOrder,
    role,
    baseSets,
    baseRepsMin,
    baseRepsMax,
    durationSeconds,
    distanceMeters,
    restSeconds,
    perSide,
    fromWeek,
    toWeek,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_template_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutTemplateExercise> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    } else if (isInserting) {
      context.missing(_templateIdMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    }
    if (data.containsKey('mobility_exercise_id')) {
      context.handle(
        _mobilityExerciseIdMeta,
        mobilityExerciseId.isAcceptableOrUnknown(
          data['mobility_exercise_id']!,
          _mobilityExerciseIdMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('base_sets')) {
      context.handle(
        _baseSetsMeta,
        baseSets.isAcceptableOrUnknown(data['base_sets']!, _baseSetsMeta),
      );
    } else if (isInserting) {
      context.missing(_baseSetsMeta);
    }
    if (data.containsKey('base_reps_min')) {
      context.handle(
        _baseRepsMinMeta,
        baseRepsMin.isAcceptableOrUnknown(
          data['base_reps_min']!,
          _baseRepsMinMeta,
        ),
      );
    }
    if (data.containsKey('base_reps_max')) {
      context.handle(
        _baseRepsMaxMeta,
        baseRepsMax.isAcceptableOrUnknown(
          data['base_reps_max']!,
          _baseRepsMaxMeta,
        ),
      );
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('distance_meters')) {
      context.handle(
        _distanceMetersMeta,
        distanceMeters.isAcceptableOrUnknown(
          data['distance_meters']!,
          _distanceMetersMeta,
        ),
      );
    }
    if (data.containsKey('rest_seconds')) {
      context.handle(
        _restSecondsMeta,
        restSeconds.isAcceptableOrUnknown(
          data['rest_seconds']!,
          _restSecondsMeta,
        ),
      );
    }
    if (data.containsKey('per_side')) {
      context.handle(
        _perSideMeta,
        perSide.isAcceptableOrUnknown(data['per_side']!, _perSideMeta),
      );
    }
    if (data.containsKey('from_week')) {
      context.handle(
        _fromWeekMeta,
        fromWeek.isAcceptableOrUnknown(data['from_week']!, _fromWeekMeta),
      );
    }
    if (data.containsKey('to_week')) {
      context.handle(
        _toWeekMeta,
        toWeek.isAcceptableOrUnknown(data['to_week']!, _toWeekMeta),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutTemplateExercise map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutTemplateExercise(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template_id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      ),
      mobilityExerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mobility_exercise_id'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      role: $WorkoutTemplateExercisesTable.$converterrole.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}role'],
        )!,
      ),
      baseSets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}base_sets'],
      )!,
      baseRepsMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}base_reps_min'],
      ),
      baseRepsMax: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}base_reps_max'],
      ),
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      ),
      distanceMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}distance_meters'],
      ),
      restSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_seconds'],
      ),
      perSide: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}per_side'],
      )!,
      fromWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}from_week'],
      ),
      toWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}to_week'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $WorkoutTemplateExercisesTable createAlias(String alias) {
    return $WorkoutTemplateExercisesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PrescriptionRole, String, String> $converterrole =
      const EnumNameConverter<PrescriptionRole>(PrescriptionRole.values);
}

class WorkoutTemplateExercise extends DataClass
    implements Insertable<WorkoutTemplateExercise> {
  final String id;
  final String templateId;
  final String? exerciseId;
  final String? mobilityExerciseId;
  final int sortOrder;
  final PrescriptionRole role;
  final int baseSets;
  final int? baseRepsMin;
  final int? baseRepsMax;
  final int? durationSeconds;
  final int? distanceMeters;
  final int? restSeconds;
  final bool perSide;

  /// Inclusive program-week window in which this prescription applies.
  final int? fromWeek;
  final int? toWeek;
  final String? notes;
  const WorkoutTemplateExercise({
    required this.id,
    required this.templateId,
    this.exerciseId,
    this.mobilityExerciseId,
    required this.sortOrder,
    required this.role,
    required this.baseSets,
    this.baseRepsMin,
    this.baseRepsMax,
    this.durationSeconds,
    this.distanceMeters,
    this.restSeconds,
    required this.perSide,
    this.fromWeek,
    this.toWeek,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['template_id'] = Variable<String>(templateId);
    if (!nullToAbsent || exerciseId != null) {
      map['exercise_id'] = Variable<String>(exerciseId);
    }
    if (!nullToAbsent || mobilityExerciseId != null) {
      map['mobility_exercise_id'] = Variable<String>(mobilityExerciseId);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    {
      map['role'] = Variable<String>(
        $WorkoutTemplateExercisesTable.$converterrole.toSql(role),
      );
    }
    map['base_sets'] = Variable<int>(baseSets);
    if (!nullToAbsent || baseRepsMin != null) {
      map['base_reps_min'] = Variable<int>(baseRepsMin);
    }
    if (!nullToAbsent || baseRepsMax != null) {
      map['base_reps_max'] = Variable<int>(baseRepsMax);
    }
    if (!nullToAbsent || durationSeconds != null) {
      map['duration_seconds'] = Variable<int>(durationSeconds);
    }
    if (!nullToAbsent || distanceMeters != null) {
      map['distance_meters'] = Variable<int>(distanceMeters);
    }
    if (!nullToAbsent || restSeconds != null) {
      map['rest_seconds'] = Variable<int>(restSeconds);
    }
    map['per_side'] = Variable<bool>(perSide);
    if (!nullToAbsent || fromWeek != null) {
      map['from_week'] = Variable<int>(fromWeek);
    }
    if (!nullToAbsent || toWeek != null) {
      map['to_week'] = Variable<int>(toWeek);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  WorkoutTemplateExercisesCompanion toCompanion(bool nullToAbsent) {
    return WorkoutTemplateExercisesCompanion(
      id: Value(id),
      templateId: Value(templateId),
      exerciseId: exerciseId == null && nullToAbsent
          ? const Value.absent()
          : Value(exerciseId),
      mobilityExerciseId: mobilityExerciseId == null && nullToAbsent
          ? const Value.absent()
          : Value(mobilityExerciseId),
      sortOrder: Value(sortOrder),
      role: Value(role),
      baseSets: Value(baseSets),
      baseRepsMin: baseRepsMin == null && nullToAbsent
          ? const Value.absent()
          : Value(baseRepsMin),
      baseRepsMax: baseRepsMax == null && nullToAbsent
          ? const Value.absent()
          : Value(baseRepsMax),
      durationSeconds: durationSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(durationSeconds),
      distanceMeters: distanceMeters == null && nullToAbsent
          ? const Value.absent()
          : Value(distanceMeters),
      restSeconds: restSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(restSeconds),
      perSide: Value(perSide),
      fromWeek: fromWeek == null && nullToAbsent
          ? const Value.absent()
          : Value(fromWeek),
      toWeek: toWeek == null && nullToAbsent
          ? const Value.absent()
          : Value(toWeek),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory WorkoutTemplateExercise.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutTemplateExercise(
      id: serializer.fromJson<String>(json['id']),
      templateId: serializer.fromJson<String>(json['templateId']),
      exerciseId: serializer.fromJson<String?>(json['exerciseId']),
      mobilityExerciseId: serializer.fromJson<String?>(
        json['mobilityExerciseId'],
      ),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      role: $WorkoutTemplateExercisesTable.$converterrole.fromJson(
        serializer.fromJson<String>(json['role']),
      ),
      baseSets: serializer.fromJson<int>(json['baseSets']),
      baseRepsMin: serializer.fromJson<int?>(json['baseRepsMin']),
      baseRepsMax: serializer.fromJson<int?>(json['baseRepsMax']),
      durationSeconds: serializer.fromJson<int?>(json['durationSeconds']),
      distanceMeters: serializer.fromJson<int?>(json['distanceMeters']),
      restSeconds: serializer.fromJson<int?>(json['restSeconds']),
      perSide: serializer.fromJson<bool>(json['perSide']),
      fromWeek: serializer.fromJson<int?>(json['fromWeek']),
      toWeek: serializer.fromJson<int?>(json['toWeek']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'templateId': serializer.toJson<String>(templateId),
      'exerciseId': serializer.toJson<String?>(exerciseId),
      'mobilityExerciseId': serializer.toJson<String?>(mobilityExerciseId),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'role': serializer.toJson<String>(
        $WorkoutTemplateExercisesTable.$converterrole.toJson(role),
      ),
      'baseSets': serializer.toJson<int>(baseSets),
      'baseRepsMin': serializer.toJson<int?>(baseRepsMin),
      'baseRepsMax': serializer.toJson<int?>(baseRepsMax),
      'durationSeconds': serializer.toJson<int?>(durationSeconds),
      'distanceMeters': serializer.toJson<int?>(distanceMeters),
      'restSeconds': serializer.toJson<int?>(restSeconds),
      'perSide': serializer.toJson<bool>(perSide),
      'fromWeek': serializer.toJson<int?>(fromWeek),
      'toWeek': serializer.toJson<int?>(toWeek),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  WorkoutTemplateExercise copyWith({
    String? id,
    String? templateId,
    Value<String?> exerciseId = const Value.absent(),
    Value<String?> mobilityExerciseId = const Value.absent(),
    int? sortOrder,
    PrescriptionRole? role,
    int? baseSets,
    Value<int?> baseRepsMin = const Value.absent(),
    Value<int?> baseRepsMax = const Value.absent(),
    Value<int?> durationSeconds = const Value.absent(),
    Value<int?> distanceMeters = const Value.absent(),
    Value<int?> restSeconds = const Value.absent(),
    bool? perSide,
    Value<int?> fromWeek = const Value.absent(),
    Value<int?> toWeek = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => WorkoutTemplateExercise(
    id: id ?? this.id,
    templateId: templateId ?? this.templateId,
    exerciseId: exerciseId.present ? exerciseId.value : this.exerciseId,
    mobilityExerciseId: mobilityExerciseId.present
        ? mobilityExerciseId.value
        : this.mobilityExerciseId,
    sortOrder: sortOrder ?? this.sortOrder,
    role: role ?? this.role,
    baseSets: baseSets ?? this.baseSets,
    baseRepsMin: baseRepsMin.present ? baseRepsMin.value : this.baseRepsMin,
    baseRepsMax: baseRepsMax.present ? baseRepsMax.value : this.baseRepsMax,
    durationSeconds: durationSeconds.present
        ? durationSeconds.value
        : this.durationSeconds,
    distanceMeters: distanceMeters.present
        ? distanceMeters.value
        : this.distanceMeters,
    restSeconds: restSeconds.present ? restSeconds.value : this.restSeconds,
    perSide: perSide ?? this.perSide,
    fromWeek: fromWeek.present ? fromWeek.value : this.fromWeek,
    toWeek: toWeek.present ? toWeek.value : this.toWeek,
    notes: notes.present ? notes.value : this.notes,
  );
  WorkoutTemplateExercise copyWithCompanion(
    WorkoutTemplateExercisesCompanion data,
  ) {
    return WorkoutTemplateExercise(
      id: data.id.present ? data.id.value : this.id,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      mobilityExerciseId: data.mobilityExerciseId.present
          ? data.mobilityExerciseId.value
          : this.mobilityExerciseId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      role: data.role.present ? data.role.value : this.role,
      baseSets: data.baseSets.present ? data.baseSets.value : this.baseSets,
      baseRepsMin: data.baseRepsMin.present
          ? data.baseRepsMin.value
          : this.baseRepsMin,
      baseRepsMax: data.baseRepsMax.present
          ? data.baseRepsMax.value
          : this.baseRepsMax,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      distanceMeters: data.distanceMeters.present
          ? data.distanceMeters.value
          : this.distanceMeters,
      restSeconds: data.restSeconds.present
          ? data.restSeconds.value
          : this.restSeconds,
      perSide: data.perSide.present ? data.perSide.value : this.perSide,
      fromWeek: data.fromWeek.present ? data.fromWeek.value : this.fromWeek,
      toWeek: data.toWeek.present ? data.toWeek.value : this.toWeek,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutTemplateExercise(')
          ..write('id: $id, ')
          ..write('templateId: $templateId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('mobilityExerciseId: $mobilityExerciseId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('role: $role, ')
          ..write('baseSets: $baseSets, ')
          ..write('baseRepsMin: $baseRepsMin, ')
          ..write('baseRepsMax: $baseRepsMax, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('distanceMeters: $distanceMeters, ')
          ..write('restSeconds: $restSeconds, ')
          ..write('perSide: $perSide, ')
          ..write('fromWeek: $fromWeek, ')
          ..write('toWeek: $toWeek, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    templateId,
    exerciseId,
    mobilityExerciseId,
    sortOrder,
    role,
    baseSets,
    baseRepsMin,
    baseRepsMax,
    durationSeconds,
    distanceMeters,
    restSeconds,
    perSide,
    fromWeek,
    toWeek,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutTemplateExercise &&
          other.id == this.id &&
          other.templateId == this.templateId &&
          other.exerciseId == this.exerciseId &&
          other.mobilityExerciseId == this.mobilityExerciseId &&
          other.sortOrder == this.sortOrder &&
          other.role == this.role &&
          other.baseSets == this.baseSets &&
          other.baseRepsMin == this.baseRepsMin &&
          other.baseRepsMax == this.baseRepsMax &&
          other.durationSeconds == this.durationSeconds &&
          other.distanceMeters == this.distanceMeters &&
          other.restSeconds == this.restSeconds &&
          other.perSide == this.perSide &&
          other.fromWeek == this.fromWeek &&
          other.toWeek == this.toWeek &&
          other.notes == this.notes);
}

class WorkoutTemplateExercisesCompanion
    extends UpdateCompanion<WorkoutTemplateExercise> {
  final Value<String> id;
  final Value<String> templateId;
  final Value<String?> exerciseId;
  final Value<String?> mobilityExerciseId;
  final Value<int> sortOrder;
  final Value<PrescriptionRole> role;
  final Value<int> baseSets;
  final Value<int?> baseRepsMin;
  final Value<int?> baseRepsMax;
  final Value<int?> durationSeconds;
  final Value<int?> distanceMeters;
  final Value<int?> restSeconds;
  final Value<bool> perSide;
  final Value<int?> fromWeek;
  final Value<int?> toWeek;
  final Value<String?> notes;
  final Value<int> rowid;
  const WorkoutTemplateExercisesCompanion({
    this.id = const Value.absent(),
    this.templateId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.mobilityExerciseId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.role = const Value.absent(),
    this.baseSets = const Value.absent(),
    this.baseRepsMin = const Value.absent(),
    this.baseRepsMax = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.distanceMeters = const Value.absent(),
    this.restSeconds = const Value.absent(),
    this.perSide = const Value.absent(),
    this.fromWeek = const Value.absent(),
    this.toWeek = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutTemplateExercisesCompanion.insert({
    this.id = const Value.absent(),
    required String templateId,
    this.exerciseId = const Value.absent(),
    this.mobilityExerciseId = const Value.absent(),
    required int sortOrder,
    required PrescriptionRole role,
    required int baseSets,
    this.baseRepsMin = const Value.absent(),
    this.baseRepsMax = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.distanceMeters = const Value.absent(),
    this.restSeconds = const Value.absent(),
    this.perSide = const Value.absent(),
    this.fromWeek = const Value.absent(),
    this.toWeek = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : templateId = Value(templateId),
       sortOrder = Value(sortOrder),
       role = Value(role),
       baseSets = Value(baseSets);
  static Insertable<WorkoutTemplateExercise> custom({
    Expression<String>? id,
    Expression<String>? templateId,
    Expression<String>? exerciseId,
    Expression<String>? mobilityExerciseId,
    Expression<int>? sortOrder,
    Expression<String>? role,
    Expression<int>? baseSets,
    Expression<int>? baseRepsMin,
    Expression<int>? baseRepsMax,
    Expression<int>? durationSeconds,
    Expression<int>? distanceMeters,
    Expression<int>? restSeconds,
    Expression<bool>? perSide,
    Expression<int>? fromWeek,
    Expression<int>? toWeek,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (templateId != null) 'template_id': templateId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (mobilityExerciseId != null)
        'mobility_exercise_id': mobilityExerciseId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (role != null) 'role': role,
      if (baseSets != null) 'base_sets': baseSets,
      if (baseRepsMin != null) 'base_reps_min': baseRepsMin,
      if (baseRepsMax != null) 'base_reps_max': baseRepsMax,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (distanceMeters != null) 'distance_meters': distanceMeters,
      if (restSeconds != null) 'rest_seconds': restSeconds,
      if (perSide != null) 'per_side': perSide,
      if (fromWeek != null) 'from_week': fromWeek,
      if (toWeek != null) 'to_week': toWeek,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutTemplateExercisesCompanion copyWith({
    Value<String>? id,
    Value<String>? templateId,
    Value<String?>? exerciseId,
    Value<String?>? mobilityExerciseId,
    Value<int>? sortOrder,
    Value<PrescriptionRole>? role,
    Value<int>? baseSets,
    Value<int?>? baseRepsMin,
    Value<int?>? baseRepsMax,
    Value<int?>? durationSeconds,
    Value<int?>? distanceMeters,
    Value<int?>? restSeconds,
    Value<bool>? perSide,
    Value<int?>? fromWeek,
    Value<int?>? toWeek,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return WorkoutTemplateExercisesCompanion(
      id: id ?? this.id,
      templateId: templateId ?? this.templateId,
      exerciseId: exerciseId ?? this.exerciseId,
      mobilityExerciseId: mobilityExerciseId ?? this.mobilityExerciseId,
      sortOrder: sortOrder ?? this.sortOrder,
      role: role ?? this.role,
      baseSets: baseSets ?? this.baseSets,
      baseRepsMin: baseRepsMin ?? this.baseRepsMin,
      baseRepsMax: baseRepsMax ?? this.baseRepsMax,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      restSeconds: restSeconds ?? this.restSeconds,
      perSide: perSide ?? this.perSide,
      fromWeek: fromWeek ?? this.fromWeek,
      toWeek: toWeek ?? this.toWeek,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (templateId.present) {
      map['template_id'] = Variable<String>(templateId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (mobilityExerciseId.present) {
      map['mobility_exercise_id'] = Variable<String>(mobilityExerciseId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(
        $WorkoutTemplateExercisesTable.$converterrole.toSql(role.value),
      );
    }
    if (baseSets.present) {
      map['base_sets'] = Variable<int>(baseSets.value);
    }
    if (baseRepsMin.present) {
      map['base_reps_min'] = Variable<int>(baseRepsMin.value);
    }
    if (baseRepsMax.present) {
      map['base_reps_max'] = Variable<int>(baseRepsMax.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (distanceMeters.present) {
      map['distance_meters'] = Variable<int>(distanceMeters.value);
    }
    if (restSeconds.present) {
      map['rest_seconds'] = Variable<int>(restSeconds.value);
    }
    if (perSide.present) {
      map['per_side'] = Variable<bool>(perSide.value);
    }
    if (fromWeek.present) {
      map['from_week'] = Variable<int>(fromWeek.value);
    }
    if (toWeek.present) {
      map['to_week'] = Variable<int>(toWeek.value);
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
    return (StringBuffer('WorkoutTemplateExercisesCompanion(')
          ..write('id: $id, ')
          ..write('templateId: $templateId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('mobilityExerciseId: $mobilityExerciseId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('role: $role, ')
          ..write('baseSets: $baseSets, ')
          ..write('baseRepsMin: $baseRepsMin, ')
          ..write('baseRepsMax: $baseRepsMax, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('distanceMeters: $distanceMeters, ')
          ..write('restSeconds: $restSeconds, ')
          ..write('perSide: $perSide, ')
          ..write('fromWeek: $fromWeek, ')
          ..write('toWeek: $toWeek, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CardioPrescriptionsTable extends CardioPrescriptions
    with TableInfo<$CardioPrescriptionsTable, CardioPrescription> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardioPrescriptionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<String> templateId = GeneratedColumn<String>(
    'template_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_templates (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _fromWeekMeta = const VerificationMeta(
    'fromWeek',
  );
  @override
  late final GeneratedColumn<int> fromWeek = GeneratedColumn<int>(
    'from_week',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toWeekMeta = const VerificationMeta('toWeek');
  @override
  late final GeneratedColumn<int> toWeek = GeneratedColumn<int>(
    'to_week',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CardioModality, String> modality =
      GeneratedColumn<String>(
        'modality',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CardioModality>(
        $CardioPrescriptionsTable.$convertermodality,
      );
  static const VerificationMeta _targetMinutesMeta = const VerificationMeta(
    'targetMinutes',
  );
  @override
  late final GeneratedColumn<int> targetMinutes = GeneratedColumn<int>(
    'target_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _warmupMinutesMeta = const VerificationMeta(
    'warmupMinutes',
  );
  @override
  late final GeneratedColumn<int> warmupMinutes = GeneratedColumn<int>(
    'warmup_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cooldownMinutesMeta = const VerificationMeta(
    'cooldownMinutes',
  );
  @override
  late final GeneratedColumn<int> cooldownMinutes = GeneratedColumn<int>(
    'cooldown_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repeatsMeta = const VerificationMeta(
    'repeats',
  );
  @override
  late final GeneratedColumn<int> repeats = GeneratedColumn<int>(
    'repeats',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _workSecondsMeta = const VerificationMeta(
    'workSeconds',
  );
  @override
  late final GeneratedColumn<int> workSeconds = GeneratedColumn<int>(
    'work_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recoverySecondsMeta = const VerificationMeta(
    'recoverySeconds',
  );
  @override
  late final GeneratedColumn<int> recoverySeconds = GeneratedColumn<int>(
    'recovery_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    templateId,
    fromWeek,
    toWeek,
    modality,
    targetMinutes,
    warmupMinutes,
    cooldownMinutes,
    repeats,
    workSeconds,
    recoverySeconds,
    description,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cardio_prescriptions';
  @override
  VerificationContext validateIntegrity(
    Insertable<CardioPrescription> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    } else if (isInserting) {
      context.missing(_templateIdMeta);
    }
    if (data.containsKey('from_week')) {
      context.handle(
        _fromWeekMeta,
        fromWeek.isAcceptableOrUnknown(data['from_week']!, _fromWeekMeta),
      );
    } else if (isInserting) {
      context.missing(_fromWeekMeta);
    }
    if (data.containsKey('to_week')) {
      context.handle(
        _toWeekMeta,
        toWeek.isAcceptableOrUnknown(data['to_week']!, _toWeekMeta),
      );
    } else if (isInserting) {
      context.missing(_toWeekMeta);
    }
    if (data.containsKey('target_minutes')) {
      context.handle(
        _targetMinutesMeta,
        targetMinutes.isAcceptableOrUnknown(
          data['target_minutes']!,
          _targetMinutesMeta,
        ),
      );
    }
    if (data.containsKey('warmup_minutes')) {
      context.handle(
        _warmupMinutesMeta,
        warmupMinutes.isAcceptableOrUnknown(
          data['warmup_minutes']!,
          _warmupMinutesMeta,
        ),
      );
    }
    if (data.containsKey('cooldown_minutes')) {
      context.handle(
        _cooldownMinutesMeta,
        cooldownMinutes.isAcceptableOrUnknown(
          data['cooldown_minutes']!,
          _cooldownMinutesMeta,
        ),
      );
    }
    if (data.containsKey('repeats')) {
      context.handle(
        _repeatsMeta,
        repeats.isAcceptableOrUnknown(data['repeats']!, _repeatsMeta),
      );
    }
    if (data.containsKey('work_seconds')) {
      context.handle(
        _workSecondsMeta,
        workSeconds.isAcceptableOrUnknown(
          data['work_seconds']!,
          _workSecondsMeta,
        ),
      );
    }
    if (data.containsKey('recovery_seconds')) {
      context.handle(
        _recoverySecondsMeta,
        recoverySeconds.isAcceptableOrUnknown(
          data['recovery_seconds']!,
          _recoverySecondsMeta,
        ),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CardioPrescription map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardioPrescription(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template_id'],
      )!,
      fromWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}from_week'],
      )!,
      toWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}to_week'],
      )!,
      modality: $CardioPrescriptionsTable.$convertermodality.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}modality'],
        )!,
      ),
      targetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_minutes'],
      ),
      warmupMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}warmup_minutes'],
      ),
      cooldownMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cooldown_minutes'],
      ),
      repeats: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repeats'],
      ),
      workSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}work_seconds'],
      ),
      recoverySeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recovery_seconds'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
    );
  }

  @override
  $CardioPrescriptionsTable createAlias(String alias) {
    return $CardioPrescriptionsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CardioModality, String, String> $convertermodality =
      const EnumNameConverter<CardioModality>(CardioModality.values);
}

class CardioPrescription extends DataClass
    implements Insertable<CardioPrescription> {
  final String id;
  final String templateId;
  final int fromWeek;
  final int toWeek;
  final CardioModality modality;

  /// Total planned minutes including warm-up and cool-down; null when the
  /// source program sets no volume (e.g. "according to tolerance").
  final int? targetMinutes;
  final int? warmupMinutes;
  final int? cooldownMinutes;
  final int? repeats;
  final int? workSeconds;
  final int? recoverySeconds;
  final String description;
  const CardioPrescription({
    required this.id,
    required this.templateId,
    required this.fromWeek,
    required this.toWeek,
    required this.modality,
    this.targetMinutes,
    this.warmupMinutes,
    this.cooldownMinutes,
    this.repeats,
    this.workSeconds,
    this.recoverySeconds,
    required this.description,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['template_id'] = Variable<String>(templateId);
    map['from_week'] = Variable<int>(fromWeek);
    map['to_week'] = Variable<int>(toWeek);
    {
      map['modality'] = Variable<String>(
        $CardioPrescriptionsTable.$convertermodality.toSql(modality),
      );
    }
    if (!nullToAbsent || targetMinutes != null) {
      map['target_minutes'] = Variable<int>(targetMinutes);
    }
    if (!nullToAbsent || warmupMinutes != null) {
      map['warmup_minutes'] = Variable<int>(warmupMinutes);
    }
    if (!nullToAbsent || cooldownMinutes != null) {
      map['cooldown_minutes'] = Variable<int>(cooldownMinutes);
    }
    if (!nullToAbsent || repeats != null) {
      map['repeats'] = Variable<int>(repeats);
    }
    if (!nullToAbsent || workSeconds != null) {
      map['work_seconds'] = Variable<int>(workSeconds);
    }
    if (!nullToAbsent || recoverySeconds != null) {
      map['recovery_seconds'] = Variable<int>(recoverySeconds);
    }
    map['description'] = Variable<String>(description);
    return map;
  }

  CardioPrescriptionsCompanion toCompanion(bool nullToAbsent) {
    return CardioPrescriptionsCompanion(
      id: Value(id),
      templateId: Value(templateId),
      fromWeek: Value(fromWeek),
      toWeek: Value(toWeek),
      modality: Value(modality),
      targetMinutes: targetMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(targetMinutes),
      warmupMinutes: warmupMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(warmupMinutes),
      cooldownMinutes: cooldownMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(cooldownMinutes),
      repeats: repeats == null && nullToAbsent
          ? const Value.absent()
          : Value(repeats),
      workSeconds: workSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(workSeconds),
      recoverySeconds: recoverySeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(recoverySeconds),
      description: Value(description),
    );
  }

  factory CardioPrescription.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardioPrescription(
      id: serializer.fromJson<String>(json['id']),
      templateId: serializer.fromJson<String>(json['templateId']),
      fromWeek: serializer.fromJson<int>(json['fromWeek']),
      toWeek: serializer.fromJson<int>(json['toWeek']),
      modality: $CardioPrescriptionsTable.$convertermodality.fromJson(
        serializer.fromJson<String>(json['modality']),
      ),
      targetMinutes: serializer.fromJson<int?>(json['targetMinutes']),
      warmupMinutes: serializer.fromJson<int?>(json['warmupMinutes']),
      cooldownMinutes: serializer.fromJson<int?>(json['cooldownMinutes']),
      repeats: serializer.fromJson<int?>(json['repeats']),
      workSeconds: serializer.fromJson<int?>(json['workSeconds']),
      recoverySeconds: serializer.fromJson<int?>(json['recoverySeconds']),
      description: serializer.fromJson<String>(json['description']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'templateId': serializer.toJson<String>(templateId),
      'fromWeek': serializer.toJson<int>(fromWeek),
      'toWeek': serializer.toJson<int>(toWeek),
      'modality': serializer.toJson<String>(
        $CardioPrescriptionsTable.$convertermodality.toJson(modality),
      ),
      'targetMinutes': serializer.toJson<int?>(targetMinutes),
      'warmupMinutes': serializer.toJson<int?>(warmupMinutes),
      'cooldownMinutes': serializer.toJson<int?>(cooldownMinutes),
      'repeats': serializer.toJson<int?>(repeats),
      'workSeconds': serializer.toJson<int?>(workSeconds),
      'recoverySeconds': serializer.toJson<int?>(recoverySeconds),
      'description': serializer.toJson<String>(description),
    };
  }

  CardioPrescription copyWith({
    String? id,
    String? templateId,
    int? fromWeek,
    int? toWeek,
    CardioModality? modality,
    Value<int?> targetMinutes = const Value.absent(),
    Value<int?> warmupMinutes = const Value.absent(),
    Value<int?> cooldownMinutes = const Value.absent(),
    Value<int?> repeats = const Value.absent(),
    Value<int?> workSeconds = const Value.absent(),
    Value<int?> recoverySeconds = const Value.absent(),
    String? description,
  }) => CardioPrescription(
    id: id ?? this.id,
    templateId: templateId ?? this.templateId,
    fromWeek: fromWeek ?? this.fromWeek,
    toWeek: toWeek ?? this.toWeek,
    modality: modality ?? this.modality,
    targetMinutes: targetMinutes.present
        ? targetMinutes.value
        : this.targetMinutes,
    warmupMinutes: warmupMinutes.present
        ? warmupMinutes.value
        : this.warmupMinutes,
    cooldownMinutes: cooldownMinutes.present
        ? cooldownMinutes.value
        : this.cooldownMinutes,
    repeats: repeats.present ? repeats.value : this.repeats,
    workSeconds: workSeconds.present ? workSeconds.value : this.workSeconds,
    recoverySeconds: recoverySeconds.present
        ? recoverySeconds.value
        : this.recoverySeconds,
    description: description ?? this.description,
  );
  CardioPrescription copyWithCompanion(CardioPrescriptionsCompanion data) {
    return CardioPrescription(
      id: data.id.present ? data.id.value : this.id,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      fromWeek: data.fromWeek.present ? data.fromWeek.value : this.fromWeek,
      toWeek: data.toWeek.present ? data.toWeek.value : this.toWeek,
      modality: data.modality.present ? data.modality.value : this.modality,
      targetMinutes: data.targetMinutes.present
          ? data.targetMinutes.value
          : this.targetMinutes,
      warmupMinutes: data.warmupMinutes.present
          ? data.warmupMinutes.value
          : this.warmupMinutes,
      cooldownMinutes: data.cooldownMinutes.present
          ? data.cooldownMinutes.value
          : this.cooldownMinutes,
      repeats: data.repeats.present ? data.repeats.value : this.repeats,
      workSeconds: data.workSeconds.present
          ? data.workSeconds.value
          : this.workSeconds,
      recoverySeconds: data.recoverySeconds.present
          ? data.recoverySeconds.value
          : this.recoverySeconds,
      description: data.description.present
          ? data.description.value
          : this.description,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardioPrescription(')
          ..write('id: $id, ')
          ..write('templateId: $templateId, ')
          ..write('fromWeek: $fromWeek, ')
          ..write('toWeek: $toWeek, ')
          ..write('modality: $modality, ')
          ..write('targetMinutes: $targetMinutes, ')
          ..write('warmupMinutes: $warmupMinutes, ')
          ..write('cooldownMinutes: $cooldownMinutes, ')
          ..write('repeats: $repeats, ')
          ..write('workSeconds: $workSeconds, ')
          ..write('recoverySeconds: $recoverySeconds, ')
          ..write('description: $description')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    templateId,
    fromWeek,
    toWeek,
    modality,
    targetMinutes,
    warmupMinutes,
    cooldownMinutes,
    repeats,
    workSeconds,
    recoverySeconds,
    description,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardioPrescription &&
          other.id == this.id &&
          other.templateId == this.templateId &&
          other.fromWeek == this.fromWeek &&
          other.toWeek == this.toWeek &&
          other.modality == this.modality &&
          other.targetMinutes == this.targetMinutes &&
          other.warmupMinutes == this.warmupMinutes &&
          other.cooldownMinutes == this.cooldownMinutes &&
          other.repeats == this.repeats &&
          other.workSeconds == this.workSeconds &&
          other.recoverySeconds == this.recoverySeconds &&
          other.description == this.description);
}

class CardioPrescriptionsCompanion extends UpdateCompanion<CardioPrescription> {
  final Value<String> id;
  final Value<String> templateId;
  final Value<int> fromWeek;
  final Value<int> toWeek;
  final Value<CardioModality> modality;
  final Value<int?> targetMinutes;
  final Value<int?> warmupMinutes;
  final Value<int?> cooldownMinutes;
  final Value<int?> repeats;
  final Value<int?> workSeconds;
  final Value<int?> recoverySeconds;
  final Value<String> description;
  final Value<int> rowid;
  const CardioPrescriptionsCompanion({
    this.id = const Value.absent(),
    this.templateId = const Value.absent(),
    this.fromWeek = const Value.absent(),
    this.toWeek = const Value.absent(),
    this.modality = const Value.absent(),
    this.targetMinutes = const Value.absent(),
    this.warmupMinutes = const Value.absent(),
    this.cooldownMinutes = const Value.absent(),
    this.repeats = const Value.absent(),
    this.workSeconds = const Value.absent(),
    this.recoverySeconds = const Value.absent(),
    this.description = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CardioPrescriptionsCompanion.insert({
    this.id = const Value.absent(),
    required String templateId,
    required int fromWeek,
    required int toWeek,
    required CardioModality modality,
    this.targetMinutes = const Value.absent(),
    this.warmupMinutes = const Value.absent(),
    this.cooldownMinutes = const Value.absent(),
    this.repeats = const Value.absent(),
    this.workSeconds = const Value.absent(),
    this.recoverySeconds = const Value.absent(),
    required String description,
    this.rowid = const Value.absent(),
  }) : templateId = Value(templateId),
       fromWeek = Value(fromWeek),
       toWeek = Value(toWeek),
       modality = Value(modality),
       description = Value(description);
  static Insertable<CardioPrescription> custom({
    Expression<String>? id,
    Expression<String>? templateId,
    Expression<int>? fromWeek,
    Expression<int>? toWeek,
    Expression<String>? modality,
    Expression<int>? targetMinutes,
    Expression<int>? warmupMinutes,
    Expression<int>? cooldownMinutes,
    Expression<int>? repeats,
    Expression<int>? workSeconds,
    Expression<int>? recoverySeconds,
    Expression<String>? description,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (templateId != null) 'template_id': templateId,
      if (fromWeek != null) 'from_week': fromWeek,
      if (toWeek != null) 'to_week': toWeek,
      if (modality != null) 'modality': modality,
      if (targetMinutes != null) 'target_minutes': targetMinutes,
      if (warmupMinutes != null) 'warmup_minutes': warmupMinutes,
      if (cooldownMinutes != null) 'cooldown_minutes': cooldownMinutes,
      if (repeats != null) 'repeats': repeats,
      if (workSeconds != null) 'work_seconds': workSeconds,
      if (recoverySeconds != null) 'recovery_seconds': recoverySeconds,
      if (description != null) 'description': description,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CardioPrescriptionsCompanion copyWith({
    Value<String>? id,
    Value<String>? templateId,
    Value<int>? fromWeek,
    Value<int>? toWeek,
    Value<CardioModality>? modality,
    Value<int?>? targetMinutes,
    Value<int?>? warmupMinutes,
    Value<int?>? cooldownMinutes,
    Value<int?>? repeats,
    Value<int?>? workSeconds,
    Value<int?>? recoverySeconds,
    Value<String>? description,
    Value<int>? rowid,
  }) {
    return CardioPrescriptionsCompanion(
      id: id ?? this.id,
      templateId: templateId ?? this.templateId,
      fromWeek: fromWeek ?? this.fromWeek,
      toWeek: toWeek ?? this.toWeek,
      modality: modality ?? this.modality,
      targetMinutes: targetMinutes ?? this.targetMinutes,
      warmupMinutes: warmupMinutes ?? this.warmupMinutes,
      cooldownMinutes: cooldownMinutes ?? this.cooldownMinutes,
      repeats: repeats ?? this.repeats,
      workSeconds: workSeconds ?? this.workSeconds,
      recoverySeconds: recoverySeconds ?? this.recoverySeconds,
      description: description ?? this.description,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (templateId.present) {
      map['template_id'] = Variable<String>(templateId.value);
    }
    if (fromWeek.present) {
      map['from_week'] = Variable<int>(fromWeek.value);
    }
    if (toWeek.present) {
      map['to_week'] = Variable<int>(toWeek.value);
    }
    if (modality.present) {
      map['modality'] = Variable<String>(
        $CardioPrescriptionsTable.$convertermodality.toSql(modality.value),
      );
    }
    if (targetMinutes.present) {
      map['target_minutes'] = Variable<int>(targetMinutes.value);
    }
    if (warmupMinutes.present) {
      map['warmup_minutes'] = Variable<int>(warmupMinutes.value);
    }
    if (cooldownMinutes.present) {
      map['cooldown_minutes'] = Variable<int>(cooldownMinutes.value);
    }
    if (repeats.present) {
      map['repeats'] = Variable<int>(repeats.value);
    }
    if (workSeconds.present) {
      map['work_seconds'] = Variable<int>(workSeconds.value);
    }
    if (recoverySeconds.present) {
      map['recovery_seconds'] = Variable<int>(recoverySeconds.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardioPrescriptionsCompanion(')
          ..write('id: $id, ')
          ..write('templateId: $templateId, ')
          ..write('fromWeek: $fromWeek, ')
          ..write('toWeek: $toWeek, ')
          ..write('modality: $modality, ')
          ..write('targetMinutes: $targetMinutes, ')
          ..write('warmupMinutes: $warmupMinutes, ')
          ..write('cooldownMinutes: $cooldownMinutes, ')
          ..write('repeats: $repeats, ')
          ..write('workSeconds: $workSeconds, ')
          ..write('recoverySeconds: $recoverySeconds, ')
          ..write('description: $description, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ScheduledWorkoutsTable extends ScheduledWorkouts
    with TableInfo<$ScheduledWorkoutsTable, ScheduledWorkout> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScheduledWorkoutsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    requiredDuringInsert: false,
    clientDefault: nowUtc,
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
    requiredDuringInsert: false,
    clientDefault: nowUtc,
  );
  static const VerificationMeta _programIdMeta = const VerificationMeta(
    'programId',
  );
  @override
  late final GeneratedColumn<String> programId = GeneratedColumn<String>(
    'program_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES training_programs (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<String> templateId = GeneratedColumn<String>(
    'template_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_templates (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _cycleMeta = const VerificationMeta('cycle');
  @override
  late final GeneratedColumn<int> cycle = GeneratedColumn<int>(
    'cycle',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekNumberMeta = const VerificationMeta(
    'weekNumber',
  );
  @override
  late final GeneratedColumn<int> weekNumber = GeneratedColumn<int>(
    'week_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameSnapshotMeta = const VerificationMeta(
    'nameSnapshot',
  );
  @override
  late final GeneratedColumn<String> nameSnapshot = GeneratedColumn<String>(
    'name_snapshot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SessionType, String> sessionType =
      GeneratedColumn<String>(
        'session_type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<SessionType>(
        $ScheduledWorkoutsTable.$convertersessionType,
      );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, String> scheduledDate =
      GeneratedColumn<String>(
        'scheduled_date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>(
        $ScheduledWorkoutsTable.$converterscheduledDate,
      );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, String> originalDate =
      GeneratedColumn<String>(
        'original_date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>(
        $ScheduledWorkoutsTable.$converteroriginalDate,
      );
  @override
  late final GeneratedColumnWithTypeConverter<ScheduledStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ScheduledStatus>(
        $ScheduledWorkoutsTable.$converterstatus,
      );
  static const VerificationMeta _rescheduledAtMeta = const VerificationMeta(
    'rescheduledAt',
  );
  @override
  late final GeneratedColumn<DateTime> rescheduledAt =
      GeneratedColumn<DateTime>(
        'rescheduled_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    programId,
    templateId,
    cycle,
    weekNumber,
    nameSnapshot,
    sessionType,
    scheduledDate,
    originalDate,
    status,
    rescheduledAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scheduled_workouts';
  @override
  VerificationContext validateIntegrity(
    Insertable<ScheduledWorkout> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('program_id')) {
      context.handle(
        _programIdMeta,
        programId.isAcceptableOrUnknown(data['program_id']!, _programIdMeta),
      );
    } else if (isInserting) {
      context.missing(_programIdMeta);
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    }
    if (data.containsKey('cycle')) {
      context.handle(
        _cycleMeta,
        cycle.isAcceptableOrUnknown(data['cycle']!, _cycleMeta),
      );
    } else if (isInserting) {
      context.missing(_cycleMeta);
    }
    if (data.containsKey('week_number')) {
      context.handle(
        _weekNumberMeta,
        weekNumber.isAcceptableOrUnknown(data['week_number']!, _weekNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_weekNumberMeta);
    }
    if (data.containsKey('name_snapshot')) {
      context.handle(
        _nameSnapshotMeta,
        nameSnapshot.isAcceptableOrUnknown(
          data['name_snapshot']!,
          _nameSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nameSnapshotMeta);
    }
    if (data.containsKey('rescheduled_at')) {
      context.handle(
        _rescheduledAtMeta,
        rescheduledAt.isAcceptableOrUnknown(
          data['rescheduled_at']!,
          _rescheduledAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ScheduledWorkout map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScheduledWorkout(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      programId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}program_id'],
      )!,
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template_id'],
      ),
      cycle: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cycle'],
      )!,
      weekNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}week_number'],
      )!,
      nameSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_snapshot'],
      )!,
      sessionType: $ScheduledWorkoutsTable.$convertersessionType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}session_type'],
        )!,
      ),
      scheduledDate: $ScheduledWorkoutsTable.$converterscheduledDate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}scheduled_date'],
        )!,
      ),
      originalDate: $ScheduledWorkoutsTable.$converteroriginalDate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}original_date'],
        )!,
      ),
      status: $ScheduledWorkoutsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      rescheduledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}rescheduled_at'],
      ),
    );
  }

  @override
  $ScheduledWorkoutsTable createAlias(String alias) {
    return $ScheduledWorkoutsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SessionType, String, String> $convertersessionType =
      const EnumNameConverter<SessionType>(SessionType.values);
  static TypeConverter<LocalDate, String> $converterscheduledDate =
      const LocalDateConverter();
  static TypeConverter<LocalDate, String> $converteroriginalDate =
      const LocalDateConverter();
  static JsonTypeConverter2<ScheduledStatus, String, String> $converterstatus =
      const EnumNameConverter<ScheduledStatus>(ScheduledStatus.values);
}

class ScheduledWorkout extends DataClass
    implements Insertable<ScheduledWorkout> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String programId;
  final String? templateId;
  final int cycle;
  final int weekNumber;
  final String nameSnapshot;
  final SessionType sessionType;
  final LocalDate scheduledDate;

  /// Date produced by the generator; differs from [scheduledDate] once the
  /// session has been moved.
  final LocalDate originalDate;
  final ScheduledStatus status;
  final DateTime? rescheduledAt;
  const ScheduledWorkout({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.programId,
    this.templateId,
    required this.cycle,
    required this.weekNumber,
    required this.nameSnapshot,
    required this.sessionType,
    required this.scheduledDate,
    required this.originalDate,
    required this.status,
    this.rescheduledAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['program_id'] = Variable<String>(programId);
    if (!nullToAbsent || templateId != null) {
      map['template_id'] = Variable<String>(templateId);
    }
    map['cycle'] = Variable<int>(cycle);
    map['week_number'] = Variable<int>(weekNumber);
    map['name_snapshot'] = Variable<String>(nameSnapshot);
    {
      map['session_type'] = Variable<String>(
        $ScheduledWorkoutsTable.$convertersessionType.toSql(sessionType),
      );
    }
    {
      map['scheduled_date'] = Variable<String>(
        $ScheduledWorkoutsTable.$converterscheduledDate.toSql(scheduledDate),
      );
    }
    {
      map['original_date'] = Variable<String>(
        $ScheduledWorkoutsTable.$converteroriginalDate.toSql(originalDate),
      );
    }
    {
      map['status'] = Variable<String>(
        $ScheduledWorkoutsTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || rescheduledAt != null) {
      map['rescheduled_at'] = Variable<DateTime>(rescheduledAt);
    }
    return map;
  }

  ScheduledWorkoutsCompanion toCompanion(bool nullToAbsent) {
    return ScheduledWorkoutsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      programId: Value(programId),
      templateId: templateId == null && nullToAbsent
          ? const Value.absent()
          : Value(templateId),
      cycle: Value(cycle),
      weekNumber: Value(weekNumber),
      nameSnapshot: Value(nameSnapshot),
      sessionType: Value(sessionType),
      scheduledDate: Value(scheduledDate),
      originalDate: Value(originalDate),
      status: Value(status),
      rescheduledAt: rescheduledAt == null && nullToAbsent
          ? const Value.absent()
          : Value(rescheduledAt),
    );
  }

  factory ScheduledWorkout.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScheduledWorkout(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      programId: serializer.fromJson<String>(json['programId']),
      templateId: serializer.fromJson<String?>(json['templateId']),
      cycle: serializer.fromJson<int>(json['cycle']),
      weekNumber: serializer.fromJson<int>(json['weekNumber']),
      nameSnapshot: serializer.fromJson<String>(json['nameSnapshot']),
      sessionType: $ScheduledWorkoutsTable.$convertersessionType.fromJson(
        serializer.fromJson<String>(json['sessionType']),
      ),
      scheduledDate: serializer.fromJson<LocalDate>(json['scheduledDate']),
      originalDate: serializer.fromJson<LocalDate>(json['originalDate']),
      status: $ScheduledWorkoutsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      rescheduledAt: serializer.fromJson<DateTime?>(json['rescheduledAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'programId': serializer.toJson<String>(programId),
      'templateId': serializer.toJson<String?>(templateId),
      'cycle': serializer.toJson<int>(cycle),
      'weekNumber': serializer.toJson<int>(weekNumber),
      'nameSnapshot': serializer.toJson<String>(nameSnapshot),
      'sessionType': serializer.toJson<String>(
        $ScheduledWorkoutsTable.$convertersessionType.toJson(sessionType),
      ),
      'scheduledDate': serializer.toJson<LocalDate>(scheduledDate),
      'originalDate': serializer.toJson<LocalDate>(originalDate),
      'status': serializer.toJson<String>(
        $ScheduledWorkoutsTable.$converterstatus.toJson(status),
      ),
      'rescheduledAt': serializer.toJson<DateTime?>(rescheduledAt),
    };
  }

  ScheduledWorkout copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? programId,
    Value<String?> templateId = const Value.absent(),
    int? cycle,
    int? weekNumber,
    String? nameSnapshot,
    SessionType? sessionType,
    LocalDate? scheduledDate,
    LocalDate? originalDate,
    ScheduledStatus? status,
    Value<DateTime?> rescheduledAt = const Value.absent(),
  }) => ScheduledWorkout(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    programId: programId ?? this.programId,
    templateId: templateId.present ? templateId.value : this.templateId,
    cycle: cycle ?? this.cycle,
    weekNumber: weekNumber ?? this.weekNumber,
    nameSnapshot: nameSnapshot ?? this.nameSnapshot,
    sessionType: sessionType ?? this.sessionType,
    scheduledDate: scheduledDate ?? this.scheduledDate,
    originalDate: originalDate ?? this.originalDate,
    status: status ?? this.status,
    rescheduledAt: rescheduledAt.present
        ? rescheduledAt.value
        : this.rescheduledAt,
  );
  ScheduledWorkout copyWithCompanion(ScheduledWorkoutsCompanion data) {
    return ScheduledWorkout(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      programId: data.programId.present ? data.programId.value : this.programId,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      cycle: data.cycle.present ? data.cycle.value : this.cycle,
      weekNumber: data.weekNumber.present
          ? data.weekNumber.value
          : this.weekNumber,
      nameSnapshot: data.nameSnapshot.present
          ? data.nameSnapshot.value
          : this.nameSnapshot,
      sessionType: data.sessionType.present
          ? data.sessionType.value
          : this.sessionType,
      scheduledDate: data.scheduledDate.present
          ? data.scheduledDate.value
          : this.scheduledDate,
      originalDate: data.originalDate.present
          ? data.originalDate.value
          : this.originalDate,
      status: data.status.present ? data.status.value : this.status,
      rescheduledAt: data.rescheduledAt.present
          ? data.rescheduledAt.value
          : this.rescheduledAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScheduledWorkout(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('programId: $programId, ')
          ..write('templateId: $templateId, ')
          ..write('cycle: $cycle, ')
          ..write('weekNumber: $weekNumber, ')
          ..write('nameSnapshot: $nameSnapshot, ')
          ..write('sessionType: $sessionType, ')
          ..write('scheduledDate: $scheduledDate, ')
          ..write('originalDate: $originalDate, ')
          ..write('status: $status, ')
          ..write('rescheduledAt: $rescheduledAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    programId,
    templateId,
    cycle,
    weekNumber,
    nameSnapshot,
    sessionType,
    scheduledDate,
    originalDate,
    status,
    rescheduledAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScheduledWorkout &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.programId == this.programId &&
          other.templateId == this.templateId &&
          other.cycle == this.cycle &&
          other.weekNumber == this.weekNumber &&
          other.nameSnapshot == this.nameSnapshot &&
          other.sessionType == this.sessionType &&
          other.scheduledDate == this.scheduledDate &&
          other.originalDate == this.originalDate &&
          other.status == this.status &&
          other.rescheduledAt == this.rescheduledAt);
}

class ScheduledWorkoutsCompanion extends UpdateCompanion<ScheduledWorkout> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> programId;
  final Value<String?> templateId;
  final Value<int> cycle;
  final Value<int> weekNumber;
  final Value<String> nameSnapshot;
  final Value<SessionType> sessionType;
  final Value<LocalDate> scheduledDate;
  final Value<LocalDate> originalDate;
  final Value<ScheduledStatus> status;
  final Value<DateTime?> rescheduledAt;
  final Value<int> rowid;
  const ScheduledWorkoutsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.programId = const Value.absent(),
    this.templateId = const Value.absent(),
    this.cycle = const Value.absent(),
    this.weekNumber = const Value.absent(),
    this.nameSnapshot = const Value.absent(),
    this.sessionType = const Value.absent(),
    this.scheduledDate = const Value.absent(),
    this.originalDate = const Value.absent(),
    this.status = const Value.absent(),
    this.rescheduledAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ScheduledWorkoutsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String programId,
    this.templateId = const Value.absent(),
    required int cycle,
    required int weekNumber,
    required String nameSnapshot,
    required SessionType sessionType,
    required LocalDate scheduledDate,
    required LocalDate originalDate,
    required ScheduledStatus status,
    this.rescheduledAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : programId = Value(programId),
       cycle = Value(cycle),
       weekNumber = Value(weekNumber),
       nameSnapshot = Value(nameSnapshot),
       sessionType = Value(sessionType),
       scheduledDate = Value(scheduledDate),
       originalDate = Value(originalDate),
       status = Value(status);
  static Insertable<ScheduledWorkout> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? programId,
    Expression<String>? templateId,
    Expression<int>? cycle,
    Expression<int>? weekNumber,
    Expression<String>? nameSnapshot,
    Expression<String>? sessionType,
    Expression<String>? scheduledDate,
    Expression<String>? originalDate,
    Expression<String>? status,
    Expression<DateTime>? rescheduledAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (programId != null) 'program_id': programId,
      if (templateId != null) 'template_id': templateId,
      if (cycle != null) 'cycle': cycle,
      if (weekNumber != null) 'week_number': weekNumber,
      if (nameSnapshot != null) 'name_snapshot': nameSnapshot,
      if (sessionType != null) 'session_type': sessionType,
      if (scheduledDate != null) 'scheduled_date': scheduledDate,
      if (originalDate != null) 'original_date': originalDate,
      if (status != null) 'status': status,
      if (rescheduledAt != null) 'rescheduled_at': rescheduledAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ScheduledWorkoutsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? programId,
    Value<String?>? templateId,
    Value<int>? cycle,
    Value<int>? weekNumber,
    Value<String>? nameSnapshot,
    Value<SessionType>? sessionType,
    Value<LocalDate>? scheduledDate,
    Value<LocalDate>? originalDate,
    Value<ScheduledStatus>? status,
    Value<DateTime?>? rescheduledAt,
    Value<int>? rowid,
  }) {
    return ScheduledWorkoutsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      programId: programId ?? this.programId,
      templateId: templateId ?? this.templateId,
      cycle: cycle ?? this.cycle,
      weekNumber: weekNumber ?? this.weekNumber,
      nameSnapshot: nameSnapshot ?? this.nameSnapshot,
      sessionType: sessionType ?? this.sessionType,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      originalDate: originalDate ?? this.originalDate,
      status: status ?? this.status,
      rescheduledAt: rescheduledAt ?? this.rescheduledAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (programId.present) {
      map['program_id'] = Variable<String>(programId.value);
    }
    if (templateId.present) {
      map['template_id'] = Variable<String>(templateId.value);
    }
    if (cycle.present) {
      map['cycle'] = Variable<int>(cycle.value);
    }
    if (weekNumber.present) {
      map['week_number'] = Variable<int>(weekNumber.value);
    }
    if (nameSnapshot.present) {
      map['name_snapshot'] = Variable<String>(nameSnapshot.value);
    }
    if (sessionType.present) {
      map['session_type'] = Variable<String>(
        $ScheduledWorkoutsTable.$convertersessionType.toSql(sessionType.value),
      );
    }
    if (scheduledDate.present) {
      map['scheduled_date'] = Variable<String>(
        $ScheduledWorkoutsTable.$converterscheduledDate.toSql(
          scheduledDate.value,
        ),
      );
    }
    if (originalDate.present) {
      map['original_date'] = Variable<String>(
        $ScheduledWorkoutsTable.$converteroriginalDate.toSql(
          originalDate.value,
        ),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $ScheduledWorkoutsTable.$converterstatus.toSql(status.value),
      );
    }
    if (rescheduledAt.present) {
      map['rescheduled_at'] = Variable<DateTime>(rescheduledAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScheduledWorkoutsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('programId: $programId, ')
          ..write('templateId: $templateId, ')
          ..write('cycle: $cycle, ')
          ..write('weekNumber: $weekNumber, ')
          ..write('nameSnapshot: $nameSnapshot, ')
          ..write('sessionType: $sessionType, ')
          ..write('scheduledDate: $scheduledDate, ')
          ..write('originalDate: $originalDate, ')
          ..write('status: $status, ')
          ..write('rescheduledAt: $rescheduledAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutSessionsTable extends WorkoutSessions
    with TableInfo<$WorkoutSessionsTable, WorkoutSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    requiredDuringInsert: false,
    clientDefault: nowUtc,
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
    requiredDuringInsert: false,
    clientDefault: nowUtc,
  );
  static const VerificationMeta _editedAtMeta = const VerificationMeta(
    'editedAt',
  );
  @override
  late final GeneratedColumn<DateTime> editedAt = GeneratedColumn<DateTime>(
    'edited_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _athleteIdMeta = const VerificationMeta(
    'athleteId',
  );
  @override
  late final GeneratedColumn<String> athleteId = GeneratedColumn<String>(
    'athlete_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES athletes (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _scheduledWorkoutIdMeta =
      const VerificationMeta('scheduledWorkoutId');
  @override
  late final GeneratedColumn<String> scheduledWorkoutId =
      GeneratedColumn<String>(
        'scheduled_workout_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES scheduled_workouts (id) ON DELETE SET NULL',
        ),
      );
  static const VerificationMeta _programIdMeta = const VerificationMeta(
    'programId',
  );
  @override
  late final GeneratedColumn<String> programId = GeneratedColumn<String>(
    'program_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES training_programs (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _nameSnapshotMeta = const VerificationMeta(
    'nameSnapshot',
  );
  @override
  late final GeneratedColumn<String> nameSnapshot = GeneratedColumn<String>(
    'name_snapshot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SessionType, String> sessionType =
      GeneratedColumn<String>(
        'session_type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<SessionType>($WorkoutSessionsTable.$convertersessionType);
  static const VerificationMeta _weekNumberMeta = const VerificationMeta(
    'weekNumber',
  );
  @override
  late final GeneratedColumn<int> weekNumber = GeneratedColumn<int>(
    'week_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, String> performedOn =
      GeneratedColumn<String>(
        'performed_on',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>($WorkoutSessionsTable.$converterperformedOn);
  @override
  late final GeneratedColumnWithTypeConverter<WorkoutSessionStatus, String>
  status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<WorkoutSessionStatus>($WorkoutSessionsTable.$converterstatus);
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pausedAtMeta = const VerificationMeta(
    'pausedAt',
  );
  @override
  late final GeneratedColumn<DateTime> pausedAt = GeneratedColumn<DateTime>(
    'paused_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pausedTotalSecondsMeta =
      const VerificationMeta('pausedTotalSeconds');
  @override
  late final GeneratedColumn<int> pausedTotalSeconds = GeneratedColumn<int>(
    'paused_total_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _restEndsAtMeta = const VerificationMeta(
    'restEndsAt',
  );
  @override
  late final GeneratedColumn<DateTime> restEndsAt = GeneratedColumn<DateTime>(
    'rest_ends_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _restPausedRemainingSecondsMeta =
      const VerificationMeta('restPausedRemainingSeconds');
  @override
  late final GeneratedColumn<int> restPausedRemainingSeconds =
      GeneratedColumn<int>(
        'rest_paused_remaining_seconds',
        aliasedName,
        true,
        type: DriftSqlType.int,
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
    id,
    createdAt,
    updatedAt,
    editedAt,
    athleteId,
    scheduledWorkoutId,
    programId,
    nameSnapshot,
    sessionType,
    weekNumber,
    performedOn,
    status,
    startedAt,
    endedAt,
    pausedAt,
    pausedTotalSeconds,
    restEndsAt,
    restPausedRemainingSeconds,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('edited_at')) {
      context.handle(
        _editedAtMeta,
        editedAt.isAcceptableOrUnknown(data['edited_at']!, _editedAtMeta),
      );
    }
    if (data.containsKey('athlete_id')) {
      context.handle(
        _athleteIdMeta,
        athleteId.isAcceptableOrUnknown(data['athlete_id']!, _athleteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_athleteIdMeta);
    }
    if (data.containsKey('scheduled_workout_id')) {
      context.handle(
        _scheduledWorkoutIdMeta,
        scheduledWorkoutId.isAcceptableOrUnknown(
          data['scheduled_workout_id']!,
          _scheduledWorkoutIdMeta,
        ),
      );
    }
    if (data.containsKey('program_id')) {
      context.handle(
        _programIdMeta,
        programId.isAcceptableOrUnknown(data['program_id']!, _programIdMeta),
      );
    }
    if (data.containsKey('name_snapshot')) {
      context.handle(
        _nameSnapshotMeta,
        nameSnapshot.isAcceptableOrUnknown(
          data['name_snapshot']!,
          _nameSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nameSnapshotMeta);
    }
    if (data.containsKey('week_number')) {
      context.handle(
        _weekNumberMeta,
        weekNumber.isAcceptableOrUnknown(data['week_number']!, _weekNumberMeta),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    if (data.containsKey('paused_at')) {
      context.handle(
        _pausedAtMeta,
        pausedAt.isAcceptableOrUnknown(data['paused_at']!, _pausedAtMeta),
      );
    }
    if (data.containsKey('paused_total_seconds')) {
      context.handle(
        _pausedTotalSecondsMeta,
        pausedTotalSeconds.isAcceptableOrUnknown(
          data['paused_total_seconds']!,
          _pausedTotalSecondsMeta,
        ),
      );
    }
    if (data.containsKey('rest_ends_at')) {
      context.handle(
        _restEndsAtMeta,
        restEndsAt.isAcceptableOrUnknown(
          data['rest_ends_at']!,
          _restEndsAtMeta,
        ),
      );
    }
    if (data.containsKey('rest_paused_remaining_seconds')) {
      context.handle(
        _restPausedRemainingSecondsMeta,
        restPausedRemainingSeconds.isAcceptableOrUnknown(
          data['rest_paused_remaining_seconds']!,
          _restPausedRemainingSecondsMeta,
        ),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      editedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}edited_at'],
      ),
      athleteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}athlete_id'],
      )!,
      scheduledWorkoutId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scheduled_workout_id'],
      ),
      programId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}program_id'],
      ),
      nameSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_snapshot'],
      )!,
      sessionType: $WorkoutSessionsTable.$convertersessionType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}session_type'],
        )!,
      ),
      weekNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}week_number'],
      ),
      performedOn: $WorkoutSessionsTable.$converterperformedOn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}performed_on'],
        )!,
      ),
      status: $WorkoutSessionsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      ),
      pausedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}paused_at'],
      ),
      pausedTotalSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paused_total_seconds'],
      )!,
      restEndsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}rest_ends_at'],
      ),
      restPausedRemainingSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_paused_remaining_seconds'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $WorkoutSessionsTable createAlias(String alias) {
    return $WorkoutSessionsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SessionType, String, String> $convertersessionType =
      const EnumNameConverter<SessionType>(SessionType.values);
  static TypeConverter<LocalDate, String> $converterperformedOn =
      const LocalDateConverter();
  static JsonTypeConverter2<WorkoutSessionStatus, String, String>
  $converterstatus = const EnumNameConverter<WorkoutSessionStatus>(
    WorkoutSessionStatus.values,
  );
}

class WorkoutSession extends DataClass implements Insertable<WorkoutSession> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? editedAt;
  final String athleteId;
  final String? scheduledWorkoutId;
  final String? programId;
  final String nameSnapshot;
  final SessionType sessionType;
  final int? weekNumber;
  final LocalDate performedOn;
  final WorkoutSessionStatus status;
  final DateTime startedAt;
  final DateTime? endedAt;

  /// Set while paused; elapsed time excludes paused intervals.
  final DateTime? pausedAt;
  final int pausedTotalSeconds;

  /// Persisted rest timer: the end instant is the source of truth, so the
  /// remaining time can be recomputed after the app is killed.
  final DateTime? restEndsAt;
  final int? restPausedRemainingSeconds;
  final String? notes;
  const WorkoutSession({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.editedAt,
    required this.athleteId,
    this.scheduledWorkoutId,
    this.programId,
    required this.nameSnapshot,
    required this.sessionType,
    this.weekNumber,
    required this.performedOn,
    required this.status,
    required this.startedAt,
    this.endedAt,
    this.pausedAt,
    required this.pausedTotalSeconds,
    this.restEndsAt,
    this.restPausedRemainingSeconds,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || editedAt != null) {
      map['edited_at'] = Variable<DateTime>(editedAt);
    }
    map['athlete_id'] = Variable<String>(athleteId);
    if (!nullToAbsent || scheduledWorkoutId != null) {
      map['scheduled_workout_id'] = Variable<String>(scheduledWorkoutId);
    }
    if (!nullToAbsent || programId != null) {
      map['program_id'] = Variable<String>(programId);
    }
    map['name_snapshot'] = Variable<String>(nameSnapshot);
    {
      map['session_type'] = Variable<String>(
        $WorkoutSessionsTable.$convertersessionType.toSql(sessionType),
      );
    }
    if (!nullToAbsent || weekNumber != null) {
      map['week_number'] = Variable<int>(weekNumber);
    }
    {
      map['performed_on'] = Variable<String>(
        $WorkoutSessionsTable.$converterperformedOn.toSql(performedOn),
      );
    }
    {
      map['status'] = Variable<String>(
        $WorkoutSessionsTable.$converterstatus.toSql(status),
      );
    }
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    if (!nullToAbsent || pausedAt != null) {
      map['paused_at'] = Variable<DateTime>(pausedAt);
    }
    map['paused_total_seconds'] = Variable<int>(pausedTotalSeconds);
    if (!nullToAbsent || restEndsAt != null) {
      map['rest_ends_at'] = Variable<DateTime>(restEndsAt);
    }
    if (!nullToAbsent || restPausedRemainingSeconds != null) {
      map['rest_paused_remaining_seconds'] = Variable<int>(
        restPausedRemainingSeconds,
      );
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  WorkoutSessionsCompanion toCompanion(bool nullToAbsent) {
    return WorkoutSessionsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      editedAt: editedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(editedAt),
      athleteId: Value(athleteId),
      scheduledWorkoutId: scheduledWorkoutId == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduledWorkoutId),
      programId: programId == null && nullToAbsent
          ? const Value.absent()
          : Value(programId),
      nameSnapshot: Value(nameSnapshot),
      sessionType: Value(sessionType),
      weekNumber: weekNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(weekNumber),
      performedOn: Value(performedOn),
      status: Value(status),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      pausedAt: pausedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(pausedAt),
      pausedTotalSeconds: Value(pausedTotalSeconds),
      restEndsAt: restEndsAt == null && nullToAbsent
          ? const Value.absent()
          : Value(restEndsAt),
      restPausedRemainingSeconds:
          restPausedRemainingSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(restPausedRemainingSeconds),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory WorkoutSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutSession(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      editedAt: serializer.fromJson<DateTime?>(json['editedAt']),
      athleteId: serializer.fromJson<String>(json['athleteId']),
      scheduledWorkoutId: serializer.fromJson<String?>(
        json['scheduledWorkoutId'],
      ),
      programId: serializer.fromJson<String?>(json['programId']),
      nameSnapshot: serializer.fromJson<String>(json['nameSnapshot']),
      sessionType: $WorkoutSessionsTable.$convertersessionType.fromJson(
        serializer.fromJson<String>(json['sessionType']),
      ),
      weekNumber: serializer.fromJson<int?>(json['weekNumber']),
      performedOn: serializer.fromJson<LocalDate>(json['performedOn']),
      status: $WorkoutSessionsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
      pausedAt: serializer.fromJson<DateTime?>(json['pausedAt']),
      pausedTotalSeconds: serializer.fromJson<int>(json['pausedTotalSeconds']),
      restEndsAt: serializer.fromJson<DateTime?>(json['restEndsAt']),
      restPausedRemainingSeconds: serializer.fromJson<int?>(
        json['restPausedRemainingSeconds'],
      ),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'editedAt': serializer.toJson<DateTime?>(editedAt),
      'athleteId': serializer.toJson<String>(athleteId),
      'scheduledWorkoutId': serializer.toJson<String?>(scheduledWorkoutId),
      'programId': serializer.toJson<String?>(programId),
      'nameSnapshot': serializer.toJson<String>(nameSnapshot),
      'sessionType': serializer.toJson<String>(
        $WorkoutSessionsTable.$convertersessionType.toJson(sessionType),
      ),
      'weekNumber': serializer.toJson<int?>(weekNumber),
      'performedOn': serializer.toJson<LocalDate>(performedOn),
      'status': serializer.toJson<String>(
        $WorkoutSessionsTable.$converterstatus.toJson(status),
      ),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
      'pausedAt': serializer.toJson<DateTime?>(pausedAt),
      'pausedTotalSeconds': serializer.toJson<int>(pausedTotalSeconds),
      'restEndsAt': serializer.toJson<DateTime?>(restEndsAt),
      'restPausedRemainingSeconds': serializer.toJson<int?>(
        restPausedRemainingSeconds,
      ),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  WorkoutSession copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> editedAt = const Value.absent(),
    String? athleteId,
    Value<String?> scheduledWorkoutId = const Value.absent(),
    Value<String?> programId = const Value.absent(),
    String? nameSnapshot,
    SessionType? sessionType,
    Value<int?> weekNumber = const Value.absent(),
    LocalDate? performedOn,
    WorkoutSessionStatus? status,
    DateTime? startedAt,
    Value<DateTime?> endedAt = const Value.absent(),
    Value<DateTime?> pausedAt = const Value.absent(),
    int? pausedTotalSeconds,
    Value<DateTime?> restEndsAt = const Value.absent(),
    Value<int?> restPausedRemainingSeconds = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => WorkoutSession(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    editedAt: editedAt.present ? editedAt.value : this.editedAt,
    athleteId: athleteId ?? this.athleteId,
    scheduledWorkoutId: scheduledWorkoutId.present
        ? scheduledWorkoutId.value
        : this.scheduledWorkoutId,
    programId: programId.present ? programId.value : this.programId,
    nameSnapshot: nameSnapshot ?? this.nameSnapshot,
    sessionType: sessionType ?? this.sessionType,
    weekNumber: weekNumber.present ? weekNumber.value : this.weekNumber,
    performedOn: performedOn ?? this.performedOn,
    status: status ?? this.status,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    pausedAt: pausedAt.present ? pausedAt.value : this.pausedAt,
    pausedTotalSeconds: pausedTotalSeconds ?? this.pausedTotalSeconds,
    restEndsAt: restEndsAt.present ? restEndsAt.value : this.restEndsAt,
    restPausedRemainingSeconds: restPausedRemainingSeconds.present
        ? restPausedRemainingSeconds.value
        : this.restPausedRemainingSeconds,
    notes: notes.present ? notes.value : this.notes,
  );
  WorkoutSession copyWithCompanion(WorkoutSessionsCompanion data) {
    return WorkoutSession(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      athleteId: data.athleteId.present ? data.athleteId.value : this.athleteId,
      scheduledWorkoutId: data.scheduledWorkoutId.present
          ? data.scheduledWorkoutId.value
          : this.scheduledWorkoutId,
      programId: data.programId.present ? data.programId.value : this.programId,
      nameSnapshot: data.nameSnapshot.present
          ? data.nameSnapshot.value
          : this.nameSnapshot,
      sessionType: data.sessionType.present
          ? data.sessionType.value
          : this.sessionType,
      weekNumber: data.weekNumber.present
          ? data.weekNumber.value
          : this.weekNumber,
      performedOn: data.performedOn.present
          ? data.performedOn.value
          : this.performedOn,
      status: data.status.present ? data.status.value : this.status,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      pausedAt: data.pausedAt.present ? data.pausedAt.value : this.pausedAt,
      pausedTotalSeconds: data.pausedTotalSeconds.present
          ? data.pausedTotalSeconds.value
          : this.pausedTotalSeconds,
      restEndsAt: data.restEndsAt.present
          ? data.restEndsAt.value
          : this.restEndsAt,
      restPausedRemainingSeconds: data.restPausedRemainingSeconds.present
          ? data.restPausedRemainingSeconds.value
          : this.restPausedRemainingSeconds,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSession(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('editedAt: $editedAt, ')
          ..write('athleteId: $athleteId, ')
          ..write('scheduledWorkoutId: $scheduledWorkoutId, ')
          ..write('programId: $programId, ')
          ..write('nameSnapshot: $nameSnapshot, ')
          ..write('sessionType: $sessionType, ')
          ..write('weekNumber: $weekNumber, ')
          ..write('performedOn: $performedOn, ')
          ..write('status: $status, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('pausedAt: $pausedAt, ')
          ..write('pausedTotalSeconds: $pausedTotalSeconds, ')
          ..write('restEndsAt: $restEndsAt, ')
          ..write('restPausedRemainingSeconds: $restPausedRemainingSeconds, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    editedAt,
    athleteId,
    scheduledWorkoutId,
    programId,
    nameSnapshot,
    sessionType,
    weekNumber,
    performedOn,
    status,
    startedAt,
    endedAt,
    pausedAt,
    pausedTotalSeconds,
    restEndsAt,
    restPausedRemainingSeconds,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutSession &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.editedAt == this.editedAt &&
          other.athleteId == this.athleteId &&
          other.scheduledWorkoutId == this.scheduledWorkoutId &&
          other.programId == this.programId &&
          other.nameSnapshot == this.nameSnapshot &&
          other.sessionType == this.sessionType &&
          other.weekNumber == this.weekNumber &&
          other.performedOn == this.performedOn &&
          other.status == this.status &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.pausedAt == this.pausedAt &&
          other.pausedTotalSeconds == this.pausedTotalSeconds &&
          other.restEndsAt == this.restEndsAt &&
          other.restPausedRemainingSeconds == this.restPausedRemainingSeconds &&
          other.notes == this.notes);
}

class WorkoutSessionsCompanion extends UpdateCompanion<WorkoutSession> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> editedAt;
  final Value<String> athleteId;
  final Value<String?> scheduledWorkoutId;
  final Value<String?> programId;
  final Value<String> nameSnapshot;
  final Value<SessionType> sessionType;
  final Value<int?> weekNumber;
  final Value<LocalDate> performedOn;
  final Value<WorkoutSessionStatus> status;
  final Value<DateTime> startedAt;
  final Value<DateTime?> endedAt;
  final Value<DateTime?> pausedAt;
  final Value<int> pausedTotalSeconds;
  final Value<DateTime?> restEndsAt;
  final Value<int?> restPausedRemainingSeconds;
  final Value<String?> notes;
  final Value<int> rowid;
  const WorkoutSessionsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.athleteId = const Value.absent(),
    this.scheduledWorkoutId = const Value.absent(),
    this.programId = const Value.absent(),
    this.nameSnapshot = const Value.absent(),
    this.sessionType = const Value.absent(),
    this.weekNumber = const Value.absent(),
    this.performedOn = const Value.absent(),
    this.status = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.pausedAt = const Value.absent(),
    this.pausedTotalSeconds = const Value.absent(),
    this.restEndsAt = const Value.absent(),
    this.restPausedRemainingSeconds = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutSessionsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.editedAt = const Value.absent(),
    required String athleteId,
    this.scheduledWorkoutId = const Value.absent(),
    this.programId = const Value.absent(),
    required String nameSnapshot,
    required SessionType sessionType,
    this.weekNumber = const Value.absent(),
    required LocalDate performedOn,
    required WorkoutSessionStatus status,
    required DateTime startedAt,
    this.endedAt = const Value.absent(),
    this.pausedAt = const Value.absent(),
    this.pausedTotalSeconds = const Value.absent(),
    this.restEndsAt = const Value.absent(),
    this.restPausedRemainingSeconds = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : athleteId = Value(athleteId),
       nameSnapshot = Value(nameSnapshot),
       sessionType = Value(sessionType),
       performedOn = Value(performedOn),
       status = Value(status),
       startedAt = Value(startedAt);
  static Insertable<WorkoutSession> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? editedAt,
    Expression<String>? athleteId,
    Expression<String>? scheduledWorkoutId,
    Expression<String>? programId,
    Expression<String>? nameSnapshot,
    Expression<String>? sessionType,
    Expression<int>? weekNumber,
    Expression<String>? performedOn,
    Expression<String>? status,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<DateTime>? pausedAt,
    Expression<int>? pausedTotalSeconds,
    Expression<DateTime>? restEndsAt,
    Expression<int>? restPausedRemainingSeconds,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (editedAt != null) 'edited_at': editedAt,
      if (athleteId != null) 'athlete_id': athleteId,
      if (scheduledWorkoutId != null)
        'scheduled_workout_id': scheduledWorkoutId,
      if (programId != null) 'program_id': programId,
      if (nameSnapshot != null) 'name_snapshot': nameSnapshot,
      if (sessionType != null) 'session_type': sessionType,
      if (weekNumber != null) 'week_number': weekNumber,
      if (performedOn != null) 'performed_on': performedOn,
      if (status != null) 'status': status,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (pausedAt != null) 'paused_at': pausedAt,
      if (pausedTotalSeconds != null)
        'paused_total_seconds': pausedTotalSeconds,
      if (restEndsAt != null) 'rest_ends_at': restEndsAt,
      if (restPausedRemainingSeconds != null)
        'rest_paused_remaining_seconds': restPausedRemainingSeconds,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutSessionsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? editedAt,
    Value<String>? athleteId,
    Value<String?>? scheduledWorkoutId,
    Value<String?>? programId,
    Value<String>? nameSnapshot,
    Value<SessionType>? sessionType,
    Value<int?>? weekNumber,
    Value<LocalDate>? performedOn,
    Value<WorkoutSessionStatus>? status,
    Value<DateTime>? startedAt,
    Value<DateTime?>? endedAt,
    Value<DateTime?>? pausedAt,
    Value<int>? pausedTotalSeconds,
    Value<DateTime?>? restEndsAt,
    Value<int?>? restPausedRemainingSeconds,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return WorkoutSessionsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      editedAt: editedAt ?? this.editedAt,
      athleteId: athleteId ?? this.athleteId,
      scheduledWorkoutId: scheduledWorkoutId ?? this.scheduledWorkoutId,
      programId: programId ?? this.programId,
      nameSnapshot: nameSnapshot ?? this.nameSnapshot,
      sessionType: sessionType ?? this.sessionType,
      weekNumber: weekNumber ?? this.weekNumber,
      performedOn: performedOn ?? this.performedOn,
      status: status ?? this.status,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      pausedAt: pausedAt ?? this.pausedAt,
      pausedTotalSeconds: pausedTotalSeconds ?? this.pausedTotalSeconds,
      restEndsAt: restEndsAt ?? this.restEndsAt,
      restPausedRemainingSeconds:
          restPausedRemainingSeconds ?? this.restPausedRemainingSeconds,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (editedAt.present) {
      map['edited_at'] = Variable<DateTime>(editedAt.value);
    }
    if (athleteId.present) {
      map['athlete_id'] = Variable<String>(athleteId.value);
    }
    if (scheduledWorkoutId.present) {
      map['scheduled_workout_id'] = Variable<String>(scheduledWorkoutId.value);
    }
    if (programId.present) {
      map['program_id'] = Variable<String>(programId.value);
    }
    if (nameSnapshot.present) {
      map['name_snapshot'] = Variable<String>(nameSnapshot.value);
    }
    if (sessionType.present) {
      map['session_type'] = Variable<String>(
        $WorkoutSessionsTable.$convertersessionType.toSql(sessionType.value),
      );
    }
    if (weekNumber.present) {
      map['week_number'] = Variable<int>(weekNumber.value);
    }
    if (performedOn.present) {
      map['performed_on'] = Variable<String>(
        $WorkoutSessionsTable.$converterperformedOn.toSql(performedOn.value),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $WorkoutSessionsTable.$converterstatus.toSql(status.value),
      );
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (pausedAt.present) {
      map['paused_at'] = Variable<DateTime>(pausedAt.value);
    }
    if (pausedTotalSeconds.present) {
      map['paused_total_seconds'] = Variable<int>(pausedTotalSeconds.value);
    }
    if (restEndsAt.present) {
      map['rest_ends_at'] = Variable<DateTime>(restEndsAt.value);
    }
    if (restPausedRemainingSeconds.present) {
      map['rest_paused_remaining_seconds'] = Variable<int>(
        restPausedRemainingSeconds.value,
      );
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
    return (StringBuffer('WorkoutSessionsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('editedAt: $editedAt, ')
          ..write('athleteId: $athleteId, ')
          ..write('scheduledWorkoutId: $scheduledWorkoutId, ')
          ..write('programId: $programId, ')
          ..write('nameSnapshot: $nameSnapshot, ')
          ..write('sessionType: $sessionType, ')
          ..write('weekNumber: $weekNumber, ')
          ..write('performedOn: $performedOn, ')
          ..write('status: $status, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('pausedAt: $pausedAt, ')
          ..write('pausedTotalSeconds: $pausedTotalSeconds, ')
          ..write('restEndsAt: $restEndsAt, ')
          ..write('restPausedRemainingSeconds: $restPausedRemainingSeconds, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutSessionExercisesTable extends WorkoutSessionExercises
    with TableInfo<$WorkoutSessionExercisesTable, WorkoutSessionExercise> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutSessionExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    requiredDuringInsert: false,
    clientDefault: nowUtc,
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
    requiredDuringInsert: false,
    clientDefault: nowUtc,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exercises (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _substitutedExerciseIdMeta =
      const VerificationMeta('substitutedExerciseId');
  @override
  late final GeneratedColumn<String> substitutedExerciseId =
      GeneratedColumn<String>(
        'substituted_exercise_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES exercises (id) ON DELETE RESTRICT',
        ),
      );
  static const VerificationMeta _nameSnapshotMeta = const VerificationMeta(
    'nameSnapshot',
  );
  @override
  late final GeneratedColumn<String> nameSnapshot = GeneratedColumn<String>(
    'name_snapshot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<LoadType, String> loadType =
      GeneratedColumn<String>(
        'load_type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LoadType>(
        $WorkoutSessionExercisesTable.$converterloadType,
      );
  static const VerificationMeta _isUnilateralMeta = const VerificationMeta(
    'isUnilateral',
  );
  @override
  late final GeneratedColumn<bool> isUnilateral = GeneratedColumn<bool>(
    'is_unilateral',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_unilateral" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<PrescriptionRole?, String> role =
      GeneratedColumn<String>(
        'role',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<PrescriptionRole?>(
        $WorkoutSessionExercisesTable.$converterrolen,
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetSetsMeta = const VerificationMeta(
    'targetSets',
  );
  @override
  late final GeneratedColumn<int> targetSets = GeneratedColumn<int>(
    'target_sets',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetRepsMinMeta = const VerificationMeta(
    'targetRepsMin',
  );
  @override
  late final GeneratedColumn<int> targetRepsMin = GeneratedColumn<int>(
    'target_reps_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetRepsMaxMeta = const VerificationMeta(
    'targetRepsMax',
  );
  @override
  late final GeneratedColumn<int> targetRepsMax = GeneratedColumn<int>(
    'target_reps_max',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetRirMinMeta = const VerificationMeta(
    'targetRirMin',
  );
  @override
  late final GeneratedColumn<int> targetRirMin = GeneratedColumn<int>(
    'target_rir_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetRirMaxMeta = const VerificationMeta(
    'targetRirMax',
  );
  @override
  late final GeneratedColumn<int> targetRirMax = GeneratedColumn<int>(
    'target_rir_max',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetRestSecondsMeta = const VerificationMeta(
    'targetRestSeconds',
  );
  @override
  late final GeneratedColumn<int> targetRestSeconds = GeneratedColumn<int>(
    'target_rest_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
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
    id,
    createdAt,
    updatedAt,
    sessionId,
    exerciseId,
    substitutedExerciseId,
    nameSnapshot,
    loadType,
    isUnilateral,
    role,
    sortOrder,
    targetSets,
    targetRepsMin,
    targetRepsMax,
    targetRirMin,
    targetRirMax,
    targetRestSeconds,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_session_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutSessionExercise> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('substituted_exercise_id')) {
      context.handle(
        _substitutedExerciseIdMeta,
        substitutedExerciseId.isAcceptableOrUnknown(
          data['substituted_exercise_id']!,
          _substitutedExerciseIdMeta,
        ),
      );
    }
    if (data.containsKey('name_snapshot')) {
      context.handle(
        _nameSnapshotMeta,
        nameSnapshot.isAcceptableOrUnknown(
          data['name_snapshot']!,
          _nameSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nameSnapshotMeta);
    }
    if (data.containsKey('is_unilateral')) {
      context.handle(
        _isUnilateralMeta,
        isUnilateral.isAcceptableOrUnknown(
          data['is_unilateral']!,
          _isUnilateralMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('target_sets')) {
      context.handle(
        _targetSetsMeta,
        targetSets.isAcceptableOrUnknown(data['target_sets']!, _targetSetsMeta),
      );
    }
    if (data.containsKey('target_reps_min')) {
      context.handle(
        _targetRepsMinMeta,
        targetRepsMin.isAcceptableOrUnknown(
          data['target_reps_min']!,
          _targetRepsMinMeta,
        ),
      );
    }
    if (data.containsKey('target_reps_max')) {
      context.handle(
        _targetRepsMaxMeta,
        targetRepsMax.isAcceptableOrUnknown(
          data['target_reps_max']!,
          _targetRepsMaxMeta,
        ),
      );
    }
    if (data.containsKey('target_rir_min')) {
      context.handle(
        _targetRirMinMeta,
        targetRirMin.isAcceptableOrUnknown(
          data['target_rir_min']!,
          _targetRirMinMeta,
        ),
      );
    }
    if (data.containsKey('target_rir_max')) {
      context.handle(
        _targetRirMaxMeta,
        targetRirMax.isAcceptableOrUnknown(
          data['target_rir_max']!,
          _targetRirMaxMeta,
        ),
      );
    }
    if (data.containsKey('target_rest_seconds')) {
      context.handle(
        _targetRestSecondsMeta,
        targetRestSeconds.isAcceptableOrUnknown(
          data['target_rest_seconds']!,
          _targetRestSecondsMeta,
        ),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutSessionExercise map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutSessionExercise(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      substitutedExerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}substituted_exercise_id'],
      ),
      nameSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_snapshot'],
      )!,
      loadType: $WorkoutSessionExercisesTable.$converterloadType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}load_type'],
        )!,
      ),
      isUnilateral: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_unilateral'],
      )!,
      role: $WorkoutSessionExercisesTable.$converterrolen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}role'],
        ),
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      targetSets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_sets'],
      ),
      targetRepsMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_reps_min'],
      ),
      targetRepsMax: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_reps_max'],
      ),
      targetRirMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_rir_min'],
      ),
      targetRirMax: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_rir_max'],
      ),
      targetRestSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_rest_seconds'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $WorkoutSessionExercisesTable createAlias(String alias) {
    return $WorkoutSessionExercisesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<LoadType, String, String> $converterloadType =
      const EnumNameConverter<LoadType>(LoadType.values);
  static JsonTypeConverter2<PrescriptionRole, String, String> $converterrole =
      const EnumNameConverter<PrescriptionRole>(PrescriptionRole.values);
  static JsonTypeConverter2<PrescriptionRole?, String?, String?>
  $converterrolen = JsonTypeConverter2.asNullable($converterrole);
}

class WorkoutSessionExercise extends DataClass
    implements Insertable<WorkoutSessionExercise> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String sessionId;
  final String exerciseId;

  /// Exercise originally prescribed when this one is a substitution.
  final String? substitutedExerciseId;
  final String nameSnapshot;
  final LoadType loadType;
  final bool isUnilateral;
  final PrescriptionRole? role;
  final int sortOrder;
  final int? targetSets;
  final int? targetRepsMin;
  final int? targetRepsMax;
  final int? targetRirMin;
  final int? targetRirMax;
  final int? targetRestSeconds;
  final String? notes;
  const WorkoutSessionExercise({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.sessionId,
    required this.exerciseId,
    this.substitutedExerciseId,
    required this.nameSnapshot,
    required this.loadType,
    required this.isUnilateral,
    this.role,
    required this.sortOrder,
    this.targetSets,
    this.targetRepsMin,
    this.targetRepsMax,
    this.targetRirMin,
    this.targetRirMax,
    this.targetRestSeconds,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['session_id'] = Variable<String>(sessionId);
    map['exercise_id'] = Variable<String>(exerciseId);
    if (!nullToAbsent || substitutedExerciseId != null) {
      map['substituted_exercise_id'] = Variable<String>(substitutedExerciseId);
    }
    map['name_snapshot'] = Variable<String>(nameSnapshot);
    {
      map['load_type'] = Variable<String>(
        $WorkoutSessionExercisesTable.$converterloadType.toSql(loadType),
      );
    }
    map['is_unilateral'] = Variable<bool>(isUnilateral);
    if (!nullToAbsent || role != null) {
      map['role'] = Variable<String>(
        $WorkoutSessionExercisesTable.$converterrolen.toSql(role),
      );
    }
    map['sort_order'] = Variable<int>(sortOrder);
    if (!nullToAbsent || targetSets != null) {
      map['target_sets'] = Variable<int>(targetSets);
    }
    if (!nullToAbsent || targetRepsMin != null) {
      map['target_reps_min'] = Variable<int>(targetRepsMin);
    }
    if (!nullToAbsent || targetRepsMax != null) {
      map['target_reps_max'] = Variable<int>(targetRepsMax);
    }
    if (!nullToAbsent || targetRirMin != null) {
      map['target_rir_min'] = Variable<int>(targetRirMin);
    }
    if (!nullToAbsent || targetRirMax != null) {
      map['target_rir_max'] = Variable<int>(targetRirMax);
    }
    if (!nullToAbsent || targetRestSeconds != null) {
      map['target_rest_seconds'] = Variable<int>(targetRestSeconds);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  WorkoutSessionExercisesCompanion toCompanion(bool nullToAbsent) {
    return WorkoutSessionExercisesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      sessionId: Value(sessionId),
      exerciseId: Value(exerciseId),
      substitutedExerciseId: substitutedExerciseId == null && nullToAbsent
          ? const Value.absent()
          : Value(substitutedExerciseId),
      nameSnapshot: Value(nameSnapshot),
      loadType: Value(loadType),
      isUnilateral: Value(isUnilateral),
      role: role == null && nullToAbsent ? const Value.absent() : Value(role),
      sortOrder: Value(sortOrder),
      targetSets: targetSets == null && nullToAbsent
          ? const Value.absent()
          : Value(targetSets),
      targetRepsMin: targetRepsMin == null && nullToAbsent
          ? const Value.absent()
          : Value(targetRepsMin),
      targetRepsMax: targetRepsMax == null && nullToAbsent
          ? const Value.absent()
          : Value(targetRepsMax),
      targetRirMin: targetRirMin == null && nullToAbsent
          ? const Value.absent()
          : Value(targetRirMin),
      targetRirMax: targetRirMax == null && nullToAbsent
          ? const Value.absent()
          : Value(targetRirMax),
      targetRestSeconds: targetRestSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(targetRestSeconds),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory WorkoutSessionExercise.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutSessionExercise(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      substitutedExerciseId: serializer.fromJson<String?>(
        json['substitutedExerciseId'],
      ),
      nameSnapshot: serializer.fromJson<String>(json['nameSnapshot']),
      loadType: $WorkoutSessionExercisesTable.$converterloadType.fromJson(
        serializer.fromJson<String>(json['loadType']),
      ),
      isUnilateral: serializer.fromJson<bool>(json['isUnilateral']),
      role: $WorkoutSessionExercisesTable.$converterrolen.fromJson(
        serializer.fromJson<String?>(json['role']),
      ),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      targetSets: serializer.fromJson<int?>(json['targetSets']),
      targetRepsMin: serializer.fromJson<int?>(json['targetRepsMin']),
      targetRepsMax: serializer.fromJson<int?>(json['targetRepsMax']),
      targetRirMin: serializer.fromJson<int?>(json['targetRirMin']),
      targetRirMax: serializer.fromJson<int?>(json['targetRirMax']),
      targetRestSeconds: serializer.fromJson<int?>(json['targetRestSeconds']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'sessionId': serializer.toJson<String>(sessionId),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'substitutedExerciseId': serializer.toJson<String?>(
        substitutedExerciseId,
      ),
      'nameSnapshot': serializer.toJson<String>(nameSnapshot),
      'loadType': serializer.toJson<String>(
        $WorkoutSessionExercisesTable.$converterloadType.toJson(loadType),
      ),
      'isUnilateral': serializer.toJson<bool>(isUnilateral),
      'role': serializer.toJson<String?>(
        $WorkoutSessionExercisesTable.$converterrolen.toJson(role),
      ),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'targetSets': serializer.toJson<int?>(targetSets),
      'targetRepsMin': serializer.toJson<int?>(targetRepsMin),
      'targetRepsMax': serializer.toJson<int?>(targetRepsMax),
      'targetRirMin': serializer.toJson<int?>(targetRirMin),
      'targetRirMax': serializer.toJson<int?>(targetRirMax),
      'targetRestSeconds': serializer.toJson<int?>(targetRestSeconds),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  WorkoutSessionExercise copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? sessionId,
    String? exerciseId,
    Value<String?> substitutedExerciseId = const Value.absent(),
    String? nameSnapshot,
    LoadType? loadType,
    bool? isUnilateral,
    Value<PrescriptionRole?> role = const Value.absent(),
    int? sortOrder,
    Value<int?> targetSets = const Value.absent(),
    Value<int?> targetRepsMin = const Value.absent(),
    Value<int?> targetRepsMax = const Value.absent(),
    Value<int?> targetRirMin = const Value.absent(),
    Value<int?> targetRirMax = const Value.absent(),
    Value<int?> targetRestSeconds = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => WorkoutSessionExercise(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    sessionId: sessionId ?? this.sessionId,
    exerciseId: exerciseId ?? this.exerciseId,
    substitutedExerciseId: substitutedExerciseId.present
        ? substitutedExerciseId.value
        : this.substitutedExerciseId,
    nameSnapshot: nameSnapshot ?? this.nameSnapshot,
    loadType: loadType ?? this.loadType,
    isUnilateral: isUnilateral ?? this.isUnilateral,
    role: role.present ? role.value : this.role,
    sortOrder: sortOrder ?? this.sortOrder,
    targetSets: targetSets.present ? targetSets.value : this.targetSets,
    targetRepsMin: targetRepsMin.present
        ? targetRepsMin.value
        : this.targetRepsMin,
    targetRepsMax: targetRepsMax.present
        ? targetRepsMax.value
        : this.targetRepsMax,
    targetRirMin: targetRirMin.present ? targetRirMin.value : this.targetRirMin,
    targetRirMax: targetRirMax.present ? targetRirMax.value : this.targetRirMax,
    targetRestSeconds: targetRestSeconds.present
        ? targetRestSeconds.value
        : this.targetRestSeconds,
    notes: notes.present ? notes.value : this.notes,
  );
  WorkoutSessionExercise copyWithCompanion(
    WorkoutSessionExercisesCompanion data,
  ) {
    return WorkoutSessionExercise(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      substitutedExerciseId: data.substitutedExerciseId.present
          ? data.substitutedExerciseId.value
          : this.substitutedExerciseId,
      nameSnapshot: data.nameSnapshot.present
          ? data.nameSnapshot.value
          : this.nameSnapshot,
      loadType: data.loadType.present ? data.loadType.value : this.loadType,
      isUnilateral: data.isUnilateral.present
          ? data.isUnilateral.value
          : this.isUnilateral,
      role: data.role.present ? data.role.value : this.role,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      targetSets: data.targetSets.present
          ? data.targetSets.value
          : this.targetSets,
      targetRepsMin: data.targetRepsMin.present
          ? data.targetRepsMin.value
          : this.targetRepsMin,
      targetRepsMax: data.targetRepsMax.present
          ? data.targetRepsMax.value
          : this.targetRepsMax,
      targetRirMin: data.targetRirMin.present
          ? data.targetRirMin.value
          : this.targetRirMin,
      targetRirMax: data.targetRirMax.present
          ? data.targetRirMax.value
          : this.targetRirMax,
      targetRestSeconds: data.targetRestSeconds.present
          ? data.targetRestSeconds.value
          : this.targetRestSeconds,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSessionExercise(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('sessionId: $sessionId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('substitutedExerciseId: $substitutedExerciseId, ')
          ..write('nameSnapshot: $nameSnapshot, ')
          ..write('loadType: $loadType, ')
          ..write('isUnilateral: $isUnilateral, ')
          ..write('role: $role, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('targetSets: $targetSets, ')
          ..write('targetRepsMin: $targetRepsMin, ')
          ..write('targetRepsMax: $targetRepsMax, ')
          ..write('targetRirMin: $targetRirMin, ')
          ..write('targetRirMax: $targetRirMax, ')
          ..write('targetRestSeconds: $targetRestSeconds, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    sessionId,
    exerciseId,
    substitutedExerciseId,
    nameSnapshot,
    loadType,
    isUnilateral,
    role,
    sortOrder,
    targetSets,
    targetRepsMin,
    targetRepsMax,
    targetRirMin,
    targetRirMax,
    targetRestSeconds,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutSessionExercise &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.sessionId == this.sessionId &&
          other.exerciseId == this.exerciseId &&
          other.substitutedExerciseId == this.substitutedExerciseId &&
          other.nameSnapshot == this.nameSnapshot &&
          other.loadType == this.loadType &&
          other.isUnilateral == this.isUnilateral &&
          other.role == this.role &&
          other.sortOrder == this.sortOrder &&
          other.targetSets == this.targetSets &&
          other.targetRepsMin == this.targetRepsMin &&
          other.targetRepsMax == this.targetRepsMax &&
          other.targetRirMin == this.targetRirMin &&
          other.targetRirMax == this.targetRirMax &&
          other.targetRestSeconds == this.targetRestSeconds &&
          other.notes == this.notes);
}

class WorkoutSessionExercisesCompanion
    extends UpdateCompanion<WorkoutSessionExercise> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> sessionId;
  final Value<String> exerciseId;
  final Value<String?> substitutedExerciseId;
  final Value<String> nameSnapshot;
  final Value<LoadType> loadType;
  final Value<bool> isUnilateral;
  final Value<PrescriptionRole?> role;
  final Value<int> sortOrder;
  final Value<int?> targetSets;
  final Value<int?> targetRepsMin;
  final Value<int?> targetRepsMax;
  final Value<int?> targetRirMin;
  final Value<int?> targetRirMax;
  final Value<int?> targetRestSeconds;
  final Value<String?> notes;
  final Value<int> rowid;
  const WorkoutSessionExercisesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.substitutedExerciseId = const Value.absent(),
    this.nameSnapshot = const Value.absent(),
    this.loadType = const Value.absent(),
    this.isUnilateral = const Value.absent(),
    this.role = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.targetSets = const Value.absent(),
    this.targetRepsMin = const Value.absent(),
    this.targetRepsMax = const Value.absent(),
    this.targetRirMin = const Value.absent(),
    this.targetRirMax = const Value.absent(),
    this.targetRestSeconds = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutSessionExercisesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String sessionId,
    required String exerciseId,
    this.substitutedExerciseId = const Value.absent(),
    required String nameSnapshot,
    required LoadType loadType,
    this.isUnilateral = const Value.absent(),
    this.role = const Value.absent(),
    required int sortOrder,
    this.targetSets = const Value.absent(),
    this.targetRepsMin = const Value.absent(),
    this.targetRepsMax = const Value.absent(),
    this.targetRirMin = const Value.absent(),
    this.targetRirMax = const Value.absent(),
    this.targetRestSeconds = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : sessionId = Value(sessionId),
       exerciseId = Value(exerciseId),
       nameSnapshot = Value(nameSnapshot),
       loadType = Value(loadType),
       sortOrder = Value(sortOrder);
  static Insertable<WorkoutSessionExercise> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? sessionId,
    Expression<String>? exerciseId,
    Expression<String>? substitutedExerciseId,
    Expression<String>? nameSnapshot,
    Expression<String>? loadType,
    Expression<bool>? isUnilateral,
    Expression<String>? role,
    Expression<int>? sortOrder,
    Expression<int>? targetSets,
    Expression<int>? targetRepsMin,
    Expression<int>? targetRepsMax,
    Expression<int>? targetRirMin,
    Expression<int>? targetRirMax,
    Expression<int>? targetRestSeconds,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (sessionId != null) 'session_id': sessionId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (substitutedExerciseId != null)
        'substituted_exercise_id': substitutedExerciseId,
      if (nameSnapshot != null) 'name_snapshot': nameSnapshot,
      if (loadType != null) 'load_type': loadType,
      if (isUnilateral != null) 'is_unilateral': isUnilateral,
      if (role != null) 'role': role,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (targetSets != null) 'target_sets': targetSets,
      if (targetRepsMin != null) 'target_reps_min': targetRepsMin,
      if (targetRepsMax != null) 'target_reps_max': targetRepsMax,
      if (targetRirMin != null) 'target_rir_min': targetRirMin,
      if (targetRirMax != null) 'target_rir_max': targetRirMax,
      if (targetRestSeconds != null) 'target_rest_seconds': targetRestSeconds,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutSessionExercisesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? sessionId,
    Value<String>? exerciseId,
    Value<String?>? substitutedExerciseId,
    Value<String>? nameSnapshot,
    Value<LoadType>? loadType,
    Value<bool>? isUnilateral,
    Value<PrescriptionRole?>? role,
    Value<int>? sortOrder,
    Value<int?>? targetSets,
    Value<int?>? targetRepsMin,
    Value<int?>? targetRepsMax,
    Value<int?>? targetRirMin,
    Value<int?>? targetRirMax,
    Value<int?>? targetRestSeconds,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return WorkoutSessionExercisesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      sessionId: sessionId ?? this.sessionId,
      exerciseId: exerciseId ?? this.exerciseId,
      substitutedExerciseId:
          substitutedExerciseId ?? this.substitutedExerciseId,
      nameSnapshot: nameSnapshot ?? this.nameSnapshot,
      loadType: loadType ?? this.loadType,
      isUnilateral: isUnilateral ?? this.isUnilateral,
      role: role ?? this.role,
      sortOrder: sortOrder ?? this.sortOrder,
      targetSets: targetSets ?? this.targetSets,
      targetRepsMin: targetRepsMin ?? this.targetRepsMin,
      targetRepsMax: targetRepsMax ?? this.targetRepsMax,
      targetRirMin: targetRirMin ?? this.targetRirMin,
      targetRirMax: targetRirMax ?? this.targetRirMax,
      targetRestSeconds: targetRestSeconds ?? this.targetRestSeconds,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (substitutedExerciseId.present) {
      map['substituted_exercise_id'] = Variable<String>(
        substitutedExerciseId.value,
      );
    }
    if (nameSnapshot.present) {
      map['name_snapshot'] = Variable<String>(nameSnapshot.value);
    }
    if (loadType.present) {
      map['load_type'] = Variable<String>(
        $WorkoutSessionExercisesTable.$converterloadType.toSql(loadType.value),
      );
    }
    if (isUnilateral.present) {
      map['is_unilateral'] = Variable<bool>(isUnilateral.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(
        $WorkoutSessionExercisesTable.$converterrolen.toSql(role.value),
      );
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (targetSets.present) {
      map['target_sets'] = Variable<int>(targetSets.value);
    }
    if (targetRepsMin.present) {
      map['target_reps_min'] = Variable<int>(targetRepsMin.value);
    }
    if (targetRepsMax.present) {
      map['target_reps_max'] = Variable<int>(targetRepsMax.value);
    }
    if (targetRirMin.present) {
      map['target_rir_min'] = Variable<int>(targetRirMin.value);
    }
    if (targetRirMax.present) {
      map['target_rir_max'] = Variable<int>(targetRirMax.value);
    }
    if (targetRestSeconds.present) {
      map['target_rest_seconds'] = Variable<int>(targetRestSeconds.value);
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
    return (StringBuffer('WorkoutSessionExercisesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('sessionId: $sessionId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('substitutedExerciseId: $substitutedExerciseId, ')
          ..write('nameSnapshot: $nameSnapshot, ')
          ..write('loadType: $loadType, ')
          ..write('isUnilateral: $isUnilateral, ')
          ..write('role: $role, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('targetSets: $targetSets, ')
          ..write('targetRepsMin: $targetRepsMin, ')
          ..write('targetRepsMax: $targetRepsMax, ')
          ..write('targetRirMin: $targetRirMin, ')
          ..write('targetRirMax: $targetRirMax, ')
          ..write('targetRestSeconds: $targetRestSeconds, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutSetsTable extends WorkoutSets
    with TableInfo<$WorkoutSetsTable, WorkoutSet> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutSetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    requiredDuringInsert: false,
    clientDefault: nowUtc,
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
    requiredDuringInsert: false,
    clientDefault: nowUtc,
  );
  static const VerificationMeta _editedAtMeta = const VerificationMeta(
    'editedAt',
  );
  @override
  late final GeneratedColumn<DateTime> editedAt = GeneratedColumn<DateTime>(
    'edited_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sessionExerciseIdMeta = const VerificationMeta(
    'sessionExerciseId',
  );
  @override
  late final GeneratedColumn<String> sessionExerciseId =
      GeneratedColumn<String>(
        'session_exercise_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES workout_session_exercises (id) ON DELETE CASCADE',
        ),
      );
  static const VerificationMeta _setNumberMeta = const VerificationMeta(
    'setNumber',
  );
  @override
  late final GeneratedColumn<int> setNumber = GeneratedColumn<int>(
    'set_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SetType, String> setType =
      GeneratedColumn<String>(
        'set_type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<SetType>($WorkoutSetsTable.$convertersetType);
  @override
  late final GeneratedColumnWithTypeConverter<SetStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<SetStatus>($WorkoutSetsTable.$converterstatus);
  static const VerificationMeta _weightMeta = const VerificationMeta('weight');
  @override
  late final GeneratedColumn<double> weight = GeneratedColumn<double>(
    'weight',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<WeightUnit, String> unit =
      GeneratedColumn<String>(
        'unit',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<WeightUnit>($WorkoutSetsTable.$converterunit);
  static const VerificationMeta _targetRepsMeta = const VerificationMeta(
    'targetReps',
  );
  @override
  late final GeneratedColumn<int> targetReps = GeneratedColumn<int>(
    'target_reps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    true,
    check: () => ComparableExpr(reps).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _distanceMetersMeta = const VerificationMeta(
    'distanceMeters',
  );
  @override
  late final GeneratedColumn<int> distanceMeters = GeneratedColumn<int>(
    'distance_meters',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _perSideMeta = const VerificationMeta(
    'perSide',
  );
  @override
  late final GeneratedColumn<bool> perSide = GeneratedColumn<bool>(
    'per_side',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("per_side" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _rirMeta = const VerificationMeta('rir');
  @override
  late final GeneratedColumn<int> rir = GeneratedColumn<int>(
    'rir',
    aliasedName,
    true,
    check: () => ComparableExpr(rir).isBetweenValues(0, 10),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rpeMeta = const VerificationMeta('rpe');
  @override
  late final GeneratedColumn<double> rpe = GeneratedColumn<double>(
    'rpe',
    aliasedName,
    true,
    check: () => ComparableExpr(rpe).isBetweenValues(1, 10),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _restTargetSecondsMeta = const VerificationMeta(
    'restTargetSeconds',
  );
  @override
  late final GeneratedColumn<int> restTargetSeconds = GeneratedColumn<int>(
    'rest_target_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _restActualSecondsMeta = const VerificationMeta(
    'restActualSeconds',
  );
  @override
  late final GeneratedColumn<int> restActualSeconds = GeneratedColumn<int>(
    'rest_actual_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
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
    id,
    createdAt,
    updatedAt,
    editedAt,
    sessionExerciseId,
    setNumber,
    setType,
    status,
    weight,
    unit,
    targetReps,
    reps,
    durationSeconds,
    distanceMeters,
    perSide,
    rir,
    rpe,
    restTargetSeconds,
    restActualSeconds,
    completedAt,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_sets';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutSet> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('edited_at')) {
      context.handle(
        _editedAtMeta,
        editedAt.isAcceptableOrUnknown(data['edited_at']!, _editedAtMeta),
      );
    }
    if (data.containsKey('session_exercise_id')) {
      context.handle(
        _sessionExerciseIdMeta,
        sessionExerciseId.isAcceptableOrUnknown(
          data['session_exercise_id']!,
          _sessionExerciseIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sessionExerciseIdMeta);
    }
    if (data.containsKey('set_number')) {
      context.handle(
        _setNumberMeta,
        setNumber.isAcceptableOrUnknown(data['set_number']!, _setNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_setNumberMeta);
    }
    if (data.containsKey('weight')) {
      context.handle(
        _weightMeta,
        weight.isAcceptableOrUnknown(data['weight']!, _weightMeta),
      );
    }
    if (data.containsKey('target_reps')) {
      context.handle(
        _targetRepsMeta,
        targetReps.isAcceptableOrUnknown(data['target_reps']!, _targetRepsMeta),
      );
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('distance_meters')) {
      context.handle(
        _distanceMetersMeta,
        distanceMeters.isAcceptableOrUnknown(
          data['distance_meters']!,
          _distanceMetersMeta,
        ),
      );
    }
    if (data.containsKey('per_side')) {
      context.handle(
        _perSideMeta,
        perSide.isAcceptableOrUnknown(data['per_side']!, _perSideMeta),
      );
    }
    if (data.containsKey('rir')) {
      context.handle(
        _rirMeta,
        rir.isAcceptableOrUnknown(data['rir']!, _rirMeta),
      );
    }
    if (data.containsKey('rpe')) {
      context.handle(
        _rpeMeta,
        rpe.isAcceptableOrUnknown(data['rpe']!, _rpeMeta),
      );
    }
    if (data.containsKey('rest_target_seconds')) {
      context.handle(
        _restTargetSecondsMeta,
        restTargetSeconds.isAcceptableOrUnknown(
          data['rest_target_seconds']!,
          _restTargetSecondsMeta,
        ),
      );
    }
    if (data.containsKey('rest_actual_seconds')) {
      context.handle(
        _restActualSecondsMeta,
        restActualSeconds.isAcceptableOrUnknown(
          data['rest_actual_seconds']!,
          _restActualSecondsMeta,
        ),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutSet map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutSet(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      editedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}edited_at'],
      ),
      sessionExerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_exercise_id'],
      )!,
      setNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}set_number'],
      )!,
      setType: $WorkoutSetsTable.$convertersetType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}set_type'],
        )!,
      ),
      status: $WorkoutSetsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      weight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight'],
      ),
      unit: $WorkoutSetsTable.$converterunit.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}unit'],
        )!,
      ),
      targetReps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_reps'],
      ),
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      ),
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      ),
      distanceMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}distance_meters'],
      ),
      perSide: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}per_side'],
      )!,
      rir: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rir'],
      ),
      rpe: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rpe'],
      ),
      restTargetSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_target_seconds'],
      ),
      restActualSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_actual_seconds'],
      ),
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $WorkoutSetsTable createAlias(String alias) {
    return $WorkoutSetsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SetType, String, String> $convertersetType =
      const EnumNameConverter<SetType>(SetType.values);
  static JsonTypeConverter2<SetStatus, String, String> $converterstatus =
      const EnumNameConverter<SetStatus>(SetStatus.values);
  static JsonTypeConverter2<WeightUnit, String, String> $converterunit =
      const EnumNameConverter<WeightUnit>(WeightUnit.values);
}

class WorkoutSet extends DataClass implements Insertable<WorkoutSet> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? editedAt;
  final String sessionExerciseId;
  final int setNumber;
  final SetType setType;
  final SetStatus status;

  /// Load in [unit] as entered; interpretation depends on the exercise's
  /// load type (total, per dumbbell, assistance…).
  final double? weight;
  final WeightUnit unit;
  final int? targetReps;
  final int? reps;
  final int? durationSeconds;
  final int? distanceMeters;

  /// True when load and reps refer to each side of a unilateral exercise.
  final bool perSide;
  final int? rir;
  final double? rpe;
  final int? restTargetSeconds;
  final int? restActualSeconds;
  final DateTime? completedAt;
  final String? notes;
  const WorkoutSet({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.editedAt,
    required this.sessionExerciseId,
    required this.setNumber,
    required this.setType,
    required this.status,
    this.weight,
    required this.unit,
    this.targetReps,
    this.reps,
    this.durationSeconds,
    this.distanceMeters,
    required this.perSide,
    this.rir,
    this.rpe,
    this.restTargetSeconds,
    this.restActualSeconds,
    this.completedAt,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || editedAt != null) {
      map['edited_at'] = Variable<DateTime>(editedAt);
    }
    map['session_exercise_id'] = Variable<String>(sessionExerciseId);
    map['set_number'] = Variable<int>(setNumber);
    {
      map['set_type'] = Variable<String>(
        $WorkoutSetsTable.$convertersetType.toSql(setType),
      );
    }
    {
      map['status'] = Variable<String>(
        $WorkoutSetsTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || weight != null) {
      map['weight'] = Variable<double>(weight);
    }
    {
      map['unit'] = Variable<String>(
        $WorkoutSetsTable.$converterunit.toSql(unit),
      );
    }
    if (!nullToAbsent || targetReps != null) {
      map['target_reps'] = Variable<int>(targetReps);
    }
    if (!nullToAbsent || reps != null) {
      map['reps'] = Variable<int>(reps);
    }
    if (!nullToAbsent || durationSeconds != null) {
      map['duration_seconds'] = Variable<int>(durationSeconds);
    }
    if (!nullToAbsent || distanceMeters != null) {
      map['distance_meters'] = Variable<int>(distanceMeters);
    }
    map['per_side'] = Variable<bool>(perSide);
    if (!nullToAbsent || rir != null) {
      map['rir'] = Variable<int>(rir);
    }
    if (!nullToAbsent || rpe != null) {
      map['rpe'] = Variable<double>(rpe);
    }
    if (!nullToAbsent || restTargetSeconds != null) {
      map['rest_target_seconds'] = Variable<int>(restTargetSeconds);
    }
    if (!nullToAbsent || restActualSeconds != null) {
      map['rest_actual_seconds'] = Variable<int>(restActualSeconds);
    }
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  WorkoutSetsCompanion toCompanion(bool nullToAbsent) {
    return WorkoutSetsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      editedAt: editedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(editedAt),
      sessionExerciseId: Value(sessionExerciseId),
      setNumber: Value(setNumber),
      setType: Value(setType),
      status: Value(status),
      weight: weight == null && nullToAbsent
          ? const Value.absent()
          : Value(weight),
      unit: Value(unit),
      targetReps: targetReps == null && nullToAbsent
          ? const Value.absent()
          : Value(targetReps),
      reps: reps == null && nullToAbsent ? const Value.absent() : Value(reps),
      durationSeconds: durationSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(durationSeconds),
      distanceMeters: distanceMeters == null && nullToAbsent
          ? const Value.absent()
          : Value(distanceMeters),
      perSide: Value(perSide),
      rir: rir == null && nullToAbsent ? const Value.absent() : Value(rir),
      rpe: rpe == null && nullToAbsent ? const Value.absent() : Value(rpe),
      restTargetSeconds: restTargetSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(restTargetSeconds),
      restActualSeconds: restActualSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(restActualSeconds),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory WorkoutSet.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutSet(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      editedAt: serializer.fromJson<DateTime?>(json['editedAt']),
      sessionExerciseId: serializer.fromJson<String>(json['sessionExerciseId']),
      setNumber: serializer.fromJson<int>(json['setNumber']),
      setType: $WorkoutSetsTable.$convertersetType.fromJson(
        serializer.fromJson<String>(json['setType']),
      ),
      status: $WorkoutSetsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      weight: serializer.fromJson<double?>(json['weight']),
      unit: $WorkoutSetsTable.$converterunit.fromJson(
        serializer.fromJson<String>(json['unit']),
      ),
      targetReps: serializer.fromJson<int?>(json['targetReps']),
      reps: serializer.fromJson<int?>(json['reps']),
      durationSeconds: serializer.fromJson<int?>(json['durationSeconds']),
      distanceMeters: serializer.fromJson<int?>(json['distanceMeters']),
      perSide: serializer.fromJson<bool>(json['perSide']),
      rir: serializer.fromJson<int?>(json['rir']),
      rpe: serializer.fromJson<double?>(json['rpe']),
      restTargetSeconds: serializer.fromJson<int?>(json['restTargetSeconds']),
      restActualSeconds: serializer.fromJson<int?>(json['restActualSeconds']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'editedAt': serializer.toJson<DateTime?>(editedAt),
      'sessionExerciseId': serializer.toJson<String>(sessionExerciseId),
      'setNumber': serializer.toJson<int>(setNumber),
      'setType': serializer.toJson<String>(
        $WorkoutSetsTable.$convertersetType.toJson(setType),
      ),
      'status': serializer.toJson<String>(
        $WorkoutSetsTable.$converterstatus.toJson(status),
      ),
      'weight': serializer.toJson<double?>(weight),
      'unit': serializer.toJson<String>(
        $WorkoutSetsTable.$converterunit.toJson(unit),
      ),
      'targetReps': serializer.toJson<int?>(targetReps),
      'reps': serializer.toJson<int?>(reps),
      'durationSeconds': serializer.toJson<int?>(durationSeconds),
      'distanceMeters': serializer.toJson<int?>(distanceMeters),
      'perSide': serializer.toJson<bool>(perSide),
      'rir': serializer.toJson<int?>(rir),
      'rpe': serializer.toJson<double?>(rpe),
      'restTargetSeconds': serializer.toJson<int?>(restTargetSeconds),
      'restActualSeconds': serializer.toJson<int?>(restActualSeconds),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  WorkoutSet copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> editedAt = const Value.absent(),
    String? sessionExerciseId,
    int? setNumber,
    SetType? setType,
    SetStatus? status,
    Value<double?> weight = const Value.absent(),
    WeightUnit? unit,
    Value<int?> targetReps = const Value.absent(),
    Value<int?> reps = const Value.absent(),
    Value<int?> durationSeconds = const Value.absent(),
    Value<int?> distanceMeters = const Value.absent(),
    bool? perSide,
    Value<int?> rir = const Value.absent(),
    Value<double?> rpe = const Value.absent(),
    Value<int?> restTargetSeconds = const Value.absent(),
    Value<int?> restActualSeconds = const Value.absent(),
    Value<DateTime?> completedAt = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => WorkoutSet(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    editedAt: editedAt.present ? editedAt.value : this.editedAt,
    sessionExerciseId: sessionExerciseId ?? this.sessionExerciseId,
    setNumber: setNumber ?? this.setNumber,
    setType: setType ?? this.setType,
    status: status ?? this.status,
    weight: weight.present ? weight.value : this.weight,
    unit: unit ?? this.unit,
    targetReps: targetReps.present ? targetReps.value : this.targetReps,
    reps: reps.present ? reps.value : this.reps,
    durationSeconds: durationSeconds.present
        ? durationSeconds.value
        : this.durationSeconds,
    distanceMeters: distanceMeters.present
        ? distanceMeters.value
        : this.distanceMeters,
    perSide: perSide ?? this.perSide,
    rir: rir.present ? rir.value : this.rir,
    rpe: rpe.present ? rpe.value : this.rpe,
    restTargetSeconds: restTargetSeconds.present
        ? restTargetSeconds.value
        : this.restTargetSeconds,
    restActualSeconds: restActualSeconds.present
        ? restActualSeconds.value
        : this.restActualSeconds,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    notes: notes.present ? notes.value : this.notes,
  );
  WorkoutSet copyWithCompanion(WorkoutSetsCompanion data) {
    return WorkoutSet(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      sessionExerciseId: data.sessionExerciseId.present
          ? data.sessionExerciseId.value
          : this.sessionExerciseId,
      setNumber: data.setNumber.present ? data.setNumber.value : this.setNumber,
      setType: data.setType.present ? data.setType.value : this.setType,
      status: data.status.present ? data.status.value : this.status,
      weight: data.weight.present ? data.weight.value : this.weight,
      unit: data.unit.present ? data.unit.value : this.unit,
      targetReps: data.targetReps.present
          ? data.targetReps.value
          : this.targetReps,
      reps: data.reps.present ? data.reps.value : this.reps,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      distanceMeters: data.distanceMeters.present
          ? data.distanceMeters.value
          : this.distanceMeters,
      perSide: data.perSide.present ? data.perSide.value : this.perSide,
      rir: data.rir.present ? data.rir.value : this.rir,
      rpe: data.rpe.present ? data.rpe.value : this.rpe,
      restTargetSeconds: data.restTargetSeconds.present
          ? data.restTargetSeconds.value
          : this.restTargetSeconds,
      restActualSeconds: data.restActualSeconds.present
          ? data.restActualSeconds.value
          : this.restActualSeconds,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSet(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('editedAt: $editedAt, ')
          ..write('sessionExerciseId: $sessionExerciseId, ')
          ..write('setNumber: $setNumber, ')
          ..write('setType: $setType, ')
          ..write('status: $status, ')
          ..write('weight: $weight, ')
          ..write('unit: $unit, ')
          ..write('targetReps: $targetReps, ')
          ..write('reps: $reps, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('distanceMeters: $distanceMeters, ')
          ..write('perSide: $perSide, ')
          ..write('rir: $rir, ')
          ..write('rpe: $rpe, ')
          ..write('restTargetSeconds: $restTargetSeconds, ')
          ..write('restActualSeconds: $restActualSeconds, ')
          ..write('completedAt: $completedAt, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    createdAt,
    updatedAt,
    editedAt,
    sessionExerciseId,
    setNumber,
    setType,
    status,
    weight,
    unit,
    targetReps,
    reps,
    durationSeconds,
    distanceMeters,
    perSide,
    rir,
    rpe,
    restTargetSeconds,
    restActualSeconds,
    completedAt,
    notes,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutSet &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.editedAt == this.editedAt &&
          other.sessionExerciseId == this.sessionExerciseId &&
          other.setNumber == this.setNumber &&
          other.setType == this.setType &&
          other.status == this.status &&
          other.weight == this.weight &&
          other.unit == this.unit &&
          other.targetReps == this.targetReps &&
          other.reps == this.reps &&
          other.durationSeconds == this.durationSeconds &&
          other.distanceMeters == this.distanceMeters &&
          other.perSide == this.perSide &&
          other.rir == this.rir &&
          other.rpe == this.rpe &&
          other.restTargetSeconds == this.restTargetSeconds &&
          other.restActualSeconds == this.restActualSeconds &&
          other.completedAt == this.completedAt &&
          other.notes == this.notes);
}

class WorkoutSetsCompanion extends UpdateCompanion<WorkoutSet> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> editedAt;
  final Value<String> sessionExerciseId;
  final Value<int> setNumber;
  final Value<SetType> setType;
  final Value<SetStatus> status;
  final Value<double?> weight;
  final Value<WeightUnit> unit;
  final Value<int?> targetReps;
  final Value<int?> reps;
  final Value<int?> durationSeconds;
  final Value<int?> distanceMeters;
  final Value<bool> perSide;
  final Value<int?> rir;
  final Value<double?> rpe;
  final Value<int?> restTargetSeconds;
  final Value<int?> restActualSeconds;
  final Value<DateTime?> completedAt;
  final Value<String?> notes;
  final Value<int> rowid;
  const WorkoutSetsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.sessionExerciseId = const Value.absent(),
    this.setNumber = const Value.absent(),
    this.setType = const Value.absent(),
    this.status = const Value.absent(),
    this.weight = const Value.absent(),
    this.unit = const Value.absent(),
    this.targetReps = const Value.absent(),
    this.reps = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.distanceMeters = const Value.absent(),
    this.perSide = const Value.absent(),
    this.rir = const Value.absent(),
    this.rpe = const Value.absent(),
    this.restTargetSeconds = const Value.absent(),
    this.restActualSeconds = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutSetsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.editedAt = const Value.absent(),
    required String sessionExerciseId,
    required int setNumber,
    required SetType setType,
    required SetStatus status,
    this.weight = const Value.absent(),
    required WeightUnit unit,
    this.targetReps = const Value.absent(),
    this.reps = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.distanceMeters = const Value.absent(),
    this.perSide = const Value.absent(),
    this.rir = const Value.absent(),
    this.rpe = const Value.absent(),
    this.restTargetSeconds = const Value.absent(),
    this.restActualSeconds = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : sessionExerciseId = Value(sessionExerciseId),
       setNumber = Value(setNumber),
       setType = Value(setType),
       status = Value(status),
       unit = Value(unit);
  static Insertable<WorkoutSet> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? editedAt,
    Expression<String>? sessionExerciseId,
    Expression<int>? setNumber,
    Expression<String>? setType,
    Expression<String>? status,
    Expression<double>? weight,
    Expression<String>? unit,
    Expression<int>? targetReps,
    Expression<int>? reps,
    Expression<int>? durationSeconds,
    Expression<int>? distanceMeters,
    Expression<bool>? perSide,
    Expression<int>? rir,
    Expression<double>? rpe,
    Expression<int>? restTargetSeconds,
    Expression<int>? restActualSeconds,
    Expression<DateTime>? completedAt,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (editedAt != null) 'edited_at': editedAt,
      if (sessionExerciseId != null) 'session_exercise_id': sessionExerciseId,
      if (setNumber != null) 'set_number': setNumber,
      if (setType != null) 'set_type': setType,
      if (status != null) 'status': status,
      if (weight != null) 'weight': weight,
      if (unit != null) 'unit': unit,
      if (targetReps != null) 'target_reps': targetReps,
      if (reps != null) 'reps': reps,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (distanceMeters != null) 'distance_meters': distanceMeters,
      if (perSide != null) 'per_side': perSide,
      if (rir != null) 'rir': rir,
      if (rpe != null) 'rpe': rpe,
      if (restTargetSeconds != null) 'rest_target_seconds': restTargetSeconds,
      if (restActualSeconds != null) 'rest_actual_seconds': restActualSeconds,
      if (completedAt != null) 'completed_at': completedAt,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutSetsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? editedAt,
    Value<String>? sessionExerciseId,
    Value<int>? setNumber,
    Value<SetType>? setType,
    Value<SetStatus>? status,
    Value<double?>? weight,
    Value<WeightUnit>? unit,
    Value<int?>? targetReps,
    Value<int?>? reps,
    Value<int?>? durationSeconds,
    Value<int?>? distanceMeters,
    Value<bool>? perSide,
    Value<int?>? rir,
    Value<double?>? rpe,
    Value<int?>? restTargetSeconds,
    Value<int?>? restActualSeconds,
    Value<DateTime?>? completedAt,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return WorkoutSetsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      editedAt: editedAt ?? this.editedAt,
      sessionExerciseId: sessionExerciseId ?? this.sessionExerciseId,
      setNumber: setNumber ?? this.setNumber,
      setType: setType ?? this.setType,
      status: status ?? this.status,
      weight: weight ?? this.weight,
      unit: unit ?? this.unit,
      targetReps: targetReps ?? this.targetReps,
      reps: reps ?? this.reps,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      perSide: perSide ?? this.perSide,
      rir: rir ?? this.rir,
      rpe: rpe ?? this.rpe,
      restTargetSeconds: restTargetSeconds ?? this.restTargetSeconds,
      restActualSeconds: restActualSeconds ?? this.restActualSeconds,
      completedAt: completedAt ?? this.completedAt,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (editedAt.present) {
      map['edited_at'] = Variable<DateTime>(editedAt.value);
    }
    if (sessionExerciseId.present) {
      map['session_exercise_id'] = Variable<String>(sessionExerciseId.value);
    }
    if (setNumber.present) {
      map['set_number'] = Variable<int>(setNumber.value);
    }
    if (setType.present) {
      map['set_type'] = Variable<String>(
        $WorkoutSetsTable.$convertersetType.toSql(setType.value),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $WorkoutSetsTable.$converterstatus.toSql(status.value),
      );
    }
    if (weight.present) {
      map['weight'] = Variable<double>(weight.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(
        $WorkoutSetsTable.$converterunit.toSql(unit.value),
      );
    }
    if (targetReps.present) {
      map['target_reps'] = Variable<int>(targetReps.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (distanceMeters.present) {
      map['distance_meters'] = Variable<int>(distanceMeters.value);
    }
    if (perSide.present) {
      map['per_side'] = Variable<bool>(perSide.value);
    }
    if (rir.present) {
      map['rir'] = Variable<int>(rir.value);
    }
    if (rpe.present) {
      map['rpe'] = Variable<double>(rpe.value);
    }
    if (restTargetSeconds.present) {
      map['rest_target_seconds'] = Variable<int>(restTargetSeconds.value);
    }
    if (restActualSeconds.present) {
      map['rest_actual_seconds'] = Variable<int>(restActualSeconds.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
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
    return (StringBuffer('WorkoutSetsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('editedAt: $editedAt, ')
          ..write('sessionExerciseId: $sessionExerciseId, ')
          ..write('setNumber: $setNumber, ')
          ..write('setType: $setType, ')
          ..write('status: $status, ')
          ..write('weight: $weight, ')
          ..write('unit: $unit, ')
          ..write('targetReps: $targetReps, ')
          ..write('reps: $reps, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('distanceMeters: $distanceMeters, ')
          ..write('perSide: $perSide, ')
          ..write('rir: $rir, ')
          ..write('rpe: $rpe, ')
          ..write('restTargetSeconds: $restTargetSeconds, ')
          ..write('restActualSeconds: $restActualSeconds, ')
          ..write('completedAt: $completedAt, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PersonalRecordsTable extends PersonalRecords
    with TableInfo<$PersonalRecordsTable, PersonalRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PersonalRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _athleteIdMeta = const VerificationMeta(
    'athleteId',
  );
  @override
  late final GeneratedColumn<String> athleteId = GeneratedColumn<String>(
    'athlete_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES athletes (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exercises (id) ON DELETE RESTRICT',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<PersonalRecordType, String>
  recordType =
      GeneratedColumn<String>(
        'record_type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PersonalRecordType>(
        $PersonalRecordsTable.$converterrecordType,
      );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightMeta = const VerificationMeta('weight');
  @override
  late final GeneratedColumn<double> weight = GeneratedColumn<double>(
    'weight',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<WeightUnit, String> unit =
      GeneratedColumn<String>(
        'unit',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<WeightUnit>($PersonalRecordsTable.$converterunit);
  static const VerificationMeta _workoutSetIdMeta = const VerificationMeta(
    'workoutSetId',
  );
  @override
  late final GeneratedColumn<String> workoutSetId = GeneratedColumn<String>(
    'workout_set_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_sets (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _achievedAtMeta = const VerificationMeta(
    'achievedAt',
  );
  @override
  late final GeneratedColumn<DateTime> achievedAt = GeneratedColumn<DateTime>(
    'achieved_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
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
    requiredDuringInsert: false,
    clientDefault: nowUtc,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    athleteId,
    exerciseId,
    recordType,
    value,
    weight,
    reps,
    unit,
    workoutSetId,
    achievedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'personal_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<PersonalRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('athlete_id')) {
      context.handle(
        _athleteIdMeta,
        athleteId.isAcceptableOrUnknown(data['athlete_id']!, _athleteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_athleteIdMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('weight')) {
      context.handle(
        _weightMeta,
        weight.isAcceptableOrUnknown(data['weight']!, _weightMeta),
      );
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    }
    if (data.containsKey('workout_set_id')) {
      context.handle(
        _workoutSetIdMeta,
        workoutSetId.isAcceptableOrUnknown(
          data['workout_set_id']!,
          _workoutSetIdMeta,
        ),
      );
    }
    if (data.containsKey('achieved_at')) {
      context.handle(
        _achievedAtMeta,
        achievedAt.isAcceptableOrUnknown(data['achieved_at']!, _achievedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_achievedAtMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PersonalRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PersonalRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      athleteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}athlete_id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      recordType: $PersonalRecordsTable.$converterrecordType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}record_type'],
        )!,
      ),
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value'],
      )!,
      weight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight'],
      ),
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      ),
      unit: $PersonalRecordsTable.$converterunit.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}unit'],
        )!,
      ),
      workoutSetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workout_set_id'],
      ),
      achievedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}achieved_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PersonalRecordsTable createAlias(String alias) {
    return $PersonalRecordsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PersonalRecordType, String, String>
  $converterrecordType = const EnumNameConverter<PersonalRecordType>(
    PersonalRecordType.values,
  );
  static JsonTypeConverter2<WeightUnit, String, String> $converterunit =
      const EnumNameConverter<WeightUnit>(WeightUnit.values);
}

class PersonalRecord extends DataClass implements Insertable<PersonalRecord> {
  final String id;
  final String athleteId;
  final String exerciseId;
  final PersonalRecordType recordType;
  final double value;
  final double? weight;
  final int? reps;
  final WeightUnit unit;
  final String? workoutSetId;
  final DateTime achievedAt;
  final DateTime createdAt;
  const PersonalRecord({
    required this.id,
    required this.athleteId,
    required this.exerciseId,
    required this.recordType,
    required this.value,
    this.weight,
    this.reps,
    required this.unit,
    this.workoutSetId,
    required this.achievedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['athlete_id'] = Variable<String>(athleteId);
    map['exercise_id'] = Variable<String>(exerciseId);
    {
      map['record_type'] = Variable<String>(
        $PersonalRecordsTable.$converterrecordType.toSql(recordType),
      );
    }
    map['value'] = Variable<double>(value);
    if (!nullToAbsent || weight != null) {
      map['weight'] = Variable<double>(weight);
    }
    if (!nullToAbsent || reps != null) {
      map['reps'] = Variable<int>(reps);
    }
    {
      map['unit'] = Variable<String>(
        $PersonalRecordsTable.$converterunit.toSql(unit),
      );
    }
    if (!nullToAbsent || workoutSetId != null) {
      map['workout_set_id'] = Variable<String>(workoutSetId);
    }
    map['achieved_at'] = Variable<DateTime>(achievedAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PersonalRecordsCompanion toCompanion(bool nullToAbsent) {
    return PersonalRecordsCompanion(
      id: Value(id),
      athleteId: Value(athleteId),
      exerciseId: Value(exerciseId),
      recordType: Value(recordType),
      value: Value(value),
      weight: weight == null && nullToAbsent
          ? const Value.absent()
          : Value(weight),
      reps: reps == null && nullToAbsent ? const Value.absent() : Value(reps),
      unit: Value(unit),
      workoutSetId: workoutSetId == null && nullToAbsent
          ? const Value.absent()
          : Value(workoutSetId),
      achievedAt: Value(achievedAt),
      createdAt: Value(createdAt),
    );
  }

  factory PersonalRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PersonalRecord(
      id: serializer.fromJson<String>(json['id']),
      athleteId: serializer.fromJson<String>(json['athleteId']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      recordType: $PersonalRecordsTable.$converterrecordType.fromJson(
        serializer.fromJson<String>(json['recordType']),
      ),
      value: serializer.fromJson<double>(json['value']),
      weight: serializer.fromJson<double?>(json['weight']),
      reps: serializer.fromJson<int?>(json['reps']),
      unit: $PersonalRecordsTable.$converterunit.fromJson(
        serializer.fromJson<String>(json['unit']),
      ),
      workoutSetId: serializer.fromJson<String?>(json['workoutSetId']),
      achievedAt: serializer.fromJson<DateTime>(json['achievedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'athleteId': serializer.toJson<String>(athleteId),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'recordType': serializer.toJson<String>(
        $PersonalRecordsTable.$converterrecordType.toJson(recordType),
      ),
      'value': serializer.toJson<double>(value),
      'weight': serializer.toJson<double?>(weight),
      'reps': serializer.toJson<int?>(reps),
      'unit': serializer.toJson<String>(
        $PersonalRecordsTable.$converterunit.toJson(unit),
      ),
      'workoutSetId': serializer.toJson<String?>(workoutSetId),
      'achievedAt': serializer.toJson<DateTime>(achievedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PersonalRecord copyWith({
    String? id,
    String? athleteId,
    String? exerciseId,
    PersonalRecordType? recordType,
    double? value,
    Value<double?> weight = const Value.absent(),
    Value<int?> reps = const Value.absent(),
    WeightUnit? unit,
    Value<String?> workoutSetId = const Value.absent(),
    DateTime? achievedAt,
    DateTime? createdAt,
  }) => PersonalRecord(
    id: id ?? this.id,
    athleteId: athleteId ?? this.athleteId,
    exerciseId: exerciseId ?? this.exerciseId,
    recordType: recordType ?? this.recordType,
    value: value ?? this.value,
    weight: weight.present ? weight.value : this.weight,
    reps: reps.present ? reps.value : this.reps,
    unit: unit ?? this.unit,
    workoutSetId: workoutSetId.present ? workoutSetId.value : this.workoutSetId,
    achievedAt: achievedAt ?? this.achievedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  PersonalRecord copyWithCompanion(PersonalRecordsCompanion data) {
    return PersonalRecord(
      id: data.id.present ? data.id.value : this.id,
      athleteId: data.athleteId.present ? data.athleteId.value : this.athleteId,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      recordType: data.recordType.present
          ? data.recordType.value
          : this.recordType,
      value: data.value.present ? data.value.value : this.value,
      weight: data.weight.present ? data.weight.value : this.weight,
      reps: data.reps.present ? data.reps.value : this.reps,
      unit: data.unit.present ? data.unit.value : this.unit,
      workoutSetId: data.workoutSetId.present
          ? data.workoutSetId.value
          : this.workoutSetId,
      achievedAt: data.achievedAt.present
          ? data.achievedAt.value
          : this.achievedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PersonalRecord(')
          ..write('id: $id, ')
          ..write('athleteId: $athleteId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('recordType: $recordType, ')
          ..write('value: $value, ')
          ..write('weight: $weight, ')
          ..write('reps: $reps, ')
          ..write('unit: $unit, ')
          ..write('workoutSetId: $workoutSetId, ')
          ..write('achievedAt: $achievedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    athleteId,
    exerciseId,
    recordType,
    value,
    weight,
    reps,
    unit,
    workoutSetId,
    achievedAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PersonalRecord &&
          other.id == this.id &&
          other.athleteId == this.athleteId &&
          other.exerciseId == this.exerciseId &&
          other.recordType == this.recordType &&
          other.value == this.value &&
          other.weight == this.weight &&
          other.reps == this.reps &&
          other.unit == this.unit &&
          other.workoutSetId == this.workoutSetId &&
          other.achievedAt == this.achievedAt &&
          other.createdAt == this.createdAt);
}

class PersonalRecordsCompanion extends UpdateCompanion<PersonalRecord> {
  final Value<String> id;
  final Value<String> athleteId;
  final Value<String> exerciseId;
  final Value<PersonalRecordType> recordType;
  final Value<double> value;
  final Value<double?> weight;
  final Value<int?> reps;
  final Value<WeightUnit> unit;
  final Value<String?> workoutSetId;
  final Value<DateTime> achievedAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const PersonalRecordsCompanion({
    this.id = const Value.absent(),
    this.athleteId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.recordType = const Value.absent(),
    this.value = const Value.absent(),
    this.weight = const Value.absent(),
    this.reps = const Value.absent(),
    this.unit = const Value.absent(),
    this.workoutSetId = const Value.absent(),
    this.achievedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PersonalRecordsCompanion.insert({
    this.id = const Value.absent(),
    required String athleteId,
    required String exerciseId,
    required PersonalRecordType recordType,
    required double value,
    this.weight = const Value.absent(),
    this.reps = const Value.absent(),
    required WeightUnit unit,
    this.workoutSetId = const Value.absent(),
    required DateTime achievedAt,
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : athleteId = Value(athleteId),
       exerciseId = Value(exerciseId),
       recordType = Value(recordType),
       value = Value(value),
       unit = Value(unit),
       achievedAt = Value(achievedAt);
  static Insertable<PersonalRecord> custom({
    Expression<String>? id,
    Expression<String>? athleteId,
    Expression<String>? exerciseId,
    Expression<String>? recordType,
    Expression<double>? value,
    Expression<double>? weight,
    Expression<int>? reps,
    Expression<String>? unit,
    Expression<String>? workoutSetId,
    Expression<DateTime>? achievedAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (athleteId != null) 'athlete_id': athleteId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (recordType != null) 'record_type': recordType,
      if (value != null) 'value': value,
      if (weight != null) 'weight': weight,
      if (reps != null) 'reps': reps,
      if (unit != null) 'unit': unit,
      if (workoutSetId != null) 'workout_set_id': workoutSetId,
      if (achievedAt != null) 'achieved_at': achievedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PersonalRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? athleteId,
    Value<String>? exerciseId,
    Value<PersonalRecordType>? recordType,
    Value<double>? value,
    Value<double?>? weight,
    Value<int?>? reps,
    Value<WeightUnit>? unit,
    Value<String?>? workoutSetId,
    Value<DateTime>? achievedAt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return PersonalRecordsCompanion(
      id: id ?? this.id,
      athleteId: athleteId ?? this.athleteId,
      exerciseId: exerciseId ?? this.exerciseId,
      recordType: recordType ?? this.recordType,
      value: value ?? this.value,
      weight: weight ?? this.weight,
      reps: reps ?? this.reps,
      unit: unit ?? this.unit,
      workoutSetId: workoutSetId ?? this.workoutSetId,
      achievedAt: achievedAt ?? this.achievedAt,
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
    if (athleteId.present) {
      map['athlete_id'] = Variable<String>(athleteId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (recordType.present) {
      map['record_type'] = Variable<String>(
        $PersonalRecordsTable.$converterrecordType.toSql(recordType.value),
      );
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (weight.present) {
      map['weight'] = Variable<double>(weight.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(
        $PersonalRecordsTable.$converterunit.toSql(unit.value),
      );
    }
    if (workoutSetId.present) {
      map['workout_set_id'] = Variable<String>(workoutSetId.value);
    }
    if (achievedAt.present) {
      map['achieved_at'] = Variable<DateTime>(achievedAt.value);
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
    return (StringBuffer('PersonalRecordsCompanion(')
          ..write('id: $id, ')
          ..write('athleteId: $athleteId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('recordType: $recordType, ')
          ..write('value: $value, ')
          ..write('weight: $weight, ')
          ..write('reps: $reps, ')
          ..write('unit: $unit, ')
          ..write('workoutSetId: $workoutSetId, ')
          ..write('achievedAt: $achievedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProgressionRecommendationsTable extends ProgressionRecommendations
    with
        TableInfo<$ProgressionRecommendationsTable, ProgressionRecommendation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProgressionRecommendationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _athleteIdMeta = const VerificationMeta(
    'athleteId',
  );
  @override
  late final GeneratedColumn<String> athleteId = GeneratedColumn<String>(
    'athlete_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES athletes (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exercises (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _basedOnSessionIdMeta = const VerificationMeta(
    'basedOnSessionId',
  );
  @override
  late final GeneratedColumn<String> basedOnSessionId = GeneratedColumn<String>(
    'based_on_session_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_sessions (id) ON DELETE SET NULL',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<RecommendationKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<RecommendationKind>(
        $ProgressionRecommendationsTable.$converterkind,
      );
  static const VerificationMeta _currentWeightMeta = const VerificationMeta(
    'currentWeight',
  );
  @override
  late final GeneratedColumn<double> currentWeight = GeneratedColumn<double>(
    'current_weight',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proposedWeightMeta = const VerificationMeta(
    'proposedWeight',
  );
  @override
  late final GeneratedColumn<double> proposedWeight = GeneratedColumn<double>(
    'proposed_weight',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proposedSetsMeta = const VerificationMeta(
    'proposedSets',
  );
  @override
  late final GeneratedColumn<int> proposedSets = GeneratedColumn<int>(
    'proposed_sets',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<WeightUnit, String> unit =
      GeneratedColumn<String>(
        'unit',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<WeightUnit>(
        $ProgressionRecommendationsTable.$converterunit,
      );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  explanation =
      GeneratedColumn<String>(
        'explanation',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<String>>(
        $ProgressionRecommendationsTable.$converterexplanation,
      );
  @override
  late final GeneratedColumnWithTypeConverter<RecommendationStatus, String>
  status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<RecommendationStatus>(
        $ProgressionRecommendationsTable.$converterstatus,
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
    requiredDuringInsert: false,
    clientDefault: nowUtc,
  );
  static const VerificationMeta _decidedAtMeta = const VerificationMeta(
    'decidedAt',
  );
  @override
  late final GeneratedColumn<DateTime> decidedAt = GeneratedColumn<DateTime>(
    'decided_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    athleteId,
    exerciseId,
    basedOnSessionId,
    kind,
    currentWeight,
    proposedWeight,
    proposedSets,
    unit,
    explanation,
    status,
    createdAt,
    decidedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'progression_recommendations';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProgressionRecommendation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('athlete_id')) {
      context.handle(
        _athleteIdMeta,
        athleteId.isAcceptableOrUnknown(data['athlete_id']!, _athleteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_athleteIdMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('based_on_session_id')) {
      context.handle(
        _basedOnSessionIdMeta,
        basedOnSessionId.isAcceptableOrUnknown(
          data['based_on_session_id']!,
          _basedOnSessionIdMeta,
        ),
      );
    }
    if (data.containsKey('current_weight')) {
      context.handle(
        _currentWeightMeta,
        currentWeight.isAcceptableOrUnknown(
          data['current_weight']!,
          _currentWeightMeta,
        ),
      );
    }
    if (data.containsKey('proposed_weight')) {
      context.handle(
        _proposedWeightMeta,
        proposedWeight.isAcceptableOrUnknown(
          data['proposed_weight']!,
          _proposedWeightMeta,
        ),
      );
    }
    if (data.containsKey('proposed_sets')) {
      context.handle(
        _proposedSetsMeta,
        proposedSets.isAcceptableOrUnknown(
          data['proposed_sets']!,
          _proposedSetsMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('decided_at')) {
      context.handle(
        _decidedAtMeta,
        decidedAt.isAcceptableOrUnknown(data['decided_at']!, _decidedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProgressionRecommendation map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProgressionRecommendation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      athleteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}athlete_id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      basedOnSessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}based_on_session_id'],
      ),
      kind: $ProgressionRecommendationsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      currentWeight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}current_weight'],
      ),
      proposedWeight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}proposed_weight'],
      ),
      proposedSets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}proposed_sets'],
      ),
      unit: $ProgressionRecommendationsTable.$converterunit.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}unit'],
        )!,
      ),
      explanation: $ProgressionRecommendationsTable.$converterexplanation
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}explanation'],
            )!,
          ),
      status: $ProgressionRecommendationsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      decidedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}decided_at'],
      ),
    );
  }

  @override
  $ProgressionRecommendationsTable createAlias(String alias) {
    return $ProgressionRecommendationsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<RecommendationKind, String, String> $converterkind =
      const EnumNameConverter<RecommendationKind>(RecommendationKind.values);
  static JsonTypeConverter2<WeightUnit, String, String> $converterunit =
      const EnumNameConverter<WeightUnit>(WeightUnit.values);
  static TypeConverter<List<String>, String> $converterexplanation =
      const StringListConverter();
  static JsonTypeConverter2<RecommendationStatus, String, String>
  $converterstatus = const EnumNameConverter<RecommendationStatus>(
    RecommendationStatus.values,
  );
}

class ProgressionRecommendation extends DataClass
    implements Insertable<ProgressionRecommendation> {
  final String id;
  final String athleteId;
  final String exerciseId;
  final String? basedOnSessionId;
  final RecommendationKind kind;
  final double? currentWeight;
  final double? proposedWeight;
  final int? proposedSets;
  final WeightUnit unit;

  /// Human-readable reasons, one per rule that fired.
  final List<String> explanation;
  final RecommendationStatus status;
  final DateTime createdAt;
  final DateTime? decidedAt;
  const ProgressionRecommendation({
    required this.id,
    required this.athleteId,
    required this.exerciseId,
    this.basedOnSessionId,
    required this.kind,
    this.currentWeight,
    this.proposedWeight,
    this.proposedSets,
    required this.unit,
    required this.explanation,
    required this.status,
    required this.createdAt,
    this.decidedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['athlete_id'] = Variable<String>(athleteId);
    map['exercise_id'] = Variable<String>(exerciseId);
    if (!nullToAbsent || basedOnSessionId != null) {
      map['based_on_session_id'] = Variable<String>(basedOnSessionId);
    }
    {
      map['kind'] = Variable<String>(
        $ProgressionRecommendationsTable.$converterkind.toSql(kind),
      );
    }
    if (!nullToAbsent || currentWeight != null) {
      map['current_weight'] = Variable<double>(currentWeight);
    }
    if (!nullToAbsent || proposedWeight != null) {
      map['proposed_weight'] = Variable<double>(proposedWeight);
    }
    if (!nullToAbsent || proposedSets != null) {
      map['proposed_sets'] = Variable<int>(proposedSets);
    }
    {
      map['unit'] = Variable<String>(
        $ProgressionRecommendationsTable.$converterunit.toSql(unit),
      );
    }
    {
      map['explanation'] = Variable<String>(
        $ProgressionRecommendationsTable.$converterexplanation.toSql(
          explanation,
        ),
      );
    }
    {
      map['status'] = Variable<String>(
        $ProgressionRecommendationsTable.$converterstatus.toSql(status),
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || decidedAt != null) {
      map['decided_at'] = Variable<DateTime>(decidedAt);
    }
    return map;
  }

  ProgressionRecommendationsCompanion toCompanion(bool nullToAbsent) {
    return ProgressionRecommendationsCompanion(
      id: Value(id),
      athleteId: Value(athleteId),
      exerciseId: Value(exerciseId),
      basedOnSessionId: basedOnSessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(basedOnSessionId),
      kind: Value(kind),
      currentWeight: currentWeight == null && nullToAbsent
          ? const Value.absent()
          : Value(currentWeight),
      proposedWeight: proposedWeight == null && nullToAbsent
          ? const Value.absent()
          : Value(proposedWeight),
      proposedSets: proposedSets == null && nullToAbsent
          ? const Value.absent()
          : Value(proposedSets),
      unit: Value(unit),
      explanation: Value(explanation),
      status: Value(status),
      createdAt: Value(createdAt),
      decidedAt: decidedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(decidedAt),
    );
  }

  factory ProgressionRecommendation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProgressionRecommendation(
      id: serializer.fromJson<String>(json['id']),
      athleteId: serializer.fromJson<String>(json['athleteId']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      basedOnSessionId: serializer.fromJson<String?>(json['basedOnSessionId']),
      kind: $ProgressionRecommendationsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      currentWeight: serializer.fromJson<double?>(json['currentWeight']),
      proposedWeight: serializer.fromJson<double?>(json['proposedWeight']),
      proposedSets: serializer.fromJson<int?>(json['proposedSets']),
      unit: $ProgressionRecommendationsTable.$converterunit.fromJson(
        serializer.fromJson<String>(json['unit']),
      ),
      explanation: serializer.fromJson<List<String>>(json['explanation']),
      status: $ProgressionRecommendationsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      decidedAt: serializer.fromJson<DateTime?>(json['decidedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'athleteId': serializer.toJson<String>(athleteId),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'basedOnSessionId': serializer.toJson<String?>(basedOnSessionId),
      'kind': serializer.toJson<String>(
        $ProgressionRecommendationsTable.$converterkind.toJson(kind),
      ),
      'currentWeight': serializer.toJson<double?>(currentWeight),
      'proposedWeight': serializer.toJson<double?>(proposedWeight),
      'proposedSets': serializer.toJson<int?>(proposedSets),
      'unit': serializer.toJson<String>(
        $ProgressionRecommendationsTable.$converterunit.toJson(unit),
      ),
      'explanation': serializer.toJson<List<String>>(explanation),
      'status': serializer.toJson<String>(
        $ProgressionRecommendationsTable.$converterstatus.toJson(status),
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'decidedAt': serializer.toJson<DateTime?>(decidedAt),
    };
  }

  ProgressionRecommendation copyWith({
    String? id,
    String? athleteId,
    String? exerciseId,
    Value<String?> basedOnSessionId = const Value.absent(),
    RecommendationKind? kind,
    Value<double?> currentWeight = const Value.absent(),
    Value<double?> proposedWeight = const Value.absent(),
    Value<int?> proposedSets = const Value.absent(),
    WeightUnit? unit,
    List<String>? explanation,
    RecommendationStatus? status,
    DateTime? createdAt,
    Value<DateTime?> decidedAt = const Value.absent(),
  }) => ProgressionRecommendation(
    id: id ?? this.id,
    athleteId: athleteId ?? this.athleteId,
    exerciseId: exerciseId ?? this.exerciseId,
    basedOnSessionId: basedOnSessionId.present
        ? basedOnSessionId.value
        : this.basedOnSessionId,
    kind: kind ?? this.kind,
    currentWeight: currentWeight.present
        ? currentWeight.value
        : this.currentWeight,
    proposedWeight: proposedWeight.present
        ? proposedWeight.value
        : this.proposedWeight,
    proposedSets: proposedSets.present ? proposedSets.value : this.proposedSets,
    unit: unit ?? this.unit,
    explanation: explanation ?? this.explanation,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    decidedAt: decidedAt.present ? decidedAt.value : this.decidedAt,
  );
  ProgressionRecommendation copyWithCompanion(
    ProgressionRecommendationsCompanion data,
  ) {
    return ProgressionRecommendation(
      id: data.id.present ? data.id.value : this.id,
      athleteId: data.athleteId.present ? data.athleteId.value : this.athleteId,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      basedOnSessionId: data.basedOnSessionId.present
          ? data.basedOnSessionId.value
          : this.basedOnSessionId,
      kind: data.kind.present ? data.kind.value : this.kind,
      currentWeight: data.currentWeight.present
          ? data.currentWeight.value
          : this.currentWeight,
      proposedWeight: data.proposedWeight.present
          ? data.proposedWeight.value
          : this.proposedWeight,
      proposedSets: data.proposedSets.present
          ? data.proposedSets.value
          : this.proposedSets,
      unit: data.unit.present ? data.unit.value : this.unit,
      explanation: data.explanation.present
          ? data.explanation.value
          : this.explanation,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      decidedAt: data.decidedAt.present ? data.decidedAt.value : this.decidedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProgressionRecommendation(')
          ..write('id: $id, ')
          ..write('athleteId: $athleteId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('basedOnSessionId: $basedOnSessionId, ')
          ..write('kind: $kind, ')
          ..write('currentWeight: $currentWeight, ')
          ..write('proposedWeight: $proposedWeight, ')
          ..write('proposedSets: $proposedSets, ')
          ..write('unit: $unit, ')
          ..write('explanation: $explanation, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('decidedAt: $decidedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    athleteId,
    exerciseId,
    basedOnSessionId,
    kind,
    currentWeight,
    proposedWeight,
    proposedSets,
    unit,
    explanation,
    status,
    createdAt,
    decidedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProgressionRecommendation &&
          other.id == this.id &&
          other.athleteId == this.athleteId &&
          other.exerciseId == this.exerciseId &&
          other.basedOnSessionId == this.basedOnSessionId &&
          other.kind == this.kind &&
          other.currentWeight == this.currentWeight &&
          other.proposedWeight == this.proposedWeight &&
          other.proposedSets == this.proposedSets &&
          other.unit == this.unit &&
          other.explanation == this.explanation &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.decidedAt == this.decidedAt);
}

class ProgressionRecommendationsCompanion
    extends UpdateCompanion<ProgressionRecommendation> {
  final Value<String> id;
  final Value<String> athleteId;
  final Value<String> exerciseId;
  final Value<String?> basedOnSessionId;
  final Value<RecommendationKind> kind;
  final Value<double?> currentWeight;
  final Value<double?> proposedWeight;
  final Value<int?> proposedSets;
  final Value<WeightUnit> unit;
  final Value<List<String>> explanation;
  final Value<RecommendationStatus> status;
  final Value<DateTime> createdAt;
  final Value<DateTime?> decidedAt;
  final Value<int> rowid;
  const ProgressionRecommendationsCompanion({
    this.id = const Value.absent(),
    this.athleteId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.basedOnSessionId = const Value.absent(),
    this.kind = const Value.absent(),
    this.currentWeight = const Value.absent(),
    this.proposedWeight = const Value.absent(),
    this.proposedSets = const Value.absent(),
    this.unit = const Value.absent(),
    this.explanation = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.decidedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProgressionRecommendationsCompanion.insert({
    this.id = const Value.absent(),
    required String athleteId,
    required String exerciseId,
    this.basedOnSessionId = const Value.absent(),
    required RecommendationKind kind,
    this.currentWeight = const Value.absent(),
    this.proposedWeight = const Value.absent(),
    this.proposedSets = const Value.absent(),
    required WeightUnit unit,
    required List<String> explanation,
    required RecommendationStatus status,
    this.createdAt = const Value.absent(),
    this.decidedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : athleteId = Value(athleteId),
       exerciseId = Value(exerciseId),
       kind = Value(kind),
       unit = Value(unit),
       explanation = Value(explanation),
       status = Value(status);
  static Insertable<ProgressionRecommendation> custom({
    Expression<String>? id,
    Expression<String>? athleteId,
    Expression<String>? exerciseId,
    Expression<String>? basedOnSessionId,
    Expression<String>? kind,
    Expression<double>? currentWeight,
    Expression<double>? proposedWeight,
    Expression<int>? proposedSets,
    Expression<String>? unit,
    Expression<String>? explanation,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? decidedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (athleteId != null) 'athlete_id': athleteId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (basedOnSessionId != null) 'based_on_session_id': basedOnSessionId,
      if (kind != null) 'kind': kind,
      if (currentWeight != null) 'current_weight': currentWeight,
      if (proposedWeight != null) 'proposed_weight': proposedWeight,
      if (proposedSets != null) 'proposed_sets': proposedSets,
      if (unit != null) 'unit': unit,
      if (explanation != null) 'explanation': explanation,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (decidedAt != null) 'decided_at': decidedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProgressionRecommendationsCompanion copyWith({
    Value<String>? id,
    Value<String>? athleteId,
    Value<String>? exerciseId,
    Value<String?>? basedOnSessionId,
    Value<RecommendationKind>? kind,
    Value<double?>? currentWeight,
    Value<double?>? proposedWeight,
    Value<int?>? proposedSets,
    Value<WeightUnit>? unit,
    Value<List<String>>? explanation,
    Value<RecommendationStatus>? status,
    Value<DateTime>? createdAt,
    Value<DateTime?>? decidedAt,
    Value<int>? rowid,
  }) {
    return ProgressionRecommendationsCompanion(
      id: id ?? this.id,
      athleteId: athleteId ?? this.athleteId,
      exerciseId: exerciseId ?? this.exerciseId,
      basedOnSessionId: basedOnSessionId ?? this.basedOnSessionId,
      kind: kind ?? this.kind,
      currentWeight: currentWeight ?? this.currentWeight,
      proposedWeight: proposedWeight ?? this.proposedWeight,
      proposedSets: proposedSets ?? this.proposedSets,
      unit: unit ?? this.unit,
      explanation: explanation ?? this.explanation,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      decidedAt: decidedAt ?? this.decidedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (athleteId.present) {
      map['athlete_id'] = Variable<String>(athleteId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (basedOnSessionId.present) {
      map['based_on_session_id'] = Variable<String>(basedOnSessionId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $ProgressionRecommendationsTable.$converterkind.toSql(kind.value),
      );
    }
    if (currentWeight.present) {
      map['current_weight'] = Variable<double>(currentWeight.value);
    }
    if (proposedWeight.present) {
      map['proposed_weight'] = Variable<double>(proposedWeight.value);
    }
    if (proposedSets.present) {
      map['proposed_sets'] = Variable<int>(proposedSets.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(
        $ProgressionRecommendationsTable.$converterunit.toSql(unit.value),
      );
    }
    if (explanation.present) {
      map['explanation'] = Variable<String>(
        $ProgressionRecommendationsTable.$converterexplanation.toSql(
          explanation.value,
        ),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $ProgressionRecommendationsTable.$converterstatus.toSql(status.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (decidedAt.present) {
      map['decided_at'] = Variable<DateTime>(decidedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProgressionRecommendationsCompanion(')
          ..write('id: $id, ')
          ..write('athleteId: $athleteId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('basedOnSessionId: $basedOnSessionId, ')
          ..write('kind: $kind, ')
          ..write('currentWeight: $currentWeight, ')
          ..write('proposedWeight: $proposedWeight, ')
          ..write('proposedSets: $proposedSets, ')
          ..write('unit: $unit, ')
          ..write('explanation: $explanation, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('decidedAt: $decidedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CardioSessionsTable extends CardioSessions
    with TableInfo<$CardioSessionsTable, CardioSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardioSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    requiredDuringInsert: false,
    clientDefault: nowUtc,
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
    requiredDuringInsert: false,
    clientDefault: nowUtc,
  );
  static const VerificationMeta _editedAtMeta = const VerificationMeta(
    'editedAt',
  );
  @override
  late final GeneratedColumn<DateTime> editedAt = GeneratedColumn<DateTime>(
    'edited_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _athleteIdMeta = const VerificationMeta(
    'athleteId',
  );
  @override
  late final GeneratedColumn<String> athleteId = GeneratedColumn<String>(
    'athlete_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES athletes (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _scheduledWorkoutIdMeta =
      const VerificationMeta('scheduledWorkoutId');
  @override
  late final GeneratedColumn<String> scheduledWorkoutId =
      GeneratedColumn<String>(
        'scheduled_workout_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES scheduled_workouts (id) ON DELETE SET NULL',
        ),
      );
  static const VerificationMeta _workoutSessionIdMeta = const VerificationMeta(
    'workoutSessionId',
  );
  @override
  late final GeneratedColumn<String> workoutSessionId = GeneratedColumn<String>(
    'workout_session_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_sessions (id) ON DELETE SET NULL',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<CardioModality, String> modality =
      GeneratedColumn<String>(
        'modality',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CardioModality>($CardioSessionsTable.$convertermodality);
  static const VerificationMeta _modalityLabelMeta = const VerificationMeta(
    'modalityLabel',
  );
  @override
  late final GeneratedColumn<String> modalityLabel = GeneratedColumn<String>(
    'modality_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, String> performedOn =
      GeneratedColumn<String>(
        'performed_on',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>($CardioSessionsTable.$converterperformedOn);
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    false,
    check: () => ComparableExpr(durationSeconds).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _distanceMetersMeta = const VerificationMeta(
    'distanceMeters',
  );
  @override
  late final GeneratedColumn<double> distanceMeters = GeneratedColumn<double>(
    'distance_meters',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _avgHeartRateMeta = const VerificationMeta(
    'avgHeartRate',
  );
  @override
  late final GeneratedColumn<int> avgHeartRate = GeneratedColumn<int>(
    'avg_heart_rate',
    aliasedName,
    true,
    check: () => ComparableExpr(avgHeartRate).isBetweenValues(25, 250),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maxHeartRateMeta = const VerificationMeta(
    'maxHeartRate',
  );
  @override
  late final GeneratedColumn<int> maxHeartRate = GeneratedColumn<int>(
    'max_heart_rate',
    aliasedName,
    true,
    check: () => ComparableExpr(maxHeartRate).isBetweenValues(25, 250),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sessionRpeMeta = const VerificationMeta(
    'sessionRpe',
  );
  @override
  late final GeneratedColumn<int> sessionRpe = GeneratedColumn<int>(
    'session_rpe',
    aliasedName,
    true,
    check: () => ComparableExpr(sessionRpe).isBetweenValues(1, 10),
    type: DriftSqlType.int,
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
    id,
    createdAt,
    updatedAt,
    editedAt,
    athleteId,
    scheduledWorkoutId,
    workoutSessionId,
    modality,
    modalityLabel,
    performedOn,
    startedAt,
    durationSeconds,
    distanceMeters,
    avgHeartRate,
    maxHeartRate,
    sessionRpe,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cardio_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<CardioSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('edited_at')) {
      context.handle(
        _editedAtMeta,
        editedAt.isAcceptableOrUnknown(data['edited_at']!, _editedAtMeta),
      );
    }
    if (data.containsKey('athlete_id')) {
      context.handle(
        _athleteIdMeta,
        athleteId.isAcceptableOrUnknown(data['athlete_id']!, _athleteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_athleteIdMeta);
    }
    if (data.containsKey('scheduled_workout_id')) {
      context.handle(
        _scheduledWorkoutIdMeta,
        scheduledWorkoutId.isAcceptableOrUnknown(
          data['scheduled_workout_id']!,
          _scheduledWorkoutIdMeta,
        ),
      );
    }
    if (data.containsKey('workout_session_id')) {
      context.handle(
        _workoutSessionIdMeta,
        workoutSessionId.isAcceptableOrUnknown(
          data['workout_session_id']!,
          _workoutSessionIdMeta,
        ),
      );
    }
    if (data.containsKey('modality_label')) {
      context.handle(
        _modalityLabelMeta,
        modalityLabel.isAcceptableOrUnknown(
          data['modality_label']!,
          _modalityLabelMeta,
        ),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationSecondsMeta);
    }
    if (data.containsKey('distance_meters')) {
      context.handle(
        _distanceMetersMeta,
        distanceMeters.isAcceptableOrUnknown(
          data['distance_meters']!,
          _distanceMetersMeta,
        ),
      );
    }
    if (data.containsKey('avg_heart_rate')) {
      context.handle(
        _avgHeartRateMeta,
        avgHeartRate.isAcceptableOrUnknown(
          data['avg_heart_rate']!,
          _avgHeartRateMeta,
        ),
      );
    }
    if (data.containsKey('max_heart_rate')) {
      context.handle(
        _maxHeartRateMeta,
        maxHeartRate.isAcceptableOrUnknown(
          data['max_heart_rate']!,
          _maxHeartRateMeta,
        ),
      );
    }
    if (data.containsKey('session_rpe')) {
      context.handle(
        _sessionRpeMeta,
        sessionRpe.isAcceptableOrUnknown(data['session_rpe']!, _sessionRpeMeta),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CardioSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardioSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      editedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}edited_at'],
      ),
      athleteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}athlete_id'],
      )!,
      scheduledWorkoutId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scheduled_workout_id'],
      ),
      workoutSessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workout_session_id'],
      ),
      modality: $CardioSessionsTable.$convertermodality.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}modality'],
        )!,
      ),
      modalityLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modality_label'],
      ),
      performedOn: $CardioSessionsTable.$converterperformedOn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}performed_on'],
        )!,
      ),
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      ),
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      )!,
      distanceMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_meters'],
      ),
      avgHeartRate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}avg_heart_rate'],
      ),
      maxHeartRate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_heart_rate'],
      ),
      sessionRpe: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_rpe'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $CardioSessionsTable createAlias(String alias) {
    return $CardioSessionsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CardioModality, String, String> $convertermodality =
      const EnumNameConverter<CardioModality>(CardioModality.values);
  static TypeConverter<LocalDate, String> $converterperformedOn =
      const LocalDateConverter();
}

class CardioSession extends DataClass implements Insertable<CardioSession> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? editedAt;
  final String athleteId;
  final String? scheduledWorkoutId;

  /// Strength session this cardio block was done in, if any.
  final String? workoutSessionId;
  final CardioModality modality;
  final String? modalityLabel;
  final LocalDate performedOn;
  final DateTime? startedAt;
  final int durationSeconds;
  final double? distanceMeters;
  final int? avgHeartRate;
  final int? maxHeartRate;
  final int? sessionRpe;
  final String? notes;
  const CardioSession({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.editedAt,
    required this.athleteId,
    this.scheduledWorkoutId,
    this.workoutSessionId,
    required this.modality,
    this.modalityLabel,
    required this.performedOn,
    this.startedAt,
    required this.durationSeconds,
    this.distanceMeters,
    this.avgHeartRate,
    this.maxHeartRate,
    this.sessionRpe,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || editedAt != null) {
      map['edited_at'] = Variable<DateTime>(editedAt);
    }
    map['athlete_id'] = Variable<String>(athleteId);
    if (!nullToAbsent || scheduledWorkoutId != null) {
      map['scheduled_workout_id'] = Variable<String>(scheduledWorkoutId);
    }
    if (!nullToAbsent || workoutSessionId != null) {
      map['workout_session_id'] = Variable<String>(workoutSessionId);
    }
    {
      map['modality'] = Variable<String>(
        $CardioSessionsTable.$convertermodality.toSql(modality),
      );
    }
    if (!nullToAbsent || modalityLabel != null) {
      map['modality_label'] = Variable<String>(modalityLabel);
    }
    {
      map['performed_on'] = Variable<String>(
        $CardioSessionsTable.$converterperformedOn.toSql(performedOn),
      );
    }
    if (!nullToAbsent || startedAt != null) {
      map['started_at'] = Variable<DateTime>(startedAt);
    }
    map['duration_seconds'] = Variable<int>(durationSeconds);
    if (!nullToAbsent || distanceMeters != null) {
      map['distance_meters'] = Variable<double>(distanceMeters);
    }
    if (!nullToAbsent || avgHeartRate != null) {
      map['avg_heart_rate'] = Variable<int>(avgHeartRate);
    }
    if (!nullToAbsent || maxHeartRate != null) {
      map['max_heart_rate'] = Variable<int>(maxHeartRate);
    }
    if (!nullToAbsent || sessionRpe != null) {
      map['session_rpe'] = Variable<int>(sessionRpe);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  CardioSessionsCompanion toCompanion(bool nullToAbsent) {
    return CardioSessionsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      editedAt: editedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(editedAt),
      athleteId: Value(athleteId),
      scheduledWorkoutId: scheduledWorkoutId == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduledWorkoutId),
      workoutSessionId: workoutSessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(workoutSessionId),
      modality: Value(modality),
      modalityLabel: modalityLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(modalityLabel),
      performedOn: Value(performedOn),
      startedAt: startedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startedAt),
      durationSeconds: Value(durationSeconds),
      distanceMeters: distanceMeters == null && nullToAbsent
          ? const Value.absent()
          : Value(distanceMeters),
      avgHeartRate: avgHeartRate == null && nullToAbsent
          ? const Value.absent()
          : Value(avgHeartRate),
      maxHeartRate: maxHeartRate == null && nullToAbsent
          ? const Value.absent()
          : Value(maxHeartRate),
      sessionRpe: sessionRpe == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionRpe),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory CardioSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardioSession(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      editedAt: serializer.fromJson<DateTime?>(json['editedAt']),
      athleteId: serializer.fromJson<String>(json['athleteId']),
      scheduledWorkoutId: serializer.fromJson<String?>(
        json['scheduledWorkoutId'],
      ),
      workoutSessionId: serializer.fromJson<String?>(json['workoutSessionId']),
      modality: $CardioSessionsTable.$convertermodality.fromJson(
        serializer.fromJson<String>(json['modality']),
      ),
      modalityLabel: serializer.fromJson<String?>(json['modalityLabel']),
      performedOn: serializer.fromJson<LocalDate>(json['performedOn']),
      startedAt: serializer.fromJson<DateTime?>(json['startedAt']),
      durationSeconds: serializer.fromJson<int>(json['durationSeconds']),
      distanceMeters: serializer.fromJson<double?>(json['distanceMeters']),
      avgHeartRate: serializer.fromJson<int?>(json['avgHeartRate']),
      maxHeartRate: serializer.fromJson<int?>(json['maxHeartRate']),
      sessionRpe: serializer.fromJson<int?>(json['sessionRpe']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'editedAt': serializer.toJson<DateTime?>(editedAt),
      'athleteId': serializer.toJson<String>(athleteId),
      'scheduledWorkoutId': serializer.toJson<String?>(scheduledWorkoutId),
      'workoutSessionId': serializer.toJson<String?>(workoutSessionId),
      'modality': serializer.toJson<String>(
        $CardioSessionsTable.$convertermodality.toJson(modality),
      ),
      'modalityLabel': serializer.toJson<String?>(modalityLabel),
      'performedOn': serializer.toJson<LocalDate>(performedOn),
      'startedAt': serializer.toJson<DateTime?>(startedAt),
      'durationSeconds': serializer.toJson<int>(durationSeconds),
      'distanceMeters': serializer.toJson<double?>(distanceMeters),
      'avgHeartRate': serializer.toJson<int?>(avgHeartRate),
      'maxHeartRate': serializer.toJson<int?>(maxHeartRate),
      'sessionRpe': serializer.toJson<int?>(sessionRpe),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  CardioSession copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> editedAt = const Value.absent(),
    String? athleteId,
    Value<String?> scheduledWorkoutId = const Value.absent(),
    Value<String?> workoutSessionId = const Value.absent(),
    CardioModality? modality,
    Value<String?> modalityLabel = const Value.absent(),
    LocalDate? performedOn,
    Value<DateTime?> startedAt = const Value.absent(),
    int? durationSeconds,
    Value<double?> distanceMeters = const Value.absent(),
    Value<int?> avgHeartRate = const Value.absent(),
    Value<int?> maxHeartRate = const Value.absent(),
    Value<int?> sessionRpe = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => CardioSession(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    editedAt: editedAt.present ? editedAt.value : this.editedAt,
    athleteId: athleteId ?? this.athleteId,
    scheduledWorkoutId: scheduledWorkoutId.present
        ? scheduledWorkoutId.value
        : this.scheduledWorkoutId,
    workoutSessionId: workoutSessionId.present
        ? workoutSessionId.value
        : this.workoutSessionId,
    modality: modality ?? this.modality,
    modalityLabel: modalityLabel.present
        ? modalityLabel.value
        : this.modalityLabel,
    performedOn: performedOn ?? this.performedOn,
    startedAt: startedAt.present ? startedAt.value : this.startedAt,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    distanceMeters: distanceMeters.present
        ? distanceMeters.value
        : this.distanceMeters,
    avgHeartRate: avgHeartRate.present ? avgHeartRate.value : this.avgHeartRate,
    maxHeartRate: maxHeartRate.present ? maxHeartRate.value : this.maxHeartRate,
    sessionRpe: sessionRpe.present ? sessionRpe.value : this.sessionRpe,
    notes: notes.present ? notes.value : this.notes,
  );
  CardioSession copyWithCompanion(CardioSessionsCompanion data) {
    return CardioSession(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      athleteId: data.athleteId.present ? data.athleteId.value : this.athleteId,
      scheduledWorkoutId: data.scheduledWorkoutId.present
          ? data.scheduledWorkoutId.value
          : this.scheduledWorkoutId,
      workoutSessionId: data.workoutSessionId.present
          ? data.workoutSessionId.value
          : this.workoutSessionId,
      modality: data.modality.present ? data.modality.value : this.modality,
      modalityLabel: data.modalityLabel.present
          ? data.modalityLabel.value
          : this.modalityLabel,
      performedOn: data.performedOn.present
          ? data.performedOn.value
          : this.performedOn,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      distanceMeters: data.distanceMeters.present
          ? data.distanceMeters.value
          : this.distanceMeters,
      avgHeartRate: data.avgHeartRate.present
          ? data.avgHeartRate.value
          : this.avgHeartRate,
      maxHeartRate: data.maxHeartRate.present
          ? data.maxHeartRate.value
          : this.maxHeartRate,
      sessionRpe: data.sessionRpe.present
          ? data.sessionRpe.value
          : this.sessionRpe,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardioSession(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('editedAt: $editedAt, ')
          ..write('athleteId: $athleteId, ')
          ..write('scheduledWorkoutId: $scheduledWorkoutId, ')
          ..write('workoutSessionId: $workoutSessionId, ')
          ..write('modality: $modality, ')
          ..write('modalityLabel: $modalityLabel, ')
          ..write('performedOn: $performedOn, ')
          ..write('startedAt: $startedAt, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('distanceMeters: $distanceMeters, ')
          ..write('avgHeartRate: $avgHeartRate, ')
          ..write('maxHeartRate: $maxHeartRate, ')
          ..write('sessionRpe: $sessionRpe, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    editedAt,
    athleteId,
    scheduledWorkoutId,
    workoutSessionId,
    modality,
    modalityLabel,
    performedOn,
    startedAt,
    durationSeconds,
    distanceMeters,
    avgHeartRate,
    maxHeartRate,
    sessionRpe,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardioSession &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.editedAt == this.editedAt &&
          other.athleteId == this.athleteId &&
          other.scheduledWorkoutId == this.scheduledWorkoutId &&
          other.workoutSessionId == this.workoutSessionId &&
          other.modality == this.modality &&
          other.modalityLabel == this.modalityLabel &&
          other.performedOn == this.performedOn &&
          other.startedAt == this.startedAt &&
          other.durationSeconds == this.durationSeconds &&
          other.distanceMeters == this.distanceMeters &&
          other.avgHeartRate == this.avgHeartRate &&
          other.maxHeartRate == this.maxHeartRate &&
          other.sessionRpe == this.sessionRpe &&
          other.notes == this.notes);
}

class CardioSessionsCompanion extends UpdateCompanion<CardioSession> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> editedAt;
  final Value<String> athleteId;
  final Value<String?> scheduledWorkoutId;
  final Value<String?> workoutSessionId;
  final Value<CardioModality> modality;
  final Value<String?> modalityLabel;
  final Value<LocalDate> performedOn;
  final Value<DateTime?> startedAt;
  final Value<int> durationSeconds;
  final Value<double?> distanceMeters;
  final Value<int?> avgHeartRate;
  final Value<int?> maxHeartRate;
  final Value<int?> sessionRpe;
  final Value<String?> notes;
  final Value<int> rowid;
  const CardioSessionsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.athleteId = const Value.absent(),
    this.scheduledWorkoutId = const Value.absent(),
    this.workoutSessionId = const Value.absent(),
    this.modality = const Value.absent(),
    this.modalityLabel = const Value.absent(),
    this.performedOn = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.distanceMeters = const Value.absent(),
    this.avgHeartRate = const Value.absent(),
    this.maxHeartRate = const Value.absent(),
    this.sessionRpe = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CardioSessionsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.editedAt = const Value.absent(),
    required String athleteId,
    this.scheduledWorkoutId = const Value.absent(),
    this.workoutSessionId = const Value.absent(),
    required CardioModality modality,
    this.modalityLabel = const Value.absent(),
    required LocalDate performedOn,
    this.startedAt = const Value.absent(),
    required int durationSeconds,
    this.distanceMeters = const Value.absent(),
    this.avgHeartRate = const Value.absent(),
    this.maxHeartRate = const Value.absent(),
    this.sessionRpe = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : athleteId = Value(athleteId),
       modality = Value(modality),
       performedOn = Value(performedOn),
       durationSeconds = Value(durationSeconds);
  static Insertable<CardioSession> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? editedAt,
    Expression<String>? athleteId,
    Expression<String>? scheduledWorkoutId,
    Expression<String>? workoutSessionId,
    Expression<String>? modality,
    Expression<String>? modalityLabel,
    Expression<String>? performedOn,
    Expression<DateTime>? startedAt,
    Expression<int>? durationSeconds,
    Expression<double>? distanceMeters,
    Expression<int>? avgHeartRate,
    Expression<int>? maxHeartRate,
    Expression<int>? sessionRpe,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (editedAt != null) 'edited_at': editedAt,
      if (athleteId != null) 'athlete_id': athleteId,
      if (scheduledWorkoutId != null)
        'scheduled_workout_id': scheduledWorkoutId,
      if (workoutSessionId != null) 'workout_session_id': workoutSessionId,
      if (modality != null) 'modality': modality,
      if (modalityLabel != null) 'modality_label': modalityLabel,
      if (performedOn != null) 'performed_on': performedOn,
      if (startedAt != null) 'started_at': startedAt,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (distanceMeters != null) 'distance_meters': distanceMeters,
      if (avgHeartRate != null) 'avg_heart_rate': avgHeartRate,
      if (maxHeartRate != null) 'max_heart_rate': maxHeartRate,
      if (sessionRpe != null) 'session_rpe': sessionRpe,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CardioSessionsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? editedAt,
    Value<String>? athleteId,
    Value<String?>? scheduledWorkoutId,
    Value<String?>? workoutSessionId,
    Value<CardioModality>? modality,
    Value<String?>? modalityLabel,
    Value<LocalDate>? performedOn,
    Value<DateTime?>? startedAt,
    Value<int>? durationSeconds,
    Value<double?>? distanceMeters,
    Value<int?>? avgHeartRate,
    Value<int?>? maxHeartRate,
    Value<int?>? sessionRpe,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return CardioSessionsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      editedAt: editedAt ?? this.editedAt,
      athleteId: athleteId ?? this.athleteId,
      scheduledWorkoutId: scheduledWorkoutId ?? this.scheduledWorkoutId,
      workoutSessionId: workoutSessionId ?? this.workoutSessionId,
      modality: modality ?? this.modality,
      modalityLabel: modalityLabel ?? this.modalityLabel,
      performedOn: performedOn ?? this.performedOn,
      startedAt: startedAt ?? this.startedAt,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      avgHeartRate: avgHeartRate ?? this.avgHeartRate,
      maxHeartRate: maxHeartRate ?? this.maxHeartRate,
      sessionRpe: sessionRpe ?? this.sessionRpe,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (editedAt.present) {
      map['edited_at'] = Variable<DateTime>(editedAt.value);
    }
    if (athleteId.present) {
      map['athlete_id'] = Variable<String>(athleteId.value);
    }
    if (scheduledWorkoutId.present) {
      map['scheduled_workout_id'] = Variable<String>(scheduledWorkoutId.value);
    }
    if (workoutSessionId.present) {
      map['workout_session_id'] = Variable<String>(workoutSessionId.value);
    }
    if (modality.present) {
      map['modality'] = Variable<String>(
        $CardioSessionsTable.$convertermodality.toSql(modality.value),
      );
    }
    if (modalityLabel.present) {
      map['modality_label'] = Variable<String>(modalityLabel.value);
    }
    if (performedOn.present) {
      map['performed_on'] = Variable<String>(
        $CardioSessionsTable.$converterperformedOn.toSql(performedOn.value),
      );
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (distanceMeters.present) {
      map['distance_meters'] = Variable<double>(distanceMeters.value);
    }
    if (avgHeartRate.present) {
      map['avg_heart_rate'] = Variable<int>(avgHeartRate.value);
    }
    if (maxHeartRate.present) {
      map['max_heart_rate'] = Variable<int>(maxHeartRate.value);
    }
    if (sessionRpe.present) {
      map['session_rpe'] = Variable<int>(sessionRpe.value);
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
    return (StringBuffer('CardioSessionsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('editedAt: $editedAt, ')
          ..write('athleteId: $athleteId, ')
          ..write('scheduledWorkoutId: $scheduledWorkoutId, ')
          ..write('workoutSessionId: $workoutSessionId, ')
          ..write('modality: $modality, ')
          ..write('modalityLabel: $modalityLabel, ')
          ..write('performedOn: $performedOn, ')
          ..write('startedAt: $startedAt, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('distanceMeters: $distanceMeters, ')
          ..write('avgHeartRate: $avgHeartRate, ')
          ..write('maxHeartRate: $maxHeartRate, ')
          ..write('sessionRpe: $sessionRpe, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CardioIntervalsTable extends CardioIntervals
    with TableInfo<$CardioIntervalsTable, CardioInterval> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardioIntervalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _cardioSessionIdMeta = const VerificationMeta(
    'cardioSessionId',
  );
  @override
  late final GeneratedColumn<String> cardioSessionId = GeneratedColumn<String>(
    'cardio_session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cardio_sessions (id) ON DELETE CASCADE',
    ),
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
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<IntervalKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<IntervalKind>($CardioIntervalsTable.$converterkind);
  @override
  late final GeneratedColumnWithTypeConverter<CardioModality, String> modality =
      GeneratedColumn<String>(
        'modality',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CardioModality>($CardioIntervalsTable.$convertermodality);
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _distanceMetersMeta = const VerificationMeta(
    'distanceMeters',
  );
  @override
  late final GeneratedColumn<double> distanceMeters = GeneratedColumn<double>(
    'distance_meters',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rpeMeta = const VerificationMeta('rpe');
  @override
  late final GeneratedColumn<int> rpe = GeneratedColumn<int>(
    'rpe',
    aliasedName,
    true,
    type: DriftSqlType.int,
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
    id,
    cardioSessionId,
    sortOrder,
    kind,
    modality,
    durationSeconds,
    distanceMeters,
    rpe,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cardio_intervals';
  @override
  VerificationContext validateIntegrity(
    Insertable<CardioInterval> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('cardio_session_id')) {
      context.handle(
        _cardioSessionIdMeta,
        cardioSessionId.isAcceptableOrUnknown(
          data['cardio_session_id']!,
          _cardioSessionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cardioSessionIdMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationSecondsMeta);
    }
    if (data.containsKey('distance_meters')) {
      context.handle(
        _distanceMetersMeta,
        distanceMeters.isAcceptableOrUnknown(
          data['distance_meters']!,
          _distanceMetersMeta,
        ),
      );
    }
    if (data.containsKey('rpe')) {
      context.handle(
        _rpeMeta,
        rpe.isAcceptableOrUnknown(data['rpe']!, _rpeMeta),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CardioInterval map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardioInterval(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      cardioSessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cardio_session_id'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      kind: $CardioIntervalsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      modality: $CardioIntervalsTable.$convertermodality.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}modality'],
        )!,
      ),
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      )!,
      distanceMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_meters'],
      ),
      rpe: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rpe'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $CardioIntervalsTable createAlias(String alias) {
    return $CardioIntervalsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<IntervalKind, String, String> $converterkind =
      const EnumNameConverter<IntervalKind>(IntervalKind.values);
  static JsonTypeConverter2<CardioModality, String, String> $convertermodality =
      const EnumNameConverter<CardioModality>(CardioModality.values);
}

class CardioInterval extends DataClass implements Insertable<CardioInterval> {
  final String id;
  final String cardioSessionId;
  final int sortOrder;
  final IntervalKind kind;
  final CardioModality modality;
  final int durationSeconds;
  final double? distanceMeters;
  final int? rpe;
  final String? notes;
  const CardioInterval({
    required this.id,
    required this.cardioSessionId,
    required this.sortOrder,
    required this.kind,
    required this.modality,
    required this.durationSeconds,
    this.distanceMeters,
    this.rpe,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['cardio_session_id'] = Variable<String>(cardioSessionId);
    map['sort_order'] = Variable<int>(sortOrder);
    {
      map['kind'] = Variable<String>(
        $CardioIntervalsTable.$converterkind.toSql(kind),
      );
    }
    {
      map['modality'] = Variable<String>(
        $CardioIntervalsTable.$convertermodality.toSql(modality),
      );
    }
    map['duration_seconds'] = Variable<int>(durationSeconds);
    if (!nullToAbsent || distanceMeters != null) {
      map['distance_meters'] = Variable<double>(distanceMeters);
    }
    if (!nullToAbsent || rpe != null) {
      map['rpe'] = Variable<int>(rpe);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  CardioIntervalsCompanion toCompanion(bool nullToAbsent) {
    return CardioIntervalsCompanion(
      id: Value(id),
      cardioSessionId: Value(cardioSessionId),
      sortOrder: Value(sortOrder),
      kind: Value(kind),
      modality: Value(modality),
      durationSeconds: Value(durationSeconds),
      distanceMeters: distanceMeters == null && nullToAbsent
          ? const Value.absent()
          : Value(distanceMeters),
      rpe: rpe == null && nullToAbsent ? const Value.absent() : Value(rpe),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory CardioInterval.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardioInterval(
      id: serializer.fromJson<String>(json['id']),
      cardioSessionId: serializer.fromJson<String>(json['cardioSessionId']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      kind: $CardioIntervalsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      modality: $CardioIntervalsTable.$convertermodality.fromJson(
        serializer.fromJson<String>(json['modality']),
      ),
      durationSeconds: serializer.fromJson<int>(json['durationSeconds']),
      distanceMeters: serializer.fromJson<double?>(json['distanceMeters']),
      rpe: serializer.fromJson<int?>(json['rpe']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'cardioSessionId': serializer.toJson<String>(cardioSessionId),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'kind': serializer.toJson<String>(
        $CardioIntervalsTable.$converterkind.toJson(kind),
      ),
      'modality': serializer.toJson<String>(
        $CardioIntervalsTable.$convertermodality.toJson(modality),
      ),
      'durationSeconds': serializer.toJson<int>(durationSeconds),
      'distanceMeters': serializer.toJson<double?>(distanceMeters),
      'rpe': serializer.toJson<int?>(rpe),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  CardioInterval copyWith({
    String? id,
    String? cardioSessionId,
    int? sortOrder,
    IntervalKind? kind,
    CardioModality? modality,
    int? durationSeconds,
    Value<double?> distanceMeters = const Value.absent(),
    Value<int?> rpe = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => CardioInterval(
    id: id ?? this.id,
    cardioSessionId: cardioSessionId ?? this.cardioSessionId,
    sortOrder: sortOrder ?? this.sortOrder,
    kind: kind ?? this.kind,
    modality: modality ?? this.modality,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    distanceMeters: distanceMeters.present
        ? distanceMeters.value
        : this.distanceMeters,
    rpe: rpe.present ? rpe.value : this.rpe,
    notes: notes.present ? notes.value : this.notes,
  );
  CardioInterval copyWithCompanion(CardioIntervalsCompanion data) {
    return CardioInterval(
      id: data.id.present ? data.id.value : this.id,
      cardioSessionId: data.cardioSessionId.present
          ? data.cardioSessionId.value
          : this.cardioSessionId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      kind: data.kind.present ? data.kind.value : this.kind,
      modality: data.modality.present ? data.modality.value : this.modality,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      distanceMeters: data.distanceMeters.present
          ? data.distanceMeters.value
          : this.distanceMeters,
      rpe: data.rpe.present ? data.rpe.value : this.rpe,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardioInterval(')
          ..write('id: $id, ')
          ..write('cardioSessionId: $cardioSessionId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('kind: $kind, ')
          ..write('modality: $modality, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('distanceMeters: $distanceMeters, ')
          ..write('rpe: $rpe, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    cardioSessionId,
    sortOrder,
    kind,
    modality,
    durationSeconds,
    distanceMeters,
    rpe,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardioInterval &&
          other.id == this.id &&
          other.cardioSessionId == this.cardioSessionId &&
          other.sortOrder == this.sortOrder &&
          other.kind == this.kind &&
          other.modality == this.modality &&
          other.durationSeconds == this.durationSeconds &&
          other.distanceMeters == this.distanceMeters &&
          other.rpe == this.rpe &&
          other.notes == this.notes);
}

class CardioIntervalsCompanion extends UpdateCompanion<CardioInterval> {
  final Value<String> id;
  final Value<String> cardioSessionId;
  final Value<int> sortOrder;
  final Value<IntervalKind> kind;
  final Value<CardioModality> modality;
  final Value<int> durationSeconds;
  final Value<double?> distanceMeters;
  final Value<int?> rpe;
  final Value<String?> notes;
  final Value<int> rowid;
  const CardioIntervalsCompanion({
    this.id = const Value.absent(),
    this.cardioSessionId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.kind = const Value.absent(),
    this.modality = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.distanceMeters = const Value.absent(),
    this.rpe = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CardioIntervalsCompanion.insert({
    this.id = const Value.absent(),
    required String cardioSessionId,
    required int sortOrder,
    required IntervalKind kind,
    required CardioModality modality,
    required int durationSeconds,
    this.distanceMeters = const Value.absent(),
    this.rpe = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : cardioSessionId = Value(cardioSessionId),
       sortOrder = Value(sortOrder),
       kind = Value(kind),
       modality = Value(modality),
       durationSeconds = Value(durationSeconds);
  static Insertable<CardioInterval> custom({
    Expression<String>? id,
    Expression<String>? cardioSessionId,
    Expression<int>? sortOrder,
    Expression<String>? kind,
    Expression<String>? modality,
    Expression<int>? durationSeconds,
    Expression<double>? distanceMeters,
    Expression<int>? rpe,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cardioSessionId != null) 'cardio_session_id': cardioSessionId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (kind != null) 'kind': kind,
      if (modality != null) 'modality': modality,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (distanceMeters != null) 'distance_meters': distanceMeters,
      if (rpe != null) 'rpe': rpe,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CardioIntervalsCompanion copyWith({
    Value<String>? id,
    Value<String>? cardioSessionId,
    Value<int>? sortOrder,
    Value<IntervalKind>? kind,
    Value<CardioModality>? modality,
    Value<int>? durationSeconds,
    Value<double?>? distanceMeters,
    Value<int?>? rpe,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return CardioIntervalsCompanion(
      id: id ?? this.id,
      cardioSessionId: cardioSessionId ?? this.cardioSessionId,
      sortOrder: sortOrder ?? this.sortOrder,
      kind: kind ?? this.kind,
      modality: modality ?? this.modality,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      rpe: rpe ?? this.rpe,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (cardioSessionId.present) {
      map['cardio_session_id'] = Variable<String>(cardioSessionId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $CardioIntervalsTable.$converterkind.toSql(kind.value),
      );
    }
    if (modality.present) {
      map['modality'] = Variable<String>(
        $CardioIntervalsTable.$convertermodality.toSql(modality.value),
      );
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (distanceMeters.present) {
      map['distance_meters'] = Variable<double>(distanceMeters.value);
    }
    if (rpe.present) {
      map['rpe'] = Variable<int>(rpe.value);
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
    return (StringBuffer('CardioIntervalsCompanion(')
          ..write('id: $id, ')
          ..write('cardioSessionId: $cardioSessionId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('kind: $kind, ')
          ..write('modality: $modality, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('distanceMeters: $distanceMeters, ')
          ..write('rpe: $rpe, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SoccerPerformanceSessionsTable extends SoccerPerformanceSessions
    with TableInfo<$SoccerPerformanceSessionsTable, SoccerPerformanceSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SoccerPerformanceSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    requiredDuringInsert: false,
    clientDefault: nowUtc,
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
    requiredDuringInsert: false,
    clientDefault: nowUtc,
  );
  static const VerificationMeta _editedAtMeta = const VerificationMeta(
    'editedAt',
  );
  @override
  late final GeneratedColumn<DateTime> editedAt = GeneratedColumn<DateTime>(
    'edited_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _athleteIdMeta = const VerificationMeta(
    'athleteId',
  );
  @override
  late final GeneratedColumn<String> athleteId = GeneratedColumn<String>(
    'athlete_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES athletes (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _scheduledWorkoutIdMeta =
      const VerificationMeta('scheduledWorkoutId');
  @override
  late final GeneratedColumn<String> scheduledWorkoutId =
      GeneratedColumn<String>(
        'scheduled_workout_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES scheduled_workouts (id) ON DELETE SET NULL',
        ),
      );
  @override
  late final GeneratedColumnWithTypeConverter<SoccerSessionKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<SoccerSessionKind>(
        $SoccerPerformanceSessionsTable.$converterkind,
      );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, String> performedOn =
      GeneratedColumn<String>(
        'performed_on',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>(
        $SoccerPerformanceSessionsTable.$converterperformedOn,
      );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workSecondsMeta = const VerificationMeta(
    'workSeconds',
  );
  @override
  late final GeneratedColumn<int> workSeconds = GeneratedColumn<int>(
    'work_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recoverySecondsMeta = const VerificationMeta(
    'recoverySeconds',
  );
  @override
  late final GeneratedColumn<int> recoverySeconds = GeneratedColumn<int>(
    'recovery_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sessionRpeMeta = const VerificationMeta(
    'sessionRpe',
  );
  @override
  late final GeneratedColumn<int> sessionRpe = GeneratedColumn<int>(
    'session_rpe',
    aliasedName,
    true,
    check: () => ComparableExpr(sessionRpe).isBetweenValues(1, 10),
    type: DriftSqlType.int,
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
    id,
    createdAt,
    updatedAt,
    editedAt,
    athleteId,
    scheduledWorkoutId,
    kind,
    performedOn,
    durationSeconds,
    workSeconds,
    recoverySeconds,
    sessionRpe,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'soccer_performance_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<SoccerPerformanceSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('edited_at')) {
      context.handle(
        _editedAtMeta,
        editedAt.isAcceptableOrUnknown(data['edited_at']!, _editedAtMeta),
      );
    }
    if (data.containsKey('athlete_id')) {
      context.handle(
        _athleteIdMeta,
        athleteId.isAcceptableOrUnknown(data['athlete_id']!, _athleteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_athleteIdMeta);
    }
    if (data.containsKey('scheduled_workout_id')) {
      context.handle(
        _scheduledWorkoutIdMeta,
        scheduledWorkoutId.isAcceptableOrUnknown(
          data['scheduled_workout_id']!,
          _scheduledWorkoutIdMeta,
        ),
      );
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationSecondsMeta);
    }
    if (data.containsKey('work_seconds')) {
      context.handle(
        _workSecondsMeta,
        workSeconds.isAcceptableOrUnknown(
          data['work_seconds']!,
          _workSecondsMeta,
        ),
      );
    }
    if (data.containsKey('recovery_seconds')) {
      context.handle(
        _recoverySecondsMeta,
        recoverySeconds.isAcceptableOrUnknown(
          data['recovery_seconds']!,
          _recoverySecondsMeta,
        ),
      );
    }
    if (data.containsKey('session_rpe')) {
      context.handle(
        _sessionRpeMeta,
        sessionRpe.isAcceptableOrUnknown(data['session_rpe']!, _sessionRpeMeta),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SoccerPerformanceSession map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SoccerPerformanceSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      editedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}edited_at'],
      ),
      athleteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}athlete_id'],
      )!,
      scheduledWorkoutId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scheduled_workout_id'],
      ),
      kind: $SoccerPerformanceSessionsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      performedOn: $SoccerPerformanceSessionsTable.$converterperformedOn
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}performed_on'],
            )!,
          ),
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      )!,
      workSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}work_seconds'],
      ),
      recoverySeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recovery_seconds'],
      ),
      sessionRpe: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_rpe'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $SoccerPerformanceSessionsTable createAlias(String alias) {
    return $SoccerPerformanceSessionsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SoccerSessionKind, String, String> $converterkind =
      const EnumNameConverter<SoccerSessionKind>(SoccerSessionKind.values);
  static TypeConverter<LocalDate, String> $converterperformedOn =
      const LocalDateConverter();
}

class SoccerPerformanceSession extends DataClass
    implements Insertable<SoccerPerformanceSession> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? editedAt;
  final String athleteId;
  final String? scheduledWorkoutId;
  final SoccerSessionKind kind;
  final LocalDate performedOn;
  final int durationSeconds;
  final int? workSeconds;
  final int? recoverySeconds;
  final int? sessionRpe;
  final String? notes;
  const SoccerPerformanceSession({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.editedAt,
    required this.athleteId,
    this.scheduledWorkoutId,
    required this.kind,
    required this.performedOn,
    required this.durationSeconds,
    this.workSeconds,
    this.recoverySeconds,
    this.sessionRpe,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || editedAt != null) {
      map['edited_at'] = Variable<DateTime>(editedAt);
    }
    map['athlete_id'] = Variable<String>(athleteId);
    if (!nullToAbsent || scheduledWorkoutId != null) {
      map['scheduled_workout_id'] = Variable<String>(scheduledWorkoutId);
    }
    {
      map['kind'] = Variable<String>(
        $SoccerPerformanceSessionsTable.$converterkind.toSql(kind),
      );
    }
    {
      map['performed_on'] = Variable<String>(
        $SoccerPerformanceSessionsTable.$converterperformedOn.toSql(
          performedOn,
        ),
      );
    }
    map['duration_seconds'] = Variable<int>(durationSeconds);
    if (!nullToAbsent || workSeconds != null) {
      map['work_seconds'] = Variable<int>(workSeconds);
    }
    if (!nullToAbsent || recoverySeconds != null) {
      map['recovery_seconds'] = Variable<int>(recoverySeconds);
    }
    if (!nullToAbsent || sessionRpe != null) {
      map['session_rpe'] = Variable<int>(sessionRpe);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  SoccerPerformanceSessionsCompanion toCompanion(bool nullToAbsent) {
    return SoccerPerformanceSessionsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      editedAt: editedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(editedAt),
      athleteId: Value(athleteId),
      scheduledWorkoutId: scheduledWorkoutId == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduledWorkoutId),
      kind: Value(kind),
      performedOn: Value(performedOn),
      durationSeconds: Value(durationSeconds),
      workSeconds: workSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(workSeconds),
      recoverySeconds: recoverySeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(recoverySeconds),
      sessionRpe: sessionRpe == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionRpe),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory SoccerPerformanceSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SoccerPerformanceSession(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      editedAt: serializer.fromJson<DateTime?>(json['editedAt']),
      athleteId: serializer.fromJson<String>(json['athleteId']),
      scheduledWorkoutId: serializer.fromJson<String?>(
        json['scheduledWorkoutId'],
      ),
      kind: $SoccerPerformanceSessionsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      performedOn: serializer.fromJson<LocalDate>(json['performedOn']),
      durationSeconds: serializer.fromJson<int>(json['durationSeconds']),
      workSeconds: serializer.fromJson<int?>(json['workSeconds']),
      recoverySeconds: serializer.fromJson<int?>(json['recoverySeconds']),
      sessionRpe: serializer.fromJson<int?>(json['sessionRpe']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'editedAt': serializer.toJson<DateTime?>(editedAt),
      'athleteId': serializer.toJson<String>(athleteId),
      'scheduledWorkoutId': serializer.toJson<String?>(scheduledWorkoutId),
      'kind': serializer.toJson<String>(
        $SoccerPerformanceSessionsTable.$converterkind.toJson(kind),
      ),
      'performedOn': serializer.toJson<LocalDate>(performedOn),
      'durationSeconds': serializer.toJson<int>(durationSeconds),
      'workSeconds': serializer.toJson<int?>(workSeconds),
      'recoverySeconds': serializer.toJson<int?>(recoverySeconds),
      'sessionRpe': serializer.toJson<int?>(sessionRpe),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  SoccerPerformanceSession copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> editedAt = const Value.absent(),
    String? athleteId,
    Value<String?> scheduledWorkoutId = const Value.absent(),
    SoccerSessionKind? kind,
    LocalDate? performedOn,
    int? durationSeconds,
    Value<int?> workSeconds = const Value.absent(),
    Value<int?> recoverySeconds = const Value.absent(),
    Value<int?> sessionRpe = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => SoccerPerformanceSession(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    editedAt: editedAt.present ? editedAt.value : this.editedAt,
    athleteId: athleteId ?? this.athleteId,
    scheduledWorkoutId: scheduledWorkoutId.present
        ? scheduledWorkoutId.value
        : this.scheduledWorkoutId,
    kind: kind ?? this.kind,
    performedOn: performedOn ?? this.performedOn,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    workSeconds: workSeconds.present ? workSeconds.value : this.workSeconds,
    recoverySeconds: recoverySeconds.present
        ? recoverySeconds.value
        : this.recoverySeconds,
    sessionRpe: sessionRpe.present ? sessionRpe.value : this.sessionRpe,
    notes: notes.present ? notes.value : this.notes,
  );
  SoccerPerformanceSession copyWithCompanion(
    SoccerPerformanceSessionsCompanion data,
  ) {
    return SoccerPerformanceSession(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      athleteId: data.athleteId.present ? data.athleteId.value : this.athleteId,
      scheduledWorkoutId: data.scheduledWorkoutId.present
          ? data.scheduledWorkoutId.value
          : this.scheduledWorkoutId,
      kind: data.kind.present ? data.kind.value : this.kind,
      performedOn: data.performedOn.present
          ? data.performedOn.value
          : this.performedOn,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      workSeconds: data.workSeconds.present
          ? data.workSeconds.value
          : this.workSeconds,
      recoverySeconds: data.recoverySeconds.present
          ? data.recoverySeconds.value
          : this.recoverySeconds,
      sessionRpe: data.sessionRpe.present
          ? data.sessionRpe.value
          : this.sessionRpe,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SoccerPerformanceSession(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('editedAt: $editedAt, ')
          ..write('athleteId: $athleteId, ')
          ..write('scheduledWorkoutId: $scheduledWorkoutId, ')
          ..write('kind: $kind, ')
          ..write('performedOn: $performedOn, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('workSeconds: $workSeconds, ')
          ..write('recoverySeconds: $recoverySeconds, ')
          ..write('sessionRpe: $sessionRpe, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    editedAt,
    athleteId,
    scheduledWorkoutId,
    kind,
    performedOn,
    durationSeconds,
    workSeconds,
    recoverySeconds,
    sessionRpe,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SoccerPerformanceSession &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.editedAt == this.editedAt &&
          other.athleteId == this.athleteId &&
          other.scheduledWorkoutId == this.scheduledWorkoutId &&
          other.kind == this.kind &&
          other.performedOn == this.performedOn &&
          other.durationSeconds == this.durationSeconds &&
          other.workSeconds == this.workSeconds &&
          other.recoverySeconds == this.recoverySeconds &&
          other.sessionRpe == this.sessionRpe &&
          other.notes == this.notes);
}

class SoccerPerformanceSessionsCompanion
    extends UpdateCompanion<SoccerPerformanceSession> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> editedAt;
  final Value<String> athleteId;
  final Value<String?> scheduledWorkoutId;
  final Value<SoccerSessionKind> kind;
  final Value<LocalDate> performedOn;
  final Value<int> durationSeconds;
  final Value<int?> workSeconds;
  final Value<int?> recoverySeconds;
  final Value<int?> sessionRpe;
  final Value<String?> notes;
  final Value<int> rowid;
  const SoccerPerformanceSessionsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.athleteId = const Value.absent(),
    this.scheduledWorkoutId = const Value.absent(),
    this.kind = const Value.absent(),
    this.performedOn = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.workSeconds = const Value.absent(),
    this.recoverySeconds = const Value.absent(),
    this.sessionRpe = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SoccerPerformanceSessionsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.editedAt = const Value.absent(),
    required String athleteId,
    this.scheduledWorkoutId = const Value.absent(),
    required SoccerSessionKind kind,
    required LocalDate performedOn,
    required int durationSeconds,
    this.workSeconds = const Value.absent(),
    this.recoverySeconds = const Value.absent(),
    this.sessionRpe = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : athleteId = Value(athleteId),
       kind = Value(kind),
       performedOn = Value(performedOn),
       durationSeconds = Value(durationSeconds);
  static Insertable<SoccerPerformanceSession> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? editedAt,
    Expression<String>? athleteId,
    Expression<String>? scheduledWorkoutId,
    Expression<String>? kind,
    Expression<String>? performedOn,
    Expression<int>? durationSeconds,
    Expression<int>? workSeconds,
    Expression<int>? recoverySeconds,
    Expression<int>? sessionRpe,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (editedAt != null) 'edited_at': editedAt,
      if (athleteId != null) 'athlete_id': athleteId,
      if (scheduledWorkoutId != null)
        'scheduled_workout_id': scheduledWorkoutId,
      if (kind != null) 'kind': kind,
      if (performedOn != null) 'performed_on': performedOn,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (workSeconds != null) 'work_seconds': workSeconds,
      if (recoverySeconds != null) 'recovery_seconds': recoverySeconds,
      if (sessionRpe != null) 'session_rpe': sessionRpe,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SoccerPerformanceSessionsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? editedAt,
    Value<String>? athleteId,
    Value<String?>? scheduledWorkoutId,
    Value<SoccerSessionKind>? kind,
    Value<LocalDate>? performedOn,
    Value<int>? durationSeconds,
    Value<int?>? workSeconds,
    Value<int?>? recoverySeconds,
    Value<int?>? sessionRpe,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return SoccerPerformanceSessionsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      editedAt: editedAt ?? this.editedAt,
      athleteId: athleteId ?? this.athleteId,
      scheduledWorkoutId: scheduledWorkoutId ?? this.scheduledWorkoutId,
      kind: kind ?? this.kind,
      performedOn: performedOn ?? this.performedOn,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      workSeconds: workSeconds ?? this.workSeconds,
      recoverySeconds: recoverySeconds ?? this.recoverySeconds,
      sessionRpe: sessionRpe ?? this.sessionRpe,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (editedAt.present) {
      map['edited_at'] = Variable<DateTime>(editedAt.value);
    }
    if (athleteId.present) {
      map['athlete_id'] = Variable<String>(athleteId.value);
    }
    if (scheduledWorkoutId.present) {
      map['scheduled_workout_id'] = Variable<String>(scheduledWorkoutId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $SoccerPerformanceSessionsTable.$converterkind.toSql(kind.value),
      );
    }
    if (performedOn.present) {
      map['performed_on'] = Variable<String>(
        $SoccerPerformanceSessionsTable.$converterperformedOn.toSql(
          performedOn.value,
        ),
      );
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (workSeconds.present) {
      map['work_seconds'] = Variable<int>(workSeconds.value);
    }
    if (recoverySeconds.present) {
      map['recovery_seconds'] = Variable<int>(recoverySeconds.value);
    }
    if (sessionRpe.present) {
      map['session_rpe'] = Variable<int>(sessionRpe.value);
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
    return (StringBuffer('SoccerPerformanceSessionsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('editedAt: $editedAt, ')
          ..write('athleteId: $athleteId, ')
          ..write('scheduledWorkoutId: $scheduledWorkoutId, ')
          ..write('kind: $kind, ')
          ..write('performedOn: $performedOn, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('workSeconds: $workSeconds, ')
          ..write('recoverySeconds: $recoverySeconds, ')
          ..write('sessionRpe: $sessionRpe, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SprintRecordsTable extends SprintRecords
    with TableInfo<$SprintRecordsTable, SprintRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SprintRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _soccerSessionIdMeta = const VerificationMeta(
    'soccerSessionId',
  );
  @override
  late final GeneratedColumn<String> soccerSessionId = GeneratedColumn<String>(
    'soccer_session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES soccer_performance_sessions (id) ON DELETE CASCADE',
    ),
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
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SprintDrill, String> drill =
      GeneratedColumn<String>(
        'drill',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<SprintDrill>($SprintRecordsTable.$converterdrill);
  static const VerificationMeta _repetitionsMeta = const VerificationMeta(
    'repetitions',
  );
  @override
  late final GeneratedColumn<int> repetitions = GeneratedColumn<int>(
    'repetitions',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _distanceMetersMeta = const VerificationMeta(
    'distanceMeters',
  );
  @override
  late final GeneratedColumn<double> distanceMeters = GeneratedColumn<double>(
    'distance_meters',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timeSecondsMeta = const VerificationMeta(
    'timeSeconds',
  );
  @override
  late final GeneratedColumn<double> timeSeconds = GeneratedColumn<double>(
    'time_seconds',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _restSecondsMeta = const VerificationMeta(
    'restSeconds',
  );
  @override
  late final GeneratedColumn<int> restSeconds = GeneratedColumn<int>(
    'rest_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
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
    id,
    soccerSessionId,
    sortOrder,
    drill,
    repetitions,
    distanceMeters,
    timeSeconds,
    restSeconds,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sprint_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<SprintRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('soccer_session_id')) {
      context.handle(
        _soccerSessionIdMeta,
        soccerSessionId.isAcceptableOrUnknown(
          data['soccer_session_id']!,
          _soccerSessionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_soccerSessionIdMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('repetitions')) {
      context.handle(
        _repetitionsMeta,
        repetitions.isAcceptableOrUnknown(
          data['repetitions']!,
          _repetitionsMeta,
        ),
      );
    }
    if (data.containsKey('distance_meters')) {
      context.handle(
        _distanceMetersMeta,
        distanceMeters.isAcceptableOrUnknown(
          data['distance_meters']!,
          _distanceMetersMeta,
        ),
      );
    }
    if (data.containsKey('time_seconds')) {
      context.handle(
        _timeSecondsMeta,
        timeSeconds.isAcceptableOrUnknown(
          data['time_seconds']!,
          _timeSecondsMeta,
        ),
      );
    }
    if (data.containsKey('rest_seconds')) {
      context.handle(
        _restSecondsMeta,
        restSeconds.isAcceptableOrUnknown(
          data['rest_seconds']!,
          _restSecondsMeta,
        ),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SprintRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SprintRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      soccerSessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}soccer_session_id'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      drill: $SprintRecordsTable.$converterdrill.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}drill'],
        )!,
      ),
      repetitions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repetitions'],
      )!,
      distanceMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_meters'],
      ),
      timeSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}time_seconds'],
      ),
      restSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_seconds'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $SprintRecordsTable createAlias(String alias) {
    return $SprintRecordsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SprintDrill, String, String> $converterdrill =
      const EnumNameConverter<SprintDrill>(SprintDrill.values);
}

class SprintRecord extends DataClass implements Insertable<SprintRecord> {
  final String id;
  final String soccerSessionId;
  final int sortOrder;
  final SprintDrill drill;
  final int repetitions;

  /// Only what the athlete actually measured; nothing is estimated.
  final double? distanceMeters;
  final double? timeSeconds;
  final int? restSeconds;
  final String? notes;
  const SprintRecord({
    required this.id,
    required this.soccerSessionId,
    required this.sortOrder,
    required this.drill,
    required this.repetitions,
    this.distanceMeters,
    this.timeSeconds,
    this.restSeconds,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['soccer_session_id'] = Variable<String>(soccerSessionId);
    map['sort_order'] = Variable<int>(sortOrder);
    {
      map['drill'] = Variable<String>(
        $SprintRecordsTable.$converterdrill.toSql(drill),
      );
    }
    map['repetitions'] = Variable<int>(repetitions);
    if (!nullToAbsent || distanceMeters != null) {
      map['distance_meters'] = Variable<double>(distanceMeters);
    }
    if (!nullToAbsent || timeSeconds != null) {
      map['time_seconds'] = Variable<double>(timeSeconds);
    }
    if (!nullToAbsent || restSeconds != null) {
      map['rest_seconds'] = Variable<int>(restSeconds);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  SprintRecordsCompanion toCompanion(bool nullToAbsent) {
    return SprintRecordsCompanion(
      id: Value(id),
      soccerSessionId: Value(soccerSessionId),
      sortOrder: Value(sortOrder),
      drill: Value(drill),
      repetitions: Value(repetitions),
      distanceMeters: distanceMeters == null && nullToAbsent
          ? const Value.absent()
          : Value(distanceMeters),
      timeSeconds: timeSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(timeSeconds),
      restSeconds: restSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(restSeconds),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory SprintRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SprintRecord(
      id: serializer.fromJson<String>(json['id']),
      soccerSessionId: serializer.fromJson<String>(json['soccerSessionId']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      drill: $SprintRecordsTable.$converterdrill.fromJson(
        serializer.fromJson<String>(json['drill']),
      ),
      repetitions: serializer.fromJson<int>(json['repetitions']),
      distanceMeters: serializer.fromJson<double?>(json['distanceMeters']),
      timeSeconds: serializer.fromJson<double?>(json['timeSeconds']),
      restSeconds: serializer.fromJson<int?>(json['restSeconds']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'soccerSessionId': serializer.toJson<String>(soccerSessionId),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'drill': serializer.toJson<String>(
        $SprintRecordsTable.$converterdrill.toJson(drill),
      ),
      'repetitions': serializer.toJson<int>(repetitions),
      'distanceMeters': serializer.toJson<double?>(distanceMeters),
      'timeSeconds': serializer.toJson<double?>(timeSeconds),
      'restSeconds': serializer.toJson<int?>(restSeconds),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  SprintRecord copyWith({
    String? id,
    String? soccerSessionId,
    int? sortOrder,
    SprintDrill? drill,
    int? repetitions,
    Value<double?> distanceMeters = const Value.absent(),
    Value<double?> timeSeconds = const Value.absent(),
    Value<int?> restSeconds = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => SprintRecord(
    id: id ?? this.id,
    soccerSessionId: soccerSessionId ?? this.soccerSessionId,
    sortOrder: sortOrder ?? this.sortOrder,
    drill: drill ?? this.drill,
    repetitions: repetitions ?? this.repetitions,
    distanceMeters: distanceMeters.present
        ? distanceMeters.value
        : this.distanceMeters,
    timeSeconds: timeSeconds.present ? timeSeconds.value : this.timeSeconds,
    restSeconds: restSeconds.present ? restSeconds.value : this.restSeconds,
    notes: notes.present ? notes.value : this.notes,
  );
  SprintRecord copyWithCompanion(SprintRecordsCompanion data) {
    return SprintRecord(
      id: data.id.present ? data.id.value : this.id,
      soccerSessionId: data.soccerSessionId.present
          ? data.soccerSessionId.value
          : this.soccerSessionId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      drill: data.drill.present ? data.drill.value : this.drill,
      repetitions: data.repetitions.present
          ? data.repetitions.value
          : this.repetitions,
      distanceMeters: data.distanceMeters.present
          ? data.distanceMeters.value
          : this.distanceMeters,
      timeSeconds: data.timeSeconds.present
          ? data.timeSeconds.value
          : this.timeSeconds,
      restSeconds: data.restSeconds.present
          ? data.restSeconds.value
          : this.restSeconds,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SprintRecord(')
          ..write('id: $id, ')
          ..write('soccerSessionId: $soccerSessionId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('drill: $drill, ')
          ..write('repetitions: $repetitions, ')
          ..write('distanceMeters: $distanceMeters, ')
          ..write('timeSeconds: $timeSeconds, ')
          ..write('restSeconds: $restSeconds, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    soccerSessionId,
    sortOrder,
    drill,
    repetitions,
    distanceMeters,
    timeSeconds,
    restSeconds,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SprintRecord &&
          other.id == this.id &&
          other.soccerSessionId == this.soccerSessionId &&
          other.sortOrder == this.sortOrder &&
          other.drill == this.drill &&
          other.repetitions == this.repetitions &&
          other.distanceMeters == this.distanceMeters &&
          other.timeSeconds == this.timeSeconds &&
          other.restSeconds == this.restSeconds &&
          other.notes == this.notes);
}

class SprintRecordsCompanion extends UpdateCompanion<SprintRecord> {
  final Value<String> id;
  final Value<String> soccerSessionId;
  final Value<int> sortOrder;
  final Value<SprintDrill> drill;
  final Value<int> repetitions;
  final Value<double?> distanceMeters;
  final Value<double?> timeSeconds;
  final Value<int?> restSeconds;
  final Value<String?> notes;
  final Value<int> rowid;
  const SprintRecordsCompanion({
    this.id = const Value.absent(),
    this.soccerSessionId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.drill = const Value.absent(),
    this.repetitions = const Value.absent(),
    this.distanceMeters = const Value.absent(),
    this.timeSeconds = const Value.absent(),
    this.restSeconds = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SprintRecordsCompanion.insert({
    this.id = const Value.absent(),
    required String soccerSessionId,
    required int sortOrder,
    required SprintDrill drill,
    this.repetitions = const Value.absent(),
    this.distanceMeters = const Value.absent(),
    this.timeSeconds = const Value.absent(),
    this.restSeconds = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : soccerSessionId = Value(soccerSessionId),
       sortOrder = Value(sortOrder),
       drill = Value(drill);
  static Insertable<SprintRecord> custom({
    Expression<String>? id,
    Expression<String>? soccerSessionId,
    Expression<int>? sortOrder,
    Expression<String>? drill,
    Expression<int>? repetitions,
    Expression<double>? distanceMeters,
    Expression<double>? timeSeconds,
    Expression<int>? restSeconds,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (soccerSessionId != null) 'soccer_session_id': soccerSessionId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (drill != null) 'drill': drill,
      if (repetitions != null) 'repetitions': repetitions,
      if (distanceMeters != null) 'distance_meters': distanceMeters,
      if (timeSeconds != null) 'time_seconds': timeSeconds,
      if (restSeconds != null) 'rest_seconds': restSeconds,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SprintRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? soccerSessionId,
    Value<int>? sortOrder,
    Value<SprintDrill>? drill,
    Value<int>? repetitions,
    Value<double?>? distanceMeters,
    Value<double?>? timeSeconds,
    Value<int?>? restSeconds,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return SprintRecordsCompanion(
      id: id ?? this.id,
      soccerSessionId: soccerSessionId ?? this.soccerSessionId,
      sortOrder: sortOrder ?? this.sortOrder,
      drill: drill ?? this.drill,
      repetitions: repetitions ?? this.repetitions,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      timeSeconds: timeSeconds ?? this.timeSeconds,
      restSeconds: restSeconds ?? this.restSeconds,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (soccerSessionId.present) {
      map['soccer_session_id'] = Variable<String>(soccerSessionId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (drill.present) {
      map['drill'] = Variable<String>(
        $SprintRecordsTable.$converterdrill.toSql(drill.value),
      );
    }
    if (repetitions.present) {
      map['repetitions'] = Variable<int>(repetitions.value);
    }
    if (distanceMeters.present) {
      map['distance_meters'] = Variable<double>(distanceMeters.value);
    }
    if (timeSeconds.present) {
      map['time_seconds'] = Variable<double>(timeSeconds.value);
    }
    if (restSeconds.present) {
      map['rest_seconds'] = Variable<int>(restSeconds.value);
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
    return (StringBuffer('SprintRecordsCompanion(')
          ..write('id: $id, ')
          ..write('soccerSessionId: $soccerSessionId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('drill: $drill, ')
          ..write('repetitions: $repetitions, ')
          ..write('distanceMeters: $distanceMeters, ')
          ..write('timeSeconds: $timeSeconds, ')
          ..write('restSeconds: $restSeconds, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MobilitySessionsTable extends MobilitySessions
    with TableInfo<$MobilitySessionsTable, MobilitySession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MobilitySessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    requiredDuringInsert: false,
    clientDefault: nowUtc,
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
    requiredDuringInsert: false,
    clientDefault: nowUtc,
  );
  static const VerificationMeta _editedAtMeta = const VerificationMeta(
    'editedAt',
  );
  @override
  late final GeneratedColumn<DateTime> editedAt = GeneratedColumn<DateTime>(
    'edited_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _athleteIdMeta = const VerificationMeta(
    'athleteId',
  );
  @override
  late final GeneratedColumn<String> athleteId = GeneratedColumn<String>(
    'athlete_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES athletes (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _scheduledWorkoutIdMeta =
      const VerificationMeta('scheduledWorkoutId');
  @override
  late final GeneratedColumn<String> scheduledWorkoutId =
      GeneratedColumn<String>(
        'scheduled_workout_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES scheduled_workouts (id) ON DELETE SET NULL',
        ),
      );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, String> performedOn =
      GeneratedColumn<String>(
        'performed_on',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>($MobilitySessionsTable.$converterperformedOn);
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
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
    id,
    createdAt,
    updatedAt,
    editedAt,
    athleteId,
    scheduledWorkoutId,
    performedOn,
    startedAt,
    endedAt,
    durationSeconds,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mobility_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<MobilitySession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('edited_at')) {
      context.handle(
        _editedAtMeta,
        editedAt.isAcceptableOrUnknown(data['edited_at']!, _editedAtMeta),
      );
    }
    if (data.containsKey('athlete_id')) {
      context.handle(
        _athleteIdMeta,
        athleteId.isAcceptableOrUnknown(data['athlete_id']!, _athleteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_athleteIdMeta);
    }
    if (data.containsKey('scheduled_workout_id')) {
      context.handle(
        _scheduledWorkoutIdMeta,
        scheduledWorkoutId.isAcceptableOrUnknown(
          data['scheduled_workout_id']!,
          _scheduledWorkoutIdMeta,
        ),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MobilitySession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MobilitySession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      editedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}edited_at'],
      ),
      athleteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}athlete_id'],
      )!,
      scheduledWorkoutId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scheduled_workout_id'],
      ),
      performedOn: $MobilitySessionsTable.$converterperformedOn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}performed_on'],
        )!,
      ),
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      ),
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      ),
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $MobilitySessionsTable createAlias(String alias) {
    return $MobilitySessionsTable(attachedDatabase, alias);
  }

  static TypeConverter<LocalDate, String> $converterperformedOn =
      const LocalDateConverter();
}

class MobilitySession extends DataClass implements Insertable<MobilitySession> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? editedAt;
  final String athleteId;
  final String? scheduledWorkoutId;
  final LocalDate performedOn;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final int? durationSeconds;
  final String? notes;
  const MobilitySession({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.editedAt,
    required this.athleteId,
    this.scheduledWorkoutId,
    required this.performedOn,
    this.startedAt,
    this.endedAt,
    this.durationSeconds,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || editedAt != null) {
      map['edited_at'] = Variable<DateTime>(editedAt);
    }
    map['athlete_id'] = Variable<String>(athleteId);
    if (!nullToAbsent || scheduledWorkoutId != null) {
      map['scheduled_workout_id'] = Variable<String>(scheduledWorkoutId);
    }
    {
      map['performed_on'] = Variable<String>(
        $MobilitySessionsTable.$converterperformedOn.toSql(performedOn),
      );
    }
    if (!nullToAbsent || startedAt != null) {
      map['started_at'] = Variable<DateTime>(startedAt);
    }
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    if (!nullToAbsent || durationSeconds != null) {
      map['duration_seconds'] = Variable<int>(durationSeconds);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  MobilitySessionsCompanion toCompanion(bool nullToAbsent) {
    return MobilitySessionsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      editedAt: editedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(editedAt),
      athleteId: Value(athleteId),
      scheduledWorkoutId: scheduledWorkoutId == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduledWorkoutId),
      performedOn: Value(performedOn),
      startedAt: startedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      durationSeconds: durationSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(durationSeconds),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory MobilitySession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MobilitySession(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      editedAt: serializer.fromJson<DateTime?>(json['editedAt']),
      athleteId: serializer.fromJson<String>(json['athleteId']),
      scheduledWorkoutId: serializer.fromJson<String?>(
        json['scheduledWorkoutId'],
      ),
      performedOn: serializer.fromJson<LocalDate>(json['performedOn']),
      startedAt: serializer.fromJson<DateTime?>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
      durationSeconds: serializer.fromJson<int?>(json['durationSeconds']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'editedAt': serializer.toJson<DateTime?>(editedAt),
      'athleteId': serializer.toJson<String>(athleteId),
      'scheduledWorkoutId': serializer.toJson<String?>(scheduledWorkoutId),
      'performedOn': serializer.toJson<LocalDate>(performedOn),
      'startedAt': serializer.toJson<DateTime?>(startedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
      'durationSeconds': serializer.toJson<int?>(durationSeconds),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  MobilitySession copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> editedAt = const Value.absent(),
    String? athleteId,
    Value<String?> scheduledWorkoutId = const Value.absent(),
    LocalDate? performedOn,
    Value<DateTime?> startedAt = const Value.absent(),
    Value<DateTime?> endedAt = const Value.absent(),
    Value<int?> durationSeconds = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => MobilitySession(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    editedAt: editedAt.present ? editedAt.value : this.editedAt,
    athleteId: athleteId ?? this.athleteId,
    scheduledWorkoutId: scheduledWorkoutId.present
        ? scheduledWorkoutId.value
        : this.scheduledWorkoutId,
    performedOn: performedOn ?? this.performedOn,
    startedAt: startedAt.present ? startedAt.value : this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    durationSeconds: durationSeconds.present
        ? durationSeconds.value
        : this.durationSeconds,
    notes: notes.present ? notes.value : this.notes,
  );
  MobilitySession copyWithCompanion(MobilitySessionsCompanion data) {
    return MobilitySession(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      athleteId: data.athleteId.present ? data.athleteId.value : this.athleteId,
      scheduledWorkoutId: data.scheduledWorkoutId.present
          ? data.scheduledWorkoutId.value
          : this.scheduledWorkoutId,
      performedOn: data.performedOn.present
          ? data.performedOn.value
          : this.performedOn,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MobilitySession(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('editedAt: $editedAt, ')
          ..write('athleteId: $athleteId, ')
          ..write('scheduledWorkoutId: $scheduledWorkoutId, ')
          ..write('performedOn: $performedOn, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    editedAt,
    athleteId,
    scheduledWorkoutId,
    performedOn,
    startedAt,
    endedAt,
    durationSeconds,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MobilitySession &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.editedAt == this.editedAt &&
          other.athleteId == this.athleteId &&
          other.scheduledWorkoutId == this.scheduledWorkoutId &&
          other.performedOn == this.performedOn &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.durationSeconds == this.durationSeconds &&
          other.notes == this.notes);
}

class MobilitySessionsCompanion extends UpdateCompanion<MobilitySession> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> editedAt;
  final Value<String> athleteId;
  final Value<String?> scheduledWorkoutId;
  final Value<LocalDate> performedOn;
  final Value<DateTime?> startedAt;
  final Value<DateTime?> endedAt;
  final Value<int?> durationSeconds;
  final Value<String?> notes;
  final Value<int> rowid;
  const MobilitySessionsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.athleteId = const Value.absent(),
    this.scheduledWorkoutId = const Value.absent(),
    this.performedOn = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MobilitySessionsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.editedAt = const Value.absent(),
    required String athleteId,
    this.scheduledWorkoutId = const Value.absent(),
    required LocalDate performedOn,
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : athleteId = Value(athleteId),
       performedOn = Value(performedOn);
  static Insertable<MobilitySession> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? editedAt,
    Expression<String>? athleteId,
    Expression<String>? scheduledWorkoutId,
    Expression<String>? performedOn,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<int>? durationSeconds,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (editedAt != null) 'edited_at': editedAt,
      if (athleteId != null) 'athlete_id': athleteId,
      if (scheduledWorkoutId != null)
        'scheduled_workout_id': scheduledWorkoutId,
      if (performedOn != null) 'performed_on': performedOn,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MobilitySessionsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? editedAt,
    Value<String>? athleteId,
    Value<String?>? scheduledWorkoutId,
    Value<LocalDate>? performedOn,
    Value<DateTime?>? startedAt,
    Value<DateTime?>? endedAt,
    Value<int?>? durationSeconds,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return MobilitySessionsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      editedAt: editedAt ?? this.editedAt,
      athleteId: athleteId ?? this.athleteId,
      scheduledWorkoutId: scheduledWorkoutId ?? this.scheduledWorkoutId,
      performedOn: performedOn ?? this.performedOn,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (editedAt.present) {
      map['edited_at'] = Variable<DateTime>(editedAt.value);
    }
    if (athleteId.present) {
      map['athlete_id'] = Variable<String>(athleteId.value);
    }
    if (scheduledWorkoutId.present) {
      map['scheduled_workout_id'] = Variable<String>(scheduledWorkoutId.value);
    }
    if (performedOn.present) {
      map['performed_on'] = Variable<String>(
        $MobilitySessionsTable.$converterperformedOn.toSql(performedOn.value),
      );
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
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
    return (StringBuffer('MobilitySessionsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('editedAt: $editedAt, ')
          ..write('athleteId: $athleteId, ')
          ..write('scheduledWorkoutId: $scheduledWorkoutId, ')
          ..write('performedOn: $performedOn, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MobilitySessionEntriesTable extends MobilitySessionEntries
    with TableInfo<$MobilitySessionEntriesTable, MobilitySessionEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MobilitySessionEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _mobilitySessionIdMeta = const VerificationMeta(
    'mobilitySessionId',
  );
  @override
  late final GeneratedColumn<String> mobilitySessionId =
      GeneratedColumn<String>(
        'mobility_session_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES mobility_sessions (id) ON DELETE CASCADE',
        ),
      );
  static const VerificationMeta _mobilityExerciseIdMeta =
      const VerificationMeta('mobilityExerciseId');
  @override
  late final GeneratedColumn<String> mobilityExerciseId =
      GeneratedColumn<String>(
        'mobility_exercise_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES mobility_exercises (id) ON DELETE RESTRICT',
        ),
      );
  static const VerificationMeta _nameSnapshotMeta = const VerificationMeta(
    'nameSnapshot',
  );
  @override
  late final GeneratedColumn<String> nameSnapshot = GeneratedColumn<String>(
    'name_snapshot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prescribedMeta = const VerificationMeta(
    'prescribed',
  );
  @override
  late final GeneratedColumn<String> prescribed = GeneratedColumn<String>(
    'prescribed',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedMeta = const VerificationMeta(
    'completed',
  );
  @override
  late final GeneratedColumn<bool> completed = GeneratedColumn<bool>(
    'completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _setsDoneMeta = const VerificationMeta(
    'setsDone',
  );
  @override
  late final GeneratedColumn<int> setsDone = GeneratedColumn<int>(
    'sets_done',
    aliasedName,
    true,
    type: DriftSqlType.int,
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
    id,
    mobilitySessionId,
    mobilityExerciseId,
    nameSnapshot,
    sortOrder,
    prescribed,
    completed,
    setsDone,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mobility_session_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<MobilitySessionEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('mobility_session_id')) {
      context.handle(
        _mobilitySessionIdMeta,
        mobilitySessionId.isAcceptableOrUnknown(
          data['mobility_session_id']!,
          _mobilitySessionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_mobilitySessionIdMeta);
    }
    if (data.containsKey('mobility_exercise_id')) {
      context.handle(
        _mobilityExerciseIdMeta,
        mobilityExerciseId.isAcceptableOrUnknown(
          data['mobility_exercise_id']!,
          _mobilityExerciseIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_mobilityExerciseIdMeta);
    }
    if (data.containsKey('name_snapshot')) {
      context.handle(
        _nameSnapshotMeta,
        nameSnapshot.isAcceptableOrUnknown(
          data['name_snapshot']!,
          _nameSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nameSnapshotMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('prescribed')) {
      context.handle(
        _prescribedMeta,
        prescribed.isAcceptableOrUnknown(data['prescribed']!, _prescribedMeta),
      );
    }
    if (data.containsKey('completed')) {
      context.handle(
        _completedMeta,
        completed.isAcceptableOrUnknown(data['completed']!, _completedMeta),
      );
    }
    if (data.containsKey('sets_done')) {
      context.handle(
        _setsDoneMeta,
        setsDone.isAcceptableOrUnknown(data['sets_done']!, _setsDoneMeta),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MobilitySessionEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MobilitySessionEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      mobilitySessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mobility_session_id'],
      )!,
      mobilityExerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mobility_exercise_id'],
      )!,
      nameSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_snapshot'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      prescribed: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prescribed'],
      ),
      completed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}completed'],
      )!,
      setsDone: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sets_done'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $MobilitySessionEntriesTable createAlias(String alias) {
    return $MobilitySessionEntriesTable(attachedDatabase, alias);
  }
}

class MobilitySessionEntry extends DataClass
    implements Insertable<MobilitySessionEntry> {
  final String id;
  final String mobilitySessionId;
  final String mobilityExerciseId;
  final String nameSnapshot;
  final int sortOrder;
  final String? prescribed;
  final bool completed;
  final int? setsDone;
  final String? notes;
  const MobilitySessionEntry({
    required this.id,
    required this.mobilitySessionId,
    required this.mobilityExerciseId,
    required this.nameSnapshot,
    required this.sortOrder,
    this.prescribed,
    required this.completed,
    this.setsDone,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['mobility_session_id'] = Variable<String>(mobilitySessionId);
    map['mobility_exercise_id'] = Variable<String>(mobilityExerciseId);
    map['name_snapshot'] = Variable<String>(nameSnapshot);
    map['sort_order'] = Variable<int>(sortOrder);
    if (!nullToAbsent || prescribed != null) {
      map['prescribed'] = Variable<String>(prescribed);
    }
    map['completed'] = Variable<bool>(completed);
    if (!nullToAbsent || setsDone != null) {
      map['sets_done'] = Variable<int>(setsDone);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  MobilitySessionEntriesCompanion toCompanion(bool nullToAbsent) {
    return MobilitySessionEntriesCompanion(
      id: Value(id),
      mobilitySessionId: Value(mobilitySessionId),
      mobilityExerciseId: Value(mobilityExerciseId),
      nameSnapshot: Value(nameSnapshot),
      sortOrder: Value(sortOrder),
      prescribed: prescribed == null && nullToAbsent
          ? const Value.absent()
          : Value(prescribed),
      completed: Value(completed),
      setsDone: setsDone == null && nullToAbsent
          ? const Value.absent()
          : Value(setsDone),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory MobilitySessionEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MobilitySessionEntry(
      id: serializer.fromJson<String>(json['id']),
      mobilitySessionId: serializer.fromJson<String>(json['mobilitySessionId']),
      mobilityExerciseId: serializer.fromJson<String>(
        json['mobilityExerciseId'],
      ),
      nameSnapshot: serializer.fromJson<String>(json['nameSnapshot']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      prescribed: serializer.fromJson<String?>(json['prescribed']),
      completed: serializer.fromJson<bool>(json['completed']),
      setsDone: serializer.fromJson<int?>(json['setsDone']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'mobilitySessionId': serializer.toJson<String>(mobilitySessionId),
      'mobilityExerciseId': serializer.toJson<String>(mobilityExerciseId),
      'nameSnapshot': serializer.toJson<String>(nameSnapshot),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'prescribed': serializer.toJson<String?>(prescribed),
      'completed': serializer.toJson<bool>(completed),
      'setsDone': serializer.toJson<int?>(setsDone),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  MobilitySessionEntry copyWith({
    String? id,
    String? mobilitySessionId,
    String? mobilityExerciseId,
    String? nameSnapshot,
    int? sortOrder,
    Value<String?> prescribed = const Value.absent(),
    bool? completed,
    Value<int?> setsDone = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => MobilitySessionEntry(
    id: id ?? this.id,
    mobilitySessionId: mobilitySessionId ?? this.mobilitySessionId,
    mobilityExerciseId: mobilityExerciseId ?? this.mobilityExerciseId,
    nameSnapshot: nameSnapshot ?? this.nameSnapshot,
    sortOrder: sortOrder ?? this.sortOrder,
    prescribed: prescribed.present ? prescribed.value : this.prescribed,
    completed: completed ?? this.completed,
    setsDone: setsDone.present ? setsDone.value : this.setsDone,
    notes: notes.present ? notes.value : this.notes,
  );
  MobilitySessionEntry copyWithCompanion(MobilitySessionEntriesCompanion data) {
    return MobilitySessionEntry(
      id: data.id.present ? data.id.value : this.id,
      mobilitySessionId: data.mobilitySessionId.present
          ? data.mobilitySessionId.value
          : this.mobilitySessionId,
      mobilityExerciseId: data.mobilityExerciseId.present
          ? data.mobilityExerciseId.value
          : this.mobilityExerciseId,
      nameSnapshot: data.nameSnapshot.present
          ? data.nameSnapshot.value
          : this.nameSnapshot,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      prescribed: data.prescribed.present
          ? data.prescribed.value
          : this.prescribed,
      completed: data.completed.present ? data.completed.value : this.completed,
      setsDone: data.setsDone.present ? data.setsDone.value : this.setsDone,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MobilitySessionEntry(')
          ..write('id: $id, ')
          ..write('mobilitySessionId: $mobilitySessionId, ')
          ..write('mobilityExerciseId: $mobilityExerciseId, ')
          ..write('nameSnapshot: $nameSnapshot, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('prescribed: $prescribed, ')
          ..write('completed: $completed, ')
          ..write('setsDone: $setsDone, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    mobilitySessionId,
    mobilityExerciseId,
    nameSnapshot,
    sortOrder,
    prescribed,
    completed,
    setsDone,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MobilitySessionEntry &&
          other.id == this.id &&
          other.mobilitySessionId == this.mobilitySessionId &&
          other.mobilityExerciseId == this.mobilityExerciseId &&
          other.nameSnapshot == this.nameSnapshot &&
          other.sortOrder == this.sortOrder &&
          other.prescribed == this.prescribed &&
          other.completed == this.completed &&
          other.setsDone == this.setsDone &&
          other.notes == this.notes);
}

class MobilitySessionEntriesCompanion
    extends UpdateCompanion<MobilitySessionEntry> {
  final Value<String> id;
  final Value<String> mobilitySessionId;
  final Value<String> mobilityExerciseId;
  final Value<String> nameSnapshot;
  final Value<int> sortOrder;
  final Value<String?> prescribed;
  final Value<bool> completed;
  final Value<int?> setsDone;
  final Value<String?> notes;
  final Value<int> rowid;
  const MobilitySessionEntriesCompanion({
    this.id = const Value.absent(),
    this.mobilitySessionId = const Value.absent(),
    this.mobilityExerciseId = const Value.absent(),
    this.nameSnapshot = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.prescribed = const Value.absent(),
    this.completed = const Value.absent(),
    this.setsDone = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MobilitySessionEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String mobilitySessionId,
    required String mobilityExerciseId,
    required String nameSnapshot,
    required int sortOrder,
    this.prescribed = const Value.absent(),
    this.completed = const Value.absent(),
    this.setsDone = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : mobilitySessionId = Value(mobilitySessionId),
       mobilityExerciseId = Value(mobilityExerciseId),
       nameSnapshot = Value(nameSnapshot),
       sortOrder = Value(sortOrder);
  static Insertable<MobilitySessionEntry> custom({
    Expression<String>? id,
    Expression<String>? mobilitySessionId,
    Expression<String>? mobilityExerciseId,
    Expression<String>? nameSnapshot,
    Expression<int>? sortOrder,
    Expression<String>? prescribed,
    Expression<bool>? completed,
    Expression<int>? setsDone,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (mobilitySessionId != null) 'mobility_session_id': mobilitySessionId,
      if (mobilityExerciseId != null)
        'mobility_exercise_id': mobilityExerciseId,
      if (nameSnapshot != null) 'name_snapshot': nameSnapshot,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (prescribed != null) 'prescribed': prescribed,
      if (completed != null) 'completed': completed,
      if (setsDone != null) 'sets_done': setsDone,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MobilitySessionEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? mobilitySessionId,
    Value<String>? mobilityExerciseId,
    Value<String>? nameSnapshot,
    Value<int>? sortOrder,
    Value<String?>? prescribed,
    Value<bool>? completed,
    Value<int?>? setsDone,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return MobilitySessionEntriesCompanion(
      id: id ?? this.id,
      mobilitySessionId: mobilitySessionId ?? this.mobilitySessionId,
      mobilityExerciseId: mobilityExerciseId ?? this.mobilityExerciseId,
      nameSnapshot: nameSnapshot ?? this.nameSnapshot,
      sortOrder: sortOrder ?? this.sortOrder,
      prescribed: prescribed ?? this.prescribed,
      completed: completed ?? this.completed,
      setsDone: setsDone ?? this.setsDone,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (mobilitySessionId.present) {
      map['mobility_session_id'] = Variable<String>(mobilitySessionId.value);
    }
    if (mobilityExerciseId.present) {
      map['mobility_exercise_id'] = Variable<String>(mobilityExerciseId.value);
    }
    if (nameSnapshot.present) {
      map['name_snapshot'] = Variable<String>(nameSnapshot.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (prescribed.present) {
      map['prescribed'] = Variable<String>(prescribed.value);
    }
    if (completed.present) {
      map['completed'] = Variable<bool>(completed.value);
    }
    if (setsDone.present) {
      map['sets_done'] = Variable<int>(setsDone.value);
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
    return (StringBuffer('MobilitySessionEntriesCompanion(')
          ..write('id: $id, ')
          ..write('mobilitySessionId: $mobilitySessionId, ')
          ..write('mobilityExerciseId: $mobilityExerciseId, ')
          ..write('nameSnapshot: $nameSnapshot, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('prescribed: $prescribed, ')
          ..write('completed: $completed, ')
          ..write('setsDone: $setsDone, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecoveryCheckinsTable extends RecoveryCheckins
    with TableInfo<$RecoveryCheckinsTable, RecoveryCheckin> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecoveryCheckinsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    requiredDuringInsert: false,
    clientDefault: nowUtc,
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
    requiredDuringInsert: false,
    clientDefault: nowUtc,
  );
  static const VerificationMeta _editedAtMeta = const VerificationMeta(
    'editedAt',
  );
  @override
  late final GeneratedColumn<DateTime> editedAt = GeneratedColumn<DateTime>(
    'edited_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _athleteIdMeta = const VerificationMeta(
    'athleteId',
  );
  @override
  late final GeneratedColumn<String> athleteId = GeneratedColumn<String>(
    'athlete_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES athletes (id) ON DELETE RESTRICT',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, String> date =
      GeneratedColumn<String>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>($RecoveryCheckinsTable.$converterdate);
  static const VerificationMeta _sleepHoursMeta = const VerificationMeta(
    'sleepHours',
  );
  @override
  late final GeneratedColumn<double> sleepHours = GeneratedColumn<double>(
    'sleep_hours',
    aliasedName,
    true,
    check: () => ComparableExpr(sleepHours).isBetweenValues(0, 24),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sleepQualityMeta = const VerificationMeta(
    'sleepQuality',
  );
  @override
  late final GeneratedColumn<int> sleepQuality = GeneratedColumn<int>(
    'sleep_quality',
    aliasedName,
    true,
    check: () => ComparableExpr(sleepQuality).isBetweenValues(1, 5),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _energyMeta = const VerificationMeta('energy');
  @override
  late final GeneratedColumn<int> energy = GeneratedColumn<int>(
    'energy',
    aliasedName,
    true,
    check: () => ComparableExpr(energy).isBetweenValues(1, 5),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fatigueMeta = const VerificationMeta(
    'fatigue',
  );
  @override
  late final GeneratedColumn<int> fatigue = GeneratedColumn<int>(
    'fatigue',
    aliasedName,
    true,
    check: () => ComparableExpr(fatigue).isBetweenValues(1, 5),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sorenessMeta = const VerificationMeta(
    'soreness',
  );
  @override
  late final GeneratedColumn<int> soreness = GeneratedColumn<int>(
    'soreness',
    aliasedName,
    true,
    check: () => ComparableExpr(soreness).isBetweenValues(0, 10),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stressMeta = const VerificationMeta('stress');
  @override
  late final GeneratedColumn<int> stress = GeneratedColumn<int>(
    'stress',
    aliasedName,
    true,
    check: () => ComparableExpr(stress).isBetweenValues(1, 5),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _jointDiscomfortMeta = const VerificationMeta(
    'jointDiscomfort',
  );
  @override
  late final GeneratedColumn<bool> jointDiscomfort = GeneratedColumn<bool>(
    'joint_discomfort',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("joint_discomfort" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  discomfortLocations =
      GeneratedColumn<String>(
        'discomfort_locations',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<String>>(
        $RecoveryCheckinsTable.$converterdiscomfortLocations,
      );
  static const VerificationMeta _discomfortAltersMovementMeta =
      const VerificationMeta('discomfortAltersMovement');
  @override
  late final GeneratedColumn<bool> discomfortAltersMovement =
      GeneratedColumn<bool>(
        'discomfort_alters_movement',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("discomfort_alters_movement" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _commentsMeta = const VerificationMeta(
    'comments',
  );
  @override
  late final GeneratedColumn<String> comments = GeneratedColumn<String>(
    'comments',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<RecoveryStatus?, String>
  assessedStatus =
      GeneratedColumn<String>(
        'assessed_status',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<RecoveryStatus?>(
        $RecoveryCheckinsTable.$converterassessedStatusn,
      );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  assessmentReasons =
      GeneratedColumn<String>(
        'assessment_reasons',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<String>>(
        $RecoveryCheckinsTable.$converterassessmentReasons,
      );
  @override
  late final GeneratedColumnWithTypeConverter<RecoveryDecision?, String>
  decision =
      GeneratedColumn<String>(
        'decision',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<RecoveryDecision?>(
        $RecoveryCheckinsTable.$converterdecisionn,
      );
  static const VerificationMeta _decisionNoteMeta = const VerificationMeta(
    'decisionNote',
  );
  @override
  late final GeneratedColumn<String> decisionNote = GeneratedColumn<String>(
    'decision_note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    editedAt,
    athleteId,
    date,
    sleepHours,
    sleepQuality,
    energy,
    fatigue,
    soreness,
    stress,
    jointDiscomfort,
    discomfortLocations,
    discomfortAltersMovement,
    comments,
    assessedStatus,
    assessmentReasons,
    decision,
    decisionNote,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recovery_checkins';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecoveryCheckin> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('edited_at')) {
      context.handle(
        _editedAtMeta,
        editedAt.isAcceptableOrUnknown(data['edited_at']!, _editedAtMeta),
      );
    }
    if (data.containsKey('athlete_id')) {
      context.handle(
        _athleteIdMeta,
        athleteId.isAcceptableOrUnknown(data['athlete_id']!, _athleteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_athleteIdMeta);
    }
    if (data.containsKey('sleep_hours')) {
      context.handle(
        _sleepHoursMeta,
        sleepHours.isAcceptableOrUnknown(data['sleep_hours']!, _sleepHoursMeta),
      );
    }
    if (data.containsKey('sleep_quality')) {
      context.handle(
        _sleepQualityMeta,
        sleepQuality.isAcceptableOrUnknown(
          data['sleep_quality']!,
          _sleepQualityMeta,
        ),
      );
    }
    if (data.containsKey('energy')) {
      context.handle(
        _energyMeta,
        energy.isAcceptableOrUnknown(data['energy']!, _energyMeta),
      );
    }
    if (data.containsKey('fatigue')) {
      context.handle(
        _fatigueMeta,
        fatigue.isAcceptableOrUnknown(data['fatigue']!, _fatigueMeta),
      );
    }
    if (data.containsKey('soreness')) {
      context.handle(
        _sorenessMeta,
        soreness.isAcceptableOrUnknown(data['soreness']!, _sorenessMeta),
      );
    }
    if (data.containsKey('stress')) {
      context.handle(
        _stressMeta,
        stress.isAcceptableOrUnknown(data['stress']!, _stressMeta),
      );
    }
    if (data.containsKey('joint_discomfort')) {
      context.handle(
        _jointDiscomfortMeta,
        jointDiscomfort.isAcceptableOrUnknown(
          data['joint_discomfort']!,
          _jointDiscomfortMeta,
        ),
      );
    }
    if (data.containsKey('discomfort_alters_movement')) {
      context.handle(
        _discomfortAltersMovementMeta,
        discomfortAltersMovement.isAcceptableOrUnknown(
          data['discomfort_alters_movement']!,
          _discomfortAltersMovementMeta,
        ),
      );
    }
    if (data.containsKey('comments')) {
      context.handle(
        _commentsMeta,
        comments.isAcceptableOrUnknown(data['comments']!, _commentsMeta),
      );
    }
    if (data.containsKey('decision_note')) {
      context.handle(
        _decisionNoteMeta,
        decisionNote.isAcceptableOrUnknown(
          data['decision_note']!,
          _decisionNoteMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {athleteId, date},
  ];
  @override
  RecoveryCheckin map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecoveryCheckin(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      editedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}edited_at'],
      ),
      athleteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}athlete_id'],
      )!,
      date: $RecoveryCheckinsTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}date'],
        )!,
      ),
      sleepHours: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sleep_hours'],
      ),
      sleepQuality: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sleep_quality'],
      ),
      energy: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}energy'],
      ),
      fatigue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fatigue'],
      ),
      soreness: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}soreness'],
      ),
      stress: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stress'],
      ),
      jointDiscomfort: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}joint_discomfort'],
      )!,
      discomfortLocations: $RecoveryCheckinsTable.$converterdiscomfortLocations
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}discomfort_locations'],
            )!,
          ),
      discomfortAltersMovement: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}discomfort_alters_movement'],
      )!,
      comments: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comments'],
      ),
      assessedStatus: $RecoveryCheckinsTable.$converterassessedStatusn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}assessed_status'],
        ),
      ),
      assessmentReasons: $RecoveryCheckinsTable.$converterassessmentReasons
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}assessment_reasons'],
            )!,
          ),
      decision: $RecoveryCheckinsTable.$converterdecisionn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}decision'],
        ),
      ),
      decisionNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}decision_note'],
      ),
    );
  }

  @override
  $RecoveryCheckinsTable createAlias(String alias) {
    return $RecoveryCheckinsTable(attachedDatabase, alias);
  }

  static TypeConverter<LocalDate, String> $converterdate =
      const LocalDateConverter();
  static TypeConverter<List<String>, String> $converterdiscomfortLocations =
      const StringListConverter();
  static JsonTypeConverter2<RecoveryStatus, String, String>
  $converterassessedStatus = const EnumNameConverter<RecoveryStatus>(
    RecoveryStatus.values,
  );
  static JsonTypeConverter2<RecoveryStatus?, String?, String?>
  $converterassessedStatusn = JsonTypeConverter2.asNullable(
    $converterassessedStatus,
  );
  static TypeConverter<List<String>, String> $converterassessmentReasons =
      const StringListConverter();
  static JsonTypeConverter2<RecoveryDecision, String, String>
  $converterdecision = const EnumNameConverter<RecoveryDecision>(
    RecoveryDecision.values,
  );
  static JsonTypeConverter2<RecoveryDecision?, String?, String?>
  $converterdecisionn = JsonTypeConverter2.asNullable($converterdecision);
}

class RecoveryCheckin extends DataClass implements Insertable<RecoveryCheckin> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? editedAt;
  final String athleteId;
  final LocalDate date;
  final double? sleepHours;
  final int? sleepQuality;
  final int? energy;
  final int? fatigue;
  final int? soreness;
  final int? stress;
  final bool jointDiscomfort;
  final List<String> discomfortLocations;

  /// Whether the discomfort changes how the athlete moves.
  final bool discomfortAltersMovement;
  final String? comments;
  final RecoveryStatus? assessedStatus;
  final List<String> assessmentReasons;
  final RecoveryDecision? decision;
  final String? decisionNote;
  const RecoveryCheckin({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.editedAt,
    required this.athleteId,
    required this.date,
    this.sleepHours,
    this.sleepQuality,
    this.energy,
    this.fatigue,
    this.soreness,
    this.stress,
    required this.jointDiscomfort,
    required this.discomfortLocations,
    required this.discomfortAltersMovement,
    this.comments,
    this.assessedStatus,
    required this.assessmentReasons,
    this.decision,
    this.decisionNote,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || editedAt != null) {
      map['edited_at'] = Variable<DateTime>(editedAt);
    }
    map['athlete_id'] = Variable<String>(athleteId);
    {
      map['date'] = Variable<String>(
        $RecoveryCheckinsTable.$converterdate.toSql(date),
      );
    }
    if (!nullToAbsent || sleepHours != null) {
      map['sleep_hours'] = Variable<double>(sleepHours);
    }
    if (!nullToAbsent || sleepQuality != null) {
      map['sleep_quality'] = Variable<int>(sleepQuality);
    }
    if (!nullToAbsent || energy != null) {
      map['energy'] = Variable<int>(energy);
    }
    if (!nullToAbsent || fatigue != null) {
      map['fatigue'] = Variable<int>(fatigue);
    }
    if (!nullToAbsent || soreness != null) {
      map['soreness'] = Variable<int>(soreness);
    }
    if (!nullToAbsent || stress != null) {
      map['stress'] = Variable<int>(stress);
    }
    map['joint_discomfort'] = Variable<bool>(jointDiscomfort);
    {
      map['discomfort_locations'] = Variable<String>(
        $RecoveryCheckinsTable.$converterdiscomfortLocations.toSql(
          discomfortLocations,
        ),
      );
    }
    map['discomfort_alters_movement'] = Variable<bool>(
      discomfortAltersMovement,
    );
    if (!nullToAbsent || comments != null) {
      map['comments'] = Variable<String>(comments);
    }
    if (!nullToAbsent || assessedStatus != null) {
      map['assessed_status'] = Variable<String>(
        $RecoveryCheckinsTable.$converterassessedStatusn.toSql(assessedStatus),
      );
    }
    {
      map['assessment_reasons'] = Variable<String>(
        $RecoveryCheckinsTable.$converterassessmentReasons.toSql(
          assessmentReasons,
        ),
      );
    }
    if (!nullToAbsent || decision != null) {
      map['decision'] = Variable<String>(
        $RecoveryCheckinsTable.$converterdecisionn.toSql(decision),
      );
    }
    if (!nullToAbsent || decisionNote != null) {
      map['decision_note'] = Variable<String>(decisionNote);
    }
    return map;
  }

  RecoveryCheckinsCompanion toCompanion(bool nullToAbsent) {
    return RecoveryCheckinsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      editedAt: editedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(editedAt),
      athleteId: Value(athleteId),
      date: Value(date),
      sleepHours: sleepHours == null && nullToAbsent
          ? const Value.absent()
          : Value(sleepHours),
      sleepQuality: sleepQuality == null && nullToAbsent
          ? const Value.absent()
          : Value(sleepQuality),
      energy: energy == null && nullToAbsent
          ? const Value.absent()
          : Value(energy),
      fatigue: fatigue == null && nullToAbsent
          ? const Value.absent()
          : Value(fatigue),
      soreness: soreness == null && nullToAbsent
          ? const Value.absent()
          : Value(soreness),
      stress: stress == null && nullToAbsent
          ? const Value.absent()
          : Value(stress),
      jointDiscomfort: Value(jointDiscomfort),
      discomfortLocations: Value(discomfortLocations),
      discomfortAltersMovement: Value(discomfortAltersMovement),
      comments: comments == null && nullToAbsent
          ? const Value.absent()
          : Value(comments),
      assessedStatus: assessedStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(assessedStatus),
      assessmentReasons: Value(assessmentReasons),
      decision: decision == null && nullToAbsent
          ? const Value.absent()
          : Value(decision),
      decisionNote: decisionNote == null && nullToAbsent
          ? const Value.absent()
          : Value(decisionNote),
    );
  }

  factory RecoveryCheckin.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecoveryCheckin(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      editedAt: serializer.fromJson<DateTime?>(json['editedAt']),
      athleteId: serializer.fromJson<String>(json['athleteId']),
      date: serializer.fromJson<LocalDate>(json['date']),
      sleepHours: serializer.fromJson<double?>(json['sleepHours']),
      sleepQuality: serializer.fromJson<int?>(json['sleepQuality']),
      energy: serializer.fromJson<int?>(json['energy']),
      fatigue: serializer.fromJson<int?>(json['fatigue']),
      soreness: serializer.fromJson<int?>(json['soreness']),
      stress: serializer.fromJson<int?>(json['stress']),
      jointDiscomfort: serializer.fromJson<bool>(json['jointDiscomfort']),
      discomfortLocations: serializer.fromJson<List<String>>(
        json['discomfortLocations'],
      ),
      discomfortAltersMovement: serializer.fromJson<bool>(
        json['discomfortAltersMovement'],
      ),
      comments: serializer.fromJson<String?>(json['comments']),
      assessedStatus: $RecoveryCheckinsTable.$converterassessedStatusn.fromJson(
        serializer.fromJson<String?>(json['assessedStatus']),
      ),
      assessmentReasons: serializer.fromJson<List<String>>(
        json['assessmentReasons'],
      ),
      decision: $RecoveryCheckinsTable.$converterdecisionn.fromJson(
        serializer.fromJson<String?>(json['decision']),
      ),
      decisionNote: serializer.fromJson<String?>(json['decisionNote']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'editedAt': serializer.toJson<DateTime?>(editedAt),
      'athleteId': serializer.toJson<String>(athleteId),
      'date': serializer.toJson<LocalDate>(date),
      'sleepHours': serializer.toJson<double?>(sleepHours),
      'sleepQuality': serializer.toJson<int?>(sleepQuality),
      'energy': serializer.toJson<int?>(energy),
      'fatigue': serializer.toJson<int?>(fatigue),
      'soreness': serializer.toJson<int?>(soreness),
      'stress': serializer.toJson<int?>(stress),
      'jointDiscomfort': serializer.toJson<bool>(jointDiscomfort),
      'discomfortLocations': serializer.toJson<List<String>>(
        discomfortLocations,
      ),
      'discomfortAltersMovement': serializer.toJson<bool>(
        discomfortAltersMovement,
      ),
      'comments': serializer.toJson<String?>(comments),
      'assessedStatus': serializer.toJson<String?>(
        $RecoveryCheckinsTable.$converterassessedStatusn.toJson(assessedStatus),
      ),
      'assessmentReasons': serializer.toJson<List<String>>(assessmentReasons),
      'decision': serializer.toJson<String?>(
        $RecoveryCheckinsTable.$converterdecisionn.toJson(decision),
      ),
      'decisionNote': serializer.toJson<String?>(decisionNote),
    };
  }

  RecoveryCheckin copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> editedAt = const Value.absent(),
    String? athleteId,
    LocalDate? date,
    Value<double?> sleepHours = const Value.absent(),
    Value<int?> sleepQuality = const Value.absent(),
    Value<int?> energy = const Value.absent(),
    Value<int?> fatigue = const Value.absent(),
    Value<int?> soreness = const Value.absent(),
    Value<int?> stress = const Value.absent(),
    bool? jointDiscomfort,
    List<String>? discomfortLocations,
    bool? discomfortAltersMovement,
    Value<String?> comments = const Value.absent(),
    Value<RecoveryStatus?> assessedStatus = const Value.absent(),
    List<String>? assessmentReasons,
    Value<RecoveryDecision?> decision = const Value.absent(),
    Value<String?> decisionNote = const Value.absent(),
  }) => RecoveryCheckin(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    editedAt: editedAt.present ? editedAt.value : this.editedAt,
    athleteId: athleteId ?? this.athleteId,
    date: date ?? this.date,
    sleepHours: sleepHours.present ? sleepHours.value : this.sleepHours,
    sleepQuality: sleepQuality.present ? sleepQuality.value : this.sleepQuality,
    energy: energy.present ? energy.value : this.energy,
    fatigue: fatigue.present ? fatigue.value : this.fatigue,
    soreness: soreness.present ? soreness.value : this.soreness,
    stress: stress.present ? stress.value : this.stress,
    jointDiscomfort: jointDiscomfort ?? this.jointDiscomfort,
    discomfortLocations: discomfortLocations ?? this.discomfortLocations,
    discomfortAltersMovement:
        discomfortAltersMovement ?? this.discomfortAltersMovement,
    comments: comments.present ? comments.value : this.comments,
    assessedStatus: assessedStatus.present
        ? assessedStatus.value
        : this.assessedStatus,
    assessmentReasons: assessmentReasons ?? this.assessmentReasons,
    decision: decision.present ? decision.value : this.decision,
    decisionNote: decisionNote.present ? decisionNote.value : this.decisionNote,
  );
  RecoveryCheckin copyWithCompanion(RecoveryCheckinsCompanion data) {
    return RecoveryCheckin(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      athleteId: data.athleteId.present ? data.athleteId.value : this.athleteId,
      date: data.date.present ? data.date.value : this.date,
      sleepHours: data.sleepHours.present
          ? data.sleepHours.value
          : this.sleepHours,
      sleepQuality: data.sleepQuality.present
          ? data.sleepQuality.value
          : this.sleepQuality,
      energy: data.energy.present ? data.energy.value : this.energy,
      fatigue: data.fatigue.present ? data.fatigue.value : this.fatigue,
      soreness: data.soreness.present ? data.soreness.value : this.soreness,
      stress: data.stress.present ? data.stress.value : this.stress,
      jointDiscomfort: data.jointDiscomfort.present
          ? data.jointDiscomfort.value
          : this.jointDiscomfort,
      discomfortLocations: data.discomfortLocations.present
          ? data.discomfortLocations.value
          : this.discomfortLocations,
      discomfortAltersMovement: data.discomfortAltersMovement.present
          ? data.discomfortAltersMovement.value
          : this.discomfortAltersMovement,
      comments: data.comments.present ? data.comments.value : this.comments,
      assessedStatus: data.assessedStatus.present
          ? data.assessedStatus.value
          : this.assessedStatus,
      assessmentReasons: data.assessmentReasons.present
          ? data.assessmentReasons.value
          : this.assessmentReasons,
      decision: data.decision.present ? data.decision.value : this.decision,
      decisionNote: data.decisionNote.present
          ? data.decisionNote.value
          : this.decisionNote,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecoveryCheckin(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('editedAt: $editedAt, ')
          ..write('athleteId: $athleteId, ')
          ..write('date: $date, ')
          ..write('sleepHours: $sleepHours, ')
          ..write('sleepQuality: $sleepQuality, ')
          ..write('energy: $energy, ')
          ..write('fatigue: $fatigue, ')
          ..write('soreness: $soreness, ')
          ..write('stress: $stress, ')
          ..write('jointDiscomfort: $jointDiscomfort, ')
          ..write('discomfortLocations: $discomfortLocations, ')
          ..write('discomfortAltersMovement: $discomfortAltersMovement, ')
          ..write('comments: $comments, ')
          ..write('assessedStatus: $assessedStatus, ')
          ..write('assessmentReasons: $assessmentReasons, ')
          ..write('decision: $decision, ')
          ..write('decisionNote: $decisionNote')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    editedAt,
    athleteId,
    date,
    sleepHours,
    sleepQuality,
    energy,
    fatigue,
    soreness,
    stress,
    jointDiscomfort,
    discomfortLocations,
    discomfortAltersMovement,
    comments,
    assessedStatus,
    assessmentReasons,
    decision,
    decisionNote,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecoveryCheckin &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.editedAt == this.editedAt &&
          other.athleteId == this.athleteId &&
          other.date == this.date &&
          other.sleepHours == this.sleepHours &&
          other.sleepQuality == this.sleepQuality &&
          other.energy == this.energy &&
          other.fatigue == this.fatigue &&
          other.soreness == this.soreness &&
          other.stress == this.stress &&
          other.jointDiscomfort == this.jointDiscomfort &&
          other.discomfortLocations == this.discomfortLocations &&
          other.discomfortAltersMovement == this.discomfortAltersMovement &&
          other.comments == this.comments &&
          other.assessedStatus == this.assessedStatus &&
          other.assessmentReasons == this.assessmentReasons &&
          other.decision == this.decision &&
          other.decisionNote == this.decisionNote);
}

class RecoveryCheckinsCompanion extends UpdateCompanion<RecoveryCheckin> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> editedAt;
  final Value<String> athleteId;
  final Value<LocalDate> date;
  final Value<double?> sleepHours;
  final Value<int?> sleepQuality;
  final Value<int?> energy;
  final Value<int?> fatigue;
  final Value<int?> soreness;
  final Value<int?> stress;
  final Value<bool> jointDiscomfort;
  final Value<List<String>> discomfortLocations;
  final Value<bool> discomfortAltersMovement;
  final Value<String?> comments;
  final Value<RecoveryStatus?> assessedStatus;
  final Value<List<String>> assessmentReasons;
  final Value<RecoveryDecision?> decision;
  final Value<String?> decisionNote;
  final Value<int> rowid;
  const RecoveryCheckinsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.athleteId = const Value.absent(),
    this.date = const Value.absent(),
    this.sleepHours = const Value.absent(),
    this.sleepQuality = const Value.absent(),
    this.energy = const Value.absent(),
    this.fatigue = const Value.absent(),
    this.soreness = const Value.absent(),
    this.stress = const Value.absent(),
    this.jointDiscomfort = const Value.absent(),
    this.discomfortLocations = const Value.absent(),
    this.discomfortAltersMovement = const Value.absent(),
    this.comments = const Value.absent(),
    this.assessedStatus = const Value.absent(),
    this.assessmentReasons = const Value.absent(),
    this.decision = const Value.absent(),
    this.decisionNote = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecoveryCheckinsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.editedAt = const Value.absent(),
    required String athleteId,
    required LocalDate date,
    this.sleepHours = const Value.absent(),
    this.sleepQuality = const Value.absent(),
    this.energy = const Value.absent(),
    this.fatigue = const Value.absent(),
    this.soreness = const Value.absent(),
    this.stress = const Value.absent(),
    this.jointDiscomfort = const Value.absent(),
    this.discomfortLocations = const Value.absent(),
    this.discomfortAltersMovement = const Value.absent(),
    this.comments = const Value.absent(),
    this.assessedStatus = const Value.absent(),
    this.assessmentReasons = const Value.absent(),
    this.decision = const Value.absent(),
    this.decisionNote = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : athleteId = Value(athleteId),
       date = Value(date);
  static Insertable<RecoveryCheckin> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? editedAt,
    Expression<String>? athleteId,
    Expression<String>? date,
    Expression<double>? sleepHours,
    Expression<int>? sleepQuality,
    Expression<int>? energy,
    Expression<int>? fatigue,
    Expression<int>? soreness,
    Expression<int>? stress,
    Expression<bool>? jointDiscomfort,
    Expression<String>? discomfortLocations,
    Expression<bool>? discomfortAltersMovement,
    Expression<String>? comments,
    Expression<String>? assessedStatus,
    Expression<String>? assessmentReasons,
    Expression<String>? decision,
    Expression<String>? decisionNote,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (editedAt != null) 'edited_at': editedAt,
      if (athleteId != null) 'athlete_id': athleteId,
      if (date != null) 'date': date,
      if (sleepHours != null) 'sleep_hours': sleepHours,
      if (sleepQuality != null) 'sleep_quality': sleepQuality,
      if (energy != null) 'energy': energy,
      if (fatigue != null) 'fatigue': fatigue,
      if (soreness != null) 'soreness': soreness,
      if (stress != null) 'stress': stress,
      if (jointDiscomfort != null) 'joint_discomfort': jointDiscomfort,
      if (discomfortLocations != null)
        'discomfort_locations': discomfortLocations,
      if (discomfortAltersMovement != null)
        'discomfort_alters_movement': discomfortAltersMovement,
      if (comments != null) 'comments': comments,
      if (assessedStatus != null) 'assessed_status': assessedStatus,
      if (assessmentReasons != null) 'assessment_reasons': assessmentReasons,
      if (decision != null) 'decision': decision,
      if (decisionNote != null) 'decision_note': decisionNote,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecoveryCheckinsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? editedAt,
    Value<String>? athleteId,
    Value<LocalDate>? date,
    Value<double?>? sleepHours,
    Value<int?>? sleepQuality,
    Value<int?>? energy,
    Value<int?>? fatigue,
    Value<int?>? soreness,
    Value<int?>? stress,
    Value<bool>? jointDiscomfort,
    Value<List<String>>? discomfortLocations,
    Value<bool>? discomfortAltersMovement,
    Value<String?>? comments,
    Value<RecoveryStatus?>? assessedStatus,
    Value<List<String>>? assessmentReasons,
    Value<RecoveryDecision?>? decision,
    Value<String?>? decisionNote,
    Value<int>? rowid,
  }) {
    return RecoveryCheckinsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      editedAt: editedAt ?? this.editedAt,
      athleteId: athleteId ?? this.athleteId,
      date: date ?? this.date,
      sleepHours: sleepHours ?? this.sleepHours,
      sleepQuality: sleepQuality ?? this.sleepQuality,
      energy: energy ?? this.energy,
      fatigue: fatigue ?? this.fatigue,
      soreness: soreness ?? this.soreness,
      stress: stress ?? this.stress,
      jointDiscomfort: jointDiscomfort ?? this.jointDiscomfort,
      discomfortLocations: discomfortLocations ?? this.discomfortLocations,
      discomfortAltersMovement:
          discomfortAltersMovement ?? this.discomfortAltersMovement,
      comments: comments ?? this.comments,
      assessedStatus: assessedStatus ?? this.assessedStatus,
      assessmentReasons: assessmentReasons ?? this.assessmentReasons,
      decision: decision ?? this.decision,
      decisionNote: decisionNote ?? this.decisionNote,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (editedAt.present) {
      map['edited_at'] = Variable<DateTime>(editedAt.value);
    }
    if (athleteId.present) {
      map['athlete_id'] = Variable<String>(athleteId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(
        $RecoveryCheckinsTable.$converterdate.toSql(date.value),
      );
    }
    if (sleepHours.present) {
      map['sleep_hours'] = Variable<double>(sleepHours.value);
    }
    if (sleepQuality.present) {
      map['sleep_quality'] = Variable<int>(sleepQuality.value);
    }
    if (energy.present) {
      map['energy'] = Variable<int>(energy.value);
    }
    if (fatigue.present) {
      map['fatigue'] = Variable<int>(fatigue.value);
    }
    if (soreness.present) {
      map['soreness'] = Variable<int>(soreness.value);
    }
    if (stress.present) {
      map['stress'] = Variable<int>(stress.value);
    }
    if (jointDiscomfort.present) {
      map['joint_discomfort'] = Variable<bool>(jointDiscomfort.value);
    }
    if (discomfortLocations.present) {
      map['discomfort_locations'] = Variable<String>(
        $RecoveryCheckinsTable.$converterdiscomfortLocations.toSql(
          discomfortLocations.value,
        ),
      );
    }
    if (discomfortAltersMovement.present) {
      map['discomfort_alters_movement'] = Variable<bool>(
        discomfortAltersMovement.value,
      );
    }
    if (comments.present) {
      map['comments'] = Variable<String>(comments.value);
    }
    if (assessedStatus.present) {
      map['assessed_status'] = Variable<String>(
        $RecoveryCheckinsTable.$converterassessedStatusn.toSql(
          assessedStatus.value,
        ),
      );
    }
    if (assessmentReasons.present) {
      map['assessment_reasons'] = Variable<String>(
        $RecoveryCheckinsTable.$converterassessmentReasons.toSql(
          assessmentReasons.value,
        ),
      );
    }
    if (decision.present) {
      map['decision'] = Variable<String>(
        $RecoveryCheckinsTable.$converterdecisionn.toSql(decision.value),
      );
    }
    if (decisionNote.present) {
      map['decision_note'] = Variable<String>(decisionNote.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecoveryCheckinsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('editedAt: $editedAt, ')
          ..write('athleteId: $athleteId, ')
          ..write('date: $date, ')
          ..write('sleepHours: $sleepHours, ')
          ..write('sleepQuality: $sleepQuality, ')
          ..write('energy: $energy, ')
          ..write('fatigue: $fatigue, ')
          ..write('soreness: $soreness, ')
          ..write('stress: $stress, ')
          ..write('jointDiscomfort: $jointDiscomfort, ')
          ..write('discomfortLocations: $discomfortLocations, ')
          ..write('discomfortAltersMovement: $discomfortAltersMovement, ')
          ..write('comments: $comments, ')
          ..write('assessedStatus: $assessedStatus, ')
          ..write('assessmentReasons: $assessmentReasons, ')
          ..write('decision: $decision, ')
          ..write('decisionNote: $decisionNote, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  late final $AthletesTable athletes = $AthletesTable(this);
  late final $AthleteMeasurementsTable athleteMeasurements =
      $AthleteMeasurementsTable(this);
  late final $MeasurementPhotosTable measurementPhotos =
      $MeasurementPhotosTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $ExercisesTable exercises = $ExercisesTable(this);
  late final $ExerciseAlternativesTable exerciseAlternatives =
      $ExerciseAlternativesTable(this);
  late final $MobilityExercisesTable mobilityExercises =
      $MobilityExercisesTable(this);
  late final $TrainingProgramsTable trainingPrograms = $TrainingProgramsTable(
    this,
  );
  late final $TrainingPhasesTable trainingPhases = $TrainingPhasesTable(this);
  late final $TrainingWeeksTable trainingWeeks = $TrainingWeeksTable(this);
  late final $WorkoutTemplatesTable workoutTemplates = $WorkoutTemplatesTable(
    this,
  );
  late final $WorkoutTemplateExercisesTable workoutTemplateExercises =
      $WorkoutTemplateExercisesTable(this);
  late final $CardioPrescriptionsTable cardioPrescriptions =
      $CardioPrescriptionsTable(this);
  late final $ScheduledWorkoutsTable scheduledWorkouts =
      $ScheduledWorkoutsTable(this);
  late final $WorkoutSessionsTable workoutSessions = $WorkoutSessionsTable(
    this,
  );
  late final $WorkoutSessionExercisesTable workoutSessionExercises =
      $WorkoutSessionExercisesTable(this);
  late final $WorkoutSetsTable workoutSets = $WorkoutSetsTable(this);
  late final $PersonalRecordsTable personalRecords = $PersonalRecordsTable(
    this,
  );
  late final $ProgressionRecommendationsTable progressionRecommendations =
      $ProgressionRecommendationsTable(this);
  late final $CardioSessionsTable cardioSessions = $CardioSessionsTable(this);
  late final $CardioIntervalsTable cardioIntervals = $CardioIntervalsTable(
    this,
  );
  late final $SoccerPerformanceSessionsTable soccerPerformanceSessions =
      $SoccerPerformanceSessionsTable(this);
  late final $SprintRecordsTable sprintRecords = $SprintRecordsTable(this);
  late final $MobilitySessionsTable mobilitySessions = $MobilitySessionsTable(
    this,
  );
  late final $MobilitySessionEntriesTable mobilitySessionEntries =
      $MobilitySessionEntriesTable(this);
  late final $RecoveryCheckinsTable recoveryCheckins = $RecoveryCheckinsTable(
    this,
  );
  late final Index athleteMeasurementsByDate = Index(
    'athlete_measurements_by_date',
    'CREATE INDEX athlete_measurements_by_date ON athlete_measurements (athlete_id, measured_on)',
  );
  late final Index exercisesByName = Index(
    'exercises_by_name',
    'CREATE INDEX exercises_by_name ON exercises (name)',
  );
  late final Index mobilityExercisesByZone = Index(
    'mobility_exercises_by_zone',
    'CREATE INDEX mobility_exercises_by_zone ON mobility_exercises (zone)',
  );
  late final Index workoutTemplatesByProgram = Index(
    'workout_templates_by_program',
    'CREATE INDEX workout_templates_by_program ON workout_templates (program_id)',
  );
  late final Index templateExercisesByTemplate = Index(
    'template_exercises_by_template',
    'CREATE INDEX template_exercises_by_template ON workout_template_exercises (template_id, sort_order)',
  );
  late final Index scheduledWorkoutsByDate = Index(
    'scheduled_workouts_by_date',
    'CREATE INDEX scheduled_workouts_by_date ON scheduled_workouts (program_id, scheduled_date)',
  );
  late final Index workoutSessionsByDate = Index(
    'workout_sessions_by_date',
    'CREATE INDEX workout_sessions_by_date ON workout_sessions (athlete_id, performed_on)',
  );
  late final Index workoutSessionsByStatus = Index(
    'workout_sessions_by_status',
    'CREATE INDEX workout_sessions_by_status ON workout_sessions (status)',
  );
  late final Index sessionExercisesBySession = Index(
    'session_exercises_by_session',
    'CREATE INDEX session_exercises_by_session ON workout_session_exercises (session_id, sort_order)',
  );
  late final Index workoutSetsByExercise = Index(
    'workout_sets_by_exercise',
    'CREATE INDEX workout_sets_by_exercise ON workout_sets (session_exercise_id, set_number)',
  );
  late final Index personalRecordsByExercise = Index(
    'personal_records_by_exercise',
    'CREATE INDEX personal_records_by_exercise ON personal_records (athlete_id, exercise_id)',
  );
  late final Index recommendationsByExercise = Index(
    'recommendations_by_exercise',
    'CREATE INDEX recommendations_by_exercise ON progression_recommendations (athlete_id, exercise_id)',
  );
  late final Index cardioSessionsByDate = Index(
    'cardio_sessions_by_date',
    'CREATE INDEX cardio_sessions_by_date ON cardio_sessions (athlete_id, performed_on)',
  );
  late final Index soccerSessionsByDate = Index(
    'soccer_sessions_by_date',
    'CREATE INDEX soccer_sessions_by_date ON soccer_performance_sessions (athlete_id, performed_on)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    athletes,
    athleteMeasurements,
    measurementPhotos,
    appSettings,
    exercises,
    exerciseAlternatives,
    mobilityExercises,
    trainingPrograms,
    trainingPhases,
    trainingWeeks,
    workoutTemplates,
    workoutTemplateExercises,
    cardioPrescriptions,
    scheduledWorkouts,
    workoutSessions,
    workoutSessionExercises,
    workoutSets,
    personalRecords,
    progressionRecommendations,
    cardioSessions,
    cardioIntervals,
    soccerPerformanceSessions,
    sprintRecords,
    mobilitySessions,
    mobilitySessionEntries,
    recoveryCheckins,
    athleteMeasurementsByDate,
    exercisesByName,
    mobilityExercisesByZone,
    workoutTemplatesByProgram,
    templateExercisesByTemplate,
    scheduledWorkoutsByDate,
    workoutSessionsByDate,
    workoutSessionsByStatus,
    sessionExercisesBySession,
    workoutSetsByExercise,
    personalRecordsByExercise,
    recommendationsByExercise,
    cardioSessionsByDate,
    soccerSessionsByDate,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'athlete_measurements',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('measurement_photos', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'exercises',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('exercise_alternatives', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'exercises',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('exercise_alternatives', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'training_programs',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('training_phases', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'training_programs',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('training_weeks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'training_phases',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('training_weeks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'training_programs',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('workout_templates', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workout_templates',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('workout_template_exercises', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workout_templates',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('cardio_prescriptions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workout_templates',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('scheduled_workouts', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'scheduled_workouts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('workout_sessions', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'training_programs',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('workout_sessions', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workout_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('workout_session_exercises', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workout_session_exercises',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('workout_sets', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workout_sets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('personal_records', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workout_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('progression_recommendations', kind: UpdateKind.update),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'scheduled_workouts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('cardio_sessions', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workout_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('cardio_sessions', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cardio_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('cardio_intervals', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'scheduled_workouts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('soccer_performance_sessions', kind: UpdateKind.update),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'soccer_performance_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sprint_records', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'scheduled_workouts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('mobility_sessions', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'mobility_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('mobility_session_entries', kind: UpdateKind.delete),
      ],
    ),
  ]);
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}
