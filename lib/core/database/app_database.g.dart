// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AccountsTable extends Accounts with TableInfo<$AccountsTable, Account> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _brokerMeta = const VerificationMeta('broker');
  @override
  late final GeneratedColumn<String> broker = GeneratedColumn<String>(
    'broker',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _marketTypeMeta = const VerificationMeta(
    'marketType',
  );
  @override
  late final GeneratedColumn<String> marketType = GeneratedColumn<String>(
    'market_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('mixed'),
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('INR'),
  );
  static const VerificationMeta _startingBalanceMeta = const VerificationMeta(
    'startingBalance',
  );
  @override
  late final GeneratedColumn<double> startingBalance = GeneratedColumn<double>(
    'starting_balance',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _dailyLossLimitMeta = const VerificationMeta(
    'dailyLossLimit',
  );
  @override
  late final GeneratedColumn<double> dailyLossLimit = GeneratedColumn<double>(
    'daily_loss_limit',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dailyLossLimitPctMeta = const VerificationMeta(
    'dailyLossLimitPct',
  );
  @override
  late final GeneratedColumn<double> dailyLossLimitPct =
      GeneratedColumn<double>(
        'daily_loss_limit_pct',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _maxTradesPerDayMeta = const VerificationMeta(
    'maxTradesPerDay',
  );
  @override
  late final GeneratedColumn<int> maxTradesPerDay = GeneratedColumn<int>(
    'max_trades_per_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _defaultRiskPctMeta = const VerificationMeta(
    'defaultRiskPct',
  );
  @override
  late final GeneratedColumn<double> defaultRiskPct = GeneratedColumn<double>(
    'default_risk_pct',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    broker,
    marketType,
    currency,
    startingBalance,
    dailyLossLimit,
    dailyLossLimitPct,
    maxTradesPerDay,
    defaultRiskPct,
    isArchived,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Account> instance, {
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
    if (data.containsKey('broker')) {
      context.handle(
        _brokerMeta,
        broker.isAcceptableOrUnknown(data['broker']!, _brokerMeta),
      );
    }
    if (data.containsKey('market_type')) {
      context.handle(
        _marketTypeMeta,
        marketType.isAcceptableOrUnknown(data['market_type']!, _marketTypeMeta),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('starting_balance')) {
      context.handle(
        _startingBalanceMeta,
        startingBalance.isAcceptableOrUnknown(
          data['starting_balance']!,
          _startingBalanceMeta,
        ),
      );
    }
    if (data.containsKey('daily_loss_limit')) {
      context.handle(
        _dailyLossLimitMeta,
        dailyLossLimit.isAcceptableOrUnknown(
          data['daily_loss_limit']!,
          _dailyLossLimitMeta,
        ),
      );
    }
    if (data.containsKey('daily_loss_limit_pct')) {
      context.handle(
        _dailyLossLimitPctMeta,
        dailyLossLimitPct.isAcceptableOrUnknown(
          data['daily_loss_limit_pct']!,
          _dailyLossLimitPctMeta,
        ),
      );
    }
    if (data.containsKey('max_trades_per_day')) {
      context.handle(
        _maxTradesPerDayMeta,
        maxTradesPerDay.isAcceptableOrUnknown(
          data['max_trades_per_day']!,
          _maxTradesPerDayMeta,
        ),
      );
    }
    if (data.containsKey('default_risk_pct')) {
      context.handle(
        _defaultRiskPctMeta,
        defaultRiskPct.isAcceptableOrUnknown(
          data['default_risk_pct']!,
          _defaultRiskPctMeta,
        ),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Account map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Account(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      broker: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}broker'],
      ),
      marketType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}market_type'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      startingBalance: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}starting_balance'],
      )!,
      dailyLossLimit: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}daily_loss_limit'],
      ),
      dailyLossLimitPct: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}daily_loss_limit_pct'],
      ),
      maxTradesPerDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_trades_per_day'],
      ),
      defaultRiskPct: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}default_risk_pct'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $AccountsTable createAlias(String alias) {
    return $AccountsTable(attachedDatabase, alias);
  }
}

class Account extends DataClass implements Insertable<Account> {
  final String id;
  final String name;
  final String? broker;
  final String marketType;
  final String currency;
  final double startingBalance;
  final double? dailyLossLimit;
  final double? dailyLossLimitPct;
  final int? maxTradesPerDay;
  final double defaultRiskPct;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const Account({
    required this.id,
    required this.name,
    this.broker,
    required this.marketType,
    required this.currency,
    required this.startingBalance,
    this.dailyLossLimit,
    this.dailyLossLimitPct,
    this.maxTradesPerDay,
    required this.defaultRiskPct,
    required this.isArchived,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || broker != null) {
      map['broker'] = Variable<String>(broker);
    }
    map['market_type'] = Variable<String>(marketType);
    map['currency'] = Variable<String>(currency);
    map['starting_balance'] = Variable<double>(startingBalance);
    if (!nullToAbsent || dailyLossLimit != null) {
      map['daily_loss_limit'] = Variable<double>(dailyLossLimit);
    }
    if (!nullToAbsent || dailyLossLimitPct != null) {
      map['daily_loss_limit_pct'] = Variable<double>(dailyLossLimitPct);
    }
    if (!nullToAbsent || maxTradesPerDay != null) {
      map['max_trades_per_day'] = Variable<int>(maxTradesPerDay);
    }
    map['default_risk_pct'] = Variable<double>(defaultRiskPct);
    map['is_archived'] = Variable<bool>(isArchived);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  AccountsCompanion toCompanion(bool nullToAbsent) {
    return AccountsCompanion(
      id: Value(id),
      name: Value(name),
      broker: broker == null && nullToAbsent
          ? const Value.absent()
          : Value(broker),
      marketType: Value(marketType),
      currency: Value(currency),
      startingBalance: Value(startingBalance),
      dailyLossLimit: dailyLossLimit == null && nullToAbsent
          ? const Value.absent()
          : Value(dailyLossLimit),
      dailyLossLimitPct: dailyLossLimitPct == null && nullToAbsent
          ? const Value.absent()
          : Value(dailyLossLimitPct),
      maxTradesPerDay: maxTradesPerDay == null && nullToAbsent
          ? const Value.absent()
          : Value(maxTradesPerDay),
      defaultRiskPct: Value(defaultRiskPct),
      isArchived: Value(isArchived),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Account.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Account(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      broker: serializer.fromJson<String?>(json['broker']),
      marketType: serializer.fromJson<String>(json['marketType']),
      currency: serializer.fromJson<String>(json['currency']),
      startingBalance: serializer.fromJson<double>(json['startingBalance']),
      dailyLossLimit: serializer.fromJson<double?>(json['dailyLossLimit']),
      dailyLossLimitPct: serializer.fromJson<double?>(
        json['dailyLossLimitPct'],
      ),
      maxTradesPerDay: serializer.fromJson<int?>(json['maxTradesPerDay']),
      defaultRiskPct: serializer.fromJson<double>(json['defaultRiskPct']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'broker': serializer.toJson<String?>(broker),
      'marketType': serializer.toJson<String>(marketType),
      'currency': serializer.toJson<String>(currency),
      'startingBalance': serializer.toJson<double>(startingBalance),
      'dailyLossLimit': serializer.toJson<double?>(dailyLossLimit),
      'dailyLossLimitPct': serializer.toJson<double?>(dailyLossLimitPct),
      'maxTradesPerDay': serializer.toJson<int?>(maxTradesPerDay),
      'defaultRiskPct': serializer.toJson<double>(defaultRiskPct),
      'isArchived': serializer.toJson<bool>(isArchived),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  Account copyWith({
    String? id,
    String? name,
    Value<String?> broker = const Value.absent(),
    String? marketType,
    String? currency,
    double? startingBalance,
    Value<double?> dailyLossLimit = const Value.absent(),
    Value<double?> dailyLossLimitPct = const Value.absent(),
    Value<int?> maxTradesPerDay = const Value.absent(),
    double? defaultRiskPct,
    bool? isArchived,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => Account(
    id: id ?? this.id,
    name: name ?? this.name,
    broker: broker.present ? broker.value : this.broker,
    marketType: marketType ?? this.marketType,
    currency: currency ?? this.currency,
    startingBalance: startingBalance ?? this.startingBalance,
    dailyLossLimit: dailyLossLimit.present
        ? dailyLossLimit.value
        : this.dailyLossLimit,
    dailyLossLimitPct: dailyLossLimitPct.present
        ? dailyLossLimitPct.value
        : this.dailyLossLimitPct,
    maxTradesPerDay: maxTradesPerDay.present
        ? maxTradesPerDay.value
        : this.maxTradesPerDay,
    defaultRiskPct: defaultRiskPct ?? this.defaultRiskPct,
    isArchived: isArchived ?? this.isArchived,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Account copyWithCompanion(AccountsCompanion data) {
    return Account(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      broker: data.broker.present ? data.broker.value : this.broker,
      marketType: data.marketType.present
          ? data.marketType.value
          : this.marketType,
      currency: data.currency.present ? data.currency.value : this.currency,
      startingBalance: data.startingBalance.present
          ? data.startingBalance.value
          : this.startingBalance,
      dailyLossLimit: data.dailyLossLimit.present
          ? data.dailyLossLimit.value
          : this.dailyLossLimit,
      dailyLossLimitPct: data.dailyLossLimitPct.present
          ? data.dailyLossLimitPct.value
          : this.dailyLossLimitPct,
      maxTradesPerDay: data.maxTradesPerDay.present
          ? data.maxTradesPerDay.value
          : this.maxTradesPerDay,
      defaultRiskPct: data.defaultRiskPct.present
          ? data.defaultRiskPct.value
          : this.defaultRiskPct,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Account(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('broker: $broker, ')
          ..write('marketType: $marketType, ')
          ..write('currency: $currency, ')
          ..write('startingBalance: $startingBalance, ')
          ..write('dailyLossLimit: $dailyLossLimit, ')
          ..write('dailyLossLimitPct: $dailyLossLimitPct, ')
          ..write('maxTradesPerDay: $maxTradesPerDay, ')
          ..write('defaultRiskPct: $defaultRiskPct, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    broker,
    marketType,
    currency,
    startingBalance,
    dailyLossLimit,
    dailyLossLimitPct,
    maxTradesPerDay,
    defaultRiskPct,
    isArchived,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Account &&
          other.id == this.id &&
          other.name == this.name &&
          other.broker == this.broker &&
          other.marketType == this.marketType &&
          other.currency == this.currency &&
          other.startingBalance == this.startingBalance &&
          other.dailyLossLimit == this.dailyLossLimit &&
          other.dailyLossLimitPct == this.dailyLossLimitPct &&
          other.maxTradesPerDay == this.maxTradesPerDay &&
          other.defaultRiskPct == this.defaultRiskPct &&
          other.isArchived == this.isArchived &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class AccountsCompanion extends UpdateCompanion<Account> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> broker;
  final Value<String> marketType;
  final Value<String> currency;
  final Value<double> startingBalance;
  final Value<double?> dailyLossLimit;
  final Value<double?> dailyLossLimitPct;
  final Value<int?> maxTradesPerDay;
  final Value<double> defaultRiskPct;
  final Value<bool> isArchived;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const AccountsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.broker = const Value.absent(),
    this.marketType = const Value.absent(),
    this.currency = const Value.absent(),
    this.startingBalance = const Value.absent(),
    this.dailyLossLimit = const Value.absent(),
    this.dailyLossLimitPct = const Value.absent(),
    this.maxTradesPerDay = const Value.absent(),
    this.defaultRiskPct = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountsCompanion.insert({
    required String id,
    required String name,
    this.broker = const Value.absent(),
    this.marketType = const Value.absent(),
    this.currency = const Value.absent(),
    this.startingBalance = const Value.absent(),
    this.dailyLossLimit = const Value.absent(),
    this.dailyLossLimitPct = const Value.absent(),
    this.maxTradesPerDay = const Value.absent(),
    this.defaultRiskPct = const Value.absent(),
    this.isArchived = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Account> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? broker,
    Expression<String>? marketType,
    Expression<String>? currency,
    Expression<double>? startingBalance,
    Expression<double>? dailyLossLimit,
    Expression<double>? dailyLossLimitPct,
    Expression<int>? maxTradesPerDay,
    Expression<double>? defaultRiskPct,
    Expression<bool>? isArchived,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (broker != null) 'broker': broker,
      if (marketType != null) 'market_type': marketType,
      if (currency != null) 'currency': currency,
      if (startingBalance != null) 'starting_balance': startingBalance,
      if (dailyLossLimit != null) 'daily_loss_limit': dailyLossLimit,
      if (dailyLossLimitPct != null) 'daily_loss_limit_pct': dailyLossLimitPct,
      if (maxTradesPerDay != null) 'max_trades_per_day': maxTradesPerDay,
      if (defaultRiskPct != null) 'default_risk_pct': defaultRiskPct,
      if (isArchived != null) 'is_archived': isArchived,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? broker,
    Value<String>? marketType,
    Value<String>? currency,
    Value<double>? startingBalance,
    Value<double?>? dailyLossLimit,
    Value<double?>? dailyLossLimitPct,
    Value<int?>? maxTradesPerDay,
    Value<double>? defaultRiskPct,
    Value<bool>? isArchived,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return AccountsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      broker: broker ?? this.broker,
      marketType: marketType ?? this.marketType,
      currency: currency ?? this.currency,
      startingBalance: startingBalance ?? this.startingBalance,
      dailyLossLimit: dailyLossLimit ?? this.dailyLossLimit,
      dailyLossLimitPct: dailyLossLimitPct ?? this.dailyLossLimitPct,
      maxTradesPerDay: maxTradesPerDay ?? this.maxTradesPerDay,
      defaultRiskPct: defaultRiskPct ?? this.defaultRiskPct,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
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
    if (broker.present) {
      map['broker'] = Variable<String>(broker.value);
    }
    if (marketType.present) {
      map['market_type'] = Variable<String>(marketType.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (startingBalance.present) {
      map['starting_balance'] = Variable<double>(startingBalance.value);
    }
    if (dailyLossLimit.present) {
      map['daily_loss_limit'] = Variable<double>(dailyLossLimit.value);
    }
    if (dailyLossLimitPct.present) {
      map['daily_loss_limit_pct'] = Variable<double>(dailyLossLimitPct.value);
    }
    if (maxTradesPerDay.present) {
      map['max_trades_per_day'] = Variable<int>(maxTradesPerDay.value);
    }
    if (defaultRiskPct.present) {
      map['default_risk_pct'] = Variable<double>(defaultRiskPct.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('broker: $broker, ')
          ..write('marketType: $marketType, ')
          ..write('currency: $currency, ')
          ..write('startingBalance: $startingBalance, ')
          ..write('dailyLossLimit: $dailyLossLimit, ')
          ..write('dailyLossLimitPct: $dailyLossLimitPct, ')
          ..write('maxTradesPerDay: $maxTradesPerDay, ')
          ..write('defaultRiskPct: $defaultRiskPct, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AccountTransactionsTable extends AccountTransactions
    with TableInfo<$AccountTransactionsTable, AccountTransaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountTransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id)',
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
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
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
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    accountId,
    type,
    amount,
    note,
    occurredAt,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'account_transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<AccountTransaction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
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
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AccountTransaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AccountTransaction(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}occurred_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $AccountTransactionsTable createAlias(String alias) {
    return $AccountTransactionsTable(attachedDatabase, alias);
  }
}

class AccountTransaction extends DataClass
    implements Insertable<AccountTransaction> {
  final String id;
  final String accountId;
  final String type;
  final double amount;
  final String? note;
  final DateTime occurredAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const AccountTransaction({
    required this.id,
    required this.accountId,
    required this.type,
    required this.amount,
    this.note,
    required this.occurredAt,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['account_id'] = Variable<String>(accountId);
    map['type'] = Variable<String>(type);
    map['amount'] = Variable<double>(amount);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['occurred_at'] = Variable<DateTime>(occurredAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  AccountTransactionsCompanion toCompanion(bool nullToAbsent) {
    return AccountTransactionsCompanion(
      id: Value(id),
      accountId: Value(accountId),
      type: Value(type),
      amount: Value(amount),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      occurredAt: Value(occurredAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory AccountTransaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AccountTransaction(
      id: serializer.fromJson<String>(json['id']),
      accountId: serializer.fromJson<String>(json['accountId']),
      type: serializer.fromJson<String>(json['type']),
      amount: serializer.fromJson<double>(json['amount']),
      note: serializer.fromJson<String?>(json['note']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'accountId': serializer.toJson<String>(accountId),
      'type': serializer.toJson<String>(type),
      'amount': serializer.toJson<double>(amount),
      'note': serializer.toJson<String?>(note),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  AccountTransaction copyWith({
    String? id,
    String? accountId,
    String? type,
    double? amount,
    Value<String?> note = const Value.absent(),
    DateTime? occurredAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => AccountTransaction(
    id: id ?? this.id,
    accountId: accountId ?? this.accountId,
    type: type ?? this.type,
    amount: amount ?? this.amount,
    note: note.present ? note.value : this.note,
    occurredAt: occurredAt ?? this.occurredAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  AccountTransaction copyWithCompanion(AccountTransactionsCompanion data) {
    return AccountTransaction(
      id: data.id.present ? data.id.value : this.id,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      type: data.type.present ? data.type.value : this.type,
      amount: data.amount.present ? data.amount.value : this.amount,
      note: data.note.present ? data.note.value : this.note,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AccountTransaction(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('note: $note, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    accountId,
    type,
    amount,
    note,
    occurredAt,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AccountTransaction &&
          other.id == this.id &&
          other.accountId == this.accountId &&
          other.type == this.type &&
          other.amount == this.amount &&
          other.note == this.note &&
          other.occurredAt == this.occurredAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class AccountTransactionsCompanion extends UpdateCompanion<AccountTransaction> {
  final Value<String> id;
  final Value<String> accountId;
  final Value<String> type;
  final Value<double> amount;
  final Value<String?> note;
  final Value<DateTime> occurredAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const AccountTransactionsCompanion({
    this.id = const Value.absent(),
    this.accountId = const Value.absent(),
    this.type = const Value.absent(),
    this.amount = const Value.absent(),
    this.note = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountTransactionsCompanion.insert({
    required String id,
    required String accountId,
    required String type,
    required double amount,
    this.note = const Value.absent(),
    required DateTime occurredAt,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       accountId = Value(accountId),
       type = Value(type),
       amount = Value(amount),
       occurredAt = Value(occurredAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<AccountTransaction> custom({
    Expression<String>? id,
    Expression<String>? accountId,
    Expression<String>? type,
    Expression<double>? amount,
    Expression<String>? note,
    Expression<DateTime>? occurredAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountId != null) 'account_id': accountId,
      if (type != null) 'type': type,
      if (amount != null) 'amount': amount,
      if (note != null) 'note': note,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountTransactionsCompanion copyWith({
    Value<String>? id,
    Value<String>? accountId,
    Value<String>? type,
    Value<double>? amount,
    Value<String?>? note,
    Value<DateTime>? occurredAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return AccountTransactionsCompanion(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      note: note ?? this.note,
      occurredAt: occurredAt ?? this.occurredAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountTransactionsCompanion(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('note: $note, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlaybooksTable extends Playbooks
    with TableInfo<$PlaybooksTable, Playbook> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlaybooksTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _entryRulesMeta = const VerificationMeta(
    'entryRules',
  );
  @override
  late final GeneratedColumn<String> entryRules = GeneratedColumn<String>(
    'entry_rules',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exitRulesMeta = const VerificationMeta(
    'exitRules',
  );
  @override
  late final GeneratedColumn<String> exitRules = GeneratedColumn<String>(
    'exit_rules',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idealConditionsMeta = const VerificationMeta(
    'idealConditions',
  );
  @override
  late final GeneratedColumn<String> idealConditions = GeneratedColumn<String>(
    'ideal_conditions',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _colorHexMeta = const VerificationMeta(
    'colorHex',
  );
  @override
  late final GeneratedColumn<String> colorHex = GeneratedColumn<String>(
    'color_hex',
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
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    entryRules,
    exitRules,
    idealConditions,
    colorHex,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playbooks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Playbook> instance, {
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
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('entry_rules')) {
      context.handle(
        _entryRulesMeta,
        entryRules.isAcceptableOrUnknown(data['entry_rules']!, _entryRulesMeta),
      );
    }
    if (data.containsKey('exit_rules')) {
      context.handle(
        _exitRulesMeta,
        exitRules.isAcceptableOrUnknown(data['exit_rules']!, _exitRulesMeta),
      );
    }
    if (data.containsKey('ideal_conditions')) {
      context.handle(
        _idealConditionsMeta,
        idealConditions.isAcceptableOrUnknown(
          data['ideal_conditions']!,
          _idealConditionsMeta,
        ),
      );
    }
    if (data.containsKey('color_hex')) {
      context.handle(
        _colorHexMeta,
        colorHex.isAcceptableOrUnknown(data['color_hex']!, _colorHexMeta),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Playbook map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Playbook(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      entryRules: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_rules'],
      ),
      exitRules: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exit_rules'],
      ),
      idealConditions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ideal_conditions'],
      ),
      colorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color_hex'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $PlaybooksTable createAlias(String alias) {
    return $PlaybooksTable(attachedDatabase, alias);
  }
}

class Playbook extends DataClass implements Insertable<Playbook> {
  final String id;
  final String name;
  final String? description;
  final String? entryRules;
  final String? exitRules;
  final String? idealConditions;
  final String? colorHex;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const Playbook({
    required this.id,
    required this.name,
    this.description,
    this.entryRules,
    this.exitRules,
    this.idealConditions,
    this.colorHex,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || entryRules != null) {
      map['entry_rules'] = Variable<String>(entryRules);
    }
    if (!nullToAbsent || exitRules != null) {
      map['exit_rules'] = Variable<String>(exitRules);
    }
    if (!nullToAbsent || idealConditions != null) {
      map['ideal_conditions'] = Variable<String>(idealConditions);
    }
    if (!nullToAbsent || colorHex != null) {
      map['color_hex'] = Variable<String>(colorHex);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  PlaybooksCompanion toCompanion(bool nullToAbsent) {
    return PlaybooksCompanion(
      id: Value(id),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      entryRules: entryRules == null && nullToAbsent
          ? const Value.absent()
          : Value(entryRules),
      exitRules: exitRules == null && nullToAbsent
          ? const Value.absent()
          : Value(exitRules),
      idealConditions: idealConditions == null && nullToAbsent
          ? const Value.absent()
          : Value(idealConditions),
      colorHex: colorHex == null && nullToAbsent
          ? const Value.absent()
          : Value(colorHex),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Playbook.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Playbook(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      entryRules: serializer.fromJson<String?>(json['entryRules']),
      exitRules: serializer.fromJson<String?>(json['exitRules']),
      idealConditions: serializer.fromJson<String?>(json['idealConditions']),
      colorHex: serializer.fromJson<String?>(json['colorHex']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'entryRules': serializer.toJson<String?>(entryRules),
      'exitRules': serializer.toJson<String?>(exitRules),
      'idealConditions': serializer.toJson<String?>(idealConditions),
      'colorHex': serializer.toJson<String?>(colorHex),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  Playbook copyWith({
    String? id,
    String? name,
    Value<String?> description = const Value.absent(),
    Value<String?> entryRules = const Value.absent(),
    Value<String?> exitRules = const Value.absent(),
    Value<String?> idealConditions = const Value.absent(),
    Value<String?> colorHex = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => Playbook(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    entryRules: entryRules.present ? entryRules.value : this.entryRules,
    exitRules: exitRules.present ? exitRules.value : this.exitRules,
    idealConditions: idealConditions.present
        ? idealConditions.value
        : this.idealConditions,
    colorHex: colorHex.present ? colorHex.value : this.colorHex,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Playbook copyWithCompanion(PlaybooksCompanion data) {
    return Playbook(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      entryRules: data.entryRules.present
          ? data.entryRules.value
          : this.entryRules,
      exitRules: data.exitRules.present ? data.exitRules.value : this.exitRules,
      idealConditions: data.idealConditions.present
          ? data.idealConditions.value
          : this.idealConditions,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Playbook(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('entryRules: $entryRules, ')
          ..write('exitRules: $exitRules, ')
          ..write('idealConditions: $idealConditions, ')
          ..write('colorHex: $colorHex, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    description,
    entryRules,
    exitRules,
    idealConditions,
    colorHex,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Playbook &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.entryRules == this.entryRules &&
          other.exitRules == this.exitRules &&
          other.idealConditions == this.idealConditions &&
          other.colorHex == this.colorHex &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class PlaybooksCompanion extends UpdateCompanion<Playbook> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> description;
  final Value<String?> entryRules;
  final Value<String?> exitRules;
  final Value<String?> idealConditions;
  final Value<String?> colorHex;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const PlaybooksCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.entryRules = const Value.absent(),
    this.exitRules = const Value.absent(),
    this.idealConditions = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlaybooksCompanion.insert({
    required String id,
    required String name,
    this.description = const Value.absent(),
    this.entryRules = const Value.absent(),
    this.exitRules = const Value.absent(),
    this.idealConditions = const Value.absent(),
    this.colorHex = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Playbook> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? entryRules,
    Expression<String>? exitRules,
    Expression<String>? idealConditions,
    Expression<String>? colorHex,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (entryRules != null) 'entry_rules': entryRules,
      if (exitRules != null) 'exit_rules': exitRules,
      if (idealConditions != null) 'ideal_conditions': idealConditions,
      if (colorHex != null) 'color_hex': colorHex,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlaybooksCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? description,
    Value<String?>? entryRules,
    Value<String?>? exitRules,
    Value<String?>? idealConditions,
    Value<String?>? colorHex,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return PlaybooksCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      entryRules: entryRules ?? this.entryRules,
      exitRules: exitRules ?? this.exitRules,
      idealConditions: idealConditions ?? this.idealConditions,
      colorHex: colorHex ?? this.colorHex,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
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
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (entryRules.present) {
      map['entry_rules'] = Variable<String>(entryRules.value);
    }
    if (exitRules.present) {
      map['exit_rules'] = Variable<String>(exitRules.value);
    }
    if (idealConditions.present) {
      map['ideal_conditions'] = Variable<String>(idealConditions.value);
    }
    if (colorHex.present) {
      map['color_hex'] = Variable<String>(colorHex.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaybooksCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('entryRules: $entryRules, ')
          ..write('exitRules: $exitRules, ')
          ..write('idealConditions: $idealConditions, ')
          ..write('colorHex: $colorHex, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlaybookExamplesTable extends PlaybookExamples
    with TableInfo<$PlaybookExamplesTable, PlaybookExample> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlaybookExamplesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _playbookIdMeta = const VerificationMeta(
    'playbookId',
  );
  @override
  late final GeneratedColumn<String> playbookId = GeneratedColumn<String>(
    'playbook_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES playbooks (id)',
    ),
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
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
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    playbookId,
    filePath,
    caption,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playbook_examples';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlaybookExample> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('playbook_id')) {
      context.handle(
        _playbookIdMeta,
        playbookId.isAcceptableOrUnknown(data['playbook_id']!, _playbookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playbookIdMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('caption')) {
      context.handle(
        _captionMeta,
        caption.isAcceptableOrUnknown(data['caption']!, _captionMeta),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlaybookExample map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaybookExample(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      playbookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}playbook_id'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      caption: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}caption'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $PlaybookExamplesTable createAlias(String alias) {
    return $PlaybookExamplesTable(attachedDatabase, alias);
  }
}

class PlaybookExample extends DataClass implements Insertable<PlaybookExample> {
  final String id;
  final String playbookId;
  final String filePath;
  final String? caption;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const PlaybookExample({
    required this.id,
    required this.playbookId,
    required this.filePath,
    this.caption,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['playbook_id'] = Variable<String>(playbookId);
    map['file_path'] = Variable<String>(filePath);
    if (!nullToAbsent || caption != null) {
      map['caption'] = Variable<String>(caption);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  PlaybookExamplesCompanion toCompanion(bool nullToAbsent) {
    return PlaybookExamplesCompanion(
      id: Value(id),
      playbookId: Value(playbookId),
      filePath: Value(filePath),
      caption: caption == null && nullToAbsent
          ? const Value.absent()
          : Value(caption),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory PlaybookExample.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaybookExample(
      id: serializer.fromJson<String>(json['id']),
      playbookId: serializer.fromJson<String>(json['playbookId']),
      filePath: serializer.fromJson<String>(json['filePath']),
      caption: serializer.fromJson<String?>(json['caption']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'playbookId': serializer.toJson<String>(playbookId),
      'filePath': serializer.toJson<String>(filePath),
      'caption': serializer.toJson<String?>(caption),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  PlaybookExample copyWith({
    String? id,
    String? playbookId,
    String? filePath,
    Value<String?> caption = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => PlaybookExample(
    id: id ?? this.id,
    playbookId: playbookId ?? this.playbookId,
    filePath: filePath ?? this.filePath,
    caption: caption.present ? caption.value : this.caption,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  PlaybookExample copyWithCompanion(PlaybookExamplesCompanion data) {
    return PlaybookExample(
      id: data.id.present ? data.id.value : this.id,
      playbookId: data.playbookId.present
          ? data.playbookId.value
          : this.playbookId,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      caption: data.caption.present ? data.caption.value : this.caption,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaybookExample(')
          ..write('id: $id, ')
          ..write('playbookId: $playbookId, ')
          ..write('filePath: $filePath, ')
          ..write('caption: $caption, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    playbookId,
    filePath,
    caption,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaybookExample &&
          other.id == this.id &&
          other.playbookId == this.playbookId &&
          other.filePath == this.filePath &&
          other.caption == this.caption &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class PlaybookExamplesCompanion extends UpdateCompanion<PlaybookExample> {
  final Value<String> id;
  final Value<String> playbookId;
  final Value<String> filePath;
  final Value<String?> caption;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const PlaybookExamplesCompanion({
    this.id = const Value.absent(),
    this.playbookId = const Value.absent(),
    this.filePath = const Value.absent(),
    this.caption = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlaybookExamplesCompanion.insert({
    required String id,
    required String playbookId,
    required String filePath,
    this.caption = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       playbookId = Value(playbookId),
       filePath = Value(filePath),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PlaybookExample> custom({
    Expression<String>? id,
    Expression<String>? playbookId,
    Expression<String>? filePath,
    Expression<String>? caption,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (playbookId != null) 'playbook_id': playbookId,
      if (filePath != null) 'file_path': filePath,
      if (caption != null) 'caption': caption,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlaybookExamplesCompanion copyWith({
    Value<String>? id,
    Value<String>? playbookId,
    Value<String>? filePath,
    Value<String?>? caption,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return PlaybookExamplesCompanion(
      id: id ?? this.id,
      playbookId: playbookId ?? this.playbookId,
      filePath: filePath ?? this.filePath,
      caption: caption ?? this.caption,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (playbookId.present) {
      map['playbook_id'] = Variable<String>(playbookId.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (caption.present) {
      map['caption'] = Variable<String>(caption.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaybookExamplesCompanion(')
          ..write('id: $id, ')
          ..write('playbookId: $playbookId, ')
          ..write('filePath: $filePath, ')
          ..write('caption: $caption, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TradesTable extends Trades with TableInfo<$TradesTable, Trade> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TradesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id)',
    ),
  );
  static const VerificationMeta _playbookIdMeta = const VerificationMeta(
    'playbookId',
  );
  @override
  late final GeneratedColumn<String> playbookId = GeneratedColumn<String>(
    'playbook_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES playbooks (id)',
    ),
  );
  static const VerificationMeta _symbolMeta = const VerificationMeta('symbol');
  @override
  late final GeneratedColumn<String> symbol = GeneratedColumn<String>(
    'symbol',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _marketMeta = const VerificationMeta('market');
  @override
  late final GeneratedColumn<String> market = GeneratedColumn<String>(
    'market',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quoteRateMeta = const VerificationMeta(
    'quoteRate',
  );
  @override
  late final GeneratedColumn<double> quoteRate = GeneratedColumn<double>(
    'quote_rate',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sectorMeta = const VerificationMeta('sector');
  @override
  late final GeneratedColumn<String> sector = GeneratedColumn<String>(
    'sector',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _directionMeta = const VerificationMeta(
    'direction',
  );
  @override
  late final GeneratedColumn<String> direction = GeneratedColumn<String>(
    'direction',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('closed'),
  );
  static const VerificationMeta _entryPriceMeta = const VerificationMeta(
    'entryPrice',
  );
  @override
  late final GeneratedColumn<double> entryPrice = GeneratedColumn<double>(
    'entry_price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exitPriceMeta = const VerificationMeta(
    'exitPrice',
  );
  @override
  late final GeneratedColumn<double> exitPrice = GeneratedColumn<double>(
    'exit_price',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lotSizeMeta = const VerificationMeta(
    'lotSize',
  );
  @override
  late final GeneratedColumn<double> lotSize = GeneratedColumn<double>(
    'lot_size',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stopLossMeta = const VerificationMeta(
    'stopLoss',
  );
  @override
  late final GeneratedColumn<double> stopLoss = GeneratedColumn<double>(
    'stop_loss',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _takeProfitMeta = const VerificationMeta(
    'takeProfit',
  );
  @override
  late final GeneratedColumn<double> takeProfit = GeneratedColumn<double>(
    'take_profit',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _entryAtMeta = const VerificationMeta(
    'entryAt',
  );
  @override
  late final GeneratedColumn<DateTime> entryAt = GeneratedColumn<DateTime>(
    'entry_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exitAtMeta = const VerificationMeta('exitAt');
  @override
  late final GeneratedColumn<DateTime> exitAt = GeneratedColumn<DateTime>(
    'exit_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _brokerageMeta = const VerificationMeta(
    'brokerage',
  );
  @override
  late final GeneratedColumn<double> brokerage = GeneratedColumn<double>(
    'brokerage',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sttMeta = const VerificationMeta('stt');
  @override
  late final GeneratedColumn<double> stt = GeneratedColumn<double>(
    'stt',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _gstMeta = const VerificationMeta('gst');
  @override
  late final GeneratedColumn<double> gst = GeneratedColumn<double>(
    'gst',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _otherChargesMeta = const VerificationMeta(
    'otherCharges',
  );
  @override
  late final GeneratedColumn<double> otherCharges = GeneratedColumn<double>(
    'other_charges',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _slippageMeta = const VerificationMeta(
    'slippage',
  );
  @override
  late final GeneratedColumn<double> slippage = GeneratedColumn<double>(
    'slippage',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _grossPnlMeta = const VerificationMeta(
    'grossPnl',
  );
  @override
  late final GeneratedColumn<double> grossPnl = GeneratedColumn<double>(
    'gross_pnl',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _netPnlMeta = const VerificationMeta('netPnl');
  @override
  late final GeneratedColumn<double> netPnl = GeneratedColumn<double>(
    'net_pnl',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _rMultipleMeta = const VerificationMeta(
    'rMultiple',
  );
  @override
  late final GeneratedColumn<double> rMultiple = GeneratedColumn<double>(
    'r_multiple',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _preMoodMeta = const VerificationMeta(
    'preMood',
  );
  @override
  late final GeneratedColumn<String> preMood = GeneratedColumn<String>(
    'pre_mood',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _postMoodMeta = const VerificationMeta(
    'postMood',
  );
  @override
  late final GeneratedColumn<String> postMood = GeneratedColumn<String>(
    'post_mood',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _disciplineScoreMeta = const VerificationMeta(
    'disciplineScore',
  );
  @override
  late final GeneratedColumn<int> disciplineScore = GeneratedColumn<int>(
    'discipline_score',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rationaleMeta = const VerificationMeta(
    'rationale',
  );
  @override
  late final GeneratedColumn<String> rationale = GeneratedColumn<String>(
    'rationale',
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
  static const VerificationMeta _externalRefMeta = const VerificationMeta(
    'externalRef',
  );
  @override
  late final GeneratedColumn<String> externalRef = GeneratedColumn<String>(
    'external_ref',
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
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    accountId,
    playbookId,
    symbol,
    market,
    quoteRate,
    revision,
    sector,
    direction,
    status,
    entryPrice,
    exitPrice,
    quantity,
    lotSize,
    stopLoss,
    takeProfit,
    entryAt,
    exitAt,
    brokerage,
    stt,
    gst,
    otherCharges,
    slippage,
    grossPnl,
    netPnl,
    rMultiple,
    preMood,
    postMood,
    disciplineScore,
    rationale,
    notes,
    externalRef,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trades';
  @override
  VerificationContext validateIntegrity(
    Insertable<Trade> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('playbook_id')) {
      context.handle(
        _playbookIdMeta,
        playbookId.isAcceptableOrUnknown(data['playbook_id']!, _playbookIdMeta),
      );
    }
    if (data.containsKey('symbol')) {
      context.handle(
        _symbolMeta,
        symbol.isAcceptableOrUnknown(data['symbol']!, _symbolMeta),
      );
    } else if (isInserting) {
      context.missing(_symbolMeta);
    }
    if (data.containsKey('market')) {
      context.handle(
        _marketMeta,
        market.isAcceptableOrUnknown(data['market']!, _marketMeta),
      );
    } else if (isInserting) {
      context.missing(_marketMeta);
    }
    if (data.containsKey('quote_rate')) {
      context.handle(
        _quoteRateMeta,
        quoteRate.isAcceptableOrUnknown(data['quote_rate']!, _quoteRateMeta),
      );
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('sector')) {
      context.handle(
        _sectorMeta,
        sector.isAcceptableOrUnknown(data['sector']!, _sectorMeta),
      );
    }
    if (data.containsKey('direction')) {
      context.handle(
        _directionMeta,
        direction.isAcceptableOrUnknown(data['direction']!, _directionMeta),
      );
    } else if (isInserting) {
      context.missing(_directionMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('entry_price')) {
      context.handle(
        _entryPriceMeta,
        entryPrice.isAcceptableOrUnknown(data['entry_price']!, _entryPriceMeta),
      );
    } else if (isInserting) {
      context.missing(_entryPriceMeta);
    }
    if (data.containsKey('exit_price')) {
      context.handle(
        _exitPriceMeta,
        exitPrice.isAcceptableOrUnknown(data['exit_price']!, _exitPriceMeta),
      );
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('lot_size')) {
      context.handle(
        _lotSizeMeta,
        lotSize.isAcceptableOrUnknown(data['lot_size']!, _lotSizeMeta),
      );
    }
    if (data.containsKey('stop_loss')) {
      context.handle(
        _stopLossMeta,
        stopLoss.isAcceptableOrUnknown(data['stop_loss']!, _stopLossMeta),
      );
    }
    if (data.containsKey('take_profit')) {
      context.handle(
        _takeProfitMeta,
        takeProfit.isAcceptableOrUnknown(data['take_profit']!, _takeProfitMeta),
      );
    }
    if (data.containsKey('entry_at')) {
      context.handle(
        _entryAtMeta,
        entryAt.isAcceptableOrUnknown(data['entry_at']!, _entryAtMeta),
      );
    } else if (isInserting) {
      context.missing(_entryAtMeta);
    }
    if (data.containsKey('exit_at')) {
      context.handle(
        _exitAtMeta,
        exitAt.isAcceptableOrUnknown(data['exit_at']!, _exitAtMeta),
      );
    }
    if (data.containsKey('brokerage')) {
      context.handle(
        _brokerageMeta,
        brokerage.isAcceptableOrUnknown(data['brokerage']!, _brokerageMeta),
      );
    }
    if (data.containsKey('stt')) {
      context.handle(
        _sttMeta,
        stt.isAcceptableOrUnknown(data['stt']!, _sttMeta),
      );
    }
    if (data.containsKey('gst')) {
      context.handle(
        _gstMeta,
        gst.isAcceptableOrUnknown(data['gst']!, _gstMeta),
      );
    }
    if (data.containsKey('other_charges')) {
      context.handle(
        _otherChargesMeta,
        otherCharges.isAcceptableOrUnknown(
          data['other_charges']!,
          _otherChargesMeta,
        ),
      );
    }
    if (data.containsKey('slippage')) {
      context.handle(
        _slippageMeta,
        slippage.isAcceptableOrUnknown(data['slippage']!, _slippageMeta),
      );
    }
    if (data.containsKey('gross_pnl')) {
      context.handle(
        _grossPnlMeta,
        grossPnl.isAcceptableOrUnknown(data['gross_pnl']!, _grossPnlMeta),
      );
    }
    if (data.containsKey('net_pnl')) {
      context.handle(
        _netPnlMeta,
        netPnl.isAcceptableOrUnknown(data['net_pnl']!, _netPnlMeta),
      );
    }
    if (data.containsKey('r_multiple')) {
      context.handle(
        _rMultipleMeta,
        rMultiple.isAcceptableOrUnknown(data['r_multiple']!, _rMultipleMeta),
      );
    }
    if (data.containsKey('pre_mood')) {
      context.handle(
        _preMoodMeta,
        preMood.isAcceptableOrUnknown(data['pre_mood']!, _preMoodMeta),
      );
    }
    if (data.containsKey('post_mood')) {
      context.handle(
        _postMoodMeta,
        postMood.isAcceptableOrUnknown(data['post_mood']!, _postMoodMeta),
      );
    }
    if (data.containsKey('discipline_score')) {
      context.handle(
        _disciplineScoreMeta,
        disciplineScore.isAcceptableOrUnknown(
          data['discipline_score']!,
          _disciplineScoreMeta,
        ),
      );
    }
    if (data.containsKey('rationale')) {
      context.handle(
        _rationaleMeta,
        rationale.isAcceptableOrUnknown(data['rationale']!, _rationaleMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('external_ref')) {
      context.handle(
        _externalRefMeta,
        externalRef.isAcceptableOrUnknown(
          data['external_ref']!,
          _externalRefMeta,
        ),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Trade map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Trade(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      playbookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}playbook_id'],
      ),
      symbol: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}symbol'],
      )!,
      market: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}market'],
      )!,
      quoteRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quote_rate'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      sector: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sector'],
      ),
      direction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direction'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      entryPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}entry_price'],
      )!,
      exitPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}exit_price'],
      ),
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      )!,
      lotSize: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lot_size'],
      ),
      stopLoss: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stop_loss'],
      ),
      takeProfit: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}take_profit'],
      ),
      entryAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}entry_at'],
      )!,
      exitAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}exit_at'],
      ),
      brokerage: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}brokerage'],
      )!,
      stt: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stt'],
      )!,
      gst: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}gst'],
      )!,
      otherCharges: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}other_charges'],
      )!,
      slippage: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}slippage'],
      )!,
      grossPnl: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}gross_pnl'],
      )!,
      netPnl: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}net_pnl'],
      )!,
      rMultiple: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}r_multiple'],
      ),
      preMood: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pre_mood'],
      ),
      postMood: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}post_mood'],
      ),
      disciplineScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}discipline_score'],
      ),
      rationale: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rationale'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      externalRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}external_ref'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $TradesTable createAlias(String alias) {
    return $TradesTable(attachedDatabase, alias);
  }
}

class Trade extends DataClass implements Insertable<Trade> {
  final String id;
  final String accountId;
  final String? playbookId;
  final String symbol;
  final String market;
  final double quoteRate;
  final int revision;
  final String? sector;
  final String direction;
  final String status;
  final double entryPrice;
  final double? exitPrice;
  final double quantity;
  final double? lotSize;
  final double? stopLoss;
  final double? takeProfit;
  final DateTime entryAt;
  final DateTime? exitAt;
  final double brokerage;
  final double stt;
  final double gst;
  final double otherCharges;
  final double slippage;
  final double grossPnl;
  final double netPnl;
  final double? rMultiple;
  final String? preMood;
  final String? postMood;
  final int? disciplineScore;
  final String? rationale;
  final String? notes;
  final String? externalRef;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const Trade({
    required this.id,
    required this.accountId,
    this.playbookId,
    required this.symbol,
    required this.market,
    required this.quoteRate,
    required this.revision,
    this.sector,
    required this.direction,
    required this.status,
    required this.entryPrice,
    this.exitPrice,
    required this.quantity,
    this.lotSize,
    this.stopLoss,
    this.takeProfit,
    required this.entryAt,
    this.exitAt,
    required this.brokerage,
    required this.stt,
    required this.gst,
    required this.otherCharges,
    required this.slippage,
    required this.grossPnl,
    required this.netPnl,
    this.rMultiple,
    this.preMood,
    this.postMood,
    this.disciplineScore,
    this.rationale,
    this.notes,
    this.externalRef,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['account_id'] = Variable<String>(accountId);
    if (!nullToAbsent || playbookId != null) {
      map['playbook_id'] = Variable<String>(playbookId);
    }
    map['symbol'] = Variable<String>(symbol);
    map['market'] = Variable<String>(market);
    map['quote_rate'] = Variable<double>(quoteRate);
    map['revision'] = Variable<int>(revision);
    if (!nullToAbsent || sector != null) {
      map['sector'] = Variable<String>(sector);
    }
    map['direction'] = Variable<String>(direction);
    map['status'] = Variable<String>(status);
    map['entry_price'] = Variable<double>(entryPrice);
    if (!nullToAbsent || exitPrice != null) {
      map['exit_price'] = Variable<double>(exitPrice);
    }
    map['quantity'] = Variable<double>(quantity);
    if (!nullToAbsent || lotSize != null) {
      map['lot_size'] = Variable<double>(lotSize);
    }
    if (!nullToAbsent || stopLoss != null) {
      map['stop_loss'] = Variable<double>(stopLoss);
    }
    if (!nullToAbsent || takeProfit != null) {
      map['take_profit'] = Variable<double>(takeProfit);
    }
    map['entry_at'] = Variable<DateTime>(entryAt);
    if (!nullToAbsent || exitAt != null) {
      map['exit_at'] = Variable<DateTime>(exitAt);
    }
    map['brokerage'] = Variable<double>(brokerage);
    map['stt'] = Variable<double>(stt);
    map['gst'] = Variable<double>(gst);
    map['other_charges'] = Variable<double>(otherCharges);
    map['slippage'] = Variable<double>(slippage);
    map['gross_pnl'] = Variable<double>(grossPnl);
    map['net_pnl'] = Variable<double>(netPnl);
    if (!nullToAbsent || rMultiple != null) {
      map['r_multiple'] = Variable<double>(rMultiple);
    }
    if (!nullToAbsent || preMood != null) {
      map['pre_mood'] = Variable<String>(preMood);
    }
    if (!nullToAbsent || postMood != null) {
      map['post_mood'] = Variable<String>(postMood);
    }
    if (!nullToAbsent || disciplineScore != null) {
      map['discipline_score'] = Variable<int>(disciplineScore);
    }
    if (!nullToAbsent || rationale != null) {
      map['rationale'] = Variable<String>(rationale);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || externalRef != null) {
      map['external_ref'] = Variable<String>(externalRef);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  TradesCompanion toCompanion(bool nullToAbsent) {
    return TradesCompanion(
      id: Value(id),
      accountId: Value(accountId),
      playbookId: playbookId == null && nullToAbsent
          ? const Value.absent()
          : Value(playbookId),
      symbol: Value(symbol),
      market: Value(market),
      quoteRate: Value(quoteRate),
      revision: Value(revision),
      sector: sector == null && nullToAbsent
          ? const Value.absent()
          : Value(sector),
      direction: Value(direction),
      status: Value(status),
      entryPrice: Value(entryPrice),
      exitPrice: exitPrice == null && nullToAbsent
          ? const Value.absent()
          : Value(exitPrice),
      quantity: Value(quantity),
      lotSize: lotSize == null && nullToAbsent
          ? const Value.absent()
          : Value(lotSize),
      stopLoss: stopLoss == null && nullToAbsent
          ? const Value.absent()
          : Value(stopLoss),
      takeProfit: takeProfit == null && nullToAbsent
          ? const Value.absent()
          : Value(takeProfit),
      entryAt: Value(entryAt),
      exitAt: exitAt == null && nullToAbsent
          ? const Value.absent()
          : Value(exitAt),
      brokerage: Value(brokerage),
      stt: Value(stt),
      gst: Value(gst),
      otherCharges: Value(otherCharges),
      slippage: Value(slippage),
      grossPnl: Value(grossPnl),
      netPnl: Value(netPnl),
      rMultiple: rMultiple == null && nullToAbsent
          ? const Value.absent()
          : Value(rMultiple),
      preMood: preMood == null && nullToAbsent
          ? const Value.absent()
          : Value(preMood),
      postMood: postMood == null && nullToAbsent
          ? const Value.absent()
          : Value(postMood),
      disciplineScore: disciplineScore == null && nullToAbsent
          ? const Value.absent()
          : Value(disciplineScore),
      rationale: rationale == null && nullToAbsent
          ? const Value.absent()
          : Value(rationale),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      externalRef: externalRef == null && nullToAbsent
          ? const Value.absent()
          : Value(externalRef),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Trade.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Trade(
      id: serializer.fromJson<String>(json['id']),
      accountId: serializer.fromJson<String>(json['accountId']),
      playbookId: serializer.fromJson<String?>(json['playbookId']),
      symbol: serializer.fromJson<String>(json['symbol']),
      market: serializer.fromJson<String>(json['market']),
      quoteRate: serializer.fromJson<double>(json['quoteRate']),
      revision: serializer.fromJson<int>(json['revision']),
      sector: serializer.fromJson<String?>(json['sector']),
      direction: serializer.fromJson<String>(json['direction']),
      status: serializer.fromJson<String>(json['status']),
      entryPrice: serializer.fromJson<double>(json['entryPrice']),
      exitPrice: serializer.fromJson<double?>(json['exitPrice']),
      quantity: serializer.fromJson<double>(json['quantity']),
      lotSize: serializer.fromJson<double?>(json['lotSize']),
      stopLoss: serializer.fromJson<double?>(json['stopLoss']),
      takeProfit: serializer.fromJson<double?>(json['takeProfit']),
      entryAt: serializer.fromJson<DateTime>(json['entryAt']),
      exitAt: serializer.fromJson<DateTime?>(json['exitAt']),
      brokerage: serializer.fromJson<double>(json['brokerage']),
      stt: serializer.fromJson<double>(json['stt']),
      gst: serializer.fromJson<double>(json['gst']),
      otherCharges: serializer.fromJson<double>(json['otherCharges']),
      slippage: serializer.fromJson<double>(json['slippage']),
      grossPnl: serializer.fromJson<double>(json['grossPnl']),
      netPnl: serializer.fromJson<double>(json['netPnl']),
      rMultiple: serializer.fromJson<double?>(json['rMultiple']),
      preMood: serializer.fromJson<String?>(json['preMood']),
      postMood: serializer.fromJson<String?>(json['postMood']),
      disciplineScore: serializer.fromJson<int?>(json['disciplineScore']),
      rationale: serializer.fromJson<String?>(json['rationale']),
      notes: serializer.fromJson<String?>(json['notes']),
      externalRef: serializer.fromJson<String?>(json['externalRef']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'accountId': serializer.toJson<String>(accountId),
      'playbookId': serializer.toJson<String?>(playbookId),
      'symbol': serializer.toJson<String>(symbol),
      'market': serializer.toJson<String>(market),
      'quoteRate': serializer.toJson<double>(quoteRate),
      'revision': serializer.toJson<int>(revision),
      'sector': serializer.toJson<String?>(sector),
      'direction': serializer.toJson<String>(direction),
      'status': serializer.toJson<String>(status),
      'entryPrice': serializer.toJson<double>(entryPrice),
      'exitPrice': serializer.toJson<double?>(exitPrice),
      'quantity': serializer.toJson<double>(quantity),
      'lotSize': serializer.toJson<double?>(lotSize),
      'stopLoss': serializer.toJson<double?>(stopLoss),
      'takeProfit': serializer.toJson<double?>(takeProfit),
      'entryAt': serializer.toJson<DateTime>(entryAt),
      'exitAt': serializer.toJson<DateTime?>(exitAt),
      'brokerage': serializer.toJson<double>(brokerage),
      'stt': serializer.toJson<double>(stt),
      'gst': serializer.toJson<double>(gst),
      'otherCharges': serializer.toJson<double>(otherCharges),
      'slippage': serializer.toJson<double>(slippage),
      'grossPnl': serializer.toJson<double>(grossPnl),
      'netPnl': serializer.toJson<double>(netPnl),
      'rMultiple': serializer.toJson<double?>(rMultiple),
      'preMood': serializer.toJson<String?>(preMood),
      'postMood': serializer.toJson<String?>(postMood),
      'disciplineScore': serializer.toJson<int?>(disciplineScore),
      'rationale': serializer.toJson<String?>(rationale),
      'notes': serializer.toJson<String?>(notes),
      'externalRef': serializer.toJson<String?>(externalRef),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  Trade copyWith({
    String? id,
    String? accountId,
    Value<String?> playbookId = const Value.absent(),
    String? symbol,
    String? market,
    double? quoteRate,
    int? revision,
    Value<String?> sector = const Value.absent(),
    String? direction,
    String? status,
    double? entryPrice,
    Value<double?> exitPrice = const Value.absent(),
    double? quantity,
    Value<double?> lotSize = const Value.absent(),
    Value<double?> stopLoss = const Value.absent(),
    Value<double?> takeProfit = const Value.absent(),
    DateTime? entryAt,
    Value<DateTime?> exitAt = const Value.absent(),
    double? brokerage,
    double? stt,
    double? gst,
    double? otherCharges,
    double? slippage,
    double? grossPnl,
    double? netPnl,
    Value<double?> rMultiple = const Value.absent(),
    Value<String?> preMood = const Value.absent(),
    Value<String?> postMood = const Value.absent(),
    Value<int?> disciplineScore = const Value.absent(),
    Value<String?> rationale = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<String?> externalRef = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => Trade(
    id: id ?? this.id,
    accountId: accountId ?? this.accountId,
    playbookId: playbookId.present ? playbookId.value : this.playbookId,
    symbol: symbol ?? this.symbol,
    market: market ?? this.market,
    quoteRate: quoteRate ?? this.quoteRate,
    revision: revision ?? this.revision,
    sector: sector.present ? sector.value : this.sector,
    direction: direction ?? this.direction,
    status: status ?? this.status,
    entryPrice: entryPrice ?? this.entryPrice,
    exitPrice: exitPrice.present ? exitPrice.value : this.exitPrice,
    quantity: quantity ?? this.quantity,
    lotSize: lotSize.present ? lotSize.value : this.lotSize,
    stopLoss: stopLoss.present ? stopLoss.value : this.stopLoss,
    takeProfit: takeProfit.present ? takeProfit.value : this.takeProfit,
    entryAt: entryAt ?? this.entryAt,
    exitAt: exitAt.present ? exitAt.value : this.exitAt,
    brokerage: brokerage ?? this.brokerage,
    stt: stt ?? this.stt,
    gst: gst ?? this.gst,
    otherCharges: otherCharges ?? this.otherCharges,
    slippage: slippage ?? this.slippage,
    grossPnl: grossPnl ?? this.grossPnl,
    netPnl: netPnl ?? this.netPnl,
    rMultiple: rMultiple.present ? rMultiple.value : this.rMultiple,
    preMood: preMood.present ? preMood.value : this.preMood,
    postMood: postMood.present ? postMood.value : this.postMood,
    disciplineScore: disciplineScore.present
        ? disciplineScore.value
        : this.disciplineScore,
    rationale: rationale.present ? rationale.value : this.rationale,
    notes: notes.present ? notes.value : this.notes,
    externalRef: externalRef.present ? externalRef.value : this.externalRef,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Trade copyWithCompanion(TradesCompanion data) {
    return Trade(
      id: data.id.present ? data.id.value : this.id,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      playbookId: data.playbookId.present
          ? data.playbookId.value
          : this.playbookId,
      symbol: data.symbol.present ? data.symbol.value : this.symbol,
      market: data.market.present ? data.market.value : this.market,
      quoteRate: data.quoteRate.present ? data.quoteRate.value : this.quoteRate,
      revision: data.revision.present ? data.revision.value : this.revision,
      sector: data.sector.present ? data.sector.value : this.sector,
      direction: data.direction.present ? data.direction.value : this.direction,
      status: data.status.present ? data.status.value : this.status,
      entryPrice: data.entryPrice.present
          ? data.entryPrice.value
          : this.entryPrice,
      exitPrice: data.exitPrice.present ? data.exitPrice.value : this.exitPrice,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      lotSize: data.lotSize.present ? data.lotSize.value : this.lotSize,
      stopLoss: data.stopLoss.present ? data.stopLoss.value : this.stopLoss,
      takeProfit: data.takeProfit.present
          ? data.takeProfit.value
          : this.takeProfit,
      entryAt: data.entryAt.present ? data.entryAt.value : this.entryAt,
      exitAt: data.exitAt.present ? data.exitAt.value : this.exitAt,
      brokerage: data.brokerage.present ? data.brokerage.value : this.brokerage,
      stt: data.stt.present ? data.stt.value : this.stt,
      gst: data.gst.present ? data.gst.value : this.gst,
      otherCharges: data.otherCharges.present
          ? data.otherCharges.value
          : this.otherCharges,
      slippage: data.slippage.present ? data.slippage.value : this.slippage,
      grossPnl: data.grossPnl.present ? data.grossPnl.value : this.grossPnl,
      netPnl: data.netPnl.present ? data.netPnl.value : this.netPnl,
      rMultiple: data.rMultiple.present ? data.rMultiple.value : this.rMultiple,
      preMood: data.preMood.present ? data.preMood.value : this.preMood,
      postMood: data.postMood.present ? data.postMood.value : this.postMood,
      disciplineScore: data.disciplineScore.present
          ? data.disciplineScore.value
          : this.disciplineScore,
      rationale: data.rationale.present ? data.rationale.value : this.rationale,
      notes: data.notes.present ? data.notes.value : this.notes,
      externalRef: data.externalRef.present
          ? data.externalRef.value
          : this.externalRef,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Trade(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('playbookId: $playbookId, ')
          ..write('symbol: $symbol, ')
          ..write('market: $market, ')
          ..write('quoteRate: $quoteRate, ')
          ..write('revision: $revision, ')
          ..write('sector: $sector, ')
          ..write('direction: $direction, ')
          ..write('status: $status, ')
          ..write('entryPrice: $entryPrice, ')
          ..write('exitPrice: $exitPrice, ')
          ..write('quantity: $quantity, ')
          ..write('lotSize: $lotSize, ')
          ..write('stopLoss: $stopLoss, ')
          ..write('takeProfit: $takeProfit, ')
          ..write('entryAt: $entryAt, ')
          ..write('exitAt: $exitAt, ')
          ..write('brokerage: $brokerage, ')
          ..write('stt: $stt, ')
          ..write('gst: $gst, ')
          ..write('otherCharges: $otherCharges, ')
          ..write('slippage: $slippage, ')
          ..write('grossPnl: $grossPnl, ')
          ..write('netPnl: $netPnl, ')
          ..write('rMultiple: $rMultiple, ')
          ..write('preMood: $preMood, ')
          ..write('postMood: $postMood, ')
          ..write('disciplineScore: $disciplineScore, ')
          ..write('rationale: $rationale, ')
          ..write('notes: $notes, ')
          ..write('externalRef: $externalRef, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    accountId,
    playbookId,
    symbol,
    market,
    quoteRate,
    revision,
    sector,
    direction,
    status,
    entryPrice,
    exitPrice,
    quantity,
    lotSize,
    stopLoss,
    takeProfit,
    entryAt,
    exitAt,
    brokerage,
    stt,
    gst,
    otherCharges,
    slippage,
    grossPnl,
    netPnl,
    rMultiple,
    preMood,
    postMood,
    disciplineScore,
    rationale,
    notes,
    externalRef,
    createdAt,
    updatedAt,
    deletedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Trade &&
          other.id == this.id &&
          other.accountId == this.accountId &&
          other.playbookId == this.playbookId &&
          other.symbol == this.symbol &&
          other.market == this.market &&
          other.quoteRate == this.quoteRate &&
          other.revision == this.revision &&
          other.sector == this.sector &&
          other.direction == this.direction &&
          other.status == this.status &&
          other.entryPrice == this.entryPrice &&
          other.exitPrice == this.exitPrice &&
          other.quantity == this.quantity &&
          other.lotSize == this.lotSize &&
          other.stopLoss == this.stopLoss &&
          other.takeProfit == this.takeProfit &&
          other.entryAt == this.entryAt &&
          other.exitAt == this.exitAt &&
          other.brokerage == this.brokerage &&
          other.stt == this.stt &&
          other.gst == this.gst &&
          other.otherCharges == this.otherCharges &&
          other.slippage == this.slippage &&
          other.grossPnl == this.grossPnl &&
          other.netPnl == this.netPnl &&
          other.rMultiple == this.rMultiple &&
          other.preMood == this.preMood &&
          other.postMood == this.postMood &&
          other.disciplineScore == this.disciplineScore &&
          other.rationale == this.rationale &&
          other.notes == this.notes &&
          other.externalRef == this.externalRef &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class TradesCompanion extends UpdateCompanion<Trade> {
  final Value<String> id;
  final Value<String> accountId;
  final Value<String?> playbookId;
  final Value<String> symbol;
  final Value<String> market;
  final Value<double> quoteRate;
  final Value<int> revision;
  final Value<String?> sector;
  final Value<String> direction;
  final Value<String> status;
  final Value<double> entryPrice;
  final Value<double?> exitPrice;
  final Value<double> quantity;
  final Value<double?> lotSize;
  final Value<double?> stopLoss;
  final Value<double?> takeProfit;
  final Value<DateTime> entryAt;
  final Value<DateTime?> exitAt;
  final Value<double> brokerage;
  final Value<double> stt;
  final Value<double> gst;
  final Value<double> otherCharges;
  final Value<double> slippage;
  final Value<double> grossPnl;
  final Value<double> netPnl;
  final Value<double?> rMultiple;
  final Value<String?> preMood;
  final Value<String?> postMood;
  final Value<int?> disciplineScore;
  final Value<String?> rationale;
  final Value<String?> notes;
  final Value<String?> externalRef;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const TradesCompanion({
    this.id = const Value.absent(),
    this.accountId = const Value.absent(),
    this.playbookId = const Value.absent(),
    this.symbol = const Value.absent(),
    this.market = const Value.absent(),
    this.quoteRate = const Value.absent(),
    this.revision = const Value.absent(),
    this.sector = const Value.absent(),
    this.direction = const Value.absent(),
    this.status = const Value.absent(),
    this.entryPrice = const Value.absent(),
    this.exitPrice = const Value.absent(),
    this.quantity = const Value.absent(),
    this.lotSize = const Value.absent(),
    this.stopLoss = const Value.absent(),
    this.takeProfit = const Value.absent(),
    this.entryAt = const Value.absent(),
    this.exitAt = const Value.absent(),
    this.brokerage = const Value.absent(),
    this.stt = const Value.absent(),
    this.gst = const Value.absent(),
    this.otherCharges = const Value.absent(),
    this.slippage = const Value.absent(),
    this.grossPnl = const Value.absent(),
    this.netPnl = const Value.absent(),
    this.rMultiple = const Value.absent(),
    this.preMood = const Value.absent(),
    this.postMood = const Value.absent(),
    this.disciplineScore = const Value.absent(),
    this.rationale = const Value.absent(),
    this.notes = const Value.absent(),
    this.externalRef = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TradesCompanion.insert({
    required String id,
    required String accountId,
    this.playbookId = const Value.absent(),
    required String symbol,
    required String market,
    this.quoteRate = const Value.absent(),
    this.revision = const Value.absent(),
    this.sector = const Value.absent(),
    required String direction,
    this.status = const Value.absent(),
    required double entryPrice,
    this.exitPrice = const Value.absent(),
    required double quantity,
    this.lotSize = const Value.absent(),
    this.stopLoss = const Value.absent(),
    this.takeProfit = const Value.absent(),
    required DateTime entryAt,
    this.exitAt = const Value.absent(),
    this.brokerage = const Value.absent(),
    this.stt = const Value.absent(),
    this.gst = const Value.absent(),
    this.otherCharges = const Value.absent(),
    this.slippage = const Value.absent(),
    this.grossPnl = const Value.absent(),
    this.netPnl = const Value.absent(),
    this.rMultiple = const Value.absent(),
    this.preMood = const Value.absent(),
    this.postMood = const Value.absent(),
    this.disciplineScore = const Value.absent(),
    this.rationale = const Value.absent(),
    this.notes = const Value.absent(),
    this.externalRef = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       accountId = Value(accountId),
       symbol = Value(symbol),
       market = Value(market),
       direction = Value(direction),
       entryPrice = Value(entryPrice),
       quantity = Value(quantity),
       entryAt = Value(entryAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Trade> custom({
    Expression<String>? id,
    Expression<String>? accountId,
    Expression<String>? playbookId,
    Expression<String>? symbol,
    Expression<String>? market,
    Expression<double>? quoteRate,
    Expression<int>? revision,
    Expression<String>? sector,
    Expression<String>? direction,
    Expression<String>? status,
    Expression<double>? entryPrice,
    Expression<double>? exitPrice,
    Expression<double>? quantity,
    Expression<double>? lotSize,
    Expression<double>? stopLoss,
    Expression<double>? takeProfit,
    Expression<DateTime>? entryAt,
    Expression<DateTime>? exitAt,
    Expression<double>? brokerage,
    Expression<double>? stt,
    Expression<double>? gst,
    Expression<double>? otherCharges,
    Expression<double>? slippage,
    Expression<double>? grossPnl,
    Expression<double>? netPnl,
    Expression<double>? rMultiple,
    Expression<String>? preMood,
    Expression<String>? postMood,
    Expression<int>? disciplineScore,
    Expression<String>? rationale,
    Expression<String>? notes,
    Expression<String>? externalRef,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountId != null) 'account_id': accountId,
      if (playbookId != null) 'playbook_id': playbookId,
      if (symbol != null) 'symbol': symbol,
      if (market != null) 'market': market,
      if (quoteRate != null) 'quote_rate': quoteRate,
      if (revision != null) 'revision': revision,
      if (sector != null) 'sector': sector,
      if (direction != null) 'direction': direction,
      if (status != null) 'status': status,
      if (entryPrice != null) 'entry_price': entryPrice,
      if (exitPrice != null) 'exit_price': exitPrice,
      if (quantity != null) 'quantity': quantity,
      if (lotSize != null) 'lot_size': lotSize,
      if (stopLoss != null) 'stop_loss': stopLoss,
      if (takeProfit != null) 'take_profit': takeProfit,
      if (entryAt != null) 'entry_at': entryAt,
      if (exitAt != null) 'exit_at': exitAt,
      if (brokerage != null) 'brokerage': brokerage,
      if (stt != null) 'stt': stt,
      if (gst != null) 'gst': gst,
      if (otherCharges != null) 'other_charges': otherCharges,
      if (slippage != null) 'slippage': slippage,
      if (grossPnl != null) 'gross_pnl': grossPnl,
      if (netPnl != null) 'net_pnl': netPnl,
      if (rMultiple != null) 'r_multiple': rMultiple,
      if (preMood != null) 'pre_mood': preMood,
      if (postMood != null) 'post_mood': postMood,
      if (disciplineScore != null) 'discipline_score': disciplineScore,
      if (rationale != null) 'rationale': rationale,
      if (notes != null) 'notes': notes,
      if (externalRef != null) 'external_ref': externalRef,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TradesCompanion copyWith({
    Value<String>? id,
    Value<String>? accountId,
    Value<String?>? playbookId,
    Value<String>? symbol,
    Value<String>? market,
    Value<double>? quoteRate,
    Value<int>? revision,
    Value<String?>? sector,
    Value<String>? direction,
    Value<String>? status,
    Value<double>? entryPrice,
    Value<double?>? exitPrice,
    Value<double>? quantity,
    Value<double?>? lotSize,
    Value<double?>? stopLoss,
    Value<double?>? takeProfit,
    Value<DateTime>? entryAt,
    Value<DateTime?>? exitAt,
    Value<double>? brokerage,
    Value<double>? stt,
    Value<double>? gst,
    Value<double>? otherCharges,
    Value<double>? slippage,
    Value<double>? grossPnl,
    Value<double>? netPnl,
    Value<double?>? rMultiple,
    Value<String?>? preMood,
    Value<String?>? postMood,
    Value<int?>? disciplineScore,
    Value<String?>? rationale,
    Value<String?>? notes,
    Value<String?>? externalRef,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return TradesCompanion(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      playbookId: playbookId ?? this.playbookId,
      symbol: symbol ?? this.symbol,
      market: market ?? this.market,
      quoteRate: quoteRate ?? this.quoteRate,
      revision: revision ?? this.revision,
      sector: sector ?? this.sector,
      direction: direction ?? this.direction,
      status: status ?? this.status,
      entryPrice: entryPrice ?? this.entryPrice,
      exitPrice: exitPrice ?? this.exitPrice,
      quantity: quantity ?? this.quantity,
      lotSize: lotSize ?? this.lotSize,
      stopLoss: stopLoss ?? this.stopLoss,
      takeProfit: takeProfit ?? this.takeProfit,
      entryAt: entryAt ?? this.entryAt,
      exitAt: exitAt ?? this.exitAt,
      brokerage: brokerage ?? this.brokerage,
      stt: stt ?? this.stt,
      gst: gst ?? this.gst,
      otherCharges: otherCharges ?? this.otherCharges,
      slippage: slippage ?? this.slippage,
      grossPnl: grossPnl ?? this.grossPnl,
      netPnl: netPnl ?? this.netPnl,
      rMultiple: rMultiple ?? this.rMultiple,
      preMood: preMood ?? this.preMood,
      postMood: postMood ?? this.postMood,
      disciplineScore: disciplineScore ?? this.disciplineScore,
      rationale: rationale ?? this.rationale,
      notes: notes ?? this.notes,
      externalRef: externalRef ?? this.externalRef,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (playbookId.present) {
      map['playbook_id'] = Variable<String>(playbookId.value);
    }
    if (symbol.present) {
      map['symbol'] = Variable<String>(symbol.value);
    }
    if (market.present) {
      map['market'] = Variable<String>(market.value);
    }
    if (quoteRate.present) {
      map['quote_rate'] = Variable<double>(quoteRate.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (sector.present) {
      map['sector'] = Variable<String>(sector.value);
    }
    if (direction.present) {
      map['direction'] = Variable<String>(direction.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (entryPrice.present) {
      map['entry_price'] = Variable<double>(entryPrice.value);
    }
    if (exitPrice.present) {
      map['exit_price'] = Variable<double>(exitPrice.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (lotSize.present) {
      map['lot_size'] = Variable<double>(lotSize.value);
    }
    if (stopLoss.present) {
      map['stop_loss'] = Variable<double>(stopLoss.value);
    }
    if (takeProfit.present) {
      map['take_profit'] = Variable<double>(takeProfit.value);
    }
    if (entryAt.present) {
      map['entry_at'] = Variable<DateTime>(entryAt.value);
    }
    if (exitAt.present) {
      map['exit_at'] = Variable<DateTime>(exitAt.value);
    }
    if (brokerage.present) {
      map['brokerage'] = Variable<double>(brokerage.value);
    }
    if (stt.present) {
      map['stt'] = Variable<double>(stt.value);
    }
    if (gst.present) {
      map['gst'] = Variable<double>(gst.value);
    }
    if (otherCharges.present) {
      map['other_charges'] = Variable<double>(otherCharges.value);
    }
    if (slippage.present) {
      map['slippage'] = Variable<double>(slippage.value);
    }
    if (grossPnl.present) {
      map['gross_pnl'] = Variable<double>(grossPnl.value);
    }
    if (netPnl.present) {
      map['net_pnl'] = Variable<double>(netPnl.value);
    }
    if (rMultiple.present) {
      map['r_multiple'] = Variable<double>(rMultiple.value);
    }
    if (preMood.present) {
      map['pre_mood'] = Variable<String>(preMood.value);
    }
    if (postMood.present) {
      map['post_mood'] = Variable<String>(postMood.value);
    }
    if (disciplineScore.present) {
      map['discipline_score'] = Variable<int>(disciplineScore.value);
    }
    if (rationale.present) {
      map['rationale'] = Variable<String>(rationale.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (externalRef.present) {
      map['external_ref'] = Variable<String>(externalRef.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TradesCompanion(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('playbookId: $playbookId, ')
          ..write('symbol: $symbol, ')
          ..write('market: $market, ')
          ..write('quoteRate: $quoteRate, ')
          ..write('revision: $revision, ')
          ..write('sector: $sector, ')
          ..write('direction: $direction, ')
          ..write('status: $status, ')
          ..write('entryPrice: $entryPrice, ')
          ..write('exitPrice: $exitPrice, ')
          ..write('quantity: $quantity, ')
          ..write('lotSize: $lotSize, ')
          ..write('stopLoss: $stopLoss, ')
          ..write('takeProfit: $takeProfit, ')
          ..write('entryAt: $entryAt, ')
          ..write('exitAt: $exitAt, ')
          ..write('brokerage: $brokerage, ')
          ..write('stt: $stt, ')
          ..write('gst: $gst, ')
          ..write('otherCharges: $otherCharges, ')
          ..write('slippage: $slippage, ')
          ..write('grossPnl: $grossPnl, ')
          ..write('netPnl: $netPnl, ')
          ..write('rMultiple: $rMultiple, ')
          ..write('preMood: $preMood, ')
          ..write('postMood: $postMood, ')
          ..write('disciplineScore: $disciplineScore, ')
          ..write('rationale: $rationale, ')
          ..write('notes: $notes, ')
          ..write('externalRef: $externalRef, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TradeExecutionsTable extends TradeExecutions
    with TableInfo<$TradeExecutionsTable, TradeExecution> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TradeExecutionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tradeIdMeta = const VerificationMeta(
    'tradeId',
  );
  @override
  late final GeneratedColumn<String> tradeId = GeneratedColumn<String>(
    'trade_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES trades (id)',
    ),
  );
  static const VerificationMeta _legTypeMeta = const VerificationMeta(
    'legType',
  );
  @override
  late final GeneratedColumn<String> legType = GeneratedColumn<String>(
    'leg_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<double> price = GeneratedColumn<double>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chargesMeta = const VerificationMeta(
    'charges',
  );
  @override
  late final GeneratedColumn<double> charges = GeneratedColumn<double>(
    'charges',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _executedAtMeta = const VerificationMeta(
    'executedAt',
  );
  @override
  late final GeneratedColumn<DateTime> executedAt = GeneratedColumn<DateTime>(
    'executed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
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
  static const VerificationMeta _externalFillIdMeta = const VerificationMeta(
    'externalFillId',
  );
  @override
  late final GeneratedColumn<String> externalFillId = GeneratedColumn<String>(
    'external_fill_id',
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
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tradeId,
    legType,
    price,
    quantity,
    charges,
    executedAt,
    note,
    externalFillId,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trade_executions';
  @override
  VerificationContext validateIntegrity(
    Insertable<TradeExecution> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('trade_id')) {
      context.handle(
        _tradeIdMeta,
        tradeId.isAcceptableOrUnknown(data['trade_id']!, _tradeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tradeIdMeta);
    }
    if (data.containsKey('leg_type')) {
      context.handle(
        _legTypeMeta,
        legType.isAcceptableOrUnknown(data['leg_type']!, _legTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_legTypeMeta);
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('charges')) {
      context.handle(
        _chargesMeta,
        charges.isAcceptableOrUnknown(data['charges']!, _chargesMeta),
      );
    }
    if (data.containsKey('executed_at')) {
      context.handle(
        _executedAtMeta,
        executedAt.isAcceptableOrUnknown(data['executed_at']!, _executedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_executedAtMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('external_fill_id')) {
      context.handle(
        _externalFillIdMeta,
        externalFillId.isAcceptableOrUnknown(
          data['external_fill_id']!,
          _externalFillIdMeta,
        ),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TradeExecution map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TradeExecution(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tradeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trade_id'],
      )!,
      legType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}leg_type'],
      )!,
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}price'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      )!,
      charges: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}charges'],
      )!,
      executedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}executed_at'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      externalFillId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}external_fill_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $TradeExecutionsTable createAlias(String alias) {
    return $TradeExecutionsTable(attachedDatabase, alias);
  }
}

class TradeExecution extends DataClass implements Insertable<TradeExecution> {
  final String id;
  final String tradeId;
  final String legType;
  final double price;
  final double quantity;
  final double charges;
  final DateTime executedAt;
  final String? note;
  final String? externalFillId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const TradeExecution({
    required this.id,
    required this.tradeId,
    required this.legType,
    required this.price,
    required this.quantity,
    required this.charges,
    required this.executedAt,
    this.note,
    this.externalFillId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['trade_id'] = Variable<String>(tradeId);
    map['leg_type'] = Variable<String>(legType);
    map['price'] = Variable<double>(price);
    map['quantity'] = Variable<double>(quantity);
    map['charges'] = Variable<double>(charges);
    map['executed_at'] = Variable<DateTime>(executedAt);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || externalFillId != null) {
      map['external_fill_id'] = Variable<String>(externalFillId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  TradeExecutionsCompanion toCompanion(bool nullToAbsent) {
    return TradeExecutionsCompanion(
      id: Value(id),
      tradeId: Value(tradeId),
      legType: Value(legType),
      price: Value(price),
      quantity: Value(quantity),
      charges: Value(charges),
      executedAt: Value(executedAt),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      externalFillId: externalFillId == null && nullToAbsent
          ? const Value.absent()
          : Value(externalFillId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory TradeExecution.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TradeExecution(
      id: serializer.fromJson<String>(json['id']),
      tradeId: serializer.fromJson<String>(json['tradeId']),
      legType: serializer.fromJson<String>(json['legType']),
      price: serializer.fromJson<double>(json['price']),
      quantity: serializer.fromJson<double>(json['quantity']),
      charges: serializer.fromJson<double>(json['charges']),
      executedAt: serializer.fromJson<DateTime>(json['executedAt']),
      note: serializer.fromJson<String?>(json['note']),
      externalFillId: serializer.fromJson<String?>(json['externalFillId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tradeId': serializer.toJson<String>(tradeId),
      'legType': serializer.toJson<String>(legType),
      'price': serializer.toJson<double>(price),
      'quantity': serializer.toJson<double>(quantity),
      'charges': serializer.toJson<double>(charges),
      'executedAt': serializer.toJson<DateTime>(executedAt),
      'note': serializer.toJson<String?>(note),
      'externalFillId': serializer.toJson<String?>(externalFillId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  TradeExecution copyWith({
    String? id,
    String? tradeId,
    String? legType,
    double? price,
    double? quantity,
    double? charges,
    DateTime? executedAt,
    Value<String?> note = const Value.absent(),
    Value<String?> externalFillId = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => TradeExecution(
    id: id ?? this.id,
    tradeId: tradeId ?? this.tradeId,
    legType: legType ?? this.legType,
    price: price ?? this.price,
    quantity: quantity ?? this.quantity,
    charges: charges ?? this.charges,
    executedAt: executedAt ?? this.executedAt,
    note: note.present ? note.value : this.note,
    externalFillId: externalFillId.present
        ? externalFillId.value
        : this.externalFillId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  TradeExecution copyWithCompanion(TradeExecutionsCompanion data) {
    return TradeExecution(
      id: data.id.present ? data.id.value : this.id,
      tradeId: data.tradeId.present ? data.tradeId.value : this.tradeId,
      legType: data.legType.present ? data.legType.value : this.legType,
      price: data.price.present ? data.price.value : this.price,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      charges: data.charges.present ? data.charges.value : this.charges,
      executedAt: data.executedAt.present
          ? data.executedAt.value
          : this.executedAt,
      note: data.note.present ? data.note.value : this.note,
      externalFillId: data.externalFillId.present
          ? data.externalFillId.value
          : this.externalFillId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TradeExecution(')
          ..write('id: $id, ')
          ..write('tradeId: $tradeId, ')
          ..write('legType: $legType, ')
          ..write('price: $price, ')
          ..write('quantity: $quantity, ')
          ..write('charges: $charges, ')
          ..write('executedAt: $executedAt, ')
          ..write('note: $note, ')
          ..write('externalFillId: $externalFillId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tradeId,
    legType,
    price,
    quantity,
    charges,
    executedAt,
    note,
    externalFillId,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TradeExecution &&
          other.id == this.id &&
          other.tradeId == this.tradeId &&
          other.legType == this.legType &&
          other.price == this.price &&
          other.quantity == this.quantity &&
          other.charges == this.charges &&
          other.executedAt == this.executedAt &&
          other.note == this.note &&
          other.externalFillId == this.externalFillId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class TradeExecutionsCompanion extends UpdateCompanion<TradeExecution> {
  final Value<String> id;
  final Value<String> tradeId;
  final Value<String> legType;
  final Value<double> price;
  final Value<double> quantity;
  final Value<double> charges;
  final Value<DateTime> executedAt;
  final Value<String?> note;
  final Value<String?> externalFillId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const TradeExecutionsCompanion({
    this.id = const Value.absent(),
    this.tradeId = const Value.absent(),
    this.legType = const Value.absent(),
    this.price = const Value.absent(),
    this.quantity = const Value.absent(),
    this.charges = const Value.absent(),
    this.executedAt = const Value.absent(),
    this.note = const Value.absent(),
    this.externalFillId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TradeExecutionsCompanion.insert({
    required String id,
    required String tradeId,
    required String legType,
    required double price,
    required double quantity,
    this.charges = const Value.absent(),
    required DateTime executedAt,
    this.note = const Value.absent(),
    this.externalFillId = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tradeId = Value(tradeId),
       legType = Value(legType),
       price = Value(price),
       quantity = Value(quantity),
       executedAt = Value(executedAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<TradeExecution> custom({
    Expression<String>? id,
    Expression<String>? tradeId,
    Expression<String>? legType,
    Expression<double>? price,
    Expression<double>? quantity,
    Expression<double>? charges,
    Expression<DateTime>? executedAt,
    Expression<String>? note,
    Expression<String>? externalFillId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tradeId != null) 'trade_id': tradeId,
      if (legType != null) 'leg_type': legType,
      if (price != null) 'price': price,
      if (quantity != null) 'quantity': quantity,
      if (charges != null) 'charges': charges,
      if (executedAt != null) 'executed_at': executedAt,
      if (note != null) 'note': note,
      if (externalFillId != null) 'external_fill_id': externalFillId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TradeExecutionsCompanion copyWith({
    Value<String>? id,
    Value<String>? tradeId,
    Value<String>? legType,
    Value<double>? price,
    Value<double>? quantity,
    Value<double>? charges,
    Value<DateTime>? executedAt,
    Value<String?>? note,
    Value<String?>? externalFillId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return TradeExecutionsCompanion(
      id: id ?? this.id,
      tradeId: tradeId ?? this.tradeId,
      legType: legType ?? this.legType,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      charges: charges ?? this.charges,
      executedAt: executedAt ?? this.executedAt,
      note: note ?? this.note,
      externalFillId: externalFillId ?? this.externalFillId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tradeId.present) {
      map['trade_id'] = Variable<String>(tradeId.value);
    }
    if (legType.present) {
      map['leg_type'] = Variable<String>(legType.value);
    }
    if (price.present) {
      map['price'] = Variable<double>(price.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (charges.present) {
      map['charges'] = Variable<double>(charges.value);
    }
    if (executedAt.present) {
      map['executed_at'] = Variable<DateTime>(executedAt.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (externalFillId.present) {
      map['external_fill_id'] = Variable<String>(externalFillId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TradeExecutionsCompanion(')
          ..write('id: $id, ')
          ..write('tradeId: $tradeId, ')
          ..write('legType: $legType, ')
          ..write('price: $price, ')
          ..write('quantity: $quantity, ')
          ..write('charges: $charges, ')
          ..write('executedAt: $executedAt, ')
          ..write('note: $note, ')
          ..write('externalFillId: $externalFillId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttachmentsTable extends Attachments
    with TableInfo<$AttachmentsTable, Attachment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttachmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tradeIdMeta = const VerificationMeta(
    'tradeId',
  );
  @override
  late final GeneratedColumn<String> tradeId = GeneratedColumn<String>(
    'trade_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES trades (id)',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('entry_chart'),
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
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
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tradeId,
    kind,
    filePath,
    caption,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attachments';
  @override
  VerificationContext validateIntegrity(
    Insertable<Attachment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('trade_id')) {
      context.handle(
        _tradeIdMeta,
        tradeId.isAcceptableOrUnknown(data['trade_id']!, _tradeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tradeIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('caption')) {
      context.handle(
        _captionMeta,
        caption.isAcceptableOrUnknown(data['caption']!, _captionMeta),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Attachment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Attachment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tradeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trade_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      caption: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}caption'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $AttachmentsTable createAlias(String alias) {
    return $AttachmentsTable(attachedDatabase, alias);
  }
}

class Attachment extends DataClass implements Insertable<Attachment> {
  final String id;
  final String tradeId;
  final String kind;
  final String filePath;
  final String? caption;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const Attachment({
    required this.id,
    required this.tradeId,
    required this.kind,
    required this.filePath,
    this.caption,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['trade_id'] = Variable<String>(tradeId);
    map['kind'] = Variable<String>(kind);
    map['file_path'] = Variable<String>(filePath);
    if (!nullToAbsent || caption != null) {
      map['caption'] = Variable<String>(caption);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  AttachmentsCompanion toCompanion(bool nullToAbsent) {
    return AttachmentsCompanion(
      id: Value(id),
      tradeId: Value(tradeId),
      kind: Value(kind),
      filePath: Value(filePath),
      caption: caption == null && nullToAbsent
          ? const Value.absent()
          : Value(caption),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Attachment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Attachment(
      id: serializer.fromJson<String>(json['id']),
      tradeId: serializer.fromJson<String>(json['tradeId']),
      kind: serializer.fromJson<String>(json['kind']),
      filePath: serializer.fromJson<String>(json['filePath']),
      caption: serializer.fromJson<String?>(json['caption']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tradeId': serializer.toJson<String>(tradeId),
      'kind': serializer.toJson<String>(kind),
      'filePath': serializer.toJson<String>(filePath),
      'caption': serializer.toJson<String?>(caption),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  Attachment copyWith({
    String? id,
    String? tradeId,
    String? kind,
    String? filePath,
    Value<String?> caption = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => Attachment(
    id: id ?? this.id,
    tradeId: tradeId ?? this.tradeId,
    kind: kind ?? this.kind,
    filePath: filePath ?? this.filePath,
    caption: caption.present ? caption.value : this.caption,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Attachment copyWithCompanion(AttachmentsCompanion data) {
    return Attachment(
      id: data.id.present ? data.id.value : this.id,
      tradeId: data.tradeId.present ? data.tradeId.value : this.tradeId,
      kind: data.kind.present ? data.kind.value : this.kind,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      caption: data.caption.present ? data.caption.value : this.caption,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Attachment(')
          ..write('id: $id, ')
          ..write('tradeId: $tradeId, ')
          ..write('kind: $kind, ')
          ..write('filePath: $filePath, ')
          ..write('caption: $caption, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tradeId,
    kind,
    filePath,
    caption,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Attachment &&
          other.id == this.id &&
          other.tradeId == this.tradeId &&
          other.kind == this.kind &&
          other.filePath == this.filePath &&
          other.caption == this.caption &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class AttachmentsCompanion extends UpdateCompanion<Attachment> {
  final Value<String> id;
  final Value<String> tradeId;
  final Value<String> kind;
  final Value<String> filePath;
  final Value<String?> caption;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const AttachmentsCompanion({
    this.id = const Value.absent(),
    this.tradeId = const Value.absent(),
    this.kind = const Value.absent(),
    this.filePath = const Value.absent(),
    this.caption = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttachmentsCompanion.insert({
    required String id,
    required String tradeId,
    this.kind = const Value.absent(),
    required String filePath,
    this.caption = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tradeId = Value(tradeId),
       filePath = Value(filePath),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Attachment> custom({
    Expression<String>? id,
    Expression<String>? tradeId,
    Expression<String>? kind,
    Expression<String>? filePath,
    Expression<String>? caption,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tradeId != null) 'trade_id': tradeId,
      if (kind != null) 'kind': kind,
      if (filePath != null) 'file_path': filePath,
      if (caption != null) 'caption': caption,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttachmentsCompanion copyWith({
    Value<String>? id,
    Value<String>? tradeId,
    Value<String>? kind,
    Value<String>? filePath,
    Value<String?>? caption,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return AttachmentsCompanion(
      id: id ?? this.id,
      tradeId: tradeId ?? this.tradeId,
      kind: kind ?? this.kind,
      filePath: filePath ?? this.filePath,
      caption: caption ?? this.caption,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tradeId.present) {
      map['trade_id'] = Variable<String>(tradeId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (caption.present) {
      map['caption'] = Variable<String>(caption.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttachmentsCompanion(')
          ..write('id: $id, ')
          ..write('tradeId: $tradeId, ')
          ..write('kind: $kind, ')
          ..write('filePath: $filePath, ')
          ..write('caption: $caption, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TagsTable extends Tags with TableInfo<$TagsTable, Tag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TagsTable(this.attachedDatabase, [this._alias]);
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
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _colorHexMeta = const VerificationMeta(
    'colorHex',
  );
  @override
  late final GeneratedColumn<String> colorHex = GeneratedColumn<String>(
    'color_hex',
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
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    colorHex,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<Tag> instance, {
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
    if (data.containsKey('color_hex')) {
      context.handle(
        _colorHexMeta,
        colorHex.isAcceptableOrUnknown(data['color_hex']!, _colorHexMeta),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Tag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Tag(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      colorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color_hex'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $TagsTable createAlias(String alias) {
    return $TagsTable(attachedDatabase, alias);
  }
}

class Tag extends DataClass implements Insertable<Tag> {
  final String id;
  final String name;
  final String? colorHex;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const Tag({
    required this.id,
    required this.name,
    this.colorHex,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || colorHex != null) {
      map['color_hex'] = Variable<String>(colorHex);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  TagsCompanion toCompanion(bool nullToAbsent) {
    return TagsCompanion(
      id: Value(id),
      name: Value(name),
      colorHex: colorHex == null && nullToAbsent
          ? const Value.absent()
          : Value(colorHex),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Tag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Tag(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      colorHex: serializer.fromJson<String?>(json['colorHex']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'colorHex': serializer.toJson<String?>(colorHex),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  Tag copyWith({
    String? id,
    String? name,
    Value<String?> colorHex = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => Tag(
    id: id ?? this.id,
    name: name ?? this.name,
    colorHex: colorHex.present ? colorHex.value : this.colorHex,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Tag copyWithCompanion(TagsCompanion data) {
    return Tag(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Tag(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('colorHex: $colorHex, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, colorHex, createdAt, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Tag &&
          other.id == this.id &&
          other.name == this.name &&
          other.colorHex == this.colorHex &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class TagsCompanion extends UpdateCompanion<Tag> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> colorHex;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const TagsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TagsCompanion.insert({
    required String id,
    required String name,
    this.colorHex = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Tag> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? colorHex,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (colorHex != null) 'color_hex': colorHex,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TagsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? colorHex,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return TagsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      colorHex: colorHex ?? this.colorHex,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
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
    if (colorHex.present) {
      map['color_hex'] = Variable<String>(colorHex.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('colorHex: $colorHex, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TradeTagsTable extends TradeTags
    with TableInfo<$TradeTagsTable, TradeTag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TradeTagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tradeIdMeta = const VerificationMeta(
    'tradeId',
  );
  @override
  late final GeneratedColumn<String> tradeId = GeneratedColumn<String>(
    'trade_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES trades (id)',
    ),
  );
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  @override
  late final GeneratedColumn<String> tagId = GeneratedColumn<String>(
    'tag_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tags (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [tradeId, tagId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trade_tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<TradeTag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('trade_id')) {
      context.handle(
        _tradeIdMeta,
        tradeId.isAcceptableOrUnknown(data['trade_id']!, _tradeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tradeIdMeta);
    }
    if (data.containsKey('tag_id')) {
      context.handle(
        _tagIdMeta,
        tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tagIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tradeId, tagId};
  @override
  TradeTag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TradeTag(
      tradeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trade_id'],
      )!,
      tagId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag_id'],
      )!,
    );
  }

  @override
  $TradeTagsTable createAlias(String alias) {
    return $TradeTagsTable(attachedDatabase, alias);
  }
}

class TradeTag extends DataClass implements Insertable<TradeTag> {
  final String tradeId;
  final String tagId;
  const TradeTag({required this.tradeId, required this.tagId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['trade_id'] = Variable<String>(tradeId);
    map['tag_id'] = Variable<String>(tagId);
    return map;
  }

  TradeTagsCompanion toCompanion(bool nullToAbsent) {
    return TradeTagsCompanion(tradeId: Value(tradeId), tagId: Value(tagId));
  }

  factory TradeTag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TradeTag(
      tradeId: serializer.fromJson<String>(json['tradeId']),
      tagId: serializer.fromJson<String>(json['tagId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tradeId': serializer.toJson<String>(tradeId),
      'tagId': serializer.toJson<String>(tagId),
    };
  }

  TradeTag copyWith({String? tradeId, String? tagId}) =>
      TradeTag(tradeId: tradeId ?? this.tradeId, tagId: tagId ?? this.tagId);
  TradeTag copyWithCompanion(TradeTagsCompanion data) {
    return TradeTag(
      tradeId: data.tradeId.present ? data.tradeId.value : this.tradeId,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TradeTag(')
          ..write('tradeId: $tradeId, ')
          ..write('tagId: $tagId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(tradeId, tagId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TradeTag &&
          other.tradeId == this.tradeId &&
          other.tagId == this.tagId);
}

class TradeTagsCompanion extends UpdateCompanion<TradeTag> {
  final Value<String> tradeId;
  final Value<String> tagId;
  final Value<int> rowid;
  const TradeTagsCompanion({
    this.tradeId = const Value.absent(),
    this.tagId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TradeTagsCompanion.insert({
    required String tradeId,
    required String tagId,
    this.rowid = const Value.absent(),
  }) : tradeId = Value(tradeId),
       tagId = Value(tagId);
  static Insertable<TradeTag> custom({
    Expression<String>? tradeId,
    Expression<String>? tagId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (tradeId != null) 'trade_id': tradeId,
      if (tagId != null) 'tag_id': tagId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TradeTagsCompanion copyWith({
    Value<String>? tradeId,
    Value<String>? tagId,
    Value<int>? rowid,
  }) {
    return TradeTagsCompanion(
      tradeId: tradeId ?? this.tradeId,
      tagId: tagId ?? this.tagId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tradeId.present) {
      map['trade_id'] = Variable<String>(tradeId.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<String>(tagId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TradeTagsCompanion(')
          ..write('tradeId: $tradeId, ')
          ..write('tagId: $tagId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MistakesTable extends Mistakes with TableInfo<$MistakesTable, Mistake> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MistakesTable(this.attachedDatabase, [this._alias]);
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
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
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
  static const VerificationMeta _colorHexMeta = const VerificationMeta(
    'colorHex',
  );
  @override
  late final GeneratedColumn<String> colorHex = GeneratedColumn<String>(
    'color_hex',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    colorHex,
    isDefault,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mistakes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Mistake> instance, {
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
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('color_hex')) {
      context.handle(
        _colorHexMeta,
        colorHex.isAcceptableOrUnknown(data['color_hex']!, _colorHexMeta),
      );
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Mistake map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Mistake(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      colorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color_hex'],
      ),
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $MistakesTable createAlias(String alias) {
    return $MistakesTable(attachedDatabase, alias);
  }
}

class Mistake extends DataClass implements Insertable<Mistake> {
  final String id;
  final String name;
  final String? description;
  final String? colorHex;
  final bool isDefault;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const Mistake({
    required this.id,
    required this.name,
    this.description,
    this.colorHex,
    required this.isDefault,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || colorHex != null) {
      map['color_hex'] = Variable<String>(colorHex);
    }
    map['is_default'] = Variable<bool>(isDefault);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  MistakesCompanion toCompanion(bool nullToAbsent) {
    return MistakesCompanion(
      id: Value(id),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      colorHex: colorHex == null && nullToAbsent
          ? const Value.absent()
          : Value(colorHex),
      isDefault: Value(isDefault),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Mistake.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Mistake(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      colorHex: serializer.fromJson<String?>(json['colorHex']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'colorHex': serializer.toJson<String?>(colorHex),
      'isDefault': serializer.toJson<bool>(isDefault),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  Mistake copyWith({
    String? id,
    String? name,
    Value<String?> description = const Value.absent(),
    Value<String?> colorHex = const Value.absent(),
    bool? isDefault,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => Mistake(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    colorHex: colorHex.present ? colorHex.value : this.colorHex,
    isDefault: isDefault ?? this.isDefault,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Mistake copyWithCompanion(MistakesCompanion data) {
    return Mistake(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Mistake(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('colorHex: $colorHex, ')
          ..write('isDefault: $isDefault, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    description,
    colorHex,
    isDefault,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Mistake &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.colorHex == this.colorHex &&
          other.isDefault == this.isDefault &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class MistakesCompanion extends UpdateCompanion<Mistake> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> description;
  final Value<String?> colorHex;
  final Value<bool> isDefault;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const MistakesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MistakesCompanion.insert({
    required String id,
    required String name,
    this.description = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.isDefault = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Mistake> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? colorHex,
    Expression<bool>? isDefault,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (colorHex != null) 'color_hex': colorHex,
      if (isDefault != null) 'is_default': isDefault,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MistakesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? description,
    Value<String?>? colorHex,
    Value<bool>? isDefault,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return MistakesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      colorHex: colorHex ?? this.colorHex,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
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
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (colorHex.present) {
      map['color_hex'] = Variable<String>(colorHex.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MistakesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('colorHex: $colorHex, ')
          ..write('isDefault: $isDefault, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TradeMistakesTable extends TradeMistakes
    with TableInfo<$TradeMistakesTable, TradeMistake> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TradeMistakesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tradeIdMeta = const VerificationMeta(
    'tradeId',
  );
  @override
  late final GeneratedColumn<String> tradeId = GeneratedColumn<String>(
    'trade_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES trades (id)',
    ),
  );
  static const VerificationMeta _mistakeIdMeta = const VerificationMeta(
    'mistakeId',
  );
  @override
  late final GeneratedColumn<String> mistakeId = GeneratedColumn<String>(
    'mistake_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES mistakes (id)',
    ),
  );
  static const VerificationMeta _estimatedCostMeta = const VerificationMeta(
    'estimatedCost',
  );
  @override
  late final GeneratedColumn<double> estimatedCost = GeneratedColumn<double>(
    'estimated_cost',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [tradeId, mistakeId, estimatedCost];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trade_mistakes';
  @override
  VerificationContext validateIntegrity(
    Insertable<TradeMistake> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('trade_id')) {
      context.handle(
        _tradeIdMeta,
        tradeId.isAcceptableOrUnknown(data['trade_id']!, _tradeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tradeIdMeta);
    }
    if (data.containsKey('mistake_id')) {
      context.handle(
        _mistakeIdMeta,
        mistakeId.isAcceptableOrUnknown(data['mistake_id']!, _mistakeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mistakeIdMeta);
    }
    if (data.containsKey('estimated_cost')) {
      context.handle(
        _estimatedCostMeta,
        estimatedCost.isAcceptableOrUnknown(
          data['estimated_cost']!,
          _estimatedCostMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tradeId, mistakeId};
  @override
  TradeMistake map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TradeMistake(
      tradeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trade_id'],
      )!,
      mistakeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mistake_id'],
      )!,
      estimatedCost: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}estimated_cost'],
      ),
    );
  }

  @override
  $TradeMistakesTable createAlias(String alias) {
    return $TradeMistakesTable(attachedDatabase, alias);
  }
}

class TradeMistake extends DataClass implements Insertable<TradeMistake> {
  final String tradeId;
  final String mistakeId;
  final double? estimatedCost;
  const TradeMistake({
    required this.tradeId,
    required this.mistakeId,
    this.estimatedCost,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['trade_id'] = Variable<String>(tradeId);
    map['mistake_id'] = Variable<String>(mistakeId);
    if (!nullToAbsent || estimatedCost != null) {
      map['estimated_cost'] = Variable<double>(estimatedCost);
    }
    return map;
  }

  TradeMistakesCompanion toCompanion(bool nullToAbsent) {
    return TradeMistakesCompanion(
      tradeId: Value(tradeId),
      mistakeId: Value(mistakeId),
      estimatedCost: estimatedCost == null && nullToAbsent
          ? const Value.absent()
          : Value(estimatedCost),
    );
  }

  factory TradeMistake.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TradeMistake(
      tradeId: serializer.fromJson<String>(json['tradeId']),
      mistakeId: serializer.fromJson<String>(json['mistakeId']),
      estimatedCost: serializer.fromJson<double?>(json['estimatedCost']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tradeId': serializer.toJson<String>(tradeId),
      'mistakeId': serializer.toJson<String>(mistakeId),
      'estimatedCost': serializer.toJson<double?>(estimatedCost),
    };
  }

  TradeMistake copyWith({
    String? tradeId,
    String? mistakeId,
    Value<double?> estimatedCost = const Value.absent(),
  }) => TradeMistake(
    tradeId: tradeId ?? this.tradeId,
    mistakeId: mistakeId ?? this.mistakeId,
    estimatedCost: estimatedCost.present
        ? estimatedCost.value
        : this.estimatedCost,
  );
  TradeMistake copyWithCompanion(TradeMistakesCompanion data) {
    return TradeMistake(
      tradeId: data.tradeId.present ? data.tradeId.value : this.tradeId,
      mistakeId: data.mistakeId.present ? data.mistakeId.value : this.mistakeId,
      estimatedCost: data.estimatedCost.present
          ? data.estimatedCost.value
          : this.estimatedCost,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TradeMistake(')
          ..write('tradeId: $tradeId, ')
          ..write('mistakeId: $mistakeId, ')
          ..write('estimatedCost: $estimatedCost')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(tradeId, mistakeId, estimatedCost);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TradeMistake &&
          other.tradeId == this.tradeId &&
          other.mistakeId == this.mistakeId &&
          other.estimatedCost == this.estimatedCost);
}

class TradeMistakesCompanion extends UpdateCompanion<TradeMistake> {
  final Value<String> tradeId;
  final Value<String> mistakeId;
  final Value<double?> estimatedCost;
  final Value<int> rowid;
  const TradeMistakesCompanion({
    this.tradeId = const Value.absent(),
    this.mistakeId = const Value.absent(),
    this.estimatedCost = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TradeMistakesCompanion.insert({
    required String tradeId,
    required String mistakeId,
    this.estimatedCost = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : tradeId = Value(tradeId),
       mistakeId = Value(mistakeId);
  static Insertable<TradeMistake> custom({
    Expression<String>? tradeId,
    Expression<String>? mistakeId,
    Expression<double>? estimatedCost,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (tradeId != null) 'trade_id': tradeId,
      if (mistakeId != null) 'mistake_id': mistakeId,
      if (estimatedCost != null) 'estimated_cost': estimatedCost,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TradeMistakesCompanion copyWith({
    Value<String>? tradeId,
    Value<String>? mistakeId,
    Value<double?>? estimatedCost,
    Value<int>? rowid,
  }) {
    return TradeMistakesCompanion(
      tradeId: tradeId ?? this.tradeId,
      mistakeId: mistakeId ?? this.mistakeId,
      estimatedCost: estimatedCost ?? this.estimatedCost,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tradeId.present) {
      map['trade_id'] = Variable<String>(tradeId.value);
    }
    if (mistakeId.present) {
      map['mistake_id'] = Variable<String>(mistakeId.value);
    }
    if (estimatedCost.present) {
      map['estimated_cost'] = Variable<double>(estimatedCost.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TradeMistakesCompanion(')
          ..write('tradeId: $tradeId, ')
          ..write('mistakeId: $mistakeId, ')
          ..write('estimatedCost: $estimatedCost, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChecklistTemplatesTable extends ChecklistTemplates
    with TableInfo<$ChecklistTemplatesTable, ChecklistTemplate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChecklistTemplatesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _playbookIdMeta = const VerificationMeta(
    'playbookId',
  );
  @override
  late final GeneratedColumn<String> playbookId = GeneratedColumn<String>(
    'playbook_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES playbooks (id)',
    ),
  );
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    playbookId,
    isDefault,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'checklist_templates';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChecklistTemplate> instance, {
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
    if (data.containsKey('playbook_id')) {
      context.handle(
        _playbookIdMeta,
        playbookId.isAcceptableOrUnknown(data['playbook_id']!, _playbookIdMeta),
      );
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChecklistTemplate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChecklistTemplate(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      playbookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}playbook_id'],
      ),
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $ChecklistTemplatesTable createAlias(String alias) {
    return $ChecklistTemplatesTable(attachedDatabase, alias);
  }
}

class ChecklistTemplate extends DataClass
    implements Insertable<ChecklistTemplate> {
  final String id;
  final String name;
  final String? playbookId;
  final bool isDefault;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const ChecklistTemplate({
    required this.id,
    required this.name,
    this.playbookId,
    required this.isDefault,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || playbookId != null) {
      map['playbook_id'] = Variable<String>(playbookId);
    }
    map['is_default'] = Variable<bool>(isDefault);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  ChecklistTemplatesCompanion toCompanion(bool nullToAbsent) {
    return ChecklistTemplatesCompanion(
      id: Value(id),
      name: Value(name),
      playbookId: playbookId == null && nullToAbsent
          ? const Value.absent()
          : Value(playbookId),
      isDefault: Value(isDefault),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory ChecklistTemplate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChecklistTemplate(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      playbookId: serializer.fromJson<String?>(json['playbookId']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'playbookId': serializer.toJson<String?>(playbookId),
      'isDefault': serializer.toJson<bool>(isDefault),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  ChecklistTemplate copyWith({
    String? id,
    String? name,
    Value<String?> playbookId = const Value.absent(),
    bool? isDefault,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => ChecklistTemplate(
    id: id ?? this.id,
    name: name ?? this.name,
    playbookId: playbookId.present ? playbookId.value : this.playbookId,
    isDefault: isDefault ?? this.isDefault,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  ChecklistTemplate copyWithCompanion(ChecklistTemplatesCompanion data) {
    return ChecklistTemplate(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      playbookId: data.playbookId.present
          ? data.playbookId.value
          : this.playbookId,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChecklistTemplate(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('playbookId: $playbookId, ')
          ..write('isDefault: $isDefault, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    playbookId,
    isDefault,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChecklistTemplate &&
          other.id == this.id &&
          other.name == this.name &&
          other.playbookId == this.playbookId &&
          other.isDefault == this.isDefault &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class ChecklistTemplatesCompanion extends UpdateCompanion<ChecklistTemplate> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> playbookId;
  final Value<bool> isDefault;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const ChecklistTemplatesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.playbookId = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChecklistTemplatesCompanion.insert({
    required String id,
    required String name,
    this.playbookId = const Value.absent(),
    this.isDefault = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ChecklistTemplate> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? playbookId,
    Expression<bool>? isDefault,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (playbookId != null) 'playbook_id': playbookId,
      if (isDefault != null) 'is_default': isDefault,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChecklistTemplatesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? playbookId,
    Value<bool>? isDefault,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return ChecklistTemplatesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      playbookId: playbookId ?? this.playbookId,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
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
    if (playbookId.present) {
      map['playbook_id'] = Variable<String>(playbookId.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChecklistTemplatesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('playbookId: $playbookId, ')
          ..write('isDefault: $isDefault, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChecklistTemplateItemsTable extends ChecklistTemplateItems
    with TableInfo<$ChecklistTemplateItemsTable, ChecklistTemplateItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChecklistTemplateItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
      'REFERENCES checklist_templates (id)',
    ),
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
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
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isRequiredMeta = const VerificationMeta(
    'isRequired',
  );
  @override
  late final GeneratedColumn<bool> isRequired = GeneratedColumn<bool>(
    'is_required',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_required" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    templateId,
    label,
    sortOrder,
    isRequired,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'checklist_template_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChecklistTemplateItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    } else if (isInserting) {
      context.missing(_templateIdMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('is_required')) {
      context.handle(
        _isRequiredMeta,
        isRequired.isAcceptableOrUnknown(data['is_required']!, _isRequiredMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChecklistTemplateItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChecklistTemplateItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template_id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      isRequired: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_required'],
      )!,
    );
  }

  @override
  $ChecklistTemplateItemsTable createAlias(String alias) {
    return $ChecklistTemplateItemsTable(attachedDatabase, alias);
  }
}

class ChecklistTemplateItem extends DataClass
    implements Insertable<ChecklistTemplateItem> {
  final String id;
  final String templateId;
  final String label;
  final int sortOrder;
  final bool isRequired;
  const ChecklistTemplateItem({
    required this.id,
    required this.templateId,
    required this.label,
    required this.sortOrder,
    required this.isRequired,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['template_id'] = Variable<String>(templateId);
    map['label'] = Variable<String>(label);
    map['sort_order'] = Variable<int>(sortOrder);
    map['is_required'] = Variable<bool>(isRequired);
    return map;
  }

  ChecklistTemplateItemsCompanion toCompanion(bool nullToAbsent) {
    return ChecklistTemplateItemsCompanion(
      id: Value(id),
      templateId: Value(templateId),
      label: Value(label),
      sortOrder: Value(sortOrder),
      isRequired: Value(isRequired),
    );
  }

  factory ChecklistTemplateItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChecklistTemplateItem(
      id: serializer.fromJson<String>(json['id']),
      templateId: serializer.fromJson<String>(json['templateId']),
      label: serializer.fromJson<String>(json['label']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      isRequired: serializer.fromJson<bool>(json['isRequired']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'templateId': serializer.toJson<String>(templateId),
      'label': serializer.toJson<String>(label),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'isRequired': serializer.toJson<bool>(isRequired),
    };
  }

  ChecklistTemplateItem copyWith({
    String? id,
    String? templateId,
    String? label,
    int? sortOrder,
    bool? isRequired,
  }) => ChecklistTemplateItem(
    id: id ?? this.id,
    templateId: templateId ?? this.templateId,
    label: label ?? this.label,
    sortOrder: sortOrder ?? this.sortOrder,
    isRequired: isRequired ?? this.isRequired,
  );
  ChecklistTemplateItem copyWithCompanion(
    ChecklistTemplateItemsCompanion data,
  ) {
    return ChecklistTemplateItem(
      id: data.id.present ? data.id.value : this.id,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      label: data.label.present ? data.label.value : this.label,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      isRequired: data.isRequired.present
          ? data.isRequired.value
          : this.isRequired,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChecklistTemplateItem(')
          ..write('id: $id, ')
          ..write('templateId: $templateId, ')
          ..write('label: $label, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isRequired: $isRequired')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, templateId, label, sortOrder, isRequired);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChecklistTemplateItem &&
          other.id == this.id &&
          other.templateId == this.templateId &&
          other.label == this.label &&
          other.sortOrder == this.sortOrder &&
          other.isRequired == this.isRequired);
}

class ChecklistTemplateItemsCompanion
    extends UpdateCompanion<ChecklistTemplateItem> {
  final Value<String> id;
  final Value<String> templateId;
  final Value<String> label;
  final Value<int> sortOrder;
  final Value<bool> isRequired;
  final Value<int> rowid;
  const ChecklistTemplateItemsCompanion({
    this.id = const Value.absent(),
    this.templateId = const Value.absent(),
    this.label = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isRequired = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChecklistTemplateItemsCompanion.insert({
    required String id,
    required String templateId,
    required String label,
    this.sortOrder = const Value.absent(),
    this.isRequired = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       templateId = Value(templateId),
       label = Value(label);
  static Insertable<ChecklistTemplateItem> custom({
    Expression<String>? id,
    Expression<String>? templateId,
    Expression<String>? label,
    Expression<int>? sortOrder,
    Expression<bool>? isRequired,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (templateId != null) 'template_id': templateId,
      if (label != null) 'label': label,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (isRequired != null) 'is_required': isRequired,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChecklistTemplateItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? templateId,
    Value<String>? label,
    Value<int>? sortOrder,
    Value<bool>? isRequired,
    Value<int>? rowid,
  }) {
    return ChecklistTemplateItemsCompanion(
      id: id ?? this.id,
      templateId: templateId ?? this.templateId,
      label: label ?? this.label,
      sortOrder: sortOrder ?? this.sortOrder,
      isRequired: isRequired ?? this.isRequired,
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
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (isRequired.present) {
      map['is_required'] = Variable<bool>(isRequired.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChecklistTemplateItemsCompanion(')
          ..write('id: $id, ')
          ..write('templateId: $templateId, ')
          ..write('label: $label, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isRequired: $isRequired, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TradeChecklistItemsTable extends TradeChecklistItems
    with TableInfo<$TradeChecklistItemsTable, TradeChecklistItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TradeChecklistItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tradeIdMeta = const VerificationMeta(
    'tradeId',
  );
  @override
  late final GeneratedColumn<String> tradeId = GeneratedColumn<String>(
    'trade_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES trades (id)',
    ),
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isCheckedMeta = const VerificationMeta(
    'isChecked',
  );
  @override
  late final GeneratedColumn<bool> isChecked = GeneratedColumn<bool>(
    'is_checked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_checked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    tradeId,
    label,
    isChecked,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trade_checklist_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<TradeChecklistItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('trade_id')) {
      context.handle(
        _tradeIdMeta,
        tradeId.isAcceptableOrUnknown(data['trade_id']!, _tradeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tradeIdMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('is_checked')) {
      context.handle(
        _isCheckedMeta,
        isChecked.isAcceptableOrUnknown(data['is_checked']!, _isCheckedMeta),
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
  TradeChecklistItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TradeChecklistItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tradeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trade_id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      isChecked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_checked'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $TradeChecklistItemsTable createAlias(String alias) {
    return $TradeChecklistItemsTable(attachedDatabase, alias);
  }
}

class TradeChecklistItem extends DataClass
    implements Insertable<TradeChecklistItem> {
  final String id;
  final String tradeId;
  final String label;
  final bool isChecked;
  final int sortOrder;
  const TradeChecklistItem({
    required this.id,
    required this.tradeId,
    required this.label,
    required this.isChecked,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['trade_id'] = Variable<String>(tradeId);
    map['label'] = Variable<String>(label);
    map['is_checked'] = Variable<bool>(isChecked);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  TradeChecklistItemsCompanion toCompanion(bool nullToAbsent) {
    return TradeChecklistItemsCompanion(
      id: Value(id),
      tradeId: Value(tradeId),
      label: Value(label),
      isChecked: Value(isChecked),
      sortOrder: Value(sortOrder),
    );
  }

  factory TradeChecklistItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TradeChecklistItem(
      id: serializer.fromJson<String>(json['id']),
      tradeId: serializer.fromJson<String>(json['tradeId']),
      label: serializer.fromJson<String>(json['label']),
      isChecked: serializer.fromJson<bool>(json['isChecked']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tradeId': serializer.toJson<String>(tradeId),
      'label': serializer.toJson<String>(label),
      'isChecked': serializer.toJson<bool>(isChecked),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  TradeChecklistItem copyWith({
    String? id,
    String? tradeId,
    String? label,
    bool? isChecked,
    int? sortOrder,
  }) => TradeChecklistItem(
    id: id ?? this.id,
    tradeId: tradeId ?? this.tradeId,
    label: label ?? this.label,
    isChecked: isChecked ?? this.isChecked,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  TradeChecklistItem copyWithCompanion(TradeChecklistItemsCompanion data) {
    return TradeChecklistItem(
      id: data.id.present ? data.id.value : this.id,
      tradeId: data.tradeId.present ? data.tradeId.value : this.tradeId,
      label: data.label.present ? data.label.value : this.label,
      isChecked: data.isChecked.present ? data.isChecked.value : this.isChecked,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TradeChecklistItem(')
          ..write('id: $id, ')
          ..write('tradeId: $tradeId, ')
          ..write('label: $label, ')
          ..write('isChecked: $isChecked, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, tradeId, label, isChecked, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TradeChecklistItem &&
          other.id == this.id &&
          other.tradeId == this.tradeId &&
          other.label == this.label &&
          other.isChecked == this.isChecked &&
          other.sortOrder == this.sortOrder);
}

class TradeChecklistItemsCompanion extends UpdateCompanion<TradeChecklistItem> {
  final Value<String> id;
  final Value<String> tradeId;
  final Value<String> label;
  final Value<bool> isChecked;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const TradeChecklistItemsCompanion({
    this.id = const Value.absent(),
    this.tradeId = const Value.absent(),
    this.label = const Value.absent(),
    this.isChecked = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TradeChecklistItemsCompanion.insert({
    required String id,
    required String tradeId,
    required String label,
    this.isChecked = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tradeId = Value(tradeId),
       label = Value(label);
  static Insertable<TradeChecklistItem> custom({
    Expression<String>? id,
    Expression<String>? tradeId,
    Expression<String>? label,
    Expression<bool>? isChecked,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tradeId != null) 'trade_id': tradeId,
      if (label != null) 'label': label,
      if (isChecked != null) 'is_checked': isChecked,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TradeChecklistItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? tradeId,
    Value<String>? label,
    Value<bool>? isChecked,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return TradeChecklistItemsCompanion(
      id: id ?? this.id,
      tradeId: tradeId ?? this.tradeId,
      label: label ?? this.label,
      isChecked: isChecked ?? this.isChecked,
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
    if (tradeId.present) {
      map['trade_id'] = Variable<String>(tradeId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (isChecked.present) {
      map['is_checked'] = Variable<bool>(isChecked.value);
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
    return (StringBuffer('TradeChecklistItemsCompanion(')
          ..write('id: $id, ')
          ..write('tradeId: $tradeId, ')
          ..write('label: $label, ')
          ..write('isChecked: $isChecked, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyReviewsTable extends DailyReviews
    with TableInfo<$DailyReviewsTable, DailyReview> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyReviewsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id)',
    ),
  );
  static const VerificationMeta _reviewTypeMeta = const VerificationMeta(
    'reviewType',
  );
  @override
  late final GeneratedColumn<String> reviewType = GeneratedColumn<String>(
    'review_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('daily'),
  );
  static const VerificationMeta _reviewDateMeta = const VerificationMeta(
    'reviewDate',
  );
  @override
  late final GeneratedColumn<String> reviewDate = GeneratedColumn<String>(
    'review_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _marketConditionMeta = const VerificationMeta(
    'marketCondition',
  );
  @override
  late final GeneratedColumn<String> marketCondition = GeneratedColumn<String>(
    'market_condition',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wentWellMeta = const VerificationMeta(
    'wentWell',
  );
  @override
  late final GeneratedColumn<String> wentWell = GeneratedColumn<String>(
    'went_well',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mistakesSummaryMeta = const VerificationMeta(
    'mistakesSummary',
  );
  @override
  late final GeneratedColumn<String> mistakesSummary = GeneratedColumn<String>(
    'mistakes_summary',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lessonsMeta = const VerificationMeta(
    'lessons',
  );
  @override
  late final GeneratedColumn<String> lessons = GeneratedColumn<String>(
    'lessons',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nextFocusMeta = const VerificationMeta(
    'nextFocus',
  );
  @override
  late final GeneratedColumn<String> nextFocus = GeneratedColumn<String>(
    'next_focus',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _moodMeta = const VerificationMeta('mood');
  @override
  late final GeneratedColumn<String> mood = GeneratedColumn<String>(
    'mood',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _disciplineScoreMeta = const VerificationMeta(
    'disciplineScore',
  );
  @override
  late final GeneratedColumn<int> disciplineScore = GeneratedColumn<int>(
    'discipline_score',
    aliasedName,
    true,
    type: DriftSqlType.int,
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
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    accountId,
    reviewType,
    reviewDate,
    marketCondition,
    wentWell,
    mistakesSummary,
    lessons,
    nextFocus,
    mood,
    disciplineScore,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_reviews';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyReview> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    }
    if (data.containsKey('review_type')) {
      context.handle(
        _reviewTypeMeta,
        reviewType.isAcceptableOrUnknown(data['review_type']!, _reviewTypeMeta),
      );
    }
    if (data.containsKey('review_date')) {
      context.handle(
        _reviewDateMeta,
        reviewDate.isAcceptableOrUnknown(data['review_date']!, _reviewDateMeta),
      );
    } else if (isInserting) {
      context.missing(_reviewDateMeta);
    }
    if (data.containsKey('market_condition')) {
      context.handle(
        _marketConditionMeta,
        marketCondition.isAcceptableOrUnknown(
          data['market_condition']!,
          _marketConditionMeta,
        ),
      );
    }
    if (data.containsKey('went_well')) {
      context.handle(
        _wentWellMeta,
        wentWell.isAcceptableOrUnknown(data['went_well']!, _wentWellMeta),
      );
    }
    if (data.containsKey('mistakes_summary')) {
      context.handle(
        _mistakesSummaryMeta,
        mistakesSummary.isAcceptableOrUnknown(
          data['mistakes_summary']!,
          _mistakesSummaryMeta,
        ),
      );
    }
    if (data.containsKey('lessons')) {
      context.handle(
        _lessonsMeta,
        lessons.isAcceptableOrUnknown(data['lessons']!, _lessonsMeta),
      );
    }
    if (data.containsKey('next_focus')) {
      context.handle(
        _nextFocusMeta,
        nextFocus.isAcceptableOrUnknown(data['next_focus']!, _nextFocusMeta),
      );
    }
    if (data.containsKey('mood')) {
      context.handle(
        _moodMeta,
        mood.isAcceptableOrUnknown(data['mood']!, _moodMeta),
      );
    }
    if (data.containsKey('discipline_score')) {
      context.handle(
        _disciplineScoreMeta,
        disciplineScore.isAcceptableOrUnknown(
          data['discipline_score']!,
          _disciplineScoreMeta,
        ),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DailyReview map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyReview(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      ),
      reviewType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}review_type'],
      )!,
      reviewDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}review_date'],
      )!,
      marketCondition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}market_condition'],
      ),
      wentWell: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}went_well'],
      ),
      mistakesSummary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mistakes_summary'],
      ),
      lessons: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lessons'],
      ),
      nextFocus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}next_focus'],
      ),
      mood: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mood'],
      ),
      disciplineScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}discipline_score'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $DailyReviewsTable createAlias(String alias) {
    return $DailyReviewsTable(attachedDatabase, alias);
  }
}

class DailyReview extends DataClass implements Insertable<DailyReview> {
  final String id;
  final String? accountId;
  final String reviewType;
  final String reviewDate;
  final String? marketCondition;
  final String? wentWell;
  final String? mistakesSummary;
  final String? lessons;
  final String? nextFocus;
  final String? mood;
  final int? disciplineScore;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const DailyReview({
    required this.id,
    this.accountId,
    required this.reviewType,
    required this.reviewDate,
    this.marketCondition,
    this.wentWell,
    this.mistakesSummary,
    this.lessons,
    this.nextFocus,
    this.mood,
    this.disciplineScore,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || accountId != null) {
      map['account_id'] = Variable<String>(accountId);
    }
    map['review_type'] = Variable<String>(reviewType);
    map['review_date'] = Variable<String>(reviewDate);
    if (!nullToAbsent || marketCondition != null) {
      map['market_condition'] = Variable<String>(marketCondition);
    }
    if (!nullToAbsent || wentWell != null) {
      map['went_well'] = Variable<String>(wentWell);
    }
    if (!nullToAbsent || mistakesSummary != null) {
      map['mistakes_summary'] = Variable<String>(mistakesSummary);
    }
    if (!nullToAbsent || lessons != null) {
      map['lessons'] = Variable<String>(lessons);
    }
    if (!nullToAbsent || nextFocus != null) {
      map['next_focus'] = Variable<String>(nextFocus);
    }
    if (!nullToAbsent || mood != null) {
      map['mood'] = Variable<String>(mood);
    }
    if (!nullToAbsent || disciplineScore != null) {
      map['discipline_score'] = Variable<int>(disciplineScore);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  DailyReviewsCompanion toCompanion(bool nullToAbsent) {
    return DailyReviewsCompanion(
      id: Value(id),
      accountId: accountId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountId),
      reviewType: Value(reviewType),
      reviewDate: Value(reviewDate),
      marketCondition: marketCondition == null && nullToAbsent
          ? const Value.absent()
          : Value(marketCondition),
      wentWell: wentWell == null && nullToAbsent
          ? const Value.absent()
          : Value(wentWell),
      mistakesSummary: mistakesSummary == null && nullToAbsent
          ? const Value.absent()
          : Value(mistakesSummary),
      lessons: lessons == null && nullToAbsent
          ? const Value.absent()
          : Value(lessons),
      nextFocus: nextFocus == null && nullToAbsent
          ? const Value.absent()
          : Value(nextFocus),
      mood: mood == null && nullToAbsent ? const Value.absent() : Value(mood),
      disciplineScore: disciplineScore == null && nullToAbsent
          ? const Value.absent()
          : Value(disciplineScore),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory DailyReview.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyReview(
      id: serializer.fromJson<String>(json['id']),
      accountId: serializer.fromJson<String?>(json['accountId']),
      reviewType: serializer.fromJson<String>(json['reviewType']),
      reviewDate: serializer.fromJson<String>(json['reviewDate']),
      marketCondition: serializer.fromJson<String?>(json['marketCondition']),
      wentWell: serializer.fromJson<String?>(json['wentWell']),
      mistakesSummary: serializer.fromJson<String?>(json['mistakesSummary']),
      lessons: serializer.fromJson<String?>(json['lessons']),
      nextFocus: serializer.fromJson<String?>(json['nextFocus']),
      mood: serializer.fromJson<String?>(json['mood']),
      disciplineScore: serializer.fromJson<int?>(json['disciplineScore']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'accountId': serializer.toJson<String?>(accountId),
      'reviewType': serializer.toJson<String>(reviewType),
      'reviewDate': serializer.toJson<String>(reviewDate),
      'marketCondition': serializer.toJson<String?>(marketCondition),
      'wentWell': serializer.toJson<String?>(wentWell),
      'mistakesSummary': serializer.toJson<String?>(mistakesSummary),
      'lessons': serializer.toJson<String?>(lessons),
      'nextFocus': serializer.toJson<String?>(nextFocus),
      'mood': serializer.toJson<String?>(mood),
      'disciplineScore': serializer.toJson<int?>(disciplineScore),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  DailyReview copyWith({
    String? id,
    Value<String?> accountId = const Value.absent(),
    String? reviewType,
    String? reviewDate,
    Value<String?> marketCondition = const Value.absent(),
    Value<String?> wentWell = const Value.absent(),
    Value<String?> mistakesSummary = const Value.absent(),
    Value<String?> lessons = const Value.absent(),
    Value<String?> nextFocus = const Value.absent(),
    Value<String?> mood = const Value.absent(),
    Value<int?> disciplineScore = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => DailyReview(
    id: id ?? this.id,
    accountId: accountId.present ? accountId.value : this.accountId,
    reviewType: reviewType ?? this.reviewType,
    reviewDate: reviewDate ?? this.reviewDate,
    marketCondition: marketCondition.present
        ? marketCondition.value
        : this.marketCondition,
    wentWell: wentWell.present ? wentWell.value : this.wentWell,
    mistakesSummary: mistakesSummary.present
        ? mistakesSummary.value
        : this.mistakesSummary,
    lessons: lessons.present ? lessons.value : this.lessons,
    nextFocus: nextFocus.present ? nextFocus.value : this.nextFocus,
    mood: mood.present ? mood.value : this.mood,
    disciplineScore: disciplineScore.present
        ? disciplineScore.value
        : this.disciplineScore,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  DailyReview copyWithCompanion(DailyReviewsCompanion data) {
    return DailyReview(
      id: data.id.present ? data.id.value : this.id,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      reviewType: data.reviewType.present
          ? data.reviewType.value
          : this.reviewType,
      reviewDate: data.reviewDate.present
          ? data.reviewDate.value
          : this.reviewDate,
      marketCondition: data.marketCondition.present
          ? data.marketCondition.value
          : this.marketCondition,
      wentWell: data.wentWell.present ? data.wentWell.value : this.wentWell,
      mistakesSummary: data.mistakesSummary.present
          ? data.mistakesSummary.value
          : this.mistakesSummary,
      lessons: data.lessons.present ? data.lessons.value : this.lessons,
      nextFocus: data.nextFocus.present ? data.nextFocus.value : this.nextFocus,
      mood: data.mood.present ? data.mood.value : this.mood,
      disciplineScore: data.disciplineScore.present
          ? data.disciplineScore.value
          : this.disciplineScore,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyReview(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('reviewType: $reviewType, ')
          ..write('reviewDate: $reviewDate, ')
          ..write('marketCondition: $marketCondition, ')
          ..write('wentWell: $wentWell, ')
          ..write('mistakesSummary: $mistakesSummary, ')
          ..write('lessons: $lessons, ')
          ..write('nextFocus: $nextFocus, ')
          ..write('mood: $mood, ')
          ..write('disciplineScore: $disciplineScore, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    accountId,
    reviewType,
    reviewDate,
    marketCondition,
    wentWell,
    mistakesSummary,
    lessons,
    nextFocus,
    mood,
    disciplineScore,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyReview &&
          other.id == this.id &&
          other.accountId == this.accountId &&
          other.reviewType == this.reviewType &&
          other.reviewDate == this.reviewDate &&
          other.marketCondition == this.marketCondition &&
          other.wentWell == this.wentWell &&
          other.mistakesSummary == this.mistakesSummary &&
          other.lessons == this.lessons &&
          other.nextFocus == this.nextFocus &&
          other.mood == this.mood &&
          other.disciplineScore == this.disciplineScore &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class DailyReviewsCompanion extends UpdateCompanion<DailyReview> {
  final Value<String> id;
  final Value<String?> accountId;
  final Value<String> reviewType;
  final Value<String> reviewDate;
  final Value<String?> marketCondition;
  final Value<String?> wentWell;
  final Value<String?> mistakesSummary;
  final Value<String?> lessons;
  final Value<String?> nextFocus;
  final Value<String?> mood;
  final Value<int?> disciplineScore;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const DailyReviewsCompanion({
    this.id = const Value.absent(),
    this.accountId = const Value.absent(),
    this.reviewType = const Value.absent(),
    this.reviewDate = const Value.absent(),
    this.marketCondition = const Value.absent(),
    this.wentWell = const Value.absent(),
    this.mistakesSummary = const Value.absent(),
    this.lessons = const Value.absent(),
    this.nextFocus = const Value.absent(),
    this.mood = const Value.absent(),
    this.disciplineScore = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyReviewsCompanion.insert({
    required String id,
    this.accountId = const Value.absent(),
    this.reviewType = const Value.absent(),
    required String reviewDate,
    this.marketCondition = const Value.absent(),
    this.wentWell = const Value.absent(),
    this.mistakesSummary = const Value.absent(),
    this.lessons = const Value.absent(),
    this.nextFocus = const Value.absent(),
    this.mood = const Value.absent(),
    this.disciplineScore = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       reviewDate = Value(reviewDate),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<DailyReview> custom({
    Expression<String>? id,
    Expression<String>? accountId,
    Expression<String>? reviewType,
    Expression<String>? reviewDate,
    Expression<String>? marketCondition,
    Expression<String>? wentWell,
    Expression<String>? mistakesSummary,
    Expression<String>? lessons,
    Expression<String>? nextFocus,
    Expression<String>? mood,
    Expression<int>? disciplineScore,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountId != null) 'account_id': accountId,
      if (reviewType != null) 'review_type': reviewType,
      if (reviewDate != null) 'review_date': reviewDate,
      if (marketCondition != null) 'market_condition': marketCondition,
      if (wentWell != null) 'went_well': wentWell,
      if (mistakesSummary != null) 'mistakes_summary': mistakesSummary,
      if (lessons != null) 'lessons': lessons,
      if (nextFocus != null) 'next_focus': nextFocus,
      if (mood != null) 'mood': mood,
      if (disciplineScore != null) 'discipline_score': disciplineScore,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyReviewsCompanion copyWith({
    Value<String>? id,
    Value<String?>? accountId,
    Value<String>? reviewType,
    Value<String>? reviewDate,
    Value<String?>? marketCondition,
    Value<String?>? wentWell,
    Value<String?>? mistakesSummary,
    Value<String?>? lessons,
    Value<String?>? nextFocus,
    Value<String?>? mood,
    Value<int?>? disciplineScore,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return DailyReviewsCompanion(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      reviewType: reviewType ?? this.reviewType,
      reviewDate: reviewDate ?? this.reviewDate,
      marketCondition: marketCondition ?? this.marketCondition,
      wentWell: wentWell ?? this.wentWell,
      mistakesSummary: mistakesSummary ?? this.mistakesSummary,
      lessons: lessons ?? this.lessons,
      nextFocus: nextFocus ?? this.nextFocus,
      mood: mood ?? this.mood,
      disciplineScore: disciplineScore ?? this.disciplineScore,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (reviewType.present) {
      map['review_type'] = Variable<String>(reviewType.value);
    }
    if (reviewDate.present) {
      map['review_date'] = Variable<String>(reviewDate.value);
    }
    if (marketCondition.present) {
      map['market_condition'] = Variable<String>(marketCondition.value);
    }
    if (wentWell.present) {
      map['went_well'] = Variable<String>(wentWell.value);
    }
    if (mistakesSummary.present) {
      map['mistakes_summary'] = Variable<String>(mistakesSummary.value);
    }
    if (lessons.present) {
      map['lessons'] = Variable<String>(lessons.value);
    }
    if (nextFocus.present) {
      map['next_focus'] = Variable<String>(nextFocus.value);
    }
    if (mood.present) {
      map['mood'] = Variable<String>(mood.value);
    }
    if (disciplineScore.present) {
      map['discipline_score'] = Variable<int>(disciplineScore.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyReviewsCompanion(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('reviewType: $reviewType, ')
          ..write('reviewDate: $reviewDate, ')
          ..write('marketCondition: $marketCondition, ')
          ..write('wentWell: $wentWell, ')
          ..write('mistakesSummary: $mistakesSummary, ')
          ..write('lessons: $lessons, ')
          ..write('nextFocus: $nextFocus, ')
          ..write('mood: $mood, ')
          ..write('disciplineScore: $disciplineScore, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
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
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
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
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String value;
  final DateTime updatedAt;
  const Setting({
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

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(
      key: Value(key),
      value: Value(value),
      updatedAt: Value(updatedAt),
    );
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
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

  Setting copyWith({String? key, String? value, DateTime? updatedAt}) =>
      Setting(
        key: key ?? this.key,
        value: value ?? this.value,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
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
      (other is Setting &&
          other.key == this.key &&
          other.value == this.value &&
          other.updatedAt == this.updatedAt);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value),
       updatedAt = Value(updatedAt);
  static Insertable<Setting> custom({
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

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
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
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AccountsTable accounts = $AccountsTable(this);
  late final $AccountTransactionsTable accountTransactions =
      $AccountTransactionsTable(this);
  late final $PlaybooksTable playbooks = $PlaybooksTable(this);
  late final $PlaybookExamplesTable playbookExamples = $PlaybookExamplesTable(
    this,
  );
  late final $TradesTable trades = $TradesTable(this);
  late final $TradeExecutionsTable tradeExecutions = $TradeExecutionsTable(
    this,
  );
  late final $AttachmentsTable attachments = $AttachmentsTable(this);
  late final $TagsTable tags = $TagsTable(this);
  late final $TradeTagsTable tradeTags = $TradeTagsTable(this);
  late final $MistakesTable mistakes = $MistakesTable(this);
  late final $TradeMistakesTable tradeMistakes = $TradeMistakesTable(this);
  late final $ChecklistTemplatesTable checklistTemplates =
      $ChecklistTemplatesTable(this);
  late final $ChecklistTemplateItemsTable checklistTemplateItems =
      $ChecklistTemplateItemsTable(this);
  late final $TradeChecklistItemsTable tradeChecklistItems =
      $TradeChecklistItemsTable(this);
  late final $DailyReviewsTable dailyReviews = $DailyReviewsTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    accounts,
    accountTransactions,
    playbooks,
    playbookExamples,
    trades,
    tradeExecutions,
    attachments,
    tags,
    tradeTags,
    mistakes,
    tradeMistakes,
    checklistTemplates,
    checklistTemplateItems,
    tradeChecklistItems,
    dailyReviews,
    settings,
  ];
}

typedef $$AccountsTableCreateCompanionBuilder =
    AccountsCompanion Function({
      required String id,
      required String name,
      Value<String?> broker,
      Value<String> marketType,
      Value<String> currency,
      Value<double> startingBalance,
      Value<double?> dailyLossLimit,
      Value<double?> dailyLossLimitPct,
      Value<int?> maxTradesPerDay,
      Value<double> defaultRiskPct,
      Value<bool> isArchived,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$AccountsTableUpdateCompanionBuilder =
    AccountsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> broker,
      Value<String> marketType,
      Value<String> currency,
      Value<double> startingBalance,
      Value<double?> dailyLossLimit,
      Value<double?> dailyLossLimitPct,
      Value<int?> maxTradesPerDay,
      Value<double> defaultRiskPct,
      Value<bool> isArchived,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

final class $$AccountsTableReferences
    extends BaseReferences<_$AppDatabase, $AccountsTable, Account> {
  $$AccountsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    $AccountTransactionsTable,
    List<AccountTransaction>
  >
  _accountTransactionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.accountTransactions,
        aliasName: 'accounts__id__account_transactions__account_id',
      );

  $$AccountTransactionsTableProcessedTableManager get accountTransactionsRefs {
    final manager = $$AccountTransactionsTableTableManager(
      $_db,
      $_db.accountTransactions,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _accountTransactionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TradesTable, List<Trade>> _tradesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.trades,
    aliasName: 'accounts__id__trades__account_id',
  );

  $$TradesTableProcessedTableManager get tradesRefs {
    final manager = $$TradesTableTableManager(
      $_db,
      $_db.trades,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_tradesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DailyReviewsTable, List<DailyReview>>
  _dailyReviewsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.dailyReviews,
    aliasName: 'accounts__id__daily_reviews__account_id',
  );

  $$DailyReviewsTableProcessedTableManager get dailyReviewsRefs {
    final manager = $$DailyReviewsTableTableManager(
      $_db,
      $_db.dailyReviews,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_dailyReviewsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AccountsTableFilterComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableFilterComposer({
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

  ColumnFilters<String> get broker => $composableBuilder(
    column: $table.broker,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get marketType => $composableBuilder(
    column: $table.marketType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get startingBalance => $composableBuilder(
    column: $table.startingBalance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get dailyLossLimit => $composableBuilder(
    column: $table.dailyLossLimit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get dailyLossLimitPct => $composableBuilder(
    column: $table.dailyLossLimitPct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxTradesPerDay => $composableBuilder(
    column: $table.maxTradesPerDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get defaultRiskPct => $composableBuilder(
    column: $table.defaultRiskPct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> accountTransactionsRefs(
    Expression<bool> Function($$AccountTransactionsTableFilterComposer f) f,
  ) {
    final $$AccountTransactionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.accountTransactions,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountTransactionsTableFilterComposer(
            $db: $db,
            $table: $db.accountTransactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> tradesRefs(
    Expression<bool> Function($$TradesTableFilterComposer f) f,
  ) {
    final $$TradesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trades,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TradesTableFilterComposer(
            $db: $db,
            $table: $db.trades,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> dailyReviewsRefs(
    Expression<bool> Function($$DailyReviewsTableFilterComposer f) f,
  ) {
    final $$DailyReviewsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dailyReviews,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DailyReviewsTableFilterComposer(
            $db: $db,
            $table: $db.dailyReviews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AccountsTableOrderingComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableOrderingComposer({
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

  ColumnOrderings<String> get broker => $composableBuilder(
    column: $table.broker,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get marketType => $composableBuilder(
    column: $table.marketType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get startingBalance => $composableBuilder(
    column: $table.startingBalance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get dailyLossLimit => $composableBuilder(
    column: $table.dailyLossLimit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get dailyLossLimitPct => $composableBuilder(
    column: $table.dailyLossLimitPct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxTradesPerDay => $composableBuilder(
    column: $table.maxTradesPerDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get defaultRiskPct => $composableBuilder(
    column: $table.defaultRiskPct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AccountsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableAnnotationComposer({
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

  GeneratedColumn<String> get broker =>
      $composableBuilder(column: $table.broker, builder: (column) => column);

  GeneratedColumn<String> get marketType => $composableBuilder(
    column: $table.marketType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<double> get startingBalance => $composableBuilder(
    column: $table.startingBalance,
    builder: (column) => column,
  );

  GeneratedColumn<double> get dailyLossLimit => $composableBuilder(
    column: $table.dailyLossLimit,
    builder: (column) => column,
  );

  GeneratedColumn<double> get dailyLossLimitPct => $composableBuilder(
    column: $table.dailyLossLimitPct,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxTradesPerDay => $composableBuilder(
    column: $table.maxTradesPerDay,
    builder: (column) => column,
  );

  GeneratedColumn<double> get defaultRiskPct => $composableBuilder(
    column: $table.defaultRiskPct,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  Expression<T> accountTransactionsRefs<T extends Object>(
    Expression<T> Function($$AccountTransactionsTableAnnotationComposer a) f,
  ) {
    final $$AccountTransactionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.accountTransactions,
          getReferencedColumn: (t) => t.accountId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AccountTransactionsTableAnnotationComposer(
                $db: $db,
                $table: $db.accountTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> tradesRefs<T extends Object>(
    Expression<T> Function($$TradesTableAnnotationComposer a) f,
  ) {
    final $$TradesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trades,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TradesTableAnnotationComposer(
            $db: $db,
            $table: $db.trades,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> dailyReviewsRefs<T extends Object>(
    Expression<T> Function($$DailyReviewsTableAnnotationComposer a) f,
  ) {
    final $$DailyReviewsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dailyReviews,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DailyReviewsTableAnnotationComposer(
            $db: $db,
            $table: $db.dailyReviews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AccountsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AccountsTable,
          Account,
          $$AccountsTableFilterComposer,
          $$AccountsTableOrderingComposer,
          $$AccountsTableAnnotationComposer,
          $$AccountsTableCreateCompanionBuilder,
          $$AccountsTableUpdateCompanionBuilder,
          (Account, $$AccountsTableReferences),
          Account,
          PrefetchHooks Function({
            bool accountTransactionsRefs,
            bool tradesRefs,
            bool dailyReviewsRefs,
          })
        > {
  $$AccountsTableTableManager(_$AppDatabase db, $AccountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> broker = const Value.absent(),
                Value<String> marketType = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<double> startingBalance = const Value.absent(),
                Value<double?> dailyLossLimit = const Value.absent(),
                Value<double?> dailyLossLimitPct = const Value.absent(),
                Value<int?> maxTradesPerDay = const Value.absent(),
                Value<double> defaultRiskPct = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion(
                id: id,
                name: name,
                broker: broker,
                marketType: marketType,
                currency: currency,
                startingBalance: startingBalance,
                dailyLossLimit: dailyLossLimit,
                dailyLossLimitPct: dailyLossLimitPct,
                maxTradesPerDay: maxTradesPerDay,
                defaultRiskPct: defaultRiskPct,
                isArchived: isArchived,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> broker = const Value.absent(),
                Value<String> marketType = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<double> startingBalance = const Value.absent(),
                Value<double?> dailyLossLimit = const Value.absent(),
                Value<double?> dailyLossLimitPct = const Value.absent(),
                Value<int?> maxTradesPerDay = const Value.absent(),
                Value<double> defaultRiskPct = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion.insert(
                id: id,
                name: name,
                broker: broker,
                marketType: marketType,
                currency: currency,
                startingBalance: startingBalance,
                dailyLossLimit: dailyLossLimit,
                dailyLossLimitPct: dailyLossLimitPct,
                maxTradesPerDay: maxTradesPerDay,
                defaultRiskPct: defaultRiskPct,
                isArchived: isArchived,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccountsTable, Account>(table),
                  $$AccountsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                accountTransactionsRefs = false,
                tradesRefs = false,
                dailyReviewsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (accountTransactionsRefs) db.accountTransactions,
                    if (tradesRefs) db.trades,
                    if (dailyReviewsRefs) db.dailyReviews,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (accountTransactionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Account,
                          $AccountsTable,
                          AccountTransaction,
                          $AccountTransactionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$AccountsTableReferences
                              ._accountTransactionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).accountTransactionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'account_id',
                          typedResults: items,
                        ),
                      if (tradesRefs)
                        await $_getPrefetchedDataByColumns<
                          Account,
                          $AccountsTable,
                          Trade,
                          $TradesTable
                        >(
                          currentTable: table,
                          referencedTable: $$AccountsTableReferences
                              ._tradesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).tradesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'account_id',
                          typedResults: items,
                        ),
                      if (dailyReviewsRefs)
                        await $_getPrefetchedDataByColumns<
                          Account,
                          $AccountsTable,
                          DailyReview,
                          $DailyReviewsTable
                        >(
                          currentTable: table,
                          referencedTable: $$AccountsTableReferences
                              ._dailyReviewsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).dailyReviewsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'account_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AccountsTable,
      Account,
      $$AccountsTableFilterComposer,
      $$AccountsTableOrderingComposer,
      $$AccountsTableAnnotationComposer,
      $$AccountsTableCreateCompanionBuilder,
      $$AccountsTableUpdateCompanionBuilder,
      (Account, $$AccountsTableReferences),
      Account,
      PrefetchHooks Function({
        bool accountTransactionsRefs,
        bool tradesRefs,
        bool dailyReviewsRefs,
      })
    >;
typedef $$AccountTransactionsTableCreateCompanionBuilder =
    AccountTransactionsCompanion Function({
      required String id,
      required String accountId,
      required String type,
      required double amount,
      Value<String?> note,
      required DateTime occurredAt,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$AccountTransactionsTableUpdateCompanionBuilder =
    AccountTransactionsCompanion Function({
      Value<String> id,
      Value<String> accountId,
      Value<String> type,
      Value<double> amount,
      Value<String?> note,
      Value<DateTime> occurredAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

final class $$AccountTransactionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $AccountTransactionsTable,
          AccountTransaction
        > {
  $$AccountTransactionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AccountsTable _accountIdTable(_$AppDatabase db) =>
      db.accounts.createAlias('account_transactions__account_id__accounts__id');

  $$AccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<String>('account_id')!;

    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AccountTransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $AccountTransactionsTable> {
  $$AccountTransactionsTableFilterComposer({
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

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$AccountsTableFilterComposer get accountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AccountTransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $AccountTransactionsTable> {
  $$AccountTransactionsTableOrderingComposer({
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

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$AccountsTableOrderingComposer get accountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AccountTransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AccountTransactionsTable> {
  $$AccountTransactionsTableAnnotationComposer({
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

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$AccountsTableAnnotationComposer get accountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AccountTransactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AccountTransactionsTable,
          AccountTransaction,
          $$AccountTransactionsTableFilterComposer,
          $$AccountTransactionsTableOrderingComposer,
          $$AccountTransactionsTableAnnotationComposer,
          $$AccountTransactionsTableCreateCompanionBuilder,
          $$AccountTransactionsTableUpdateCompanionBuilder,
          (AccountTransaction, $$AccountTransactionsTableReferences),
          AccountTransaction,
          PrefetchHooks Function({bool accountId})
        > {
  $$AccountTransactionsTableTableManager(
    _$AppDatabase db,
    $AccountTransactionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountTransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountTransactionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AccountTransactionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> occurredAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountTransactionsCompanion(
                id: id,
                accountId: accountId,
                type: type,
                amount: amount,
                note: note,
                occurredAt: occurredAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String accountId,
                required String type,
                required double amount,
                Value<String?> note = const Value.absent(),
                required DateTime occurredAt,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountTransactionsCompanion.insert(
                id: id,
                accountId: accountId,
                type: type,
                amount: amount,
                note: note,
                occurredAt: occurredAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccountTransactionsTable, AccountTransaction>(
                    table,
                  ),
                  $$AccountTransactionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({accountId = false}) {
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
                    if (accountId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.accountId,
                                referencedTable:
                                    $$AccountTransactionsTableReferences
                                        ._accountIdTable(db),
                                referencedColumn:
                                    $$AccountTransactionsTableReferences
                                        ._accountIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$AccountTransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AccountTransactionsTable,
      AccountTransaction,
      $$AccountTransactionsTableFilterComposer,
      $$AccountTransactionsTableOrderingComposer,
      $$AccountTransactionsTableAnnotationComposer,
      $$AccountTransactionsTableCreateCompanionBuilder,
      $$AccountTransactionsTableUpdateCompanionBuilder,
      (AccountTransaction, $$AccountTransactionsTableReferences),
      AccountTransaction,
      PrefetchHooks Function({bool accountId})
    >;
typedef $$PlaybooksTableCreateCompanionBuilder =
    PlaybooksCompanion Function({
      required String id,
      required String name,
      Value<String?> description,
      Value<String?> entryRules,
      Value<String?> exitRules,
      Value<String?> idealConditions,
      Value<String?> colorHex,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$PlaybooksTableUpdateCompanionBuilder =
    PlaybooksCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> description,
      Value<String?> entryRules,
      Value<String?> exitRules,
      Value<String?> idealConditions,
      Value<String?> colorHex,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

final class $$PlaybooksTableReferences
    extends BaseReferences<_$AppDatabase, $PlaybooksTable, Playbook> {
  $$PlaybooksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PlaybookExamplesTable, List<PlaybookExample>>
  _playbookExamplesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.playbookExamples,
    aliasName: 'playbooks__id__playbook_examples__playbook_id',
  );

  $$PlaybookExamplesTableProcessedTableManager get playbookExamplesRefs {
    final manager = $$PlaybookExamplesTableTableManager(
      $_db,
      $_db.playbookExamples,
    ).filter((f) => f.playbookId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _playbookExamplesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TradesTable, List<Trade>> _tradesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.trades,
    aliasName: 'playbooks__id__trades__playbook_id',
  );

  $$TradesTableProcessedTableManager get tradesRefs {
    final manager = $$TradesTableTableManager(
      $_db,
      $_db.trades,
    ).filter((f) => f.playbookId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_tradesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ChecklistTemplatesTable, List<ChecklistTemplate>>
  _checklistTemplatesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.checklistTemplates,
        aliasName: 'playbooks__id__checklist_templates__playbook_id',
      );

  $$ChecklistTemplatesTableProcessedTableManager get checklistTemplatesRefs {
    final manager = $$ChecklistTemplatesTableTableManager(
      $_db,
      $_db.checklistTemplates,
    ).filter((f) => f.playbookId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _checklistTemplatesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PlaybooksTableFilterComposer
    extends Composer<_$AppDatabase, $PlaybooksTable> {
  $$PlaybooksTableFilterComposer({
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

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entryRules => $composableBuilder(
    column: $table.entryRules,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exitRules => $composableBuilder(
    column: $table.exitRules,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idealConditions => $composableBuilder(
    column: $table.idealConditions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> playbookExamplesRefs(
    Expression<bool> Function($$PlaybookExamplesTableFilterComposer f) f,
  ) {
    final $$PlaybookExamplesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playbookExamples,
      getReferencedColumn: (t) => t.playbookId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaybookExamplesTableFilterComposer(
            $db: $db,
            $table: $db.playbookExamples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> tradesRefs(
    Expression<bool> Function($$TradesTableFilterComposer f) f,
  ) {
    final $$TradesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trades,
      getReferencedColumn: (t) => t.playbookId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TradesTableFilterComposer(
            $db: $db,
            $table: $db.trades,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> checklistTemplatesRefs(
    Expression<bool> Function($$ChecklistTemplatesTableFilterComposer f) f,
  ) {
    final $$ChecklistTemplatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.checklistTemplates,
      getReferencedColumn: (t) => t.playbookId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChecklistTemplatesTableFilterComposer(
            $db: $db,
            $table: $db.checklistTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlaybooksTableOrderingComposer
    extends Composer<_$AppDatabase, $PlaybooksTable> {
  $$PlaybooksTableOrderingComposer({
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

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entryRules => $composableBuilder(
    column: $table.entryRules,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exitRules => $composableBuilder(
    column: $table.exitRules,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idealConditions => $composableBuilder(
    column: $table.idealConditions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlaybooksTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlaybooksTable> {
  $$PlaybooksTableAnnotationComposer({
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

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entryRules => $composableBuilder(
    column: $table.entryRules,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exitRules =>
      $composableBuilder(column: $table.exitRules, builder: (column) => column);

  GeneratedColumn<String> get idealConditions => $composableBuilder(
    column: $table.idealConditions,
    builder: (column) => column,
  );

  GeneratedColumn<String> get colorHex =>
      $composableBuilder(column: $table.colorHex, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  Expression<T> playbookExamplesRefs<T extends Object>(
    Expression<T> Function($$PlaybookExamplesTableAnnotationComposer a) f,
  ) {
    final $$PlaybookExamplesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playbookExamples,
      getReferencedColumn: (t) => t.playbookId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaybookExamplesTableAnnotationComposer(
            $db: $db,
            $table: $db.playbookExamples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> tradesRefs<T extends Object>(
    Expression<T> Function($$TradesTableAnnotationComposer a) f,
  ) {
    final $$TradesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trades,
      getReferencedColumn: (t) => t.playbookId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TradesTableAnnotationComposer(
            $db: $db,
            $table: $db.trades,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> checklistTemplatesRefs<T extends Object>(
    Expression<T> Function($$ChecklistTemplatesTableAnnotationComposer a) f,
  ) {
    final $$ChecklistTemplatesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.checklistTemplates,
          getReferencedColumn: (t) => t.playbookId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ChecklistTemplatesTableAnnotationComposer(
                $db: $db,
                $table: $db.checklistTemplates,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PlaybooksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlaybooksTable,
          Playbook,
          $$PlaybooksTableFilterComposer,
          $$PlaybooksTableOrderingComposer,
          $$PlaybooksTableAnnotationComposer,
          $$PlaybooksTableCreateCompanionBuilder,
          $$PlaybooksTableUpdateCompanionBuilder,
          (Playbook, $$PlaybooksTableReferences),
          Playbook,
          PrefetchHooks Function({
            bool playbookExamplesRefs,
            bool tradesRefs,
            bool checklistTemplatesRefs,
          })
        > {
  $$PlaybooksTableTableManager(_$AppDatabase db, $PlaybooksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlaybooksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlaybooksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlaybooksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> entryRules = const Value.absent(),
                Value<String?> exitRules = const Value.absent(),
                Value<String?> idealConditions = const Value.absent(),
                Value<String?> colorHex = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlaybooksCompanion(
                id: id,
                name: name,
                description: description,
                entryRules: entryRules,
                exitRules: exitRules,
                idealConditions: idealConditions,
                colorHex: colorHex,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> description = const Value.absent(),
                Value<String?> entryRules = const Value.absent(),
                Value<String?> exitRules = const Value.absent(),
                Value<String?> idealConditions = const Value.absent(),
                Value<String?> colorHex = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlaybooksCompanion.insert(
                id: id,
                name: name,
                description: description,
                entryRules: entryRules,
                exitRules: exitRules,
                idealConditions: idealConditions,
                colorHex: colorHex,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlaybooksTable, Playbook>(table),
                  $$PlaybooksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                playbookExamplesRefs = false,
                tradesRefs = false,
                checklistTemplatesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (playbookExamplesRefs) db.playbookExamples,
                    if (tradesRefs) db.trades,
                    if (checklistTemplatesRefs) db.checklistTemplates,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (playbookExamplesRefs)
                        await $_getPrefetchedDataByColumns<
                          Playbook,
                          $PlaybooksTable,
                          PlaybookExample,
                          $PlaybookExamplesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlaybooksTableReferences
                              ._playbookExamplesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlaybooksTableReferences(
                                db,
                                table,
                                p0,
                              ).playbookExamplesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'playbook_id',
                          typedResults: items,
                        ),
                      if (tradesRefs)
                        await $_getPrefetchedDataByColumns<
                          Playbook,
                          $PlaybooksTable,
                          Trade,
                          $TradesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlaybooksTableReferences
                              ._tradesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlaybooksTableReferences(
                                db,
                                table,
                                p0,
                              ).tradesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'playbook_id',
                          typedResults: items,
                        ),
                      if (checklistTemplatesRefs)
                        await $_getPrefetchedDataByColumns<
                          Playbook,
                          $PlaybooksTable,
                          ChecklistTemplate,
                          $ChecklistTemplatesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlaybooksTableReferences
                              ._checklistTemplatesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlaybooksTableReferences(
                                db,
                                table,
                                p0,
                              ).checklistTemplatesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'playbook_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PlaybooksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlaybooksTable,
      Playbook,
      $$PlaybooksTableFilterComposer,
      $$PlaybooksTableOrderingComposer,
      $$PlaybooksTableAnnotationComposer,
      $$PlaybooksTableCreateCompanionBuilder,
      $$PlaybooksTableUpdateCompanionBuilder,
      (Playbook, $$PlaybooksTableReferences),
      Playbook,
      PrefetchHooks Function({
        bool playbookExamplesRefs,
        bool tradesRefs,
        bool checklistTemplatesRefs,
      })
    >;
typedef $$PlaybookExamplesTableCreateCompanionBuilder =
    PlaybookExamplesCompanion Function({
      required String id,
      required String playbookId,
      required String filePath,
      Value<String?> caption,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$PlaybookExamplesTableUpdateCompanionBuilder =
    PlaybookExamplesCompanion Function({
      Value<String> id,
      Value<String> playbookId,
      Value<String> filePath,
      Value<String?> caption,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

final class $$PlaybookExamplesTableReferences
    extends
        BaseReferences<_$AppDatabase, $PlaybookExamplesTable, PlaybookExample> {
  $$PlaybookExamplesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PlaybooksTable _playbookIdTable(_$AppDatabase db) =>
      db.playbooks.createAlias('playbook_examples__playbook_id__playbooks__id');

  $$PlaybooksTableProcessedTableManager get playbookId {
    final $_column = $_itemColumn<String>('playbook_id')!;

    final manager = $$PlaybooksTableTableManager(
      $_db,
      $_db.playbooks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_playbookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlaybookExamplesTableFilterComposer
    extends Composer<_$AppDatabase, $PlaybookExamplesTable> {
  $$PlaybookExamplesTableFilterComposer({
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

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get caption => $composableBuilder(
    column: $table.caption,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PlaybooksTableFilterComposer get playbookId {
    final $$PlaybooksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playbookId,
      referencedTable: $db.playbooks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaybooksTableFilterComposer(
            $db: $db,
            $table: $db.playbooks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaybookExamplesTableOrderingComposer
    extends Composer<_$AppDatabase, $PlaybookExamplesTable> {
  $$PlaybookExamplesTableOrderingComposer({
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

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get caption => $composableBuilder(
    column: $table.caption,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlaybooksTableOrderingComposer get playbookId {
    final $$PlaybooksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playbookId,
      referencedTable: $db.playbooks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaybooksTableOrderingComposer(
            $db: $db,
            $table: $db.playbooks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaybookExamplesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlaybookExamplesTable> {
  $$PlaybookExamplesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get caption =>
      $composableBuilder(column: $table.caption, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$PlaybooksTableAnnotationComposer get playbookId {
    final $$PlaybooksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playbookId,
      referencedTable: $db.playbooks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaybooksTableAnnotationComposer(
            $db: $db,
            $table: $db.playbooks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaybookExamplesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlaybookExamplesTable,
          PlaybookExample,
          $$PlaybookExamplesTableFilterComposer,
          $$PlaybookExamplesTableOrderingComposer,
          $$PlaybookExamplesTableAnnotationComposer,
          $$PlaybookExamplesTableCreateCompanionBuilder,
          $$PlaybookExamplesTableUpdateCompanionBuilder,
          (PlaybookExample, $$PlaybookExamplesTableReferences),
          PlaybookExample,
          PrefetchHooks Function({bool playbookId})
        > {
  $$PlaybookExamplesTableTableManager(
    _$AppDatabase db,
    $PlaybookExamplesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlaybookExamplesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlaybookExamplesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlaybookExamplesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> playbookId = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<String?> caption = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlaybookExamplesCompanion(
                id: id,
                playbookId: playbookId,
                filePath: filePath,
                caption: caption,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String playbookId,
                required String filePath,
                Value<String?> caption = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlaybookExamplesCompanion.insert(
                id: id,
                playbookId: playbookId,
                filePath: filePath,
                caption: caption,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlaybookExamplesTable, PlaybookExample>(table),
                  $$PlaybookExamplesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({playbookId = false}) {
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
                    if (playbookId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.playbookId,
                                referencedTable:
                                    $$PlaybookExamplesTableReferences
                                        ._playbookIdTable(db),
                                referencedColumn:
                                    $$PlaybookExamplesTableReferences
                                        ._playbookIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$PlaybookExamplesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlaybookExamplesTable,
      PlaybookExample,
      $$PlaybookExamplesTableFilterComposer,
      $$PlaybookExamplesTableOrderingComposer,
      $$PlaybookExamplesTableAnnotationComposer,
      $$PlaybookExamplesTableCreateCompanionBuilder,
      $$PlaybookExamplesTableUpdateCompanionBuilder,
      (PlaybookExample, $$PlaybookExamplesTableReferences),
      PlaybookExample,
      PrefetchHooks Function({bool playbookId})
    >;
typedef $$TradesTableCreateCompanionBuilder =
    TradesCompanion Function({
      required String id,
      required String accountId,
      Value<String?> playbookId,
      required String symbol,
      required String market,
      Value<double> quoteRate,
      Value<int> revision,
      Value<String?> sector,
      required String direction,
      Value<String> status,
      required double entryPrice,
      Value<double?> exitPrice,
      required double quantity,
      Value<double?> lotSize,
      Value<double?> stopLoss,
      Value<double?> takeProfit,
      required DateTime entryAt,
      Value<DateTime?> exitAt,
      Value<double> brokerage,
      Value<double> stt,
      Value<double> gst,
      Value<double> otherCharges,
      Value<double> slippage,
      Value<double> grossPnl,
      Value<double> netPnl,
      Value<double?> rMultiple,
      Value<String?> preMood,
      Value<String?> postMood,
      Value<int?> disciplineScore,
      Value<String?> rationale,
      Value<String?> notes,
      Value<String?> externalRef,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$TradesTableUpdateCompanionBuilder =
    TradesCompanion Function({
      Value<String> id,
      Value<String> accountId,
      Value<String?> playbookId,
      Value<String> symbol,
      Value<String> market,
      Value<double> quoteRate,
      Value<int> revision,
      Value<String?> sector,
      Value<String> direction,
      Value<String> status,
      Value<double> entryPrice,
      Value<double?> exitPrice,
      Value<double> quantity,
      Value<double?> lotSize,
      Value<double?> stopLoss,
      Value<double?> takeProfit,
      Value<DateTime> entryAt,
      Value<DateTime?> exitAt,
      Value<double> brokerage,
      Value<double> stt,
      Value<double> gst,
      Value<double> otherCharges,
      Value<double> slippage,
      Value<double> grossPnl,
      Value<double> netPnl,
      Value<double?> rMultiple,
      Value<String?> preMood,
      Value<String?> postMood,
      Value<int?> disciplineScore,
      Value<String?> rationale,
      Value<String?> notes,
      Value<String?> externalRef,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

final class $$TradesTableReferences
    extends BaseReferences<_$AppDatabase, $TradesTable, Trade> {
  $$TradesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AccountsTable _accountIdTable(_$AppDatabase db) =>
      db.accounts.createAlias('trades__account_id__accounts__id');

  $$AccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<String>('account_id')!;

    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PlaybooksTable _playbookIdTable(_$AppDatabase db) =>
      db.playbooks.createAlias('trades__playbook_id__playbooks__id');

  $$PlaybooksTableProcessedTableManager? get playbookId {
    final $_column = $_itemColumn<String>('playbook_id');
    if ($_column == null) return null;
    final manager = $$PlaybooksTableTableManager(
      $_db,
      $_db.playbooks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_playbookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$TradeExecutionsTable, List<TradeExecution>>
  _tradeExecutionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.tradeExecutions,
    aliasName: 'trades__id__trade_executions__trade_id',
  );

  $$TradeExecutionsTableProcessedTableManager get tradeExecutionsRefs {
    final manager = $$TradeExecutionsTableTableManager(
      $_db,
      $_db.tradeExecutions,
    ).filter((f) => f.tradeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _tradeExecutionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AttachmentsTable, List<Attachment>>
  _attachmentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.attachments,
    aliasName: 'trades__id__attachments__trade_id',
  );

  $$AttachmentsTableProcessedTableManager get attachmentsRefs {
    final manager = $$AttachmentsTableTableManager(
      $_db,
      $_db.attachments,
    ).filter((f) => f.tradeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_attachmentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TradeTagsTable, List<TradeTag>>
  _tradeTagsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.tradeTags,
    aliasName: 'trades__id__trade_tags__trade_id',
  );

  $$TradeTagsTableProcessedTableManager get tradeTagsRefs {
    final manager = $$TradeTagsTableTableManager(
      $_db,
      $_db.tradeTags,
    ).filter((f) => f.tradeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_tradeTagsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TradeMistakesTable, List<TradeMistake>>
  _tradeMistakesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.tradeMistakes,
    aliasName: 'trades__id__trade_mistakes__trade_id',
  );

  $$TradeMistakesTableProcessedTableManager get tradeMistakesRefs {
    final manager = $$TradeMistakesTableTableManager(
      $_db,
      $_db.tradeMistakes,
    ).filter((f) => f.tradeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_tradeMistakesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $TradeChecklistItemsTable,
    List<TradeChecklistItem>
  >
  _tradeChecklistItemsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.tradeChecklistItems,
        aliasName: 'trades__id__trade_checklist_items__trade_id',
      );

  $$TradeChecklistItemsTableProcessedTableManager get tradeChecklistItemsRefs {
    final manager = $$TradeChecklistItemsTableTableManager(
      $_db,
      $_db.tradeChecklistItems,
    ).filter((f) => f.tradeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _tradeChecklistItemsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TradesTableFilterComposer
    extends Composer<_$AppDatabase, $TradesTable> {
  $$TradesTableFilterComposer({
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

  ColumnFilters<String> get symbol => $composableBuilder(
    column: $table.symbol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get market => $composableBuilder(
    column: $table.market,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quoteRate => $composableBuilder(
    column: $table.quoteRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sector => $composableBuilder(
    column: $table.sector,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get entryPrice => $composableBuilder(
    column: $table.entryPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get exitPrice => $composableBuilder(
    column: $table.exitPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lotSize => $composableBuilder(
    column: $table.lotSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stopLoss => $composableBuilder(
    column: $table.stopLoss,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get takeProfit => $composableBuilder(
    column: $table.takeProfit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get entryAt => $composableBuilder(
    column: $table.entryAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get exitAt => $composableBuilder(
    column: $table.exitAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get brokerage => $composableBuilder(
    column: $table.brokerage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stt => $composableBuilder(
    column: $table.stt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get gst => $composableBuilder(
    column: $table.gst,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get otherCharges => $composableBuilder(
    column: $table.otherCharges,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get slippage => $composableBuilder(
    column: $table.slippage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get grossPnl => $composableBuilder(
    column: $table.grossPnl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get netPnl => $composableBuilder(
    column: $table.netPnl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rMultiple => $composableBuilder(
    column: $table.rMultiple,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preMood => $composableBuilder(
    column: $table.preMood,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get postMood => $composableBuilder(
    column: $table.postMood,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get disciplineScore => $composableBuilder(
    column: $table.disciplineScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rationale => $composableBuilder(
    column: $table.rationale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get externalRef => $composableBuilder(
    column: $table.externalRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$AccountsTableFilterComposer get accountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlaybooksTableFilterComposer get playbookId {
    final $$PlaybooksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playbookId,
      referencedTable: $db.playbooks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaybooksTableFilterComposer(
            $db: $db,
            $table: $db.playbooks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> tradeExecutionsRefs(
    Expression<bool> Function($$TradeExecutionsTableFilterComposer f) f,
  ) {
    final $$TradeExecutionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tradeExecutions,
      getReferencedColumn: (t) => t.tradeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TradeExecutionsTableFilterComposer(
            $db: $db,
            $table: $db.tradeExecutions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> attachmentsRefs(
    Expression<bool> Function($$AttachmentsTableFilterComposer f) f,
  ) {
    final $$AttachmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.tradeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableFilterComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> tradeTagsRefs(
    Expression<bool> Function($$TradeTagsTableFilterComposer f) f,
  ) {
    final $$TradeTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tradeTags,
      getReferencedColumn: (t) => t.tradeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TradeTagsTableFilterComposer(
            $db: $db,
            $table: $db.tradeTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> tradeMistakesRefs(
    Expression<bool> Function($$TradeMistakesTableFilterComposer f) f,
  ) {
    final $$TradeMistakesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tradeMistakes,
      getReferencedColumn: (t) => t.tradeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TradeMistakesTableFilterComposer(
            $db: $db,
            $table: $db.tradeMistakes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> tradeChecklistItemsRefs(
    Expression<bool> Function($$TradeChecklistItemsTableFilterComposer f) f,
  ) {
    final $$TradeChecklistItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tradeChecklistItems,
      getReferencedColumn: (t) => t.tradeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TradeChecklistItemsTableFilterComposer(
            $db: $db,
            $table: $db.tradeChecklistItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TradesTableOrderingComposer
    extends Composer<_$AppDatabase, $TradesTable> {
  $$TradesTableOrderingComposer({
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

  ColumnOrderings<String> get symbol => $composableBuilder(
    column: $table.symbol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get market => $composableBuilder(
    column: $table.market,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quoteRate => $composableBuilder(
    column: $table.quoteRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sector => $composableBuilder(
    column: $table.sector,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get entryPrice => $composableBuilder(
    column: $table.entryPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get exitPrice => $composableBuilder(
    column: $table.exitPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lotSize => $composableBuilder(
    column: $table.lotSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stopLoss => $composableBuilder(
    column: $table.stopLoss,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get takeProfit => $composableBuilder(
    column: $table.takeProfit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get entryAt => $composableBuilder(
    column: $table.entryAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get exitAt => $composableBuilder(
    column: $table.exitAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get brokerage => $composableBuilder(
    column: $table.brokerage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stt => $composableBuilder(
    column: $table.stt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get gst => $composableBuilder(
    column: $table.gst,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get otherCharges => $composableBuilder(
    column: $table.otherCharges,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get slippage => $composableBuilder(
    column: $table.slippage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get grossPnl => $composableBuilder(
    column: $table.grossPnl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get netPnl => $composableBuilder(
    column: $table.netPnl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rMultiple => $composableBuilder(
    column: $table.rMultiple,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preMood => $composableBuilder(
    column: $table.preMood,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get postMood => $composableBuilder(
    column: $table.postMood,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get disciplineScore => $composableBuilder(
    column: $table.disciplineScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rationale => $composableBuilder(
    column: $table.rationale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get externalRef => $composableBuilder(
    column: $table.externalRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$AccountsTableOrderingComposer get accountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlaybooksTableOrderingComposer get playbookId {
    final $$PlaybooksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playbookId,
      referencedTable: $db.playbooks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaybooksTableOrderingComposer(
            $db: $db,
            $table: $db.playbooks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TradesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TradesTable> {
  $$TradesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get symbol =>
      $composableBuilder(column: $table.symbol, builder: (column) => column);

  GeneratedColumn<String> get market =>
      $composableBuilder(column: $table.market, builder: (column) => column);

  GeneratedColumn<double> get quoteRate =>
      $composableBuilder(column: $table.quoteRate, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get sector =>
      $composableBuilder(column: $table.sector, builder: (column) => column);

  GeneratedColumn<String> get direction =>
      $composableBuilder(column: $table.direction, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get entryPrice => $composableBuilder(
    column: $table.entryPrice,
    builder: (column) => column,
  );

  GeneratedColumn<double> get exitPrice =>
      $composableBuilder(column: $table.exitPrice, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<double> get lotSize =>
      $composableBuilder(column: $table.lotSize, builder: (column) => column);

  GeneratedColumn<double> get stopLoss =>
      $composableBuilder(column: $table.stopLoss, builder: (column) => column);

  GeneratedColumn<double> get takeProfit => $composableBuilder(
    column: $table.takeProfit,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get entryAt =>
      $composableBuilder(column: $table.entryAt, builder: (column) => column);

  GeneratedColumn<DateTime> get exitAt =>
      $composableBuilder(column: $table.exitAt, builder: (column) => column);

  GeneratedColumn<double> get brokerage =>
      $composableBuilder(column: $table.brokerage, builder: (column) => column);

  GeneratedColumn<double> get stt =>
      $composableBuilder(column: $table.stt, builder: (column) => column);

  GeneratedColumn<double> get gst =>
      $composableBuilder(column: $table.gst, builder: (column) => column);

  GeneratedColumn<double> get otherCharges => $composableBuilder(
    column: $table.otherCharges,
    builder: (column) => column,
  );

  GeneratedColumn<double> get slippage =>
      $composableBuilder(column: $table.slippage, builder: (column) => column);

  GeneratedColumn<double> get grossPnl =>
      $composableBuilder(column: $table.grossPnl, builder: (column) => column);

  GeneratedColumn<double> get netPnl =>
      $composableBuilder(column: $table.netPnl, builder: (column) => column);

  GeneratedColumn<double> get rMultiple =>
      $composableBuilder(column: $table.rMultiple, builder: (column) => column);

  GeneratedColumn<String> get preMood =>
      $composableBuilder(column: $table.preMood, builder: (column) => column);

  GeneratedColumn<String> get postMood =>
      $composableBuilder(column: $table.postMood, builder: (column) => column);

  GeneratedColumn<int> get disciplineScore => $composableBuilder(
    column: $table.disciplineScore,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rationale =>
      $composableBuilder(column: $table.rationale, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get externalRef => $composableBuilder(
    column: $table.externalRef,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$AccountsTableAnnotationComposer get accountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlaybooksTableAnnotationComposer get playbookId {
    final $$PlaybooksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playbookId,
      referencedTable: $db.playbooks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaybooksTableAnnotationComposer(
            $db: $db,
            $table: $db.playbooks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> tradeExecutionsRefs<T extends Object>(
    Expression<T> Function($$TradeExecutionsTableAnnotationComposer a) f,
  ) {
    final $$TradeExecutionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tradeExecutions,
      getReferencedColumn: (t) => t.tradeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TradeExecutionsTableAnnotationComposer(
            $db: $db,
            $table: $db.tradeExecutions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> attachmentsRefs<T extends Object>(
    Expression<T> Function($$AttachmentsTableAnnotationComposer a) f,
  ) {
    final $$AttachmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.tradeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> tradeTagsRefs<T extends Object>(
    Expression<T> Function($$TradeTagsTableAnnotationComposer a) f,
  ) {
    final $$TradeTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tradeTags,
      getReferencedColumn: (t) => t.tradeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TradeTagsTableAnnotationComposer(
            $db: $db,
            $table: $db.tradeTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> tradeMistakesRefs<T extends Object>(
    Expression<T> Function($$TradeMistakesTableAnnotationComposer a) f,
  ) {
    final $$TradeMistakesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tradeMistakes,
      getReferencedColumn: (t) => t.tradeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TradeMistakesTableAnnotationComposer(
            $db: $db,
            $table: $db.tradeMistakes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> tradeChecklistItemsRefs<T extends Object>(
    Expression<T> Function($$TradeChecklistItemsTableAnnotationComposer a) f,
  ) {
    final $$TradeChecklistItemsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.tradeChecklistItems,
          getReferencedColumn: (t) => t.tradeId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TradeChecklistItemsTableAnnotationComposer(
                $db: $db,
                $table: $db.tradeChecklistItems,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$TradesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TradesTable,
          Trade,
          $$TradesTableFilterComposer,
          $$TradesTableOrderingComposer,
          $$TradesTableAnnotationComposer,
          $$TradesTableCreateCompanionBuilder,
          $$TradesTableUpdateCompanionBuilder,
          (Trade, $$TradesTableReferences),
          Trade,
          PrefetchHooks Function({
            bool accountId,
            bool playbookId,
            bool tradeExecutionsRefs,
            bool attachmentsRefs,
            bool tradeTagsRefs,
            bool tradeMistakesRefs,
            bool tradeChecklistItemsRefs,
          })
        > {
  $$TradesTableTableManager(_$AppDatabase db, $TradesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TradesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TradesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TradesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<String?> playbookId = const Value.absent(),
                Value<String> symbol = const Value.absent(),
                Value<String> market = const Value.absent(),
                Value<double> quoteRate = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String?> sector = const Value.absent(),
                Value<String> direction = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<double> entryPrice = const Value.absent(),
                Value<double?> exitPrice = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<double?> lotSize = const Value.absent(),
                Value<double?> stopLoss = const Value.absent(),
                Value<double?> takeProfit = const Value.absent(),
                Value<DateTime> entryAt = const Value.absent(),
                Value<DateTime?> exitAt = const Value.absent(),
                Value<double> brokerage = const Value.absent(),
                Value<double> stt = const Value.absent(),
                Value<double> gst = const Value.absent(),
                Value<double> otherCharges = const Value.absent(),
                Value<double> slippage = const Value.absent(),
                Value<double> grossPnl = const Value.absent(),
                Value<double> netPnl = const Value.absent(),
                Value<double?> rMultiple = const Value.absent(),
                Value<String?> preMood = const Value.absent(),
                Value<String?> postMood = const Value.absent(),
                Value<int?> disciplineScore = const Value.absent(),
                Value<String?> rationale = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> externalRef = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TradesCompanion(
                id: id,
                accountId: accountId,
                playbookId: playbookId,
                symbol: symbol,
                market: market,
                quoteRate: quoteRate,
                revision: revision,
                sector: sector,
                direction: direction,
                status: status,
                entryPrice: entryPrice,
                exitPrice: exitPrice,
                quantity: quantity,
                lotSize: lotSize,
                stopLoss: stopLoss,
                takeProfit: takeProfit,
                entryAt: entryAt,
                exitAt: exitAt,
                brokerage: brokerage,
                stt: stt,
                gst: gst,
                otherCharges: otherCharges,
                slippage: slippage,
                grossPnl: grossPnl,
                netPnl: netPnl,
                rMultiple: rMultiple,
                preMood: preMood,
                postMood: postMood,
                disciplineScore: disciplineScore,
                rationale: rationale,
                notes: notes,
                externalRef: externalRef,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String accountId,
                Value<String?> playbookId = const Value.absent(),
                required String symbol,
                required String market,
                Value<double> quoteRate = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String?> sector = const Value.absent(),
                required String direction,
                Value<String> status = const Value.absent(),
                required double entryPrice,
                Value<double?> exitPrice = const Value.absent(),
                required double quantity,
                Value<double?> lotSize = const Value.absent(),
                Value<double?> stopLoss = const Value.absent(),
                Value<double?> takeProfit = const Value.absent(),
                required DateTime entryAt,
                Value<DateTime?> exitAt = const Value.absent(),
                Value<double> brokerage = const Value.absent(),
                Value<double> stt = const Value.absent(),
                Value<double> gst = const Value.absent(),
                Value<double> otherCharges = const Value.absent(),
                Value<double> slippage = const Value.absent(),
                Value<double> grossPnl = const Value.absent(),
                Value<double> netPnl = const Value.absent(),
                Value<double?> rMultiple = const Value.absent(),
                Value<String?> preMood = const Value.absent(),
                Value<String?> postMood = const Value.absent(),
                Value<int?> disciplineScore = const Value.absent(),
                Value<String?> rationale = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> externalRef = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TradesCompanion.insert(
                id: id,
                accountId: accountId,
                playbookId: playbookId,
                symbol: symbol,
                market: market,
                quoteRate: quoteRate,
                revision: revision,
                sector: sector,
                direction: direction,
                status: status,
                entryPrice: entryPrice,
                exitPrice: exitPrice,
                quantity: quantity,
                lotSize: lotSize,
                stopLoss: stopLoss,
                takeProfit: takeProfit,
                entryAt: entryAt,
                exitAt: exitAt,
                brokerage: brokerage,
                stt: stt,
                gst: gst,
                otherCharges: otherCharges,
                slippage: slippage,
                grossPnl: grossPnl,
                netPnl: netPnl,
                rMultiple: rMultiple,
                preMood: preMood,
                postMood: postMood,
                disciplineScore: disciplineScore,
                rationale: rationale,
                notes: notes,
                externalRef: externalRef,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TradesTable, Trade>(table),
                  $$TradesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                accountId = false,
                playbookId = false,
                tradeExecutionsRefs = false,
                attachmentsRefs = false,
                tradeTagsRefs = false,
                tradeMistakesRefs = false,
                tradeChecklistItemsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (tradeExecutionsRefs) db.tradeExecutions,
                    if (attachmentsRefs) db.attachments,
                    if (tradeTagsRefs) db.tradeTags,
                    if (tradeMistakesRefs) db.tradeMistakes,
                    if (tradeChecklistItemsRefs) db.tradeChecklistItems,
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
                        if (accountId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.accountId,
                                    referencedTable: $$TradesTableReferences
                                        ._accountIdTable(db),
                                    referencedColumn: $$TradesTableReferences
                                        ._accountIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (playbookId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.playbookId,
                                    referencedTable: $$TradesTableReferences
                                        ._playbookIdTable(db),
                                    referencedColumn: $$TradesTableReferences
                                        ._playbookIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (tradeExecutionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Trade,
                          $TradesTable,
                          TradeExecution,
                          $TradeExecutionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TradesTableReferences
                              ._tradeExecutionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TradesTableReferences(
                                db,
                                table,
                                p0,
                              ).tradeExecutionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'trade_id',
                          typedResults: items,
                        ),
                      if (attachmentsRefs)
                        await $_getPrefetchedDataByColumns<
                          Trade,
                          $TradesTable,
                          Attachment,
                          $AttachmentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TradesTableReferences
                              ._attachmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TradesTableReferences(
                                db,
                                table,
                                p0,
                              ).attachmentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'trade_id',
                          typedResults: items,
                        ),
                      if (tradeTagsRefs)
                        await $_getPrefetchedDataByColumns<
                          Trade,
                          $TradesTable,
                          TradeTag,
                          $TradeTagsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TradesTableReferences
                              ._tradeTagsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TradesTableReferences(
                                db,
                                table,
                                p0,
                              ).tradeTagsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'trade_id',
                          typedResults: items,
                        ),
                      if (tradeMistakesRefs)
                        await $_getPrefetchedDataByColumns<
                          Trade,
                          $TradesTable,
                          TradeMistake,
                          $TradeMistakesTable
                        >(
                          currentTable: table,
                          referencedTable: $$TradesTableReferences
                              ._tradeMistakesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TradesTableReferences(
                                db,
                                table,
                                p0,
                              ).tradeMistakesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'trade_id',
                          typedResults: items,
                        ),
                      if (tradeChecklistItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          Trade,
                          $TradesTable,
                          TradeChecklistItem,
                          $TradeChecklistItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TradesTableReferences
                              ._tradeChecklistItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TradesTableReferences(
                                db,
                                table,
                                p0,
                              ).tradeChecklistItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'trade_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TradesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TradesTable,
      Trade,
      $$TradesTableFilterComposer,
      $$TradesTableOrderingComposer,
      $$TradesTableAnnotationComposer,
      $$TradesTableCreateCompanionBuilder,
      $$TradesTableUpdateCompanionBuilder,
      (Trade, $$TradesTableReferences),
      Trade,
      PrefetchHooks Function({
        bool accountId,
        bool playbookId,
        bool tradeExecutionsRefs,
        bool attachmentsRefs,
        bool tradeTagsRefs,
        bool tradeMistakesRefs,
        bool tradeChecklistItemsRefs,
      })
    >;
typedef $$TradeExecutionsTableCreateCompanionBuilder =
    TradeExecutionsCompanion Function({
      required String id,
      required String tradeId,
      required String legType,
      required double price,
      required double quantity,
      Value<double> charges,
      required DateTime executedAt,
      Value<String?> note,
      Value<String?> externalFillId,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$TradeExecutionsTableUpdateCompanionBuilder =
    TradeExecutionsCompanion Function({
      Value<String> id,
      Value<String> tradeId,
      Value<String> legType,
      Value<double> price,
      Value<double> quantity,
      Value<double> charges,
      Value<DateTime> executedAt,
      Value<String?> note,
      Value<String?> externalFillId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

final class $$TradeExecutionsTableReferences
    extends
        BaseReferences<_$AppDatabase, $TradeExecutionsTable, TradeExecution> {
  $$TradeExecutionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TradesTable _tradeIdTable(_$AppDatabase db) =>
      db.trades.createAlias('trade_executions__trade_id__trades__id');

  $$TradesTableProcessedTableManager get tradeId {
    final $_column = $_itemColumn<String>('trade_id')!;

    final manager = $$TradesTableTableManager(
      $_db,
      $_db.trades,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tradeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TradeExecutionsTableFilterComposer
    extends Composer<_$AppDatabase, $TradeExecutionsTable> {
  $$TradeExecutionsTableFilterComposer({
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

  ColumnFilters<String> get legType => $composableBuilder(
    column: $table.legType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get charges => $composableBuilder(
    column: $table.charges,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get executedAt => $composableBuilder(
    column: $table.executedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get externalFillId => $composableBuilder(
    column: $table.externalFillId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$TradesTableFilterComposer get tradeId {
    final $$TradesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tradeId,
      referencedTable: $db.trades,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TradesTableFilterComposer(
            $db: $db,
            $table: $db.trades,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TradeExecutionsTableOrderingComposer
    extends Composer<_$AppDatabase, $TradeExecutionsTable> {
  $$TradeExecutionsTableOrderingComposer({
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

  ColumnOrderings<String> get legType => $composableBuilder(
    column: $table.legType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get charges => $composableBuilder(
    column: $table.charges,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get executedAt => $composableBuilder(
    column: $table.executedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get externalFillId => $composableBuilder(
    column: $table.externalFillId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$TradesTableOrderingComposer get tradeId {
    final $$TradesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tradeId,
      referencedTable: $db.trades,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TradesTableOrderingComposer(
            $db: $db,
            $table: $db.trades,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TradeExecutionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TradeExecutionsTable> {
  $$TradeExecutionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get legType =>
      $composableBuilder(column: $table.legType, builder: (column) => column);

  GeneratedColumn<double> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<double> get charges =>
      $composableBuilder(column: $table.charges, builder: (column) => column);

  GeneratedColumn<DateTime> get executedAt => $composableBuilder(
    column: $table.executedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get externalFillId => $composableBuilder(
    column: $table.externalFillId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$TradesTableAnnotationComposer get tradeId {
    final $$TradesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tradeId,
      referencedTable: $db.trades,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TradesTableAnnotationComposer(
            $db: $db,
            $table: $db.trades,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TradeExecutionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TradeExecutionsTable,
          TradeExecution,
          $$TradeExecutionsTableFilterComposer,
          $$TradeExecutionsTableOrderingComposer,
          $$TradeExecutionsTableAnnotationComposer,
          $$TradeExecutionsTableCreateCompanionBuilder,
          $$TradeExecutionsTableUpdateCompanionBuilder,
          (TradeExecution, $$TradeExecutionsTableReferences),
          TradeExecution,
          PrefetchHooks Function({bool tradeId})
        > {
  $$TradeExecutionsTableTableManager(
    _$AppDatabase db,
    $TradeExecutionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TradeExecutionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TradeExecutionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TradeExecutionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> tradeId = const Value.absent(),
                Value<String> legType = const Value.absent(),
                Value<double> price = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<double> charges = const Value.absent(),
                Value<DateTime> executedAt = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> externalFillId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TradeExecutionsCompanion(
                id: id,
                tradeId: tradeId,
                legType: legType,
                price: price,
                quantity: quantity,
                charges: charges,
                executedAt: executedAt,
                note: note,
                externalFillId: externalFillId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String tradeId,
                required String legType,
                required double price,
                required double quantity,
                Value<double> charges = const Value.absent(),
                required DateTime executedAt,
                Value<String?> note = const Value.absent(),
                Value<String?> externalFillId = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TradeExecutionsCompanion.insert(
                id: id,
                tradeId: tradeId,
                legType: legType,
                price: price,
                quantity: quantity,
                charges: charges,
                executedAt: executedAt,
                note: note,
                externalFillId: externalFillId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TradeExecutionsTable, TradeExecution>(table),
                  $$TradeExecutionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({tradeId = false}) {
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
                    if (tradeId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.tradeId,
                                referencedTable:
                                    $$TradeExecutionsTableReferences
                                        ._tradeIdTable(db),
                                referencedColumn:
                                    $$TradeExecutionsTableReferences
                                        ._tradeIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$TradeExecutionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TradeExecutionsTable,
      TradeExecution,
      $$TradeExecutionsTableFilterComposer,
      $$TradeExecutionsTableOrderingComposer,
      $$TradeExecutionsTableAnnotationComposer,
      $$TradeExecutionsTableCreateCompanionBuilder,
      $$TradeExecutionsTableUpdateCompanionBuilder,
      (TradeExecution, $$TradeExecutionsTableReferences),
      TradeExecution,
      PrefetchHooks Function({bool tradeId})
    >;
typedef $$AttachmentsTableCreateCompanionBuilder =
    AttachmentsCompanion Function({
      required String id,
      required String tradeId,
      Value<String> kind,
      required String filePath,
      Value<String?> caption,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$AttachmentsTableUpdateCompanionBuilder =
    AttachmentsCompanion Function({
      Value<String> id,
      Value<String> tradeId,
      Value<String> kind,
      Value<String> filePath,
      Value<String?> caption,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

final class $$AttachmentsTableReferences
    extends BaseReferences<_$AppDatabase, $AttachmentsTable, Attachment> {
  $$AttachmentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TradesTable _tradeIdTable(_$AppDatabase db) =>
      db.trades.createAlias('attachments__trade_id__trades__id');

  $$TradesTableProcessedTableManager get tradeId {
    final $_column = $_itemColumn<String>('trade_id')!;

    final manager = $$TradesTableTableManager(
      $_db,
      $_db.trades,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tradeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AttachmentsTableFilterComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableFilterComposer({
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

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get caption => $composableBuilder(
    column: $table.caption,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$TradesTableFilterComposer get tradeId {
    final $$TradesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tradeId,
      referencedTable: $db.trades,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TradesTableFilterComposer(
            $db: $db,
            $table: $db.trades,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get caption => $composableBuilder(
    column: $table.caption,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$TradesTableOrderingComposer get tradeId {
    final $$TradesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tradeId,
      referencedTable: $db.trades,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TradesTableOrderingComposer(
            $db: $db,
            $table: $db.trades,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get caption =>
      $composableBuilder(column: $table.caption, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$TradesTableAnnotationComposer get tradeId {
    final $$TradesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tradeId,
      referencedTable: $db.trades,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TradesTableAnnotationComposer(
            $db: $db,
            $table: $db.trades,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttachmentsTable,
          Attachment,
          $$AttachmentsTableFilterComposer,
          $$AttachmentsTableOrderingComposer,
          $$AttachmentsTableAnnotationComposer,
          $$AttachmentsTableCreateCompanionBuilder,
          $$AttachmentsTableUpdateCompanionBuilder,
          (Attachment, $$AttachmentsTableReferences),
          Attachment,
          PrefetchHooks Function({bool tradeId})
        > {
  $$AttachmentsTableTableManager(_$AppDatabase db, $AttachmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttachmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttachmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttachmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> tradeId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<String?> caption = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttachmentsCompanion(
                id: id,
                tradeId: tradeId,
                kind: kind,
                filePath: filePath,
                caption: caption,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String tradeId,
                Value<String> kind = const Value.absent(),
                required String filePath,
                Value<String?> caption = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttachmentsCompanion.insert(
                id: id,
                tradeId: tradeId,
                kind: kind,
                filePath: filePath,
                caption: caption,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AttachmentsTable, Attachment>(table),
                  $$AttachmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({tradeId = false}) {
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
                    if (tradeId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.tradeId,
                                referencedTable: $$AttachmentsTableReferences
                                    ._tradeIdTable(db),
                                referencedColumn: $$AttachmentsTableReferences
                                    ._tradeIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$AttachmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttachmentsTable,
      Attachment,
      $$AttachmentsTableFilterComposer,
      $$AttachmentsTableOrderingComposer,
      $$AttachmentsTableAnnotationComposer,
      $$AttachmentsTableCreateCompanionBuilder,
      $$AttachmentsTableUpdateCompanionBuilder,
      (Attachment, $$AttachmentsTableReferences),
      Attachment,
      PrefetchHooks Function({bool tradeId})
    >;
typedef $$TagsTableCreateCompanionBuilder =
    TagsCompanion Function({
      required String id,
      required String name,
      Value<String?> colorHex,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$TagsTableUpdateCompanionBuilder =
    TagsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> colorHex,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

final class $$TagsTableReferences
    extends BaseReferences<_$AppDatabase, $TagsTable, Tag> {
  $$TagsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TradeTagsTable, List<TradeTag>>
  _tradeTagsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.tradeTags,
    aliasName: 'tags__id__trade_tags__tag_id',
  );

  $$TradeTagsTableProcessedTableManager get tradeTagsRefs {
    final manager = $$TradeTagsTableTableManager(
      $_db,
      $_db.tradeTags,
    ).filter((f) => f.tagId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_tradeTagsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TagsTableFilterComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableFilterComposer({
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

  ColumnFilters<String> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> tradeTagsRefs(
    Expression<bool> Function($$TradeTagsTableFilterComposer f) f,
  ) {
    final $$TradeTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tradeTags,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TradeTagsTableFilterComposer(
            $db: $db,
            $table: $db.tradeTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TagsTableOrderingComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableOrderingComposer({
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

  ColumnOrderings<String> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableAnnotationComposer({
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

  GeneratedColumn<String> get colorHex =>
      $composableBuilder(column: $table.colorHex, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  Expression<T> tradeTagsRefs<T extends Object>(
    Expression<T> Function($$TradeTagsTableAnnotationComposer a) f,
  ) {
    final $$TradeTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tradeTags,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TradeTagsTableAnnotationComposer(
            $db: $db,
            $table: $db.tradeTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TagsTable,
          Tag,
          $$TagsTableFilterComposer,
          $$TagsTableOrderingComposer,
          $$TagsTableAnnotationComposer,
          $$TagsTableCreateCompanionBuilder,
          $$TagsTableUpdateCompanionBuilder,
          (Tag, $$TagsTableReferences),
          Tag,
          PrefetchHooks Function({bool tradeTagsRefs})
        > {
  $$TagsTableTableManager(_$AppDatabase db, $TagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> colorHex = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TagsCompanion(
                id: id,
                name: name,
                colorHex: colorHex,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> colorHex = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TagsCompanion.insert(
                id: id,
                name: name,
                colorHex: colorHex,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TagsTable, Tag>(table),
                  $$TagsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({tradeTagsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (tradeTagsRefs) db.tradeTags],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (tradeTagsRefs)
                    await $_getPrefetchedDataByColumns<
                      Tag,
                      $TagsTable,
                      TradeTag,
                      $TradeTagsTable
                    >(
                      currentTable: table,
                      referencedTable: $$TagsTableReferences
                          ._tradeTagsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$TagsTableReferences(db, table, p0).tradeTagsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'tag_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$TagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TagsTable,
      Tag,
      $$TagsTableFilterComposer,
      $$TagsTableOrderingComposer,
      $$TagsTableAnnotationComposer,
      $$TagsTableCreateCompanionBuilder,
      $$TagsTableUpdateCompanionBuilder,
      (Tag, $$TagsTableReferences),
      Tag,
      PrefetchHooks Function({bool tradeTagsRefs})
    >;
typedef $$TradeTagsTableCreateCompanionBuilder =
    TradeTagsCompanion Function({
      required String tradeId,
      required String tagId,
      Value<int> rowid,
    });
typedef $$TradeTagsTableUpdateCompanionBuilder =
    TradeTagsCompanion Function({
      Value<String> tradeId,
      Value<String> tagId,
      Value<int> rowid,
    });

final class $$TradeTagsTableReferences
    extends BaseReferences<_$AppDatabase, $TradeTagsTable, TradeTag> {
  $$TradeTagsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TradesTable _tradeIdTable(_$AppDatabase db) =>
      db.trades.createAlias('trade_tags__trade_id__trades__id');

  $$TradesTableProcessedTableManager get tradeId {
    final $_column = $_itemColumn<String>('trade_id')!;

    final manager = $$TradesTableTableManager(
      $_db,
      $_db.trades,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tradeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TagsTable _tagIdTable(_$AppDatabase db) =>
      db.tags.createAlias('trade_tags__tag_id__tags__id');

  $$TagsTableProcessedTableManager get tagId {
    final $_column = $_itemColumn<String>('tag_id')!;

    final manager = $$TagsTableTableManager(
      $_db,
      $_db.tags,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tagIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TradeTagsTableFilterComposer
    extends Composer<_$AppDatabase, $TradeTagsTable> {
  $$TradeTagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$TradesTableFilterComposer get tradeId {
    final $$TradesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tradeId,
      referencedTable: $db.trades,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TradesTableFilterComposer(
            $db: $db,
            $table: $db.trades,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagsTableFilterComposer get tagId {
    final $$TagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableFilterComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TradeTagsTableOrderingComposer
    extends Composer<_$AppDatabase, $TradeTagsTable> {
  $$TradeTagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$TradesTableOrderingComposer get tradeId {
    final $$TradesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tradeId,
      referencedTable: $db.trades,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TradesTableOrderingComposer(
            $db: $db,
            $table: $db.trades,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagsTableOrderingComposer get tagId {
    final $$TagsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableOrderingComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TradeTagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TradeTagsTable> {
  $$TradeTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$TradesTableAnnotationComposer get tradeId {
    final $$TradesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tradeId,
      referencedTable: $db.trades,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TradesTableAnnotationComposer(
            $db: $db,
            $table: $db.trades,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagsTableAnnotationComposer get tagId {
    final $$TagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableAnnotationComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TradeTagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TradeTagsTable,
          TradeTag,
          $$TradeTagsTableFilterComposer,
          $$TradeTagsTableOrderingComposer,
          $$TradeTagsTableAnnotationComposer,
          $$TradeTagsTableCreateCompanionBuilder,
          $$TradeTagsTableUpdateCompanionBuilder,
          (TradeTag, $$TradeTagsTableReferences),
          TradeTag,
          PrefetchHooks Function({bool tradeId, bool tagId})
        > {
  $$TradeTagsTableTableManager(_$AppDatabase db, $TradeTagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TradeTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TradeTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TradeTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> tradeId = const Value.absent(),
                Value<String> tagId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TradeTagsCompanion(
                tradeId: tradeId,
                tagId: tagId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String tradeId,
                required String tagId,
                Value<int> rowid = const Value.absent(),
              }) => TradeTagsCompanion.insert(
                tradeId: tradeId,
                tagId: tagId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TradeTagsTable, TradeTag>(table),
                  $$TradeTagsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({tradeId = false, tagId = false}) {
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
                    if (tradeId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.tradeId,
                                referencedTable: $$TradeTagsTableReferences
                                    ._tradeIdTable(db),
                                referencedColumn: $$TradeTagsTableReferences
                                    ._tradeIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (tagId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.tagId,
                                referencedTable: $$TradeTagsTableReferences
                                    ._tagIdTable(db),
                                referencedColumn: $$TradeTagsTableReferences
                                    ._tagIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$TradeTagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TradeTagsTable,
      TradeTag,
      $$TradeTagsTableFilterComposer,
      $$TradeTagsTableOrderingComposer,
      $$TradeTagsTableAnnotationComposer,
      $$TradeTagsTableCreateCompanionBuilder,
      $$TradeTagsTableUpdateCompanionBuilder,
      (TradeTag, $$TradeTagsTableReferences),
      TradeTag,
      PrefetchHooks Function({bool tradeId, bool tagId})
    >;
typedef $$MistakesTableCreateCompanionBuilder =
    MistakesCompanion Function({
      required String id,
      required String name,
      Value<String?> description,
      Value<String?> colorHex,
      Value<bool> isDefault,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$MistakesTableUpdateCompanionBuilder =
    MistakesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> description,
      Value<String?> colorHex,
      Value<bool> isDefault,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

final class $$MistakesTableReferences
    extends BaseReferences<_$AppDatabase, $MistakesTable, Mistake> {
  $$MistakesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TradeMistakesTable, List<TradeMistake>>
  _tradeMistakesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.tradeMistakes,
    aliasName: 'mistakes__id__trade_mistakes__mistake_id',
  );

  $$TradeMistakesTableProcessedTableManager get tradeMistakesRefs {
    final manager = $$TradeMistakesTableTableManager(
      $_db,
      $_db.tradeMistakes,
    ).filter((f) => f.mistakeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_tradeMistakesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MistakesTableFilterComposer
    extends Composer<_$AppDatabase, $MistakesTable> {
  $$MistakesTableFilterComposer({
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

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> tradeMistakesRefs(
    Expression<bool> Function($$TradeMistakesTableFilterComposer f) f,
  ) {
    final $$TradeMistakesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tradeMistakes,
      getReferencedColumn: (t) => t.mistakeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TradeMistakesTableFilterComposer(
            $db: $db,
            $table: $db.tradeMistakes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MistakesTableOrderingComposer
    extends Composer<_$AppDatabase, $MistakesTable> {
  $$MistakesTableOrderingComposer({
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

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MistakesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MistakesTable> {
  $$MistakesTableAnnotationComposer({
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

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get colorHex =>
      $composableBuilder(column: $table.colorHex, builder: (column) => column);

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  Expression<T> tradeMistakesRefs<T extends Object>(
    Expression<T> Function($$TradeMistakesTableAnnotationComposer a) f,
  ) {
    final $$TradeMistakesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tradeMistakes,
      getReferencedColumn: (t) => t.mistakeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TradeMistakesTableAnnotationComposer(
            $db: $db,
            $table: $db.tradeMistakes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MistakesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MistakesTable,
          Mistake,
          $$MistakesTableFilterComposer,
          $$MistakesTableOrderingComposer,
          $$MistakesTableAnnotationComposer,
          $$MistakesTableCreateCompanionBuilder,
          $$MistakesTableUpdateCompanionBuilder,
          (Mistake, $$MistakesTableReferences),
          Mistake,
          PrefetchHooks Function({bool tradeMistakesRefs})
        > {
  $$MistakesTableTableManager(_$AppDatabase db, $MistakesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MistakesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MistakesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MistakesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> colorHex = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MistakesCompanion(
                id: id,
                name: name,
                description: description,
                colorHex: colorHex,
                isDefault: isDefault,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> description = const Value.absent(),
                Value<String?> colorHex = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MistakesCompanion.insert(
                id: id,
                name: name,
                description: description,
                colorHex: colorHex,
                isDefault: isDefault,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MistakesTable, Mistake>(table),
                  $$MistakesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({tradeMistakesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (tradeMistakesRefs) db.tradeMistakes,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (tradeMistakesRefs)
                    await $_getPrefetchedDataByColumns<
                      Mistake,
                      $MistakesTable,
                      TradeMistake,
                      $TradeMistakesTable
                    >(
                      currentTable: table,
                      referencedTable: $$MistakesTableReferences
                          ._tradeMistakesRefsTable(db),
                      managerFromTypedResult: (p0) => $$MistakesTableReferences(
                        db,
                        table,
                        p0,
                      ).tradeMistakesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'mistake_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$MistakesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MistakesTable,
      Mistake,
      $$MistakesTableFilterComposer,
      $$MistakesTableOrderingComposer,
      $$MistakesTableAnnotationComposer,
      $$MistakesTableCreateCompanionBuilder,
      $$MistakesTableUpdateCompanionBuilder,
      (Mistake, $$MistakesTableReferences),
      Mistake,
      PrefetchHooks Function({bool tradeMistakesRefs})
    >;
typedef $$TradeMistakesTableCreateCompanionBuilder =
    TradeMistakesCompanion Function({
      required String tradeId,
      required String mistakeId,
      Value<double?> estimatedCost,
      Value<int> rowid,
    });
typedef $$TradeMistakesTableUpdateCompanionBuilder =
    TradeMistakesCompanion Function({
      Value<String> tradeId,
      Value<String> mistakeId,
      Value<double?> estimatedCost,
      Value<int> rowid,
    });

final class $$TradeMistakesTableReferences
    extends BaseReferences<_$AppDatabase, $TradeMistakesTable, TradeMistake> {
  $$TradeMistakesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TradesTable _tradeIdTable(_$AppDatabase db) =>
      db.trades.createAlias('trade_mistakes__trade_id__trades__id');

  $$TradesTableProcessedTableManager get tradeId {
    final $_column = $_itemColumn<String>('trade_id')!;

    final manager = $$TradesTableTableManager(
      $_db,
      $_db.trades,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tradeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MistakesTable _mistakeIdTable(_$AppDatabase db) =>
      db.mistakes.createAlias('trade_mistakes__mistake_id__mistakes__id');

  $$MistakesTableProcessedTableManager get mistakeId {
    final $_column = $_itemColumn<String>('mistake_id')!;

    final manager = $$MistakesTableTableManager(
      $_db,
      $_db.mistakes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_mistakeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TradeMistakesTableFilterComposer
    extends Composer<_$AppDatabase, $TradeMistakesTable> {
  $$TradeMistakesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<double> get estimatedCost => $composableBuilder(
    column: $table.estimatedCost,
    builder: (column) => ColumnFilters(column),
  );

  $$TradesTableFilterComposer get tradeId {
    final $$TradesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tradeId,
      referencedTable: $db.trades,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TradesTableFilterComposer(
            $db: $db,
            $table: $db.trades,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MistakesTableFilterComposer get mistakeId {
    final $$MistakesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mistakeId,
      referencedTable: $db.mistakes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MistakesTableFilterComposer(
            $db: $db,
            $table: $db.mistakes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TradeMistakesTableOrderingComposer
    extends Composer<_$AppDatabase, $TradeMistakesTable> {
  $$TradeMistakesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<double> get estimatedCost => $composableBuilder(
    column: $table.estimatedCost,
    builder: (column) => ColumnOrderings(column),
  );

  $$TradesTableOrderingComposer get tradeId {
    final $$TradesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tradeId,
      referencedTable: $db.trades,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TradesTableOrderingComposer(
            $db: $db,
            $table: $db.trades,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MistakesTableOrderingComposer get mistakeId {
    final $$MistakesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mistakeId,
      referencedTable: $db.mistakes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MistakesTableOrderingComposer(
            $db: $db,
            $table: $db.mistakes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TradeMistakesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TradeMistakesTable> {
  $$TradeMistakesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<double> get estimatedCost => $composableBuilder(
    column: $table.estimatedCost,
    builder: (column) => column,
  );

  $$TradesTableAnnotationComposer get tradeId {
    final $$TradesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tradeId,
      referencedTable: $db.trades,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TradesTableAnnotationComposer(
            $db: $db,
            $table: $db.trades,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MistakesTableAnnotationComposer get mistakeId {
    final $$MistakesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mistakeId,
      referencedTable: $db.mistakes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MistakesTableAnnotationComposer(
            $db: $db,
            $table: $db.mistakes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TradeMistakesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TradeMistakesTable,
          TradeMistake,
          $$TradeMistakesTableFilterComposer,
          $$TradeMistakesTableOrderingComposer,
          $$TradeMistakesTableAnnotationComposer,
          $$TradeMistakesTableCreateCompanionBuilder,
          $$TradeMistakesTableUpdateCompanionBuilder,
          (TradeMistake, $$TradeMistakesTableReferences),
          TradeMistake,
          PrefetchHooks Function({bool tradeId, bool mistakeId})
        > {
  $$TradeMistakesTableTableManager(_$AppDatabase db, $TradeMistakesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TradeMistakesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TradeMistakesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TradeMistakesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> tradeId = const Value.absent(),
                Value<String> mistakeId = const Value.absent(),
                Value<double?> estimatedCost = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TradeMistakesCompanion(
                tradeId: tradeId,
                mistakeId: mistakeId,
                estimatedCost: estimatedCost,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String tradeId,
                required String mistakeId,
                Value<double?> estimatedCost = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TradeMistakesCompanion.insert(
                tradeId: tradeId,
                mistakeId: mistakeId,
                estimatedCost: estimatedCost,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TradeMistakesTable, TradeMistake>(table),
                  $$TradeMistakesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({tradeId = false, mistakeId = false}) {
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
                    if (tradeId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.tradeId,
                                referencedTable: $$TradeMistakesTableReferences
                                    ._tradeIdTable(db),
                                referencedColumn: $$TradeMistakesTableReferences
                                    ._tradeIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (mistakeId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.mistakeId,
                                referencedTable: $$TradeMistakesTableReferences
                                    ._mistakeIdTable(db),
                                referencedColumn: $$TradeMistakesTableReferences
                                    ._mistakeIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$TradeMistakesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TradeMistakesTable,
      TradeMistake,
      $$TradeMistakesTableFilterComposer,
      $$TradeMistakesTableOrderingComposer,
      $$TradeMistakesTableAnnotationComposer,
      $$TradeMistakesTableCreateCompanionBuilder,
      $$TradeMistakesTableUpdateCompanionBuilder,
      (TradeMistake, $$TradeMistakesTableReferences),
      TradeMistake,
      PrefetchHooks Function({bool tradeId, bool mistakeId})
    >;
typedef $$ChecklistTemplatesTableCreateCompanionBuilder =
    ChecklistTemplatesCompanion Function({
      required String id,
      required String name,
      Value<String?> playbookId,
      Value<bool> isDefault,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$ChecklistTemplatesTableUpdateCompanionBuilder =
    ChecklistTemplatesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> playbookId,
      Value<bool> isDefault,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

final class $$ChecklistTemplatesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ChecklistTemplatesTable,
          ChecklistTemplate
        > {
  $$ChecklistTemplatesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PlaybooksTable _playbookIdTable(_$AppDatabase db) => db.playbooks
      .createAlias('checklist_templates__playbook_id__playbooks__id');

  $$PlaybooksTableProcessedTableManager? get playbookId {
    final $_column = $_itemColumn<String>('playbook_id');
    if ($_column == null) return null;
    final manager = $$PlaybooksTableTableManager(
      $_db,
      $_db.playbooks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_playbookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $ChecklistTemplateItemsTable,
    List<ChecklistTemplateItem>
  >
  _checklistTemplateItemsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.checklistTemplateItems,
        aliasName:
            'checklist_templates__id__checklist_template_items__template_id',
      );

  $$ChecklistTemplateItemsTableProcessedTableManager
  get checklistTemplateItemsRefs {
    final manager = $$ChecklistTemplateItemsTableTableManager(
      $_db,
      $_db.checklistTemplateItems,
    ).filter((f) => f.templateId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _checklistTemplateItemsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ChecklistTemplatesTableFilterComposer
    extends Composer<_$AppDatabase, $ChecklistTemplatesTable> {
  $$ChecklistTemplatesTableFilterComposer({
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

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PlaybooksTableFilterComposer get playbookId {
    final $$PlaybooksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playbookId,
      referencedTable: $db.playbooks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaybooksTableFilterComposer(
            $db: $db,
            $table: $db.playbooks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> checklistTemplateItemsRefs(
    Expression<bool> Function($$ChecklistTemplateItemsTableFilterComposer f) f,
  ) {
    final $$ChecklistTemplateItemsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.checklistTemplateItems,
          getReferencedColumn: (t) => t.templateId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ChecklistTemplateItemsTableFilterComposer(
                $db: $db,
                $table: $db.checklistTemplateItems,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ChecklistTemplatesTableOrderingComposer
    extends Composer<_$AppDatabase, $ChecklistTemplatesTable> {
  $$ChecklistTemplatesTableOrderingComposer({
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

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlaybooksTableOrderingComposer get playbookId {
    final $$PlaybooksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playbookId,
      referencedTable: $db.playbooks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaybooksTableOrderingComposer(
            $db: $db,
            $table: $db.playbooks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChecklistTemplatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChecklistTemplatesTable> {
  $$ChecklistTemplatesTableAnnotationComposer({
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

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$PlaybooksTableAnnotationComposer get playbookId {
    final $$PlaybooksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playbookId,
      referencedTable: $db.playbooks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaybooksTableAnnotationComposer(
            $db: $db,
            $table: $db.playbooks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> checklistTemplateItemsRefs<T extends Object>(
    Expression<T> Function($$ChecklistTemplateItemsTableAnnotationComposer a) f,
  ) {
    final $$ChecklistTemplateItemsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.checklistTemplateItems,
          getReferencedColumn: (t) => t.templateId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ChecklistTemplateItemsTableAnnotationComposer(
                $db: $db,
                $table: $db.checklistTemplateItems,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ChecklistTemplatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChecklistTemplatesTable,
          ChecklistTemplate,
          $$ChecklistTemplatesTableFilterComposer,
          $$ChecklistTemplatesTableOrderingComposer,
          $$ChecklistTemplatesTableAnnotationComposer,
          $$ChecklistTemplatesTableCreateCompanionBuilder,
          $$ChecklistTemplatesTableUpdateCompanionBuilder,
          (ChecklistTemplate, $$ChecklistTemplatesTableReferences),
          ChecklistTemplate,
          PrefetchHooks Function({
            bool playbookId,
            bool checklistTemplateItemsRefs,
          })
        > {
  $$ChecklistTemplatesTableTableManager(
    _$AppDatabase db,
    $ChecklistTemplatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChecklistTemplatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChecklistTemplatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChecklistTemplatesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> playbookId = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChecklistTemplatesCompanion(
                id: id,
                name: name,
                playbookId: playbookId,
                isDefault: isDefault,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> playbookId = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChecklistTemplatesCompanion.insert(
                id: id,
                name: name,
                playbookId: playbookId,
                isDefault: isDefault,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChecklistTemplatesTable, ChecklistTemplate>(
                    table,
                  ),
                  $$ChecklistTemplatesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({playbookId = false, checklistTemplateItemsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (checklistTemplateItemsRefs) db.checklistTemplateItems,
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
                        if (playbookId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.playbookId,
                                    referencedTable:
                                        $$ChecklistTemplatesTableReferences
                                            ._playbookIdTable(db),
                                    referencedColumn:
                                        $$ChecklistTemplatesTableReferences
                                            ._playbookIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (checklistTemplateItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          ChecklistTemplate,
                          $ChecklistTemplatesTable,
                          ChecklistTemplateItem,
                          $ChecklistTemplateItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ChecklistTemplatesTableReferences
                              ._checklistTemplateItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChecklistTemplatesTableReferences(
                                db,
                                table,
                                p0,
                              ).checklistTemplateItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'template_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ChecklistTemplatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChecklistTemplatesTable,
      ChecklistTemplate,
      $$ChecklistTemplatesTableFilterComposer,
      $$ChecklistTemplatesTableOrderingComposer,
      $$ChecklistTemplatesTableAnnotationComposer,
      $$ChecklistTemplatesTableCreateCompanionBuilder,
      $$ChecklistTemplatesTableUpdateCompanionBuilder,
      (ChecklistTemplate, $$ChecklistTemplatesTableReferences),
      ChecklistTemplate,
      PrefetchHooks Function({bool playbookId, bool checklistTemplateItemsRefs})
    >;
typedef $$ChecklistTemplateItemsTableCreateCompanionBuilder =
    ChecklistTemplateItemsCompanion Function({
      required String id,
      required String templateId,
      required String label,
      Value<int> sortOrder,
      Value<bool> isRequired,
      Value<int> rowid,
    });
typedef $$ChecklistTemplateItemsTableUpdateCompanionBuilder =
    ChecklistTemplateItemsCompanion Function({
      Value<String> id,
      Value<String> templateId,
      Value<String> label,
      Value<int> sortOrder,
      Value<bool> isRequired,
      Value<int> rowid,
    });

final class $$ChecklistTemplateItemsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ChecklistTemplateItemsTable,
          ChecklistTemplateItem
        > {
  $$ChecklistTemplateItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ChecklistTemplatesTable _templateIdTable(_$AppDatabase db) =>
      db.checklistTemplates.createAlias(
        'checklist_template_items__template_id__checklist_templates__id',
      );

  $$ChecklistTemplatesTableProcessedTableManager get templateId {
    final $_column = $_itemColumn<String>('template_id')!;

    final manager = $$ChecklistTemplatesTableTableManager(
      $_db,
      $_db.checklistTemplates,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_templateIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ChecklistTemplateItemsTableFilterComposer
    extends Composer<_$AppDatabase, $ChecklistTemplateItemsTable> {
  $$ChecklistTemplateItemsTableFilterComposer({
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

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRequired => $composableBuilder(
    column: $table.isRequired,
    builder: (column) => ColumnFilters(column),
  );

  $$ChecklistTemplatesTableFilterComposer get templateId {
    final $$ChecklistTemplatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateId,
      referencedTable: $db.checklistTemplates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChecklistTemplatesTableFilterComposer(
            $db: $db,
            $table: $db.checklistTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChecklistTemplateItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ChecklistTemplateItemsTable> {
  $$ChecklistTemplateItemsTableOrderingComposer({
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

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRequired => $composableBuilder(
    column: $table.isRequired,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChecklistTemplatesTableOrderingComposer get templateId {
    final $$ChecklistTemplatesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateId,
      referencedTable: $db.checklistTemplates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChecklistTemplatesTableOrderingComposer(
            $db: $db,
            $table: $db.checklistTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChecklistTemplateItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChecklistTemplateItemsTable> {
  $$ChecklistTemplateItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get isRequired => $composableBuilder(
    column: $table.isRequired,
    builder: (column) => column,
  );

  $$ChecklistTemplatesTableAnnotationComposer get templateId {
    final $$ChecklistTemplatesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.templateId,
          referencedTable: $db.checklistTemplates,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ChecklistTemplatesTableAnnotationComposer(
                $db: $db,
                $table: $db.checklistTemplates,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ChecklistTemplateItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChecklistTemplateItemsTable,
          ChecklistTemplateItem,
          $$ChecklistTemplateItemsTableFilterComposer,
          $$ChecklistTemplateItemsTableOrderingComposer,
          $$ChecklistTemplateItemsTableAnnotationComposer,
          $$ChecklistTemplateItemsTableCreateCompanionBuilder,
          $$ChecklistTemplateItemsTableUpdateCompanionBuilder,
          (ChecklistTemplateItem, $$ChecklistTemplateItemsTableReferences),
          ChecklistTemplateItem,
          PrefetchHooks Function({bool templateId})
        > {
  $$ChecklistTemplateItemsTableTableManager(
    _$AppDatabase db,
    $ChecklistTemplateItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChecklistTemplateItemsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ChecklistTemplateItemsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ChecklistTemplateItemsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> templateId = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isRequired = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChecklistTemplateItemsCompanion(
                id: id,
                templateId: templateId,
                label: label,
                sortOrder: sortOrder,
                isRequired: isRequired,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String templateId,
                required String label,
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isRequired = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChecklistTemplateItemsCompanion.insert(
                id: id,
                templateId: templateId,
                label: label,
                sortOrder: sortOrder,
                isRequired: isRequired,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ChecklistTemplateItemsTable,
                    ChecklistTemplateItem
                  >(table),
                  $$ChecklistTemplateItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({templateId = false}) {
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
                    if (templateId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.templateId,
                                referencedTable:
                                    $$ChecklistTemplateItemsTableReferences
                                        ._templateIdTable(db),
                                referencedColumn:
                                    $$ChecklistTemplateItemsTableReferences
                                        ._templateIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$ChecklistTemplateItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChecklistTemplateItemsTable,
      ChecklistTemplateItem,
      $$ChecklistTemplateItemsTableFilterComposer,
      $$ChecklistTemplateItemsTableOrderingComposer,
      $$ChecklistTemplateItemsTableAnnotationComposer,
      $$ChecklistTemplateItemsTableCreateCompanionBuilder,
      $$ChecklistTemplateItemsTableUpdateCompanionBuilder,
      (ChecklistTemplateItem, $$ChecklistTemplateItemsTableReferences),
      ChecklistTemplateItem,
      PrefetchHooks Function({bool templateId})
    >;
typedef $$TradeChecklistItemsTableCreateCompanionBuilder =
    TradeChecklistItemsCompanion Function({
      required String id,
      required String tradeId,
      required String label,
      Value<bool> isChecked,
      Value<int> sortOrder,
      Value<int> rowid,
    });
typedef $$TradeChecklistItemsTableUpdateCompanionBuilder =
    TradeChecklistItemsCompanion Function({
      Value<String> id,
      Value<String> tradeId,
      Value<String> label,
      Value<bool> isChecked,
      Value<int> sortOrder,
      Value<int> rowid,
    });

final class $$TradeChecklistItemsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $TradeChecklistItemsTable,
          TradeChecklistItem
        > {
  $$TradeChecklistItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TradesTable _tradeIdTable(_$AppDatabase db) =>
      db.trades.createAlias('trade_checklist_items__trade_id__trades__id');

  $$TradesTableProcessedTableManager get tradeId {
    final $_column = $_itemColumn<String>('trade_id')!;

    final manager = $$TradesTableTableManager(
      $_db,
      $_db.trades,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tradeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TradeChecklistItemsTableFilterComposer
    extends Composer<_$AppDatabase, $TradeChecklistItemsTable> {
  $$TradeChecklistItemsTableFilterComposer({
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

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isChecked => $composableBuilder(
    column: $table.isChecked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$TradesTableFilterComposer get tradeId {
    final $$TradesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tradeId,
      referencedTable: $db.trades,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TradesTableFilterComposer(
            $db: $db,
            $table: $db.trades,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TradeChecklistItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $TradeChecklistItemsTable> {
  $$TradeChecklistItemsTableOrderingComposer({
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

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isChecked => $composableBuilder(
    column: $table.isChecked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$TradesTableOrderingComposer get tradeId {
    final $$TradesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tradeId,
      referencedTable: $db.trades,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TradesTableOrderingComposer(
            $db: $db,
            $table: $db.trades,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TradeChecklistItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TradeChecklistItemsTable> {
  $$TradeChecklistItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<bool> get isChecked =>
      $composableBuilder(column: $table.isChecked, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$TradesTableAnnotationComposer get tradeId {
    final $$TradesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tradeId,
      referencedTable: $db.trades,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TradesTableAnnotationComposer(
            $db: $db,
            $table: $db.trades,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TradeChecklistItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TradeChecklistItemsTable,
          TradeChecklistItem,
          $$TradeChecklistItemsTableFilterComposer,
          $$TradeChecklistItemsTableOrderingComposer,
          $$TradeChecklistItemsTableAnnotationComposer,
          $$TradeChecklistItemsTableCreateCompanionBuilder,
          $$TradeChecklistItemsTableUpdateCompanionBuilder,
          (TradeChecklistItem, $$TradeChecklistItemsTableReferences),
          TradeChecklistItem,
          PrefetchHooks Function({bool tradeId})
        > {
  $$TradeChecklistItemsTableTableManager(
    _$AppDatabase db,
    $TradeChecklistItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TradeChecklistItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TradeChecklistItemsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$TradeChecklistItemsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> tradeId = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<bool> isChecked = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TradeChecklistItemsCompanion(
                id: id,
                tradeId: tradeId,
                label: label,
                isChecked: isChecked,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String tradeId,
                required String label,
                Value<bool> isChecked = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TradeChecklistItemsCompanion.insert(
                id: id,
                tradeId: tradeId,
                label: label,
                isChecked: isChecked,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TradeChecklistItemsTable, TradeChecklistItem>(
                    table,
                  ),
                  $$TradeChecklistItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({tradeId = false}) {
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
                    if (tradeId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.tradeId,
                                referencedTable:
                                    $$TradeChecklistItemsTableReferences
                                        ._tradeIdTable(db),
                                referencedColumn:
                                    $$TradeChecklistItemsTableReferences
                                        ._tradeIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$TradeChecklistItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TradeChecklistItemsTable,
      TradeChecklistItem,
      $$TradeChecklistItemsTableFilterComposer,
      $$TradeChecklistItemsTableOrderingComposer,
      $$TradeChecklistItemsTableAnnotationComposer,
      $$TradeChecklistItemsTableCreateCompanionBuilder,
      $$TradeChecklistItemsTableUpdateCompanionBuilder,
      (TradeChecklistItem, $$TradeChecklistItemsTableReferences),
      TradeChecklistItem,
      PrefetchHooks Function({bool tradeId})
    >;
typedef $$DailyReviewsTableCreateCompanionBuilder =
    DailyReviewsCompanion Function({
      required String id,
      Value<String?> accountId,
      Value<String> reviewType,
      required String reviewDate,
      Value<String?> marketCondition,
      Value<String?> wentWell,
      Value<String?> mistakesSummary,
      Value<String?> lessons,
      Value<String?> nextFocus,
      Value<String?> mood,
      Value<int?> disciplineScore,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$DailyReviewsTableUpdateCompanionBuilder =
    DailyReviewsCompanion Function({
      Value<String> id,
      Value<String?> accountId,
      Value<String> reviewType,
      Value<String> reviewDate,
      Value<String?> marketCondition,
      Value<String?> wentWell,
      Value<String?> mistakesSummary,
      Value<String?> lessons,
      Value<String?> nextFocus,
      Value<String?> mood,
      Value<int?> disciplineScore,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

final class $$DailyReviewsTableReferences
    extends BaseReferences<_$AppDatabase, $DailyReviewsTable, DailyReview> {
  $$DailyReviewsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AccountsTable _accountIdTable(_$AppDatabase db) =>
      db.accounts.createAlias('daily_reviews__account_id__accounts__id');

  $$AccountsTableProcessedTableManager? get accountId {
    final $_column = $_itemColumn<String>('account_id');
    if ($_column == null) return null;
    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DailyReviewsTableFilterComposer
    extends Composer<_$AppDatabase, $DailyReviewsTable> {
  $$DailyReviewsTableFilterComposer({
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

  ColumnFilters<String> get reviewType => $composableBuilder(
    column: $table.reviewType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reviewDate => $composableBuilder(
    column: $table.reviewDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get marketCondition => $composableBuilder(
    column: $table.marketCondition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wentWell => $composableBuilder(
    column: $table.wentWell,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mistakesSummary => $composableBuilder(
    column: $table.mistakesSummary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lessons => $composableBuilder(
    column: $table.lessons,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nextFocus => $composableBuilder(
    column: $table.nextFocus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get disciplineScore => $composableBuilder(
    column: $table.disciplineScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$AccountsTableFilterComposer get accountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DailyReviewsTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyReviewsTable> {
  $$DailyReviewsTableOrderingComposer({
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

  ColumnOrderings<String> get reviewType => $composableBuilder(
    column: $table.reviewType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reviewDate => $composableBuilder(
    column: $table.reviewDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get marketCondition => $composableBuilder(
    column: $table.marketCondition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wentWell => $composableBuilder(
    column: $table.wentWell,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mistakesSummary => $composableBuilder(
    column: $table.mistakesSummary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lessons => $composableBuilder(
    column: $table.lessons,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nextFocus => $composableBuilder(
    column: $table.nextFocus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get disciplineScore => $composableBuilder(
    column: $table.disciplineScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$AccountsTableOrderingComposer get accountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DailyReviewsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyReviewsTable> {
  $$DailyReviewsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get reviewType => $composableBuilder(
    column: $table.reviewType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reviewDate => $composableBuilder(
    column: $table.reviewDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get marketCondition => $composableBuilder(
    column: $table.marketCondition,
    builder: (column) => column,
  );

  GeneratedColumn<String> get wentWell =>
      $composableBuilder(column: $table.wentWell, builder: (column) => column);

  GeneratedColumn<String> get mistakesSummary => $composableBuilder(
    column: $table.mistakesSummary,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lessons =>
      $composableBuilder(column: $table.lessons, builder: (column) => column);

  GeneratedColumn<String> get nextFocus =>
      $composableBuilder(column: $table.nextFocus, builder: (column) => column);

  GeneratedColumn<String> get mood =>
      $composableBuilder(column: $table.mood, builder: (column) => column);

  GeneratedColumn<int> get disciplineScore => $composableBuilder(
    column: $table.disciplineScore,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$AccountsTableAnnotationComposer get accountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DailyReviewsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyReviewsTable,
          DailyReview,
          $$DailyReviewsTableFilterComposer,
          $$DailyReviewsTableOrderingComposer,
          $$DailyReviewsTableAnnotationComposer,
          $$DailyReviewsTableCreateCompanionBuilder,
          $$DailyReviewsTableUpdateCompanionBuilder,
          (DailyReview, $$DailyReviewsTableReferences),
          DailyReview,
          PrefetchHooks Function({bool accountId})
        > {
  $$DailyReviewsTableTableManager(_$AppDatabase db, $DailyReviewsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyReviewsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyReviewsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyReviewsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> accountId = const Value.absent(),
                Value<String> reviewType = const Value.absent(),
                Value<String> reviewDate = const Value.absent(),
                Value<String?> marketCondition = const Value.absent(),
                Value<String?> wentWell = const Value.absent(),
                Value<String?> mistakesSummary = const Value.absent(),
                Value<String?> lessons = const Value.absent(),
                Value<String?> nextFocus = const Value.absent(),
                Value<String?> mood = const Value.absent(),
                Value<int?> disciplineScore = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyReviewsCompanion(
                id: id,
                accountId: accountId,
                reviewType: reviewType,
                reviewDate: reviewDate,
                marketCondition: marketCondition,
                wentWell: wentWell,
                mistakesSummary: mistakesSummary,
                lessons: lessons,
                nextFocus: nextFocus,
                mood: mood,
                disciplineScore: disciplineScore,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> accountId = const Value.absent(),
                Value<String> reviewType = const Value.absent(),
                required String reviewDate,
                Value<String?> marketCondition = const Value.absent(),
                Value<String?> wentWell = const Value.absent(),
                Value<String?> mistakesSummary = const Value.absent(),
                Value<String?> lessons = const Value.absent(),
                Value<String?> nextFocus = const Value.absent(),
                Value<String?> mood = const Value.absent(),
                Value<int?> disciplineScore = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyReviewsCompanion.insert(
                id: id,
                accountId: accountId,
                reviewType: reviewType,
                reviewDate: reviewDate,
                marketCondition: marketCondition,
                wentWell: wentWell,
                mistakesSummary: mistakesSummary,
                lessons: lessons,
                nextFocus: nextFocus,
                mood: mood,
                disciplineScore: disciplineScore,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailyReviewsTable, DailyReview>(table),
                  $$DailyReviewsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({accountId = false}) {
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
                    if (accountId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.accountId,
                                referencedTable: $$DailyReviewsTableReferences
                                    ._accountIdTable(db),
                                referencedColumn: $$DailyReviewsTableReferences
                                    ._accountIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$DailyReviewsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyReviewsTable,
      DailyReview,
      $$DailyReviewsTableFilterComposer,
      $$DailyReviewsTableOrderingComposer,
      $$DailyReviewsTableAnnotationComposer,
      $$DailyReviewsTableCreateCompanionBuilder,
      $$DailyReviewsTableUpdateCompanionBuilder,
      (DailyReview, $$DailyReviewsTableReferences),
      DailyReview,
      PrefetchHooks Function({bool accountId})
    >;
typedef $$SettingsTableCreateCompanionBuilder =
    SettingsCompanion Function({
      required String key,
      required String value,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$SettingsTableUpdateCompanionBuilder =
    SettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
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

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, Setting>(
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

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AccountsTableTableManager get accounts =>
      $$AccountsTableTableManager(_db, _db.accounts);
  $$AccountTransactionsTableTableManager get accountTransactions =>
      $$AccountTransactionsTableTableManager(_db, _db.accountTransactions);
  $$PlaybooksTableTableManager get playbooks =>
      $$PlaybooksTableTableManager(_db, _db.playbooks);
  $$PlaybookExamplesTableTableManager get playbookExamples =>
      $$PlaybookExamplesTableTableManager(_db, _db.playbookExamples);
  $$TradesTableTableManager get trades =>
      $$TradesTableTableManager(_db, _db.trades);
  $$TradeExecutionsTableTableManager get tradeExecutions =>
      $$TradeExecutionsTableTableManager(_db, _db.tradeExecutions);
  $$AttachmentsTableTableManager get attachments =>
      $$AttachmentsTableTableManager(_db, _db.attachments);
  $$TagsTableTableManager get tags => $$TagsTableTableManager(_db, _db.tags);
  $$TradeTagsTableTableManager get tradeTags =>
      $$TradeTagsTableTableManager(_db, _db.tradeTags);
  $$MistakesTableTableManager get mistakes =>
      $$MistakesTableTableManager(_db, _db.mistakes);
  $$TradeMistakesTableTableManager get tradeMistakes =>
      $$TradeMistakesTableTableManager(_db, _db.tradeMistakes);
  $$ChecklistTemplatesTableTableManager get checklistTemplates =>
      $$ChecklistTemplatesTableTableManager(_db, _db.checklistTemplates);
  $$ChecklistTemplateItemsTableTableManager get checklistTemplateItems =>
      $$ChecklistTemplateItemsTableTableManager(
        _db,
        _db.checklistTemplateItems,
      );
  $$TradeChecklistItemsTableTableManager get tradeChecklistItems =>
      $$TradeChecklistItemsTableTableManager(_db, _db.tradeChecklistItems);
  $$DailyReviewsTableTableManager get dailyReviews =>
      $$DailyReviewsTableTableManager(_db, _db.dailyReviews);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
}
