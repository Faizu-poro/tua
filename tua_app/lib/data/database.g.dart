// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $JournalEntriesTable extends JournalEntries
    with TableInfo<$JournalEntriesTable, JournalEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JournalEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _moodIdMeta = const VerificationMeta('moodId');
  @override
  late final GeneratedColumn<String> moodId = GeneratedColumn<String>(
      'mood_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _bodyTextMeta =
      const VerificationMeta('bodyText');
  @override
  late final GeneratedColumn<String> bodyText = GeneratedColumn<String>(
      'body_text', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _oneLineWinMeta =
      const VerificationMeta('oneLineWin');
  @override
  late final GeneratedColumn<String> oneLineWin = GeneratedColumn<String>(
      'one_line_win', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _tagsCsvMeta =
      const VerificationMeta('tagsCsv');
  @override
  late final GeneratedColumn<String> tagsCsv = GeneratedColumn<String>(
      'tags_csv', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _buddyReplyMeta =
      const VerificationMeta('buddyReply');
  @override
  late final GeneratedColumn<String> buddyReply = GeneratedColumn<String>(
      'buddy_reply', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, createdAt, moodId, bodyText, oneLineWin, tagsCsv, buddyReply];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'journal_entries';
  @override
  VerificationContext validateIntegrity(Insertable<JournalEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('mood_id')) {
      context.handle(_moodIdMeta,
          moodId.isAcceptableOrUnknown(data['mood_id']!, _moodIdMeta));
    } else if (isInserting) {
      context.missing(_moodIdMeta);
    }
    if (data.containsKey('body_text')) {
      context.handle(_bodyTextMeta,
          bodyText.isAcceptableOrUnknown(data['body_text']!, _bodyTextMeta));
    }
    if (data.containsKey('one_line_win')) {
      context.handle(
          _oneLineWinMeta,
          oneLineWin.isAcceptableOrUnknown(
              data['one_line_win']!, _oneLineWinMeta));
    }
    if (data.containsKey('tags_csv')) {
      context.handle(_tagsCsvMeta,
          tagsCsv.isAcceptableOrUnknown(data['tags_csv']!, _tagsCsvMeta));
    }
    if (data.containsKey('buddy_reply')) {
      context.handle(
          _buddyReplyMeta,
          buddyReply.isAcceptableOrUnknown(
              data['buddy_reply']!, _buddyReplyMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  JournalEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JournalEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      moodId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}mood_id'])!,
      bodyText: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}body_text'])!,
      oneLineWin: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}one_line_win'])!,
      tagsCsv: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tags_csv'])!,
      buddyReply: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}buddy_reply']),
    );
  }

  @override
  $JournalEntriesTable createAlias(String alias) {
    return $JournalEntriesTable(attachedDatabase, alias);
  }
}

class JournalEntry extends DataClass implements Insertable<JournalEntry> {
  final int id;
  final DateTime createdAt;
  final String moodId;
  final String bodyText;
  final String oneLineWin;
  final String tagsCsv;
  final String? buddyReply;
  const JournalEntry(
      {required this.id,
      required this.createdAt,
      required this.moodId,
      required this.bodyText,
      required this.oneLineWin,
      required this.tagsCsv,
      this.buddyReply});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['mood_id'] = Variable<String>(moodId);
    map['body_text'] = Variable<String>(bodyText);
    map['one_line_win'] = Variable<String>(oneLineWin);
    map['tags_csv'] = Variable<String>(tagsCsv);
    if (!nullToAbsent || buddyReply != null) {
      map['buddy_reply'] = Variable<String>(buddyReply);
    }
    return map;
  }

  JournalEntriesCompanion toCompanion(bool nullToAbsent) {
    return JournalEntriesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      moodId: Value(moodId),
      bodyText: Value(bodyText),
      oneLineWin: Value(oneLineWin),
      tagsCsv: Value(tagsCsv),
      buddyReply: buddyReply == null && nullToAbsent
          ? const Value.absent()
          : Value(buddyReply),
    );
  }

  factory JournalEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JournalEntry(
      id: serializer.fromJson<int>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      moodId: serializer.fromJson<String>(json['moodId']),
      bodyText: serializer.fromJson<String>(json['bodyText']),
      oneLineWin: serializer.fromJson<String>(json['oneLineWin']),
      tagsCsv: serializer.fromJson<String>(json['tagsCsv']),
      buddyReply: serializer.fromJson<String?>(json['buddyReply']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'moodId': serializer.toJson<String>(moodId),
      'bodyText': serializer.toJson<String>(bodyText),
      'oneLineWin': serializer.toJson<String>(oneLineWin),
      'tagsCsv': serializer.toJson<String>(tagsCsv),
      'buddyReply': serializer.toJson<String?>(buddyReply),
    };
  }

  JournalEntry copyWith(
          {int? id,
          DateTime? createdAt,
          String? moodId,
          String? bodyText,
          String? oneLineWin,
          String? tagsCsv,
          Value<String?> buddyReply = const Value.absent()}) =>
      JournalEntry(
        id: id ?? this.id,
        createdAt: createdAt ?? this.createdAt,
        moodId: moodId ?? this.moodId,
        bodyText: bodyText ?? this.bodyText,
        oneLineWin: oneLineWin ?? this.oneLineWin,
        tagsCsv: tagsCsv ?? this.tagsCsv,
        buddyReply: buddyReply.present ? buddyReply.value : this.buddyReply,
      );
  JournalEntry copyWithCompanion(JournalEntriesCompanion data) {
    return JournalEntry(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      moodId: data.moodId.present ? data.moodId.value : this.moodId,
      bodyText: data.bodyText.present ? data.bodyText.value : this.bodyText,
      oneLineWin:
          data.oneLineWin.present ? data.oneLineWin.value : this.oneLineWin,
      tagsCsv: data.tagsCsv.present ? data.tagsCsv.value : this.tagsCsv,
      buddyReply:
          data.buddyReply.present ? data.buddyReply.value : this.buddyReply,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JournalEntry(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('moodId: $moodId, ')
          ..write('bodyText: $bodyText, ')
          ..write('oneLineWin: $oneLineWin, ')
          ..write('tagsCsv: $tagsCsv, ')
          ..write('buddyReply: $buddyReply')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, createdAt, moodId, bodyText, oneLineWin, tagsCsv, buddyReply);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JournalEntry &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.moodId == this.moodId &&
          other.bodyText == this.bodyText &&
          other.oneLineWin == this.oneLineWin &&
          other.tagsCsv == this.tagsCsv &&
          other.buddyReply == this.buddyReply);
}

class JournalEntriesCompanion extends UpdateCompanion<JournalEntry> {
  final Value<int> id;
  final Value<DateTime> createdAt;
  final Value<String> moodId;
  final Value<String> bodyText;
  final Value<String> oneLineWin;
  final Value<String> tagsCsv;
  final Value<String?> buddyReply;
  const JournalEntriesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.moodId = const Value.absent(),
    this.bodyText = const Value.absent(),
    this.oneLineWin = const Value.absent(),
    this.tagsCsv = const Value.absent(),
    this.buddyReply = const Value.absent(),
  });
  JournalEntriesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    required String moodId,
    this.bodyText = const Value.absent(),
    this.oneLineWin = const Value.absent(),
    this.tagsCsv = const Value.absent(),
    this.buddyReply = const Value.absent(),
  }) : moodId = Value(moodId);
  static Insertable<JournalEntry> custom({
    Expression<int>? id,
    Expression<DateTime>? createdAt,
    Expression<String>? moodId,
    Expression<String>? bodyText,
    Expression<String>? oneLineWin,
    Expression<String>? tagsCsv,
    Expression<String>? buddyReply,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (moodId != null) 'mood_id': moodId,
      if (bodyText != null) 'body_text': bodyText,
      if (oneLineWin != null) 'one_line_win': oneLineWin,
      if (tagsCsv != null) 'tags_csv': tagsCsv,
      if (buddyReply != null) 'buddy_reply': buddyReply,
    });
  }

  JournalEntriesCompanion copyWith(
      {Value<int>? id,
      Value<DateTime>? createdAt,
      Value<String>? moodId,
      Value<String>? bodyText,
      Value<String>? oneLineWin,
      Value<String>? tagsCsv,
      Value<String?>? buddyReply}) {
    return JournalEntriesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      moodId: moodId ?? this.moodId,
      bodyText: bodyText ?? this.bodyText,
      oneLineWin: oneLineWin ?? this.oneLineWin,
      tagsCsv: tagsCsv ?? this.tagsCsv,
      buddyReply: buddyReply ?? this.buddyReply,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (moodId.present) {
      map['mood_id'] = Variable<String>(moodId.value);
    }
    if (bodyText.present) {
      map['body_text'] = Variable<String>(bodyText.value);
    }
    if (oneLineWin.present) {
      map['one_line_win'] = Variable<String>(oneLineWin.value);
    }
    if (tagsCsv.present) {
      map['tags_csv'] = Variable<String>(tagsCsv.value);
    }
    if (buddyReply.present) {
      map['buddy_reply'] = Variable<String>(buddyReply.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JournalEntriesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('moodId: $moodId, ')
          ..write('bodyText: $bodyText, ')
          ..write('oneLineWin: $oneLineWin, ')
          ..write('tagsCsv: $tagsCsv, ')
          ..write('buddyReply: $buddyReply')
          ..write(')'))
        .toString();
  }
}

class $CycleLogsTable extends CycleLogs
    with TableInfo<$CycleLogsTable, CycleLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CycleLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _logDateMeta =
      const VerificationMeta('logDate');
  @override
  late final GeneratedColumn<DateTime> logDate = GeneratedColumn<DateTime>(
      'log_date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _isPeriodStartMeta =
      const VerificationMeta('isPeriodStart');
  @override
  late final GeneratedColumn<bool> isPeriodStart = GeneratedColumn<bool>(
      'is_period_start', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_period_start" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _flowLevelMeta =
      const VerificationMeta('flowLevel');
  @override
  late final GeneratedColumn<String> flowLevel = GeneratedColumn<String>(
      'flow_level', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('none'));
  static const VerificationMeta _painLevelMeta =
      const VerificationMeta('painLevel');
  @override
  late final GeneratedColumn<int> painLevel = GeneratedColumn<int>(
      'pain_level', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _symptomsCsvMeta =
      const VerificationMeta('symptomsCsv');
  @override
  late final GeneratedColumn<String> symptomsCsv = GeneratedColumn<String>(
      'symptoms_csv', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  @override
  List<GeneratedColumn> get $columns =>
      [id, logDate, isPeriodStart, flowLevel, painLevel, symptomsCsv];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cycle_logs';
  @override
  VerificationContext validateIntegrity(Insertable<CycleLog> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('log_date')) {
      context.handle(_logDateMeta,
          logDate.isAcceptableOrUnknown(data['log_date']!, _logDateMeta));
    } else if (isInserting) {
      context.missing(_logDateMeta);
    }
    if (data.containsKey('is_period_start')) {
      context.handle(
          _isPeriodStartMeta,
          isPeriodStart.isAcceptableOrUnknown(
              data['is_period_start']!, _isPeriodStartMeta));
    }
    if (data.containsKey('flow_level')) {
      context.handle(_flowLevelMeta,
          flowLevel.isAcceptableOrUnknown(data['flow_level']!, _flowLevelMeta));
    }
    if (data.containsKey('pain_level')) {
      context.handle(_painLevelMeta,
          painLevel.isAcceptableOrUnknown(data['pain_level']!, _painLevelMeta));
    }
    if (data.containsKey('symptoms_csv')) {
      context.handle(
          _symptomsCsvMeta,
          symptomsCsv.isAcceptableOrUnknown(
              data['symptoms_csv']!, _symptomsCsvMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CycleLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CycleLog(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      logDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}log_date'])!,
      isPeriodStart: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_period_start'])!,
      flowLevel: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}flow_level'])!,
      painLevel: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}pain_level'])!,
      symptomsCsv: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}symptoms_csv'])!,
    );
  }

  @override
  $CycleLogsTable createAlias(String alias) {
    return $CycleLogsTable(attachedDatabase, alias);
  }
}

class CycleLog extends DataClass implements Insertable<CycleLog> {
  final int id;
  final DateTime logDate;
  final bool isPeriodStart;
  final String flowLevel;
  final int painLevel;
  final String symptomsCsv;
  const CycleLog(
      {required this.id,
      required this.logDate,
      required this.isPeriodStart,
      required this.flowLevel,
      required this.painLevel,
      required this.symptomsCsv});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['log_date'] = Variable<DateTime>(logDate);
    map['is_period_start'] = Variable<bool>(isPeriodStart);
    map['flow_level'] = Variable<String>(flowLevel);
    map['pain_level'] = Variable<int>(painLevel);
    map['symptoms_csv'] = Variable<String>(symptomsCsv);
    return map;
  }

  CycleLogsCompanion toCompanion(bool nullToAbsent) {
    return CycleLogsCompanion(
      id: Value(id),
      logDate: Value(logDate),
      isPeriodStart: Value(isPeriodStart),
      flowLevel: Value(flowLevel),
      painLevel: Value(painLevel),
      symptomsCsv: Value(symptomsCsv),
    );
  }

  factory CycleLog.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CycleLog(
      id: serializer.fromJson<int>(json['id']),
      logDate: serializer.fromJson<DateTime>(json['logDate']),
      isPeriodStart: serializer.fromJson<bool>(json['isPeriodStart']),
      flowLevel: serializer.fromJson<String>(json['flowLevel']),
      painLevel: serializer.fromJson<int>(json['painLevel']),
      symptomsCsv: serializer.fromJson<String>(json['symptomsCsv']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'logDate': serializer.toJson<DateTime>(logDate),
      'isPeriodStart': serializer.toJson<bool>(isPeriodStart),
      'flowLevel': serializer.toJson<String>(flowLevel),
      'painLevel': serializer.toJson<int>(painLevel),
      'symptomsCsv': serializer.toJson<String>(symptomsCsv),
    };
  }

  CycleLog copyWith(
          {int? id,
          DateTime? logDate,
          bool? isPeriodStart,
          String? flowLevel,
          int? painLevel,
          String? symptomsCsv}) =>
      CycleLog(
        id: id ?? this.id,
        logDate: logDate ?? this.logDate,
        isPeriodStart: isPeriodStart ?? this.isPeriodStart,
        flowLevel: flowLevel ?? this.flowLevel,
        painLevel: painLevel ?? this.painLevel,
        symptomsCsv: symptomsCsv ?? this.symptomsCsv,
      );
  CycleLog copyWithCompanion(CycleLogsCompanion data) {
    return CycleLog(
      id: data.id.present ? data.id.value : this.id,
      logDate: data.logDate.present ? data.logDate.value : this.logDate,
      isPeriodStart: data.isPeriodStart.present
          ? data.isPeriodStart.value
          : this.isPeriodStart,
      flowLevel: data.flowLevel.present ? data.flowLevel.value : this.flowLevel,
      painLevel: data.painLevel.present ? data.painLevel.value : this.painLevel,
      symptomsCsv:
          data.symptomsCsv.present ? data.symptomsCsv.value : this.symptomsCsv,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CycleLog(')
          ..write('id: $id, ')
          ..write('logDate: $logDate, ')
          ..write('isPeriodStart: $isPeriodStart, ')
          ..write('flowLevel: $flowLevel, ')
          ..write('painLevel: $painLevel, ')
          ..write('symptomsCsv: $symptomsCsv')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, logDate, isPeriodStart, flowLevel, painLevel, symptomsCsv);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CycleLog &&
          other.id == this.id &&
          other.logDate == this.logDate &&
          other.isPeriodStart == this.isPeriodStart &&
          other.flowLevel == this.flowLevel &&
          other.painLevel == this.painLevel &&
          other.symptomsCsv == this.symptomsCsv);
}

class CycleLogsCompanion extends UpdateCompanion<CycleLog> {
  final Value<int> id;
  final Value<DateTime> logDate;
  final Value<bool> isPeriodStart;
  final Value<String> flowLevel;
  final Value<int> painLevel;
  final Value<String> symptomsCsv;
  const CycleLogsCompanion({
    this.id = const Value.absent(),
    this.logDate = const Value.absent(),
    this.isPeriodStart = const Value.absent(),
    this.flowLevel = const Value.absent(),
    this.painLevel = const Value.absent(),
    this.symptomsCsv = const Value.absent(),
  });
  CycleLogsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime logDate,
    this.isPeriodStart = const Value.absent(),
    this.flowLevel = const Value.absent(),
    this.painLevel = const Value.absent(),
    this.symptomsCsv = const Value.absent(),
  }) : logDate = Value(logDate);
  static Insertable<CycleLog> custom({
    Expression<int>? id,
    Expression<DateTime>? logDate,
    Expression<bool>? isPeriodStart,
    Expression<String>? flowLevel,
    Expression<int>? painLevel,
    Expression<String>? symptomsCsv,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (logDate != null) 'log_date': logDate,
      if (isPeriodStart != null) 'is_period_start': isPeriodStart,
      if (flowLevel != null) 'flow_level': flowLevel,
      if (painLevel != null) 'pain_level': painLevel,
      if (symptomsCsv != null) 'symptoms_csv': symptomsCsv,
    });
  }

  CycleLogsCompanion copyWith(
      {Value<int>? id,
      Value<DateTime>? logDate,
      Value<bool>? isPeriodStart,
      Value<String>? flowLevel,
      Value<int>? painLevel,
      Value<String>? symptomsCsv}) {
    return CycleLogsCompanion(
      id: id ?? this.id,
      logDate: logDate ?? this.logDate,
      isPeriodStart: isPeriodStart ?? this.isPeriodStart,
      flowLevel: flowLevel ?? this.flowLevel,
      painLevel: painLevel ?? this.painLevel,
      symptomsCsv: symptomsCsv ?? this.symptomsCsv,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (logDate.present) {
      map['log_date'] = Variable<DateTime>(logDate.value);
    }
    if (isPeriodStart.present) {
      map['is_period_start'] = Variable<bool>(isPeriodStart.value);
    }
    if (flowLevel.present) {
      map['flow_level'] = Variable<String>(flowLevel.value);
    }
    if (painLevel.present) {
      map['pain_level'] = Variable<int>(painLevel.value);
    }
    if (symptomsCsv.present) {
      map['symptoms_csv'] = Variable<String>(symptomsCsv.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CycleLogsCompanion(')
          ..write('id: $id, ')
          ..write('logDate: $logDate, ')
          ..write('isPeriodStart: $isPeriodStart, ')
          ..write('flowLevel: $flowLevel, ')
          ..write('painLevel: $painLevel, ')
          ..write('symptomsCsv: $symptomsCsv')
          ..write(')'))
        .toString();
  }
}

class $AppPreferencesTable extends AppPreferences
    with TableInfo<$AppPreferencesTable, AppPreference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppPreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
      'key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
      'value', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_preferences';
  @override
  VerificationContext validateIntegrity(Insertable<AppPreference> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
          _keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
          _valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppPreference map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppPreference(
      key: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}value'])!,
    );
  }

  @override
  $AppPreferencesTable createAlias(String alias) {
    return $AppPreferencesTable(attachedDatabase, alias);
  }
}

class AppPreference extends DataClass implements Insertable<AppPreference> {
  final String key;
  final String value;
  const AppPreference({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppPreferencesCompanion toCompanion(bool nullToAbsent) {
    return AppPreferencesCompanion(
      key: Value(key),
      value: Value(value),
    );
  }

  factory AppPreference.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppPreference(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppPreference copyWith({String? key, String? value}) => AppPreference(
        key: key ?? this.key,
        value: value ?? this.value,
      );
  AppPreference copyWithCompanion(AppPreferencesCompanion data) {
    return AppPreference(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppPreference(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppPreference &&
          other.key == this.key &&
          other.value == this.value);
}

class AppPreferencesCompanion extends UpdateCompanion<AppPreference> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppPreferencesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppPreferencesCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  })  : key = Value(key),
        value = Value(value);
  static Insertable<AppPreference> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppPreferencesCompanion copyWith(
      {Value<String>? key, Value<String>? value, Value<int>? rowid}) {
    return AppPreferencesCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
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
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppPreferencesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$TuaDatabase extends GeneratedDatabase {
  _$TuaDatabase(QueryExecutor e) : super(e);
  $TuaDatabaseManager get managers => $TuaDatabaseManager(this);
  late final $JournalEntriesTable journalEntries = $JournalEntriesTable(this);
  late final $CycleLogsTable cycleLogs = $CycleLogsTable(this);
  late final $AppPreferencesTable appPreferences = $AppPreferencesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [journalEntries, cycleLogs, appPreferences];
}

typedef $$JournalEntriesTableCreateCompanionBuilder = JournalEntriesCompanion
    Function({
  Value<int> id,
  Value<DateTime> createdAt,
  required String moodId,
  Value<String> bodyText,
  Value<String> oneLineWin,
  Value<String> tagsCsv,
  Value<String?> buddyReply,
});
typedef $$JournalEntriesTableUpdateCompanionBuilder = JournalEntriesCompanion
    Function({
  Value<int> id,
  Value<DateTime> createdAt,
  Value<String> moodId,
  Value<String> bodyText,
  Value<String> oneLineWin,
  Value<String> tagsCsv,
  Value<String?> buddyReply,
});

class $$JournalEntriesTableFilterComposer
    extends Composer<_$TuaDatabase, $JournalEntriesTable> {
  $$JournalEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get moodId => $composableBuilder(
      column: $table.moodId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bodyText => $composableBuilder(
      column: $table.bodyText, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get oneLineWin => $composableBuilder(
      column: $table.oneLineWin, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tagsCsv => $composableBuilder(
      column: $table.tagsCsv, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get buddyReply => $composableBuilder(
      column: $table.buddyReply, builder: (column) => ColumnFilters(column));
}

class $$JournalEntriesTableOrderingComposer
    extends Composer<_$TuaDatabase, $JournalEntriesTable> {
  $$JournalEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get moodId => $composableBuilder(
      column: $table.moodId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bodyText => $composableBuilder(
      column: $table.bodyText, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get oneLineWin => $composableBuilder(
      column: $table.oneLineWin, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tagsCsv => $composableBuilder(
      column: $table.tagsCsv, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get buddyReply => $composableBuilder(
      column: $table.buddyReply, builder: (column) => ColumnOrderings(column));
}

class $$JournalEntriesTableAnnotationComposer
    extends Composer<_$TuaDatabase, $JournalEntriesTable> {
  $$JournalEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get moodId =>
      $composableBuilder(column: $table.moodId, builder: (column) => column);

  GeneratedColumn<String> get bodyText =>
      $composableBuilder(column: $table.bodyText, builder: (column) => column);

  GeneratedColumn<String> get oneLineWin => $composableBuilder(
      column: $table.oneLineWin, builder: (column) => column);

  GeneratedColumn<String> get tagsCsv =>
      $composableBuilder(column: $table.tagsCsv, builder: (column) => column);

  GeneratedColumn<String> get buddyReply => $composableBuilder(
      column: $table.buddyReply, builder: (column) => column);
}

class $$JournalEntriesTableTableManager extends RootTableManager<
    _$TuaDatabase,
    $JournalEntriesTable,
    JournalEntry,
    $$JournalEntriesTableFilterComposer,
    $$JournalEntriesTableOrderingComposer,
    $$JournalEntriesTableAnnotationComposer,
    $$JournalEntriesTableCreateCompanionBuilder,
    $$JournalEntriesTableUpdateCompanionBuilder,
    (
      JournalEntry,
      BaseReferences<_$TuaDatabase, $JournalEntriesTable, JournalEntry>
    ),
    JournalEntry,
    PrefetchHooks Function()> {
  $$JournalEntriesTableTableManager(
      _$TuaDatabase db, $JournalEntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JournalEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JournalEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JournalEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<String> moodId = const Value.absent(),
            Value<String> bodyText = const Value.absent(),
            Value<String> oneLineWin = const Value.absent(),
            Value<String> tagsCsv = const Value.absent(),
            Value<String?> buddyReply = const Value.absent(),
          }) =>
              JournalEntriesCompanion(
            id: id,
            createdAt: createdAt,
            moodId: moodId,
            bodyText: bodyText,
            oneLineWin: oneLineWin,
            tagsCsv: tagsCsv,
            buddyReply: buddyReply,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            required String moodId,
            Value<String> bodyText = const Value.absent(),
            Value<String> oneLineWin = const Value.absent(),
            Value<String> tagsCsv = const Value.absent(),
            Value<String?> buddyReply = const Value.absent(),
          }) =>
              JournalEntriesCompanion.insert(
            id: id,
            createdAt: createdAt,
            moodId: moodId,
            bodyText: bodyText,
            oneLineWin: oneLineWin,
            tagsCsv: tagsCsv,
            buddyReply: buddyReply,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$JournalEntriesTableProcessedTableManager = ProcessedTableManager<
    _$TuaDatabase,
    $JournalEntriesTable,
    JournalEntry,
    $$JournalEntriesTableFilterComposer,
    $$JournalEntriesTableOrderingComposer,
    $$JournalEntriesTableAnnotationComposer,
    $$JournalEntriesTableCreateCompanionBuilder,
    $$JournalEntriesTableUpdateCompanionBuilder,
    (
      JournalEntry,
      BaseReferences<_$TuaDatabase, $JournalEntriesTable, JournalEntry>
    ),
    JournalEntry,
    PrefetchHooks Function()>;
typedef $$CycleLogsTableCreateCompanionBuilder = CycleLogsCompanion Function({
  Value<int> id,
  required DateTime logDate,
  Value<bool> isPeriodStart,
  Value<String> flowLevel,
  Value<int> painLevel,
  Value<String> symptomsCsv,
});
typedef $$CycleLogsTableUpdateCompanionBuilder = CycleLogsCompanion Function({
  Value<int> id,
  Value<DateTime> logDate,
  Value<bool> isPeriodStart,
  Value<String> flowLevel,
  Value<int> painLevel,
  Value<String> symptomsCsv,
});

class $$CycleLogsTableFilterComposer
    extends Composer<_$TuaDatabase, $CycleLogsTable> {
  $$CycleLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get logDate => $composableBuilder(
      column: $table.logDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isPeriodStart => $composableBuilder(
      column: $table.isPeriodStart, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get flowLevel => $composableBuilder(
      column: $table.flowLevel, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get painLevel => $composableBuilder(
      column: $table.painLevel, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get symptomsCsv => $composableBuilder(
      column: $table.symptomsCsv, builder: (column) => ColumnFilters(column));
}

class $$CycleLogsTableOrderingComposer
    extends Composer<_$TuaDatabase, $CycleLogsTable> {
  $$CycleLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get logDate => $composableBuilder(
      column: $table.logDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isPeriodStart => $composableBuilder(
      column: $table.isPeriodStart,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get flowLevel => $composableBuilder(
      column: $table.flowLevel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get painLevel => $composableBuilder(
      column: $table.painLevel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get symptomsCsv => $composableBuilder(
      column: $table.symptomsCsv, builder: (column) => ColumnOrderings(column));
}

class $$CycleLogsTableAnnotationComposer
    extends Composer<_$TuaDatabase, $CycleLogsTable> {
  $$CycleLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get logDate =>
      $composableBuilder(column: $table.logDate, builder: (column) => column);

  GeneratedColumn<bool> get isPeriodStart => $composableBuilder(
      column: $table.isPeriodStart, builder: (column) => column);

  GeneratedColumn<String> get flowLevel =>
      $composableBuilder(column: $table.flowLevel, builder: (column) => column);

  GeneratedColumn<int> get painLevel =>
      $composableBuilder(column: $table.painLevel, builder: (column) => column);

  GeneratedColumn<String> get symptomsCsv => $composableBuilder(
      column: $table.symptomsCsv, builder: (column) => column);
}

class $$CycleLogsTableTableManager extends RootTableManager<
    _$TuaDatabase,
    $CycleLogsTable,
    CycleLog,
    $$CycleLogsTableFilterComposer,
    $$CycleLogsTableOrderingComposer,
    $$CycleLogsTableAnnotationComposer,
    $$CycleLogsTableCreateCompanionBuilder,
    $$CycleLogsTableUpdateCompanionBuilder,
    (CycleLog, BaseReferences<_$TuaDatabase, $CycleLogsTable, CycleLog>),
    CycleLog,
    PrefetchHooks Function()> {
  $$CycleLogsTableTableManager(_$TuaDatabase db, $CycleLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CycleLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CycleLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CycleLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<DateTime> logDate = const Value.absent(),
            Value<bool> isPeriodStart = const Value.absent(),
            Value<String> flowLevel = const Value.absent(),
            Value<int> painLevel = const Value.absent(),
            Value<String> symptomsCsv = const Value.absent(),
          }) =>
              CycleLogsCompanion(
            id: id,
            logDate: logDate,
            isPeriodStart: isPeriodStart,
            flowLevel: flowLevel,
            painLevel: painLevel,
            symptomsCsv: symptomsCsv,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required DateTime logDate,
            Value<bool> isPeriodStart = const Value.absent(),
            Value<String> flowLevel = const Value.absent(),
            Value<int> painLevel = const Value.absent(),
            Value<String> symptomsCsv = const Value.absent(),
          }) =>
              CycleLogsCompanion.insert(
            id: id,
            logDate: logDate,
            isPeriodStart: isPeriodStart,
            flowLevel: flowLevel,
            painLevel: painLevel,
            symptomsCsv: symptomsCsv,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CycleLogsTableProcessedTableManager = ProcessedTableManager<
    _$TuaDatabase,
    $CycleLogsTable,
    CycleLog,
    $$CycleLogsTableFilterComposer,
    $$CycleLogsTableOrderingComposer,
    $$CycleLogsTableAnnotationComposer,
    $$CycleLogsTableCreateCompanionBuilder,
    $$CycleLogsTableUpdateCompanionBuilder,
    (CycleLog, BaseReferences<_$TuaDatabase, $CycleLogsTable, CycleLog>),
    CycleLog,
    PrefetchHooks Function()>;
typedef $$AppPreferencesTableCreateCompanionBuilder = AppPreferencesCompanion
    Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$AppPreferencesTableUpdateCompanionBuilder = AppPreferencesCompanion
    Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$AppPreferencesTableFilterComposer
    extends Composer<_$TuaDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnFilters(column));
}

class $$AppPreferencesTableOrderingComposer
    extends Composer<_$TuaDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $$AppPreferencesTableAnnotationComposer
    extends Composer<_$TuaDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppPreferencesTableTableManager extends RootTableManager<
    _$TuaDatabase,
    $AppPreferencesTable,
    AppPreference,
    $$AppPreferencesTableFilterComposer,
    $$AppPreferencesTableOrderingComposer,
    $$AppPreferencesTableAnnotationComposer,
    $$AppPreferencesTableCreateCompanionBuilder,
    $$AppPreferencesTableUpdateCompanionBuilder,
    (
      AppPreference,
      BaseReferences<_$TuaDatabase, $AppPreferencesTable, AppPreference>
    ),
    AppPreference,
    PrefetchHooks Function()> {
  $$AppPreferencesTableTableManager(
      _$TuaDatabase db, $AppPreferencesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppPreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppPreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppPreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AppPreferencesCompanion(
            key: key,
            value: value,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) =>
              AppPreferencesCompanion.insert(
            key: key,
            value: value,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AppPreferencesTableProcessedTableManager = ProcessedTableManager<
    _$TuaDatabase,
    $AppPreferencesTable,
    AppPreference,
    $$AppPreferencesTableFilterComposer,
    $$AppPreferencesTableOrderingComposer,
    $$AppPreferencesTableAnnotationComposer,
    $$AppPreferencesTableCreateCompanionBuilder,
    $$AppPreferencesTableUpdateCompanionBuilder,
    (
      AppPreference,
      BaseReferences<_$TuaDatabase, $AppPreferencesTable, AppPreference>
    ),
    AppPreference,
    PrefetchHooks Function()>;

class $TuaDatabaseManager {
  final _$TuaDatabase _db;
  $TuaDatabaseManager(this._db);
  $$JournalEntriesTableTableManager get journalEntries =>
      $$JournalEntriesTableTableManager(_db, _db.journalEntries);
  $$CycleLogsTableTableManager get cycleLogs =>
      $$CycleLogsTableTableManager(_db, _db.cycleLogs);
  $$AppPreferencesTableTableManager get appPreferences =>
      $$AppPreferencesTableTableManager(_db, _db.appPreferences);
}
