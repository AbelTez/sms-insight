// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $MessagesTable extends Messages with TableInfo<$MessagesTable, Message> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _senderMeta = const VerificationMeta('sender');
  @override
  late final GeneratedColumn<String> sender = GeneratedColumn<String>(
    'sender',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> receivedAt =
      GeneratedColumn<int>(
        'received_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($MessagesTable.$converterreceivedAt);
  @override
  late final GeneratedColumnWithTypeConverter<ProviderType, String> provider =
      GeneratedColumn<String>(
        'provider',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ProviderType>($MessagesTable.$converterprovider);
  @override
  late final GeneratedColumnWithTypeConverter<MessageCategory, String>
  category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<MessageCategory>($MessagesTable.$convertercategory);
  @override
  late final GeneratedColumnWithTypeConverter<MessageType, String> messageType =
      GeneratedColumn<String>(
        'message_type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<MessageType>($MessagesTable.$convertermessageType);
  @override
  late final GeneratedColumnWithTypeConverter<ParseStatus, String>
  processingStatus = GeneratedColumn<String>(
    'processing_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<ParseStatus>($MessagesTable.$converterprocessingStatus);
  @override
  late final GeneratedColumnWithTypeConverter<MessageSource, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<MessageSource>($MessagesTable.$convertersource);
  @override
  late final GeneratedColumnWithTypeConverter<ProviderConfidence, String>
  providerConfidence =
      GeneratedColumn<String>(
        'provider_confidence',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ProviderConfidence>(
        $MessagesTable.$converterproviderConfidence,
      );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> bodyDeletedAt =
      GeneratedColumn<int>(
        'body_deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($MessagesTable.$converterbodyDeletedAtn);
  static const VerificationMeta _parserVersionMeta = const VerificationMeta(
    'parserVersion',
  );
  @override
  late final GeneratedColumn<String> parserVersion = GeneratedColumn<String>(
    'parser_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fingerprintMeta = const VerificationMeta(
    'fingerprint',
  );
  @override
  late final GeneratedColumn<String> fingerprint = GeneratedColumn<String>(
    'fingerprint',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($MessagesTable.$convertercreatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sender,
    body,
    receivedAt,
    provider,
    category,
    messageType,
    processingStatus,
    source,
    providerConfidence,
    bodyDeletedAt,
    parserVersion,
    fingerprint,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'messages';
  @override
  VerificationContext validateIntegrity(
    Insertable<Message> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sender')) {
      context.handle(
        _senderMeta,
        sender.isAcceptableOrUnknown(data['sender']!, _senderMeta),
      );
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('parser_version')) {
      context.handle(
        _parserVersionMeta,
        parserVersion.isAcceptableOrUnknown(
          data['parser_version']!,
          _parserVersionMeta,
        ),
      );
    }
    if (data.containsKey('fingerprint')) {
      context.handle(
        _fingerprintMeta,
        fingerprint.isAcceptableOrUnknown(
          data['fingerprint']!,
          _fingerprintMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fingerprintMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Message map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Message(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender'],
      ),
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      receivedAt: $MessagesTable.$converterreceivedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}received_at'],
        )!,
      ),
      provider: $MessagesTable.$converterprovider.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}provider'],
        )!,
      ),
      category: $MessagesTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
      ),
      messageType: $MessagesTable.$convertermessageType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}message_type'],
        )!,
      ),
      processingStatus: $MessagesTable.$converterprocessingStatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}processing_status'],
        )!,
      ),
      source: $MessagesTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
      providerConfidence: $MessagesTable.$converterproviderConfidence.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}provider_confidence'],
        )!,
      ),
      bodyDeletedAt: $MessagesTable.$converterbodyDeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}body_deleted_at'],
        ),
      ),
      parserVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parser_version'],
      ),
      fingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fingerprint'],
      )!,
      createdAt: $MessagesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
    );
  }

  @override
  $MessagesTable createAlias(String alias) {
    return $MessagesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterreceivedAt =
      const DateTimeMillisConverter();
  static JsonTypeConverter2<ProviderType, String, String> $converterprovider =
      const EnumNameConverter<ProviderType>(ProviderType.values);
  static JsonTypeConverter2<MessageCategory, String, String>
  $convertercategory = const EnumNameConverter<MessageCategory>(
    MessageCategory.values,
  );
  static JsonTypeConverter2<MessageType, String, String> $convertermessageType =
      const EnumNameConverter<MessageType>(MessageType.values);
  static JsonTypeConverter2<ParseStatus, String, String>
  $converterprocessingStatus = const EnumNameConverter<ParseStatus>(
    ParseStatus.values,
  );
  static JsonTypeConverter2<MessageSource, String, String> $convertersource =
      const EnumNameConverter<MessageSource>(MessageSource.values);
  static JsonTypeConverter2<ProviderConfidence, String, String>
  $converterproviderConfidence = const EnumNameConverter<ProviderConfidence>(
    ProviderConfidence.values,
  );
  static TypeConverter<DateTime, int> $converterbodyDeletedAt =
      const DateTimeMillisConverter();
  static TypeConverter<DateTime?, int?> $converterbodyDeletedAtn =
      NullAwareTypeConverter.wrap($converterbodyDeletedAt);
  static TypeConverter<DateTime, int> $convertercreatedAt =
      const DateTimeMillisConverter();
}

class Message extends DataClass implements Insertable<Message> {
  final String id;

  /// The originating address as the platform reported it. Null for anything
  /// that did not arrive through the receiver.
  final String? sender;
  final String body;
  final DateTime receivedAt;
  final ProviderType provider;
  final MessageCategory category;
  final MessageType messageType;
  final ParseStatus processingStatus;

  /// How the message arrived, and how firmly the provider was established.
  /// Stored, not recomputed, so a record can always be audited for why it was
  /// trusted.
  final MessageSource source;
  final ProviderConfidence providerConfidence;

  /// When the user deleted the text of this message, if they did.
  ///
  /// The row survives its body. Two reasons, both of which a plain DELETE
  /// would break: a transaction is anchored to the message it was read from,
  /// and deleting the row would take the figure with it — which is exactly
  /// what the user does not want when clearing out their inbox. And the
  /// fingerprint here is what stops the same SMS being imported again from
  /// the platform's staging queue; drop it and the message comes back.
  ///
  /// The body is emptied, so the storage it took is genuinely returned: the
  /// text is almost all of a message row's weight.
  final DateTime? bodyDeletedAt;
  final String? parserVersion;

  /// Unique: the same message must never be recorded twice.
  final String fingerprint;
  final DateTime createdAt;
  const Message({
    required this.id,
    this.sender,
    required this.body,
    required this.receivedAt,
    required this.provider,
    required this.category,
    required this.messageType,
    required this.processingStatus,
    required this.source,
    required this.providerConfidence,
    this.bodyDeletedAt,
    this.parserVersion,
    required this.fingerprint,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || sender != null) {
      map['sender'] = Variable<String>(sender);
    }
    map['body'] = Variable<String>(body);
    {
      map['received_at'] = Variable<int>(
        $MessagesTable.$converterreceivedAt.toSql(receivedAt),
      );
    }
    {
      map['provider'] = Variable<String>(
        $MessagesTable.$converterprovider.toSql(provider),
      );
    }
    {
      map['category'] = Variable<String>(
        $MessagesTable.$convertercategory.toSql(category),
      );
    }
    {
      map['message_type'] = Variable<String>(
        $MessagesTable.$convertermessageType.toSql(messageType),
      );
    }
    {
      map['processing_status'] = Variable<String>(
        $MessagesTable.$converterprocessingStatus.toSql(processingStatus),
      );
    }
    {
      map['source'] = Variable<String>(
        $MessagesTable.$convertersource.toSql(source),
      );
    }
    {
      map['provider_confidence'] = Variable<String>(
        $MessagesTable.$converterproviderConfidence.toSql(providerConfidence),
      );
    }
    if (!nullToAbsent || bodyDeletedAt != null) {
      map['body_deleted_at'] = Variable<int>(
        $MessagesTable.$converterbodyDeletedAtn.toSql(bodyDeletedAt),
      );
    }
    if (!nullToAbsent || parserVersion != null) {
      map['parser_version'] = Variable<String>(parserVersion);
    }
    map['fingerprint'] = Variable<String>(fingerprint);
    {
      map['created_at'] = Variable<int>(
        $MessagesTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    return map;
  }

  MessagesCompanion toCompanion(bool nullToAbsent) {
    return MessagesCompanion(
      id: Value(id),
      sender: sender == null && nullToAbsent
          ? const Value.absent()
          : Value(sender),
      body: Value(body),
      receivedAt: Value(receivedAt),
      provider: Value(provider),
      category: Value(category),
      messageType: Value(messageType),
      processingStatus: Value(processingStatus),
      source: Value(source),
      providerConfidence: Value(providerConfidence),
      bodyDeletedAt: bodyDeletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(bodyDeletedAt),
      parserVersion: parserVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(parserVersion),
      fingerprint: Value(fingerprint),
      createdAt: Value(createdAt),
    );
  }

  factory Message.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Message(
      id: serializer.fromJson<String>(json['id']),
      sender: serializer.fromJson<String?>(json['sender']),
      body: serializer.fromJson<String>(json['body']),
      receivedAt: serializer.fromJson<DateTime>(json['receivedAt']),
      provider: $MessagesTable.$converterprovider.fromJson(
        serializer.fromJson<String>(json['provider']),
      ),
      category: $MessagesTable.$convertercategory.fromJson(
        serializer.fromJson<String>(json['category']),
      ),
      messageType: $MessagesTable.$convertermessageType.fromJson(
        serializer.fromJson<String>(json['messageType']),
      ),
      processingStatus: $MessagesTable.$converterprocessingStatus.fromJson(
        serializer.fromJson<String>(json['processingStatus']),
      ),
      source: $MessagesTable.$convertersource.fromJson(
        serializer.fromJson<String>(json['source']),
      ),
      providerConfidence: $MessagesTable.$converterproviderConfidence.fromJson(
        serializer.fromJson<String>(json['providerConfidence']),
      ),
      bodyDeletedAt: serializer.fromJson<DateTime?>(json['bodyDeletedAt']),
      parserVersion: serializer.fromJson<String?>(json['parserVersion']),
      fingerprint: serializer.fromJson<String>(json['fingerprint']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sender': serializer.toJson<String?>(sender),
      'body': serializer.toJson<String>(body),
      'receivedAt': serializer.toJson<DateTime>(receivedAt),
      'provider': serializer.toJson<String>(
        $MessagesTable.$converterprovider.toJson(provider),
      ),
      'category': serializer.toJson<String>(
        $MessagesTable.$convertercategory.toJson(category),
      ),
      'messageType': serializer.toJson<String>(
        $MessagesTable.$convertermessageType.toJson(messageType),
      ),
      'processingStatus': serializer.toJson<String>(
        $MessagesTable.$converterprocessingStatus.toJson(processingStatus),
      ),
      'source': serializer.toJson<String>(
        $MessagesTable.$convertersource.toJson(source),
      ),
      'providerConfidence': serializer.toJson<String>(
        $MessagesTable.$converterproviderConfidence.toJson(providerConfidence),
      ),
      'bodyDeletedAt': serializer.toJson<DateTime?>(bodyDeletedAt),
      'parserVersion': serializer.toJson<String?>(parserVersion),
      'fingerprint': serializer.toJson<String>(fingerprint),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Message copyWith({
    String? id,
    Value<String?> sender = const Value.absent(),
    String? body,
    DateTime? receivedAt,
    ProviderType? provider,
    MessageCategory? category,
    MessageType? messageType,
    ParseStatus? processingStatus,
    MessageSource? source,
    ProviderConfidence? providerConfidence,
    Value<DateTime?> bodyDeletedAt = const Value.absent(),
    Value<String?> parserVersion = const Value.absent(),
    String? fingerprint,
    DateTime? createdAt,
  }) => Message(
    id: id ?? this.id,
    sender: sender.present ? sender.value : this.sender,
    body: body ?? this.body,
    receivedAt: receivedAt ?? this.receivedAt,
    provider: provider ?? this.provider,
    category: category ?? this.category,
    messageType: messageType ?? this.messageType,
    processingStatus: processingStatus ?? this.processingStatus,
    source: source ?? this.source,
    providerConfidence: providerConfidence ?? this.providerConfidence,
    bodyDeletedAt: bodyDeletedAt.present
        ? bodyDeletedAt.value
        : this.bodyDeletedAt,
    parserVersion: parserVersion.present
        ? parserVersion.value
        : this.parserVersion,
    fingerprint: fingerprint ?? this.fingerprint,
    createdAt: createdAt ?? this.createdAt,
  );
  Message copyWithCompanion(MessagesCompanion data) {
    return Message(
      id: data.id.present ? data.id.value : this.id,
      sender: data.sender.present ? data.sender.value : this.sender,
      body: data.body.present ? data.body.value : this.body,
      receivedAt: data.receivedAt.present
          ? data.receivedAt.value
          : this.receivedAt,
      provider: data.provider.present ? data.provider.value : this.provider,
      category: data.category.present ? data.category.value : this.category,
      messageType: data.messageType.present
          ? data.messageType.value
          : this.messageType,
      processingStatus: data.processingStatus.present
          ? data.processingStatus.value
          : this.processingStatus,
      source: data.source.present ? data.source.value : this.source,
      providerConfidence: data.providerConfidence.present
          ? data.providerConfidence.value
          : this.providerConfidence,
      bodyDeletedAt: data.bodyDeletedAt.present
          ? data.bodyDeletedAt.value
          : this.bodyDeletedAt,
      parserVersion: data.parserVersion.present
          ? data.parserVersion.value
          : this.parserVersion,
      fingerprint: data.fingerprint.present
          ? data.fingerprint.value
          : this.fingerprint,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Message(')
          ..write('id: $id, ')
          ..write('sender: $sender, ')
          ..write('body: $body, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('provider: $provider, ')
          ..write('category: $category, ')
          ..write('messageType: $messageType, ')
          ..write('processingStatus: $processingStatus, ')
          ..write('source: $source, ')
          ..write('providerConfidence: $providerConfidence, ')
          ..write('bodyDeletedAt: $bodyDeletedAt, ')
          ..write('parserVersion: $parserVersion, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sender,
    body,
    receivedAt,
    provider,
    category,
    messageType,
    processingStatus,
    source,
    providerConfidence,
    bodyDeletedAt,
    parserVersion,
    fingerprint,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Message &&
          other.id == this.id &&
          other.sender == this.sender &&
          other.body == this.body &&
          other.receivedAt == this.receivedAt &&
          other.provider == this.provider &&
          other.category == this.category &&
          other.messageType == this.messageType &&
          other.processingStatus == this.processingStatus &&
          other.source == this.source &&
          other.providerConfidence == this.providerConfidence &&
          other.bodyDeletedAt == this.bodyDeletedAt &&
          other.parserVersion == this.parserVersion &&
          other.fingerprint == this.fingerprint &&
          other.createdAt == this.createdAt);
}

class MessagesCompanion extends UpdateCompanion<Message> {
  final Value<String> id;
  final Value<String?> sender;
  final Value<String> body;
  final Value<DateTime> receivedAt;
  final Value<ProviderType> provider;
  final Value<MessageCategory> category;
  final Value<MessageType> messageType;
  final Value<ParseStatus> processingStatus;
  final Value<MessageSource> source;
  final Value<ProviderConfidence> providerConfidence;
  final Value<DateTime?> bodyDeletedAt;
  final Value<String?> parserVersion;
  final Value<String> fingerprint;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const MessagesCompanion({
    this.id = const Value.absent(),
    this.sender = const Value.absent(),
    this.body = const Value.absent(),
    this.receivedAt = const Value.absent(),
    this.provider = const Value.absent(),
    this.category = const Value.absent(),
    this.messageType = const Value.absent(),
    this.processingStatus = const Value.absent(),
    this.source = const Value.absent(),
    this.providerConfidence = const Value.absent(),
    this.bodyDeletedAt = const Value.absent(),
    this.parserVersion = const Value.absent(),
    this.fingerprint = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MessagesCompanion.insert({
    required String id,
    this.sender = const Value.absent(),
    required String body,
    required DateTime receivedAt,
    required ProviderType provider,
    required MessageCategory category,
    required MessageType messageType,
    required ParseStatus processingStatus,
    required MessageSource source,
    required ProviderConfidence providerConfidence,
    this.bodyDeletedAt = const Value.absent(),
    this.parserVersion = const Value.absent(),
    required String fingerprint,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       body = Value(body),
       receivedAt = Value(receivedAt),
       provider = Value(provider),
       category = Value(category),
       messageType = Value(messageType),
       processingStatus = Value(processingStatus),
       source = Value(source),
       providerConfidence = Value(providerConfidence),
       fingerprint = Value(fingerprint),
       createdAt = Value(createdAt);
  static Insertable<Message> custom({
    Expression<String>? id,
    Expression<String>? sender,
    Expression<String>? body,
    Expression<int>? receivedAt,
    Expression<String>? provider,
    Expression<String>? category,
    Expression<String>? messageType,
    Expression<String>? processingStatus,
    Expression<String>? source,
    Expression<String>? providerConfidence,
    Expression<int>? bodyDeletedAt,
    Expression<String>? parserVersion,
    Expression<String>? fingerprint,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sender != null) 'sender': sender,
      if (body != null) 'body': body,
      if (receivedAt != null) 'received_at': receivedAt,
      if (provider != null) 'provider': provider,
      if (category != null) 'category': category,
      if (messageType != null) 'message_type': messageType,
      if (processingStatus != null) 'processing_status': processingStatus,
      if (source != null) 'source': source,
      if (providerConfidence != null) 'provider_confidence': providerConfidence,
      if (bodyDeletedAt != null) 'body_deleted_at': bodyDeletedAt,
      if (parserVersion != null) 'parser_version': parserVersion,
      if (fingerprint != null) 'fingerprint': fingerprint,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MessagesCompanion copyWith({
    Value<String>? id,
    Value<String?>? sender,
    Value<String>? body,
    Value<DateTime>? receivedAt,
    Value<ProviderType>? provider,
    Value<MessageCategory>? category,
    Value<MessageType>? messageType,
    Value<ParseStatus>? processingStatus,
    Value<MessageSource>? source,
    Value<ProviderConfidence>? providerConfidence,
    Value<DateTime?>? bodyDeletedAt,
    Value<String?>? parserVersion,
    Value<String>? fingerprint,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return MessagesCompanion(
      id: id ?? this.id,
      sender: sender ?? this.sender,
      body: body ?? this.body,
      receivedAt: receivedAt ?? this.receivedAt,
      provider: provider ?? this.provider,
      category: category ?? this.category,
      messageType: messageType ?? this.messageType,
      processingStatus: processingStatus ?? this.processingStatus,
      source: source ?? this.source,
      providerConfidence: providerConfidence ?? this.providerConfidence,
      bodyDeletedAt: bodyDeletedAt ?? this.bodyDeletedAt,
      parserVersion: parserVersion ?? this.parserVersion,
      fingerprint: fingerprint ?? this.fingerprint,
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
    if (sender.present) {
      map['sender'] = Variable<String>(sender.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (receivedAt.present) {
      map['received_at'] = Variable<int>(
        $MessagesTable.$converterreceivedAt.toSql(receivedAt.value),
      );
    }
    if (provider.present) {
      map['provider'] = Variable<String>(
        $MessagesTable.$converterprovider.toSql(provider.value),
      );
    }
    if (category.present) {
      map['category'] = Variable<String>(
        $MessagesTable.$convertercategory.toSql(category.value),
      );
    }
    if (messageType.present) {
      map['message_type'] = Variable<String>(
        $MessagesTable.$convertermessageType.toSql(messageType.value),
      );
    }
    if (processingStatus.present) {
      map['processing_status'] = Variable<String>(
        $MessagesTable.$converterprocessingStatus.toSql(processingStatus.value),
      );
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $MessagesTable.$convertersource.toSql(source.value),
      );
    }
    if (providerConfidence.present) {
      map['provider_confidence'] = Variable<String>(
        $MessagesTable.$converterproviderConfidence.toSql(
          providerConfidence.value,
        ),
      );
    }
    if (bodyDeletedAt.present) {
      map['body_deleted_at'] = Variable<int>(
        $MessagesTable.$converterbodyDeletedAtn.toSql(bodyDeletedAt.value),
      );
    }
    if (parserVersion.present) {
      map['parser_version'] = Variable<String>(parserVersion.value);
    }
    if (fingerprint.present) {
      map['fingerprint'] = Variable<String>(fingerprint.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $MessagesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MessagesCompanion(')
          ..write('id: $id, ')
          ..write('sender: $sender, ')
          ..write('body: $body, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('provider: $provider, ')
          ..write('category: $category, ')
          ..write('messageType: $messageType, ')
          ..write('processingStatus: $processingStatus, ')
          ..write('source: $source, ')
          ..write('providerConfidence: $providerConfidence, ')
          ..write('bodyDeletedAt: $bodyDeletedAt, ')
          ..write('parserVersion: $parserVersion, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, Category> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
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
  @override
  late final GeneratedColumnWithTypeConverter<CategoryKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CategoryKind>($CategoriesTable.$converterkind);
  static const VerificationMeta _iconKeyMeta = const VerificationMeta(
    'iconKey',
  );
  @override
  late final GeneratedColumn<String> iconKey = GeneratedColumn<String>(
    'icon_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorValueMeta = const VerificationMeta(
    'colorValue',
  );
  @override
  late final GeneratedColumn<int> colorValue = GeneratedColumn<int>(
    'color_value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isBuiltInMeta = const VerificationMeta(
    'isBuiltIn',
  );
  @override
  late final GeneratedColumn<bool> isBuiltIn = GeneratedColumn<bool>(
    'is_built_in',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_built_in" IN (0, 1))',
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
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($CategoriesTable.$convertercreatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    kind,
    iconKey,
    colorValue,
    isBuiltIn,
    sortOrder,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<Category> instance, {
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
    if (data.containsKey('icon_key')) {
      context.handle(
        _iconKeyMeta,
        iconKey.isAcceptableOrUnknown(data['icon_key']!, _iconKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_iconKeyMeta);
    }
    if (data.containsKey('color_value')) {
      context.handle(
        _colorValueMeta,
        colorValue.isAcceptableOrUnknown(data['color_value']!, _colorValueMeta),
      );
    } else if (isInserting) {
      context.missing(_colorValueMeta);
    }
    if (data.containsKey('is_built_in')) {
      context.handle(
        _isBuiltInMeta,
        isBuiltIn.isAcceptableOrUnknown(data['is_built_in']!, _isBuiltInMeta),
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
  Category map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Category(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      kind: $CategoriesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      iconKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_key'],
      )!,
      colorValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_value'],
      )!,
      isBuiltIn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_built_in'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: $CategoriesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CategoryKind, String, String> $converterkind =
      const EnumNameConverter<CategoryKind>(CategoryKind.values);
  static TypeConverter<DateTime, int> $convertercreatedAt =
      const DateTimeMillisConverter();
}

class Category extends DataClass implements Insertable<Category> {
  final String id;
  final String name;
  final CategoryKind kind;
  final String iconKey;

  /// ARGB, stored rather than derived, so renaming a category does not
  /// change the colour it has had in every chart.
  final int colorValue;

  /// Built-ins can be renamed and recoloured but not deleted: a transaction
  /// pointing at a category that vanished would silently lose its meaning.
  final bool isBuiltIn;
  final int sortOrder;
  final DateTime createdAt;
  const Category({
    required this.id,
    required this.name,
    required this.kind,
    required this.iconKey,
    required this.colorValue,
    required this.isBuiltIn,
    required this.sortOrder,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    {
      map['kind'] = Variable<String>(
        $CategoriesTable.$converterkind.toSql(kind),
      );
    }
    map['icon_key'] = Variable<String>(iconKey);
    map['color_value'] = Variable<int>(colorValue);
    map['is_built_in'] = Variable<bool>(isBuiltIn);
    map['sort_order'] = Variable<int>(sortOrder);
    {
      map['created_at'] = Variable<int>(
        $CategoriesTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      name: Value(name),
      kind: Value(kind),
      iconKey: Value(iconKey),
      colorValue: Value(colorValue),
      isBuiltIn: Value(isBuiltIn),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
    );
  }

  factory Category.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Category(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      kind: $CategoriesTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      iconKey: serializer.fromJson<String>(json['iconKey']),
      colorValue: serializer.fromJson<int>(json['colorValue']),
      isBuiltIn: serializer.fromJson<bool>(json['isBuiltIn']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(
        $CategoriesTable.$converterkind.toJson(kind),
      ),
      'iconKey': serializer.toJson<String>(iconKey),
      'colorValue': serializer.toJson<int>(colorValue),
      'isBuiltIn': serializer.toJson<bool>(isBuiltIn),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Category copyWith({
    String? id,
    String? name,
    CategoryKind? kind,
    String? iconKey,
    int? colorValue,
    bool? isBuiltIn,
    int? sortOrder,
    DateTime? createdAt,
  }) => Category(
    id: id ?? this.id,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    iconKey: iconKey ?? this.iconKey,
    colorValue: colorValue ?? this.colorValue,
    isBuiltIn: isBuiltIn ?? this.isBuiltIn,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
  );
  Category copyWithCompanion(CategoriesCompanion data) {
    return Category(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      colorValue: data.colorValue.present
          ? data.colorValue.value
          : this.colorValue,
      isBuiltIn: data.isBuiltIn.present ? data.isBuiltIn.value : this.isBuiltIn,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Category(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('iconKey: $iconKey, ')
          ..write('colorValue: $colorValue, ')
          ..write('isBuiltIn: $isBuiltIn, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    kind,
    iconKey,
    colorValue,
    isBuiltIn,
    sortOrder,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Category &&
          other.id == this.id &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.iconKey == this.iconKey &&
          other.colorValue == this.colorValue &&
          other.isBuiltIn == this.isBuiltIn &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt);
}

class CategoriesCompanion extends UpdateCompanion<Category> {
  final Value<String> id;
  final Value<String> name;
  final Value<CategoryKind> kind;
  final Value<String> iconKey;
  final Value<int> colorValue;
  final Value<bool> isBuiltIn;
  final Value<int> sortOrder;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.colorValue = const Value.absent(),
    this.isBuiltIn = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String id,
    required String name,
    required CategoryKind kind,
    required String iconKey,
    required int colorValue,
    this.isBuiltIn = const Value.absent(),
    this.sortOrder = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       kind = Value(kind),
       iconKey = Value(iconKey),
       colorValue = Value(colorValue),
       createdAt = Value(createdAt);
  static Insertable<Category> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<String>? iconKey,
    Expression<int>? colorValue,
    Expression<bool>? isBuiltIn,
    Expression<int>? sortOrder,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (iconKey != null) 'icon_key': iconKey,
      if (colorValue != null) 'color_value': colorValue,
      if (isBuiltIn != null) 'is_built_in': isBuiltIn,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<CategoryKind>? kind,
    Value<String>? iconKey,
    Value<int>? colorValue,
    Value<bool>? isBuiltIn,
    Value<int>? sortOrder,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      isBuiltIn: isBuiltIn ?? this.isBuiltIn,
      sortOrder: sortOrder ?? this.sortOrder,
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
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $CategoriesTable.$converterkind.toSql(kind.value),
      );
    }
    if (iconKey.present) {
      map['icon_key'] = Variable<String>(iconKey.value);
    }
    if (colorValue.present) {
      map['color_value'] = Variable<int>(colorValue.value);
    }
    if (isBuiltIn.present) {
      map['is_built_in'] = Variable<bool>(isBuiltIn.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $CategoriesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('iconKey: $iconKey, ')
          ..write('colorValue: $colorValue, ')
          ..write('isBuiltIn: $isBuiltIn, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TransactionsTable extends Transactions
    with TableInfo<$TransactionsTable, Transaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _messageIdMeta = const VerificationMeta(
    'messageId',
  );
  @override
  late final GeneratedColumn<String> messageId = GeneratedColumn<String>(
    'message_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES messages (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<ProviderType, String> provider =
      GeneratedColumn<String>(
        'provider',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ProviderType>($TransactionsTable.$converterprovider);
  @override
  late final GeneratedColumnWithTypeConverter<TransactionDirection, String>
  transactionType =
      GeneratedColumn<String>(
        'transaction_type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TransactionDirection>(
        $TransactionsTable.$convertertransactionType,
      );
  static const VerificationMeta _amountMinorMeta = const VerificationMeta(
    'amountMinor',
  );
  @override
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
    defaultValue: const Constant('ETB'),
  );
  static const VerificationMeta _feeMinorMeta = const VerificationMeta(
    'feeMinor',
  );
  @override
  late final GeneratedColumn<int> feeMinor = GeneratedColumn<int>(
    'fee_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _taxMinorMeta = const VerificationMeta(
    'taxMinor',
  );
  @override
  late final GeneratedColumn<int> taxMinor = GeneratedColumn<int>(
    'tax_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _otherChargesMinorMeta = const VerificationMeta(
    'otherChargesMinor',
  );
  @override
  late final GeneratedColumn<int> otherChargesMinor = GeneratedColumn<int>(
    'other_charges_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalDebitMinorMeta = const VerificationMeta(
    'totalDebitMinor',
  );
  @override
  late final GeneratedColumn<int> totalDebitMinor = GeneratedColumn<int>(
    'total_debit_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _counterpartyNameMeta = const VerificationMeta(
    'counterpartyName',
  );
  @override
  late final GeneratedColumn<String> counterpartyName = GeneratedColumn<String>(
    'counterparty_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _counterpartyPhoneMeta = const VerificationMeta(
    'counterpartyPhone',
  );
  @override
  late final GeneratedColumn<String> counterpartyPhone =
      GeneratedColumn<String>(
        'counterparty_phone',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _accountRefMeta = const VerificationMeta(
    'accountRef',
  );
  @override
  late final GeneratedColumn<String> accountRef = GeneratedColumn<String>(
    'account_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reportedBalanceMinorMeta =
      const VerificationMeta('reportedBalanceMinor');
  @override
  late final GeneratedColumn<int> reportedBalanceMinor = GeneratedColumn<int>(
    'reported_balance_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> transactionAt =
      GeneratedColumn<int>(
        'transaction_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($TransactionsTable.$convertertransactionAtn);
  static const VerificationMeta _referenceMeta = const VerificationMeta(
    'reference',
  );
  @override
  late final GeneratedColumn<String> reference = GeneratedColumn<String>(
    'reference',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _remarkMeta = const VerificationMeta('remark');
  @override
  late final GeneratedColumn<String> remark = GeneratedColumn<String>(
    'remark',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TransactionsTable.$convertercreatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    messageId,
    provider,
    transactionType,
    amountMinor,
    currency,
    feeMinor,
    taxMinor,
    otherChargesMinor,
    totalDebitMinor,
    counterpartyName,
    counterpartyPhone,
    accountRef,
    reportedBalanceMinor,
    transactionAt,
    reference,
    categoryId,
    remark,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Transaction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('message_id')) {
      context.handle(
        _messageIdMeta,
        messageId.isAcceptableOrUnknown(data['message_id']!, _messageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_messageIdMeta);
    }
    if (data.containsKey('amount_minor')) {
      context.handle(
        _amountMinorMeta,
        amountMinor.isAcceptableOrUnknown(
          data['amount_minor']!,
          _amountMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountMinorMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('fee_minor')) {
      context.handle(
        _feeMinorMeta,
        feeMinor.isAcceptableOrUnknown(data['fee_minor']!, _feeMinorMeta),
      );
    }
    if (data.containsKey('tax_minor')) {
      context.handle(
        _taxMinorMeta,
        taxMinor.isAcceptableOrUnknown(data['tax_minor']!, _taxMinorMeta),
      );
    }
    if (data.containsKey('other_charges_minor')) {
      context.handle(
        _otherChargesMinorMeta,
        otherChargesMinor.isAcceptableOrUnknown(
          data['other_charges_minor']!,
          _otherChargesMinorMeta,
        ),
      );
    }
    if (data.containsKey('total_debit_minor')) {
      context.handle(
        _totalDebitMinorMeta,
        totalDebitMinor.isAcceptableOrUnknown(
          data['total_debit_minor']!,
          _totalDebitMinorMeta,
        ),
      );
    }
    if (data.containsKey('counterparty_name')) {
      context.handle(
        _counterpartyNameMeta,
        counterpartyName.isAcceptableOrUnknown(
          data['counterparty_name']!,
          _counterpartyNameMeta,
        ),
      );
    }
    if (data.containsKey('counterparty_phone')) {
      context.handle(
        _counterpartyPhoneMeta,
        counterpartyPhone.isAcceptableOrUnknown(
          data['counterparty_phone']!,
          _counterpartyPhoneMeta,
        ),
      );
    }
    if (data.containsKey('account_ref')) {
      context.handle(
        _accountRefMeta,
        accountRef.isAcceptableOrUnknown(data['account_ref']!, _accountRefMeta),
      );
    }
    if (data.containsKey('reported_balance_minor')) {
      context.handle(
        _reportedBalanceMinorMeta,
        reportedBalanceMinor.isAcceptableOrUnknown(
          data['reported_balance_minor']!,
          _reportedBalanceMinorMeta,
        ),
      );
    }
    if (data.containsKey('reference')) {
      context.handle(
        _referenceMeta,
        reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta),
      );
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('remark')) {
      context.handle(
        _remarkMeta,
        remark.isAcceptableOrUnknown(data['remark']!, _remarkMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Transaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Transaction(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      messageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message_id'],
      )!,
      provider: $TransactionsTable.$converterprovider.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}provider'],
        )!,
      ),
      transactionType: $TransactionsTable.$convertertransactionType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}transaction_type'],
        )!,
      ),
      amountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_minor'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      feeMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fee_minor'],
      ),
      taxMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tax_minor'],
      ),
      otherChargesMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}other_charges_minor'],
      ),
      totalDebitMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_debit_minor'],
      ),
      counterpartyName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}counterparty_name'],
      ),
      counterpartyPhone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}counterparty_phone'],
      ),
      accountRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_ref'],
      ),
      reportedBalanceMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reported_balance_minor'],
      ),
      transactionAt: $TransactionsTable.$convertertransactionAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}transaction_at'],
        ),
      ),
      reference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference'],
      ),
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      remark: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remark'],
      ),
      createdAt: $TransactionsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
    );
  }

  @override
  $TransactionsTable createAlias(String alias) {
    return $TransactionsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ProviderType, String, String> $converterprovider =
      const EnumNameConverter<ProviderType>(ProviderType.values);
  static JsonTypeConverter2<TransactionDirection, String, String>
  $convertertransactionType = const EnumNameConverter<TransactionDirection>(
    TransactionDirection.values,
  );
  static TypeConverter<DateTime, int> $convertertransactionAt =
      const DateTimeMillisConverter();
  static TypeConverter<DateTime?, int?> $convertertransactionAtn =
      NullAwareTypeConverter.wrap($convertertransactionAt);
  static TypeConverter<DateTime, int> $convertercreatedAt =
      const DateTimeMillisConverter();
}

class Transaction extends DataClass implements Insertable<Transaction> {
  final String id;
  final String messageId;
  final ProviderType provider;
  final TransactionDirection transactionType;
  final int amountMinor;
  final String currency;
  final int? feeMinor;
  final int? taxMinor;
  final int? otherChargesMinor;

  /// Only set when the message stated the charges it is made of.
  final int? totalDebitMinor;
  final String? counterpartyName;

  /// Kept masked exactly as the provider sent it; the app never unmasks.
  final String? counterpartyPhone;

  /// Which of the user's own accounts moved, as the bank masked it. People
  /// hold several accounts at one bank, and a balance belongs to one of them.
  final String? accountRef;

  /// The balance the provider reported in this message. Not a live balance.
  final int? reportedBalanceMinor;
  final DateTime? transactionAt;
  final String? reference;

  /// What the money was for, as the user decided. Null means nobody has said
  /// yet — which is a real state the UI has to show, not a zero.
  ///
  /// Set to null rather than cascading if the category is deleted: losing a
  /// label is not a reason to lose the transaction.
  final String? categoryId;

  /// The note the user attached when they made the transfer, where the
  /// provider echoed it back. The best category signal there is: written by
  /// the person who knew what the money was for, as they spent it.
  final String? remark;
  final DateTime createdAt;
  const Transaction({
    required this.id,
    required this.messageId,
    required this.provider,
    required this.transactionType,
    required this.amountMinor,
    required this.currency,
    this.feeMinor,
    this.taxMinor,
    this.otherChargesMinor,
    this.totalDebitMinor,
    this.counterpartyName,
    this.counterpartyPhone,
    this.accountRef,
    this.reportedBalanceMinor,
    this.transactionAt,
    this.reference,
    this.categoryId,
    this.remark,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['message_id'] = Variable<String>(messageId);
    {
      map['provider'] = Variable<String>(
        $TransactionsTable.$converterprovider.toSql(provider),
      );
    }
    {
      map['transaction_type'] = Variable<String>(
        $TransactionsTable.$convertertransactionType.toSql(transactionType),
      );
    }
    map['amount_minor'] = Variable<int>(amountMinor);
    map['currency'] = Variable<String>(currency);
    if (!nullToAbsent || feeMinor != null) {
      map['fee_minor'] = Variable<int>(feeMinor);
    }
    if (!nullToAbsent || taxMinor != null) {
      map['tax_minor'] = Variable<int>(taxMinor);
    }
    if (!nullToAbsent || otherChargesMinor != null) {
      map['other_charges_minor'] = Variable<int>(otherChargesMinor);
    }
    if (!nullToAbsent || totalDebitMinor != null) {
      map['total_debit_minor'] = Variable<int>(totalDebitMinor);
    }
    if (!nullToAbsent || counterpartyName != null) {
      map['counterparty_name'] = Variable<String>(counterpartyName);
    }
    if (!nullToAbsent || counterpartyPhone != null) {
      map['counterparty_phone'] = Variable<String>(counterpartyPhone);
    }
    if (!nullToAbsent || accountRef != null) {
      map['account_ref'] = Variable<String>(accountRef);
    }
    if (!nullToAbsent || reportedBalanceMinor != null) {
      map['reported_balance_minor'] = Variable<int>(reportedBalanceMinor);
    }
    if (!nullToAbsent || transactionAt != null) {
      map['transaction_at'] = Variable<int>(
        $TransactionsTable.$convertertransactionAtn.toSql(transactionAt),
      );
    }
    if (!nullToAbsent || reference != null) {
      map['reference'] = Variable<String>(reference);
    }
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    if (!nullToAbsent || remark != null) {
      map['remark'] = Variable<String>(remark);
    }
    {
      map['created_at'] = Variable<int>(
        $TransactionsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    return map;
  }

  TransactionsCompanion toCompanion(bool nullToAbsent) {
    return TransactionsCompanion(
      id: Value(id),
      messageId: Value(messageId),
      provider: Value(provider),
      transactionType: Value(transactionType),
      amountMinor: Value(amountMinor),
      currency: Value(currency),
      feeMinor: feeMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(feeMinor),
      taxMinor: taxMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(taxMinor),
      otherChargesMinor: otherChargesMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(otherChargesMinor),
      totalDebitMinor: totalDebitMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(totalDebitMinor),
      counterpartyName: counterpartyName == null && nullToAbsent
          ? const Value.absent()
          : Value(counterpartyName),
      counterpartyPhone: counterpartyPhone == null && nullToAbsent
          ? const Value.absent()
          : Value(counterpartyPhone),
      accountRef: accountRef == null && nullToAbsent
          ? const Value.absent()
          : Value(accountRef),
      reportedBalanceMinor: reportedBalanceMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(reportedBalanceMinor),
      transactionAt: transactionAt == null && nullToAbsent
          ? const Value.absent()
          : Value(transactionAt),
      reference: reference == null && nullToAbsent
          ? const Value.absent()
          : Value(reference),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      remark: remark == null && nullToAbsent
          ? const Value.absent()
          : Value(remark),
      createdAt: Value(createdAt),
    );
  }

  factory Transaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Transaction(
      id: serializer.fromJson<String>(json['id']),
      messageId: serializer.fromJson<String>(json['messageId']),
      provider: $TransactionsTable.$converterprovider.fromJson(
        serializer.fromJson<String>(json['provider']),
      ),
      transactionType: $TransactionsTable.$convertertransactionType.fromJson(
        serializer.fromJson<String>(json['transactionType']),
      ),
      amountMinor: serializer.fromJson<int>(json['amountMinor']),
      currency: serializer.fromJson<String>(json['currency']),
      feeMinor: serializer.fromJson<int?>(json['feeMinor']),
      taxMinor: serializer.fromJson<int?>(json['taxMinor']),
      otherChargesMinor: serializer.fromJson<int?>(json['otherChargesMinor']),
      totalDebitMinor: serializer.fromJson<int?>(json['totalDebitMinor']),
      counterpartyName: serializer.fromJson<String?>(json['counterpartyName']),
      counterpartyPhone: serializer.fromJson<String?>(
        json['counterpartyPhone'],
      ),
      accountRef: serializer.fromJson<String?>(json['accountRef']),
      reportedBalanceMinor: serializer.fromJson<int?>(
        json['reportedBalanceMinor'],
      ),
      transactionAt: serializer.fromJson<DateTime?>(json['transactionAt']),
      reference: serializer.fromJson<String?>(json['reference']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      remark: serializer.fromJson<String?>(json['remark']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'messageId': serializer.toJson<String>(messageId),
      'provider': serializer.toJson<String>(
        $TransactionsTable.$converterprovider.toJson(provider),
      ),
      'transactionType': serializer.toJson<String>(
        $TransactionsTable.$convertertransactionType.toJson(transactionType),
      ),
      'amountMinor': serializer.toJson<int>(amountMinor),
      'currency': serializer.toJson<String>(currency),
      'feeMinor': serializer.toJson<int?>(feeMinor),
      'taxMinor': serializer.toJson<int?>(taxMinor),
      'otherChargesMinor': serializer.toJson<int?>(otherChargesMinor),
      'totalDebitMinor': serializer.toJson<int?>(totalDebitMinor),
      'counterpartyName': serializer.toJson<String?>(counterpartyName),
      'counterpartyPhone': serializer.toJson<String?>(counterpartyPhone),
      'accountRef': serializer.toJson<String?>(accountRef),
      'reportedBalanceMinor': serializer.toJson<int?>(reportedBalanceMinor),
      'transactionAt': serializer.toJson<DateTime?>(transactionAt),
      'reference': serializer.toJson<String?>(reference),
      'categoryId': serializer.toJson<String?>(categoryId),
      'remark': serializer.toJson<String?>(remark),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Transaction copyWith({
    String? id,
    String? messageId,
    ProviderType? provider,
    TransactionDirection? transactionType,
    int? amountMinor,
    String? currency,
    Value<int?> feeMinor = const Value.absent(),
    Value<int?> taxMinor = const Value.absent(),
    Value<int?> otherChargesMinor = const Value.absent(),
    Value<int?> totalDebitMinor = const Value.absent(),
    Value<String?> counterpartyName = const Value.absent(),
    Value<String?> counterpartyPhone = const Value.absent(),
    Value<String?> accountRef = const Value.absent(),
    Value<int?> reportedBalanceMinor = const Value.absent(),
    Value<DateTime?> transactionAt = const Value.absent(),
    Value<String?> reference = const Value.absent(),
    Value<String?> categoryId = const Value.absent(),
    Value<String?> remark = const Value.absent(),
    DateTime? createdAt,
  }) => Transaction(
    id: id ?? this.id,
    messageId: messageId ?? this.messageId,
    provider: provider ?? this.provider,
    transactionType: transactionType ?? this.transactionType,
    amountMinor: amountMinor ?? this.amountMinor,
    currency: currency ?? this.currency,
    feeMinor: feeMinor.present ? feeMinor.value : this.feeMinor,
    taxMinor: taxMinor.present ? taxMinor.value : this.taxMinor,
    otherChargesMinor: otherChargesMinor.present
        ? otherChargesMinor.value
        : this.otherChargesMinor,
    totalDebitMinor: totalDebitMinor.present
        ? totalDebitMinor.value
        : this.totalDebitMinor,
    counterpartyName: counterpartyName.present
        ? counterpartyName.value
        : this.counterpartyName,
    counterpartyPhone: counterpartyPhone.present
        ? counterpartyPhone.value
        : this.counterpartyPhone,
    accountRef: accountRef.present ? accountRef.value : this.accountRef,
    reportedBalanceMinor: reportedBalanceMinor.present
        ? reportedBalanceMinor.value
        : this.reportedBalanceMinor,
    transactionAt: transactionAt.present
        ? transactionAt.value
        : this.transactionAt,
    reference: reference.present ? reference.value : this.reference,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    remark: remark.present ? remark.value : this.remark,
    createdAt: createdAt ?? this.createdAt,
  );
  Transaction copyWithCompanion(TransactionsCompanion data) {
    return Transaction(
      id: data.id.present ? data.id.value : this.id,
      messageId: data.messageId.present ? data.messageId.value : this.messageId,
      provider: data.provider.present ? data.provider.value : this.provider,
      transactionType: data.transactionType.present
          ? data.transactionType.value
          : this.transactionType,
      amountMinor: data.amountMinor.present
          ? data.amountMinor.value
          : this.amountMinor,
      currency: data.currency.present ? data.currency.value : this.currency,
      feeMinor: data.feeMinor.present ? data.feeMinor.value : this.feeMinor,
      taxMinor: data.taxMinor.present ? data.taxMinor.value : this.taxMinor,
      otherChargesMinor: data.otherChargesMinor.present
          ? data.otherChargesMinor.value
          : this.otherChargesMinor,
      totalDebitMinor: data.totalDebitMinor.present
          ? data.totalDebitMinor.value
          : this.totalDebitMinor,
      counterpartyName: data.counterpartyName.present
          ? data.counterpartyName.value
          : this.counterpartyName,
      counterpartyPhone: data.counterpartyPhone.present
          ? data.counterpartyPhone.value
          : this.counterpartyPhone,
      accountRef: data.accountRef.present
          ? data.accountRef.value
          : this.accountRef,
      reportedBalanceMinor: data.reportedBalanceMinor.present
          ? data.reportedBalanceMinor.value
          : this.reportedBalanceMinor,
      transactionAt: data.transactionAt.present
          ? data.transactionAt.value
          : this.transactionAt,
      reference: data.reference.present ? data.reference.value : this.reference,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      remark: data.remark.present ? data.remark.value : this.remark,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Transaction(')
          ..write('id: $id, ')
          ..write('messageId: $messageId, ')
          ..write('provider: $provider, ')
          ..write('transactionType: $transactionType, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('currency: $currency, ')
          ..write('feeMinor: $feeMinor, ')
          ..write('taxMinor: $taxMinor, ')
          ..write('otherChargesMinor: $otherChargesMinor, ')
          ..write('totalDebitMinor: $totalDebitMinor, ')
          ..write('counterpartyName: $counterpartyName, ')
          ..write('counterpartyPhone: $counterpartyPhone, ')
          ..write('accountRef: $accountRef, ')
          ..write('reportedBalanceMinor: $reportedBalanceMinor, ')
          ..write('transactionAt: $transactionAt, ')
          ..write('reference: $reference, ')
          ..write('categoryId: $categoryId, ')
          ..write('remark: $remark, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    messageId,
    provider,
    transactionType,
    amountMinor,
    currency,
    feeMinor,
    taxMinor,
    otherChargesMinor,
    totalDebitMinor,
    counterpartyName,
    counterpartyPhone,
    accountRef,
    reportedBalanceMinor,
    transactionAt,
    reference,
    categoryId,
    remark,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Transaction &&
          other.id == this.id &&
          other.messageId == this.messageId &&
          other.provider == this.provider &&
          other.transactionType == this.transactionType &&
          other.amountMinor == this.amountMinor &&
          other.currency == this.currency &&
          other.feeMinor == this.feeMinor &&
          other.taxMinor == this.taxMinor &&
          other.otherChargesMinor == this.otherChargesMinor &&
          other.totalDebitMinor == this.totalDebitMinor &&
          other.counterpartyName == this.counterpartyName &&
          other.counterpartyPhone == this.counterpartyPhone &&
          other.accountRef == this.accountRef &&
          other.reportedBalanceMinor == this.reportedBalanceMinor &&
          other.transactionAt == this.transactionAt &&
          other.reference == this.reference &&
          other.categoryId == this.categoryId &&
          other.remark == this.remark &&
          other.createdAt == this.createdAt);
}

class TransactionsCompanion extends UpdateCompanion<Transaction> {
  final Value<String> id;
  final Value<String> messageId;
  final Value<ProviderType> provider;
  final Value<TransactionDirection> transactionType;
  final Value<int> amountMinor;
  final Value<String> currency;
  final Value<int?> feeMinor;
  final Value<int?> taxMinor;
  final Value<int?> otherChargesMinor;
  final Value<int?> totalDebitMinor;
  final Value<String?> counterpartyName;
  final Value<String?> counterpartyPhone;
  final Value<String?> accountRef;
  final Value<int?> reportedBalanceMinor;
  final Value<DateTime?> transactionAt;
  final Value<String?> reference;
  final Value<String?> categoryId;
  final Value<String?> remark;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const TransactionsCompanion({
    this.id = const Value.absent(),
    this.messageId = const Value.absent(),
    this.provider = const Value.absent(),
    this.transactionType = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.currency = const Value.absent(),
    this.feeMinor = const Value.absent(),
    this.taxMinor = const Value.absent(),
    this.otherChargesMinor = const Value.absent(),
    this.totalDebitMinor = const Value.absent(),
    this.counterpartyName = const Value.absent(),
    this.counterpartyPhone = const Value.absent(),
    this.accountRef = const Value.absent(),
    this.reportedBalanceMinor = const Value.absent(),
    this.transactionAt = const Value.absent(),
    this.reference = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.remark = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionsCompanion.insert({
    required String id,
    required String messageId,
    required ProviderType provider,
    required TransactionDirection transactionType,
    required int amountMinor,
    this.currency = const Value.absent(),
    this.feeMinor = const Value.absent(),
    this.taxMinor = const Value.absent(),
    this.otherChargesMinor = const Value.absent(),
    this.totalDebitMinor = const Value.absent(),
    this.counterpartyName = const Value.absent(),
    this.counterpartyPhone = const Value.absent(),
    this.accountRef = const Value.absent(),
    this.reportedBalanceMinor = const Value.absent(),
    this.transactionAt = const Value.absent(),
    this.reference = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.remark = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       messageId = Value(messageId),
       provider = Value(provider),
       transactionType = Value(transactionType),
       amountMinor = Value(amountMinor),
       createdAt = Value(createdAt);
  static Insertable<Transaction> custom({
    Expression<String>? id,
    Expression<String>? messageId,
    Expression<String>? provider,
    Expression<String>? transactionType,
    Expression<int>? amountMinor,
    Expression<String>? currency,
    Expression<int>? feeMinor,
    Expression<int>? taxMinor,
    Expression<int>? otherChargesMinor,
    Expression<int>? totalDebitMinor,
    Expression<String>? counterpartyName,
    Expression<String>? counterpartyPhone,
    Expression<String>? accountRef,
    Expression<int>? reportedBalanceMinor,
    Expression<int>? transactionAt,
    Expression<String>? reference,
    Expression<String>? categoryId,
    Expression<String>? remark,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (messageId != null) 'message_id': messageId,
      if (provider != null) 'provider': provider,
      if (transactionType != null) 'transaction_type': transactionType,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (currency != null) 'currency': currency,
      if (feeMinor != null) 'fee_minor': feeMinor,
      if (taxMinor != null) 'tax_minor': taxMinor,
      if (otherChargesMinor != null) 'other_charges_minor': otherChargesMinor,
      if (totalDebitMinor != null) 'total_debit_minor': totalDebitMinor,
      if (counterpartyName != null) 'counterparty_name': counterpartyName,
      if (counterpartyPhone != null) 'counterparty_phone': counterpartyPhone,
      if (accountRef != null) 'account_ref': accountRef,
      if (reportedBalanceMinor != null)
        'reported_balance_minor': reportedBalanceMinor,
      if (transactionAt != null) 'transaction_at': transactionAt,
      if (reference != null) 'reference': reference,
      if (categoryId != null) 'category_id': categoryId,
      if (remark != null) 'remark': remark,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionsCompanion copyWith({
    Value<String>? id,
    Value<String>? messageId,
    Value<ProviderType>? provider,
    Value<TransactionDirection>? transactionType,
    Value<int>? amountMinor,
    Value<String>? currency,
    Value<int?>? feeMinor,
    Value<int?>? taxMinor,
    Value<int?>? otherChargesMinor,
    Value<int?>? totalDebitMinor,
    Value<String?>? counterpartyName,
    Value<String?>? counterpartyPhone,
    Value<String?>? accountRef,
    Value<int?>? reportedBalanceMinor,
    Value<DateTime?>? transactionAt,
    Value<String?>? reference,
    Value<String?>? categoryId,
    Value<String?>? remark,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return TransactionsCompanion(
      id: id ?? this.id,
      messageId: messageId ?? this.messageId,
      provider: provider ?? this.provider,
      transactionType: transactionType ?? this.transactionType,
      amountMinor: amountMinor ?? this.amountMinor,
      currency: currency ?? this.currency,
      feeMinor: feeMinor ?? this.feeMinor,
      taxMinor: taxMinor ?? this.taxMinor,
      otherChargesMinor: otherChargesMinor ?? this.otherChargesMinor,
      totalDebitMinor: totalDebitMinor ?? this.totalDebitMinor,
      counterpartyName: counterpartyName ?? this.counterpartyName,
      counterpartyPhone: counterpartyPhone ?? this.counterpartyPhone,
      accountRef: accountRef ?? this.accountRef,
      reportedBalanceMinor: reportedBalanceMinor ?? this.reportedBalanceMinor,
      transactionAt: transactionAt ?? this.transactionAt,
      reference: reference ?? this.reference,
      categoryId: categoryId ?? this.categoryId,
      remark: remark ?? this.remark,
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
    if (messageId.present) {
      map['message_id'] = Variable<String>(messageId.value);
    }
    if (provider.present) {
      map['provider'] = Variable<String>(
        $TransactionsTable.$converterprovider.toSql(provider.value),
      );
    }
    if (transactionType.present) {
      map['transaction_type'] = Variable<String>(
        $TransactionsTable.$convertertransactionType.toSql(
          transactionType.value,
        ),
      );
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (feeMinor.present) {
      map['fee_minor'] = Variable<int>(feeMinor.value);
    }
    if (taxMinor.present) {
      map['tax_minor'] = Variable<int>(taxMinor.value);
    }
    if (otherChargesMinor.present) {
      map['other_charges_minor'] = Variable<int>(otherChargesMinor.value);
    }
    if (totalDebitMinor.present) {
      map['total_debit_minor'] = Variable<int>(totalDebitMinor.value);
    }
    if (counterpartyName.present) {
      map['counterparty_name'] = Variable<String>(counterpartyName.value);
    }
    if (counterpartyPhone.present) {
      map['counterparty_phone'] = Variable<String>(counterpartyPhone.value);
    }
    if (accountRef.present) {
      map['account_ref'] = Variable<String>(accountRef.value);
    }
    if (reportedBalanceMinor.present) {
      map['reported_balance_minor'] = Variable<int>(reportedBalanceMinor.value);
    }
    if (transactionAt.present) {
      map['transaction_at'] = Variable<int>(
        $TransactionsTable.$convertertransactionAtn.toSql(transactionAt.value),
      );
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (remark.present) {
      map['remark'] = Variable<String>(remark.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $TransactionsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsCompanion(')
          ..write('id: $id, ')
          ..write('messageId: $messageId, ')
          ..write('provider: $provider, ')
          ..write('transactionType: $transactionType, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('currency: $currency, ')
          ..write('feeMinor: $feeMinor, ')
          ..write('taxMinor: $taxMinor, ')
          ..write('otherChargesMinor: $otherChargesMinor, ')
          ..write('totalDebitMinor: $totalDebitMinor, ')
          ..write('counterpartyName: $counterpartyName, ')
          ..write('counterpartyPhone: $counterpartyPhone, ')
          ..write('accountRef: $accountRef, ')
          ..write('reportedBalanceMinor: $reportedBalanceMinor, ')
          ..write('transactionAt: $transactionAt, ')
          ..write('reference: $reference, ')
          ..write('categoryId: $categoryId, ')
          ..write('remark: $remark, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PackageInstancesTable extends PackageInstances
    with TableInfo<$PackageInstancesTable, PackageInstance> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PackageInstancesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ProviderType, String> provider =
      GeneratedColumn<String>(
        'provider',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ProviderType>($PackageInstancesTable.$converterprovider);
  static const VerificationMeta _packageNameMeta = const VerificationMeta(
    'packageName',
  );
  @override
  late final GeneratedColumn<String> packageName = GeneratedColumn<String>(
    'package_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> activatedAt =
      GeneratedColumn<int>(
        'activated_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($PackageInstancesTable.$converteractivatedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> expiresAt =
      GeneratedColumn<int>(
        'expires_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($PackageInstancesTable.$converterexpiresAtn);
  @override
  late final GeneratedColumnWithTypeConverter<PackageStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PackageStatus>($PackageInstancesTable.$converterstatus);
  static const VerificationMeta _initialAmountThousandthsMeta =
      const VerificationMeta('initialAmountThousandths');
  @override
  late final GeneratedColumn<int> initialAmountThousandths =
      GeneratedColumn<int>(
        'initial_amount_thousandths',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($PackageInstancesTable.$convertercreatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    provider,
    packageName,
    activatedAt,
    expiresAt,
    status,
    initialAmountThousandths,
    unit,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'package_instances';
  @override
  VerificationContext validateIntegrity(
    Insertable<PackageInstance> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('package_name')) {
      context.handle(
        _packageNameMeta,
        packageName.isAcceptableOrUnknown(
          data['package_name']!,
          _packageNameMeta,
        ),
      );
    }
    if (data.containsKey('initial_amount_thousandths')) {
      context.handle(
        _initialAmountThousandthsMeta,
        initialAmountThousandths.isAcceptableOrUnknown(
          data['initial_amount_thousandths']!,
          _initialAmountThousandthsMeta,
        ),
      );
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PackageInstance map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PackageInstance(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      provider: $PackageInstancesTable.$converterprovider.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}provider'],
        )!,
      ),
      packageName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_name'],
      ),
      activatedAt: $PackageInstancesTable.$converteractivatedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}activated_at'],
        ),
      ),
      expiresAt: $PackageInstancesTable.$converterexpiresAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}expires_at'],
        ),
      ),
      status: $PackageInstancesTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      initialAmountThousandths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}initial_amount_thousandths'],
      ),
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      ),
      createdAt: $PackageInstancesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
    );
  }

  @override
  $PackageInstancesTable createAlias(String alias) {
    return $PackageInstancesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ProviderType, String, String> $converterprovider =
      const EnumNameConverter<ProviderType>(ProviderType.values);
  static TypeConverter<DateTime, int> $converteractivatedAt =
      const DateTimeMillisConverter();
  static TypeConverter<DateTime?, int?> $converteractivatedAtn =
      NullAwareTypeConverter.wrap($converteractivatedAt);
  static TypeConverter<DateTime, int> $converterexpiresAt =
      const DateTimeMillisConverter();
  static TypeConverter<DateTime?, int?> $converterexpiresAtn =
      NullAwareTypeConverter.wrap($converterexpiresAt);
  static JsonTypeConverter2<PackageStatus, String, String> $converterstatus =
      const EnumNameConverter<PackageStatus>(PackageStatus.values);
  static TypeConverter<DateTime, int> $convertercreatedAt =
      const DateTimeMillisConverter();
}

class PackageInstance extends DataClass implements Insertable<PackageInstance> {
  final String id;
  final ProviderType provider;

  /// Only set when a message identified the package reliably.
  final String? packageName;
  final DateTime? activatedAt;
  final DateTime? expiresAt;
  final PackageStatus status;

  /// The bundle size as first reported, in thousandths of [unit], or null when
  /// no message ever stated it. The progress rings need this as a denominator
  /// and must degrade without it rather than assume a total.
  final int? initialAmountThousandths;
  final String? unit;
  final DateTime createdAt;
  const PackageInstance({
    required this.id,
    required this.provider,
    this.packageName,
    this.activatedAt,
    this.expiresAt,
    required this.status,
    this.initialAmountThousandths,
    this.unit,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['provider'] = Variable<String>(
        $PackageInstancesTable.$converterprovider.toSql(provider),
      );
    }
    if (!nullToAbsent || packageName != null) {
      map['package_name'] = Variable<String>(packageName);
    }
    if (!nullToAbsent || activatedAt != null) {
      map['activated_at'] = Variable<int>(
        $PackageInstancesTable.$converteractivatedAtn.toSql(activatedAt),
      );
    }
    if (!nullToAbsent || expiresAt != null) {
      map['expires_at'] = Variable<int>(
        $PackageInstancesTable.$converterexpiresAtn.toSql(expiresAt),
      );
    }
    {
      map['status'] = Variable<String>(
        $PackageInstancesTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || initialAmountThousandths != null) {
      map['initial_amount_thousandths'] = Variable<int>(
        initialAmountThousandths,
      );
    }
    if (!nullToAbsent || unit != null) {
      map['unit'] = Variable<String>(unit);
    }
    {
      map['created_at'] = Variable<int>(
        $PackageInstancesTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    return map;
  }

  PackageInstancesCompanion toCompanion(bool nullToAbsent) {
    return PackageInstancesCompanion(
      id: Value(id),
      provider: Value(provider),
      packageName: packageName == null && nullToAbsent
          ? const Value.absent()
          : Value(packageName),
      activatedAt: activatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(activatedAt),
      expiresAt: expiresAt == null && nullToAbsent
          ? const Value.absent()
          : Value(expiresAt),
      status: Value(status),
      initialAmountThousandths: initialAmountThousandths == null && nullToAbsent
          ? const Value.absent()
          : Value(initialAmountThousandths),
      unit: unit == null && nullToAbsent ? const Value.absent() : Value(unit),
      createdAt: Value(createdAt),
    );
  }

  factory PackageInstance.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PackageInstance(
      id: serializer.fromJson<String>(json['id']),
      provider: $PackageInstancesTable.$converterprovider.fromJson(
        serializer.fromJson<String>(json['provider']),
      ),
      packageName: serializer.fromJson<String?>(json['packageName']),
      activatedAt: serializer.fromJson<DateTime?>(json['activatedAt']),
      expiresAt: serializer.fromJson<DateTime?>(json['expiresAt']),
      status: $PackageInstancesTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      initialAmountThousandths: serializer.fromJson<int?>(
        json['initialAmountThousandths'],
      ),
      unit: serializer.fromJson<String?>(json['unit']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'provider': serializer.toJson<String>(
        $PackageInstancesTable.$converterprovider.toJson(provider),
      ),
      'packageName': serializer.toJson<String?>(packageName),
      'activatedAt': serializer.toJson<DateTime?>(activatedAt),
      'expiresAt': serializer.toJson<DateTime?>(expiresAt),
      'status': serializer.toJson<String>(
        $PackageInstancesTable.$converterstatus.toJson(status),
      ),
      'initialAmountThousandths': serializer.toJson<int?>(
        initialAmountThousandths,
      ),
      'unit': serializer.toJson<String?>(unit),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PackageInstance copyWith({
    String? id,
    ProviderType? provider,
    Value<String?> packageName = const Value.absent(),
    Value<DateTime?> activatedAt = const Value.absent(),
    Value<DateTime?> expiresAt = const Value.absent(),
    PackageStatus? status,
    Value<int?> initialAmountThousandths = const Value.absent(),
    Value<String?> unit = const Value.absent(),
    DateTime? createdAt,
  }) => PackageInstance(
    id: id ?? this.id,
    provider: provider ?? this.provider,
    packageName: packageName.present ? packageName.value : this.packageName,
    activatedAt: activatedAt.present ? activatedAt.value : this.activatedAt,
    expiresAt: expiresAt.present ? expiresAt.value : this.expiresAt,
    status: status ?? this.status,
    initialAmountThousandths: initialAmountThousandths.present
        ? initialAmountThousandths.value
        : this.initialAmountThousandths,
    unit: unit.present ? unit.value : this.unit,
    createdAt: createdAt ?? this.createdAt,
  );
  PackageInstance copyWithCompanion(PackageInstancesCompanion data) {
    return PackageInstance(
      id: data.id.present ? data.id.value : this.id,
      provider: data.provider.present ? data.provider.value : this.provider,
      packageName: data.packageName.present
          ? data.packageName.value
          : this.packageName,
      activatedAt: data.activatedAt.present
          ? data.activatedAt.value
          : this.activatedAt,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      status: data.status.present ? data.status.value : this.status,
      initialAmountThousandths: data.initialAmountThousandths.present
          ? data.initialAmountThousandths.value
          : this.initialAmountThousandths,
      unit: data.unit.present ? data.unit.value : this.unit,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PackageInstance(')
          ..write('id: $id, ')
          ..write('provider: $provider, ')
          ..write('packageName: $packageName, ')
          ..write('activatedAt: $activatedAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('status: $status, ')
          ..write('initialAmountThousandths: $initialAmountThousandths, ')
          ..write('unit: $unit, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    provider,
    packageName,
    activatedAt,
    expiresAt,
    status,
    initialAmountThousandths,
    unit,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PackageInstance &&
          other.id == this.id &&
          other.provider == this.provider &&
          other.packageName == this.packageName &&
          other.activatedAt == this.activatedAt &&
          other.expiresAt == this.expiresAt &&
          other.status == this.status &&
          other.initialAmountThousandths == this.initialAmountThousandths &&
          other.unit == this.unit &&
          other.createdAt == this.createdAt);
}

class PackageInstancesCompanion extends UpdateCompanion<PackageInstance> {
  final Value<String> id;
  final Value<ProviderType> provider;
  final Value<String?> packageName;
  final Value<DateTime?> activatedAt;
  final Value<DateTime?> expiresAt;
  final Value<PackageStatus> status;
  final Value<int?> initialAmountThousandths;
  final Value<String?> unit;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const PackageInstancesCompanion({
    this.id = const Value.absent(),
    this.provider = const Value.absent(),
    this.packageName = const Value.absent(),
    this.activatedAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.status = const Value.absent(),
    this.initialAmountThousandths = const Value.absent(),
    this.unit = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PackageInstancesCompanion.insert({
    required String id,
    required ProviderType provider,
    this.packageName = const Value.absent(),
    this.activatedAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    required PackageStatus status,
    this.initialAmountThousandths = const Value.absent(),
    this.unit = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       provider = Value(provider),
       status = Value(status),
       createdAt = Value(createdAt);
  static Insertable<PackageInstance> custom({
    Expression<String>? id,
    Expression<String>? provider,
    Expression<String>? packageName,
    Expression<int>? activatedAt,
    Expression<int>? expiresAt,
    Expression<String>? status,
    Expression<int>? initialAmountThousandths,
    Expression<String>? unit,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (provider != null) 'provider': provider,
      if (packageName != null) 'package_name': packageName,
      if (activatedAt != null) 'activated_at': activatedAt,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (status != null) 'status': status,
      if (initialAmountThousandths != null)
        'initial_amount_thousandths': initialAmountThousandths,
      if (unit != null) 'unit': unit,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PackageInstancesCompanion copyWith({
    Value<String>? id,
    Value<ProviderType>? provider,
    Value<String?>? packageName,
    Value<DateTime?>? activatedAt,
    Value<DateTime?>? expiresAt,
    Value<PackageStatus>? status,
    Value<int?>? initialAmountThousandths,
    Value<String?>? unit,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return PackageInstancesCompanion(
      id: id ?? this.id,
      provider: provider ?? this.provider,
      packageName: packageName ?? this.packageName,
      activatedAt: activatedAt ?? this.activatedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      status: status ?? this.status,
      initialAmountThousandths:
          initialAmountThousandths ?? this.initialAmountThousandths,
      unit: unit ?? this.unit,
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
    if (provider.present) {
      map['provider'] = Variable<String>(
        $PackageInstancesTable.$converterprovider.toSql(provider.value),
      );
    }
    if (packageName.present) {
      map['package_name'] = Variable<String>(packageName.value);
    }
    if (activatedAt.present) {
      map['activated_at'] = Variable<int>(
        $PackageInstancesTable.$converteractivatedAtn.toSql(activatedAt.value),
      );
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<int>(
        $PackageInstancesTable.$converterexpiresAtn.toSql(expiresAt.value),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $PackageInstancesTable.$converterstatus.toSql(status.value),
      );
    }
    if (initialAmountThousandths.present) {
      map['initial_amount_thousandths'] = Variable<int>(
        initialAmountThousandths.value,
      );
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $PackageInstancesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PackageInstancesCompanion(')
          ..write('id: $id, ')
          ..write('provider: $provider, ')
          ..write('packageName: $packageName, ')
          ..write('activatedAt: $activatedAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('status: $status, ')
          ..write('initialAmountThousandths: $initialAmountThousandths, ')
          ..write('unit: $unit, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PackageBalancesTable extends PackageBalances
    with TableInfo<$PackageBalancesTable, PackageBalance> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PackageBalancesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _packageInstanceIdMeta = const VerificationMeta(
    'packageInstanceId',
  );
  @override
  late final GeneratedColumn<String> packageInstanceId =
      GeneratedColumn<String>(
        'package_instance_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES package_instances (id) ON DELETE SET NULL',
        ),
      );
  static const VerificationMeta _messageIdMeta = const VerificationMeta(
    'messageId',
  );
  @override
  late final GeneratedColumn<String> messageId = GeneratedColumn<String>(
    'message_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES messages (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<ResourceType, String>
  resourceType = GeneratedColumn<String>(
    'resource_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<ResourceType>($PackageBalancesTable.$converterresourceType);
  static const VerificationMeta _remainingThousandthsMeta =
      const VerificationMeta('remainingThousandths');
  @override
  late final GeneratedColumn<int> remainingThousandths = GeneratedColumn<int>(
    'remaining_thousandths',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> observedAt =
      GeneratedColumn<int>(
        'observed_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($PackageBalancesTable.$converterobservedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> expiresAt =
      GeneratedColumn<int>(
        'expires_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($PackageBalancesTable.$converterexpiresAtn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($PackageBalancesTable.$convertercreatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    packageInstanceId,
    messageId,
    resourceType,
    remainingThousandths,
    unit,
    observedAt,
    expiresAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'package_balances';
  @override
  VerificationContext validateIntegrity(
    Insertable<PackageBalance> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('package_instance_id')) {
      context.handle(
        _packageInstanceIdMeta,
        packageInstanceId.isAcceptableOrUnknown(
          data['package_instance_id']!,
          _packageInstanceIdMeta,
        ),
      );
    }
    if (data.containsKey('message_id')) {
      context.handle(
        _messageIdMeta,
        messageId.isAcceptableOrUnknown(data['message_id']!, _messageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_messageIdMeta);
    }
    if (data.containsKey('remaining_thousandths')) {
      context.handle(
        _remainingThousandthsMeta,
        remainingThousandths.isAcceptableOrUnknown(
          data['remaining_thousandths']!,
          _remainingThousandthsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_remainingThousandthsMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PackageBalance map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PackageBalance(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      packageInstanceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_instance_id'],
      ),
      messageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message_id'],
      )!,
      resourceType: $PackageBalancesTable.$converterresourceType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}resource_type'],
        )!,
      ),
      remainingThousandths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remaining_thousandths'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      observedAt: $PackageBalancesTable.$converterobservedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}observed_at'],
        )!,
      ),
      expiresAt: $PackageBalancesTable.$converterexpiresAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}expires_at'],
        ),
      ),
      createdAt: $PackageBalancesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
    );
  }

  @override
  $PackageBalancesTable createAlias(String alias) {
    return $PackageBalancesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ResourceType, String, String>
  $converterresourceType = const EnumNameConverter<ResourceType>(
    ResourceType.values,
  );
  static TypeConverter<DateTime, int> $converterobservedAt =
      const DateTimeMillisConverter();
  static TypeConverter<DateTime, int> $converterexpiresAt =
      const DateTimeMillisConverter();
  static TypeConverter<DateTime?, int?> $converterexpiresAtn =
      NullAwareTypeConverter.wrap($converterexpiresAt);
  static TypeConverter<DateTime, int> $convertercreatedAt =
      const DateTimeMillisConverter();
}

class PackageBalance extends DataClass implements Insertable<PackageBalance> {
  final String id;

  /// Null when the reading could not be tied to a known bundle with
  /// confidence.
  final String? packageInstanceId;
  final String messageId;
  final ResourceType resourceType;

  /// Remaining quantity in thousandths of [unit]; 3.4 GB is stored as 3400.
  final int remainingThousandths;
  final String unit;
  final DateTime observedAt;
  final DateTime? expiresAt;
  final DateTime createdAt;
  const PackageBalance({
    required this.id,
    this.packageInstanceId,
    required this.messageId,
    required this.resourceType,
    required this.remainingThousandths,
    required this.unit,
    required this.observedAt,
    this.expiresAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || packageInstanceId != null) {
      map['package_instance_id'] = Variable<String>(packageInstanceId);
    }
    map['message_id'] = Variable<String>(messageId);
    {
      map['resource_type'] = Variable<String>(
        $PackageBalancesTable.$converterresourceType.toSql(resourceType),
      );
    }
    map['remaining_thousandths'] = Variable<int>(remainingThousandths);
    map['unit'] = Variable<String>(unit);
    {
      map['observed_at'] = Variable<int>(
        $PackageBalancesTable.$converterobservedAt.toSql(observedAt),
      );
    }
    if (!nullToAbsent || expiresAt != null) {
      map['expires_at'] = Variable<int>(
        $PackageBalancesTable.$converterexpiresAtn.toSql(expiresAt),
      );
    }
    {
      map['created_at'] = Variable<int>(
        $PackageBalancesTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    return map;
  }

  PackageBalancesCompanion toCompanion(bool nullToAbsent) {
    return PackageBalancesCompanion(
      id: Value(id),
      packageInstanceId: packageInstanceId == null && nullToAbsent
          ? const Value.absent()
          : Value(packageInstanceId),
      messageId: Value(messageId),
      resourceType: Value(resourceType),
      remainingThousandths: Value(remainingThousandths),
      unit: Value(unit),
      observedAt: Value(observedAt),
      expiresAt: expiresAt == null && nullToAbsent
          ? const Value.absent()
          : Value(expiresAt),
      createdAt: Value(createdAt),
    );
  }

  factory PackageBalance.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PackageBalance(
      id: serializer.fromJson<String>(json['id']),
      packageInstanceId: serializer.fromJson<String?>(
        json['packageInstanceId'],
      ),
      messageId: serializer.fromJson<String>(json['messageId']),
      resourceType: $PackageBalancesTable.$converterresourceType.fromJson(
        serializer.fromJson<String>(json['resourceType']),
      ),
      remainingThousandths: serializer.fromJson<int>(
        json['remainingThousandths'],
      ),
      unit: serializer.fromJson<String>(json['unit']),
      observedAt: serializer.fromJson<DateTime>(json['observedAt']),
      expiresAt: serializer.fromJson<DateTime?>(json['expiresAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'packageInstanceId': serializer.toJson<String?>(packageInstanceId),
      'messageId': serializer.toJson<String>(messageId),
      'resourceType': serializer.toJson<String>(
        $PackageBalancesTable.$converterresourceType.toJson(resourceType),
      ),
      'remainingThousandths': serializer.toJson<int>(remainingThousandths),
      'unit': serializer.toJson<String>(unit),
      'observedAt': serializer.toJson<DateTime>(observedAt),
      'expiresAt': serializer.toJson<DateTime?>(expiresAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PackageBalance copyWith({
    String? id,
    Value<String?> packageInstanceId = const Value.absent(),
    String? messageId,
    ResourceType? resourceType,
    int? remainingThousandths,
    String? unit,
    DateTime? observedAt,
    Value<DateTime?> expiresAt = const Value.absent(),
    DateTime? createdAt,
  }) => PackageBalance(
    id: id ?? this.id,
    packageInstanceId: packageInstanceId.present
        ? packageInstanceId.value
        : this.packageInstanceId,
    messageId: messageId ?? this.messageId,
    resourceType: resourceType ?? this.resourceType,
    remainingThousandths: remainingThousandths ?? this.remainingThousandths,
    unit: unit ?? this.unit,
    observedAt: observedAt ?? this.observedAt,
    expiresAt: expiresAt.present ? expiresAt.value : this.expiresAt,
    createdAt: createdAt ?? this.createdAt,
  );
  PackageBalance copyWithCompanion(PackageBalancesCompanion data) {
    return PackageBalance(
      id: data.id.present ? data.id.value : this.id,
      packageInstanceId: data.packageInstanceId.present
          ? data.packageInstanceId.value
          : this.packageInstanceId,
      messageId: data.messageId.present ? data.messageId.value : this.messageId,
      resourceType: data.resourceType.present
          ? data.resourceType.value
          : this.resourceType,
      remainingThousandths: data.remainingThousandths.present
          ? data.remainingThousandths.value
          : this.remainingThousandths,
      unit: data.unit.present ? data.unit.value : this.unit,
      observedAt: data.observedAt.present
          ? data.observedAt.value
          : this.observedAt,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PackageBalance(')
          ..write('id: $id, ')
          ..write('packageInstanceId: $packageInstanceId, ')
          ..write('messageId: $messageId, ')
          ..write('resourceType: $resourceType, ')
          ..write('remainingThousandths: $remainingThousandths, ')
          ..write('unit: $unit, ')
          ..write('observedAt: $observedAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    packageInstanceId,
    messageId,
    resourceType,
    remainingThousandths,
    unit,
    observedAt,
    expiresAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PackageBalance &&
          other.id == this.id &&
          other.packageInstanceId == this.packageInstanceId &&
          other.messageId == this.messageId &&
          other.resourceType == this.resourceType &&
          other.remainingThousandths == this.remainingThousandths &&
          other.unit == this.unit &&
          other.observedAt == this.observedAt &&
          other.expiresAt == this.expiresAt &&
          other.createdAt == this.createdAt);
}

class PackageBalancesCompanion extends UpdateCompanion<PackageBalance> {
  final Value<String> id;
  final Value<String?> packageInstanceId;
  final Value<String> messageId;
  final Value<ResourceType> resourceType;
  final Value<int> remainingThousandths;
  final Value<String> unit;
  final Value<DateTime> observedAt;
  final Value<DateTime?> expiresAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const PackageBalancesCompanion({
    this.id = const Value.absent(),
    this.packageInstanceId = const Value.absent(),
    this.messageId = const Value.absent(),
    this.resourceType = const Value.absent(),
    this.remainingThousandths = const Value.absent(),
    this.unit = const Value.absent(),
    this.observedAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PackageBalancesCompanion.insert({
    required String id,
    this.packageInstanceId = const Value.absent(),
    required String messageId,
    required ResourceType resourceType,
    required int remainingThousandths,
    required String unit,
    required DateTime observedAt,
    this.expiresAt = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       messageId = Value(messageId),
       resourceType = Value(resourceType),
       remainingThousandths = Value(remainingThousandths),
       unit = Value(unit),
       observedAt = Value(observedAt),
       createdAt = Value(createdAt);
  static Insertable<PackageBalance> custom({
    Expression<String>? id,
    Expression<String>? packageInstanceId,
    Expression<String>? messageId,
    Expression<String>? resourceType,
    Expression<int>? remainingThousandths,
    Expression<String>? unit,
    Expression<int>? observedAt,
    Expression<int>? expiresAt,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (packageInstanceId != null) 'package_instance_id': packageInstanceId,
      if (messageId != null) 'message_id': messageId,
      if (resourceType != null) 'resource_type': resourceType,
      if (remainingThousandths != null)
        'remaining_thousandths': remainingThousandths,
      if (unit != null) 'unit': unit,
      if (observedAt != null) 'observed_at': observedAt,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PackageBalancesCompanion copyWith({
    Value<String>? id,
    Value<String?>? packageInstanceId,
    Value<String>? messageId,
    Value<ResourceType>? resourceType,
    Value<int>? remainingThousandths,
    Value<String>? unit,
    Value<DateTime>? observedAt,
    Value<DateTime?>? expiresAt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return PackageBalancesCompanion(
      id: id ?? this.id,
      packageInstanceId: packageInstanceId ?? this.packageInstanceId,
      messageId: messageId ?? this.messageId,
      resourceType: resourceType ?? this.resourceType,
      remainingThousandths: remainingThousandths ?? this.remainingThousandths,
      unit: unit ?? this.unit,
      observedAt: observedAt ?? this.observedAt,
      expiresAt: expiresAt ?? this.expiresAt,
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
    if (packageInstanceId.present) {
      map['package_instance_id'] = Variable<String>(packageInstanceId.value);
    }
    if (messageId.present) {
      map['message_id'] = Variable<String>(messageId.value);
    }
    if (resourceType.present) {
      map['resource_type'] = Variable<String>(
        $PackageBalancesTable.$converterresourceType.toSql(resourceType.value),
      );
    }
    if (remainingThousandths.present) {
      map['remaining_thousandths'] = Variable<int>(remainingThousandths.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (observedAt.present) {
      map['observed_at'] = Variable<int>(
        $PackageBalancesTable.$converterobservedAt.toSql(observedAt.value),
      );
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<int>(
        $PackageBalancesTable.$converterexpiresAtn.toSql(expiresAt.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $PackageBalancesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PackageBalancesCompanion(')
          ..write('id: $id, ')
          ..write('packageInstanceId: $packageInstanceId, ')
          ..write('messageId: $messageId, ')
          ..write('resourceType: $resourceType, ')
          ..write('remainingThousandths: $remainingThousandths, ')
          ..write('unit: $unit, ')
          ..write('observedAt: $observedAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AlertsTable extends Alerts with TableInfo<$AlertsTable, Alert> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlertsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _messageIdMeta = const VerificationMeta(
    'messageId',
  );
  @override
  late final GeneratedColumn<String> messageId = GeneratedColumn<String>(
    'message_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES messages (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<AlertType, String> alertType =
      GeneratedColumn<String>(
        'alert_type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<AlertType>($AlertsTable.$converteralertType);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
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
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isReadMeta = const VerificationMeta('isRead');
  @override
  late final GeneratedColumn<bool> isRead = GeneratedColumn<bool>(
    'is_read',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_read" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($AlertsTable.$convertercreatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    messageId,
    alertType,
    title,
    description,
    priority,
    isRead,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alerts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Alert> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('message_id')) {
      context.handle(
        _messageIdMeta,
        messageId.isAcceptableOrUnknown(data['message_id']!, _messageIdMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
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
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    } else if (isInserting) {
      context.missing(_priorityMeta);
    }
    if (data.containsKey('is_read')) {
      context.handle(
        _isReadMeta,
        isRead.isAcceptableOrUnknown(data['is_read']!, _isReadMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Alert map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Alert(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      messageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message_id'],
      ),
      alertType: $AlertsTable.$converteralertType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}alert_type'],
        )!,
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority'],
      )!,
      isRead: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_read'],
      )!,
      createdAt: $AlertsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
    );
  }

  @override
  $AlertsTable createAlias(String alias) {
    return $AlertsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AlertType, String, String> $converteralertType =
      const EnumNameConverter<AlertType>(AlertType.values);
  static TypeConverter<DateTime, int> $convertercreatedAt =
      const DateTimeMillisConverter();
}

class Alert extends DataClass implements Insertable<Alert> {
  final String id;
  final String? messageId;
  final AlertType alertType;
  final String title;
  final String description;

  /// 1 = info, 2 = warning, 3 = critical.
  final int priority;
  final bool isRead;
  final DateTime createdAt;
  const Alert({
    required this.id,
    this.messageId,
    required this.alertType,
    required this.title,
    required this.description,
    required this.priority,
    required this.isRead,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || messageId != null) {
      map['message_id'] = Variable<String>(messageId);
    }
    {
      map['alert_type'] = Variable<String>(
        $AlertsTable.$converteralertType.toSql(alertType),
      );
    }
    map['title'] = Variable<String>(title);
    map['description'] = Variable<String>(description);
    map['priority'] = Variable<int>(priority);
    map['is_read'] = Variable<bool>(isRead);
    {
      map['created_at'] = Variable<int>(
        $AlertsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    return map;
  }

  AlertsCompanion toCompanion(bool nullToAbsent) {
    return AlertsCompanion(
      id: Value(id),
      messageId: messageId == null && nullToAbsent
          ? const Value.absent()
          : Value(messageId),
      alertType: Value(alertType),
      title: Value(title),
      description: Value(description),
      priority: Value(priority),
      isRead: Value(isRead),
      createdAt: Value(createdAt),
    );
  }

  factory Alert.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Alert(
      id: serializer.fromJson<String>(json['id']),
      messageId: serializer.fromJson<String?>(json['messageId']),
      alertType: $AlertsTable.$converteralertType.fromJson(
        serializer.fromJson<String>(json['alertType']),
      ),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String>(json['description']),
      priority: serializer.fromJson<int>(json['priority']),
      isRead: serializer.fromJson<bool>(json['isRead']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'messageId': serializer.toJson<String?>(messageId),
      'alertType': serializer.toJson<String>(
        $AlertsTable.$converteralertType.toJson(alertType),
      ),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String>(description),
      'priority': serializer.toJson<int>(priority),
      'isRead': serializer.toJson<bool>(isRead),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Alert copyWith({
    String? id,
    Value<String?> messageId = const Value.absent(),
    AlertType? alertType,
    String? title,
    String? description,
    int? priority,
    bool? isRead,
    DateTime? createdAt,
  }) => Alert(
    id: id ?? this.id,
    messageId: messageId.present ? messageId.value : this.messageId,
    alertType: alertType ?? this.alertType,
    title: title ?? this.title,
    description: description ?? this.description,
    priority: priority ?? this.priority,
    isRead: isRead ?? this.isRead,
    createdAt: createdAt ?? this.createdAt,
  );
  Alert copyWithCompanion(AlertsCompanion data) {
    return Alert(
      id: data.id.present ? data.id.value : this.id,
      messageId: data.messageId.present ? data.messageId.value : this.messageId,
      alertType: data.alertType.present ? data.alertType.value : this.alertType,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      priority: data.priority.present ? data.priority.value : this.priority,
      isRead: data.isRead.present ? data.isRead.value : this.isRead,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Alert(')
          ..write('id: $id, ')
          ..write('messageId: $messageId, ')
          ..write('alertType: $alertType, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('priority: $priority, ')
          ..write('isRead: $isRead, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    messageId,
    alertType,
    title,
    description,
    priority,
    isRead,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Alert &&
          other.id == this.id &&
          other.messageId == this.messageId &&
          other.alertType == this.alertType &&
          other.title == this.title &&
          other.description == this.description &&
          other.priority == this.priority &&
          other.isRead == this.isRead &&
          other.createdAt == this.createdAt);
}

class AlertsCompanion extends UpdateCompanion<Alert> {
  final Value<String> id;
  final Value<String?> messageId;
  final Value<AlertType> alertType;
  final Value<String> title;
  final Value<String> description;
  final Value<int> priority;
  final Value<bool> isRead;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const AlertsCompanion({
    this.id = const Value.absent(),
    this.messageId = const Value.absent(),
    this.alertType = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.priority = const Value.absent(),
    this.isRead = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AlertsCompanion.insert({
    required String id,
    this.messageId = const Value.absent(),
    required AlertType alertType,
    required String title,
    required String description,
    required int priority,
    this.isRead = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       alertType = Value(alertType),
       title = Value(title),
       description = Value(description),
       priority = Value(priority),
       createdAt = Value(createdAt);
  static Insertable<Alert> custom({
    Expression<String>? id,
    Expression<String>? messageId,
    Expression<String>? alertType,
    Expression<String>? title,
    Expression<String>? description,
    Expression<int>? priority,
    Expression<bool>? isRead,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (messageId != null) 'message_id': messageId,
      if (alertType != null) 'alert_type': alertType,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (priority != null) 'priority': priority,
      if (isRead != null) 'is_read': isRead,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AlertsCompanion copyWith({
    Value<String>? id,
    Value<String?>? messageId,
    Value<AlertType>? alertType,
    Value<String>? title,
    Value<String>? description,
    Value<int>? priority,
    Value<bool>? isRead,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return AlertsCompanion(
      id: id ?? this.id,
      messageId: messageId ?? this.messageId,
      alertType: alertType ?? this.alertType,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      isRead: isRead ?? this.isRead,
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
    if (messageId.present) {
      map['message_id'] = Variable<String>(messageId.value);
    }
    if (alertType.present) {
      map['alert_type'] = Variable<String>(
        $AlertsTable.$converteralertType.toSql(alertType.value),
      );
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (isRead.present) {
      map['is_read'] = Variable<bool>(isRead.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $AlertsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlertsCompanion(')
          ..write('id: $id, ')
          ..write('messageId: $messageId, ')
          ..write('alertType: $alertType, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('priority: $priority, ')
          ..write('isRead: $isRead, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ParseAttemptsTable extends ParseAttempts
    with TableInfo<$ParseAttemptsTable, ParseAttempt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ParseAttemptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _messageIdMeta = const VerificationMeta(
    'messageId',
  );
  @override
  late final GeneratedColumn<String> messageId = GeneratedColumn<String>(
    'message_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES messages (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _parserNameMeta = const VerificationMeta(
    'parserName',
  );
  @override
  late final GeneratedColumn<String> parserName = GeneratedColumn<String>(
    'parser_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parserVersionMeta = const VerificationMeta(
    'parserVersion',
  );
  @override
  late final GeneratedColumn<String> parserVersion = GeneratedColumn<String>(
    'parser_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ParseStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ParseStatus>($ParseAttemptsTable.$converterstatus);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> warnings =
      GeneratedColumn<String>(
        'warnings',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<String>>($ParseAttemptsTable.$converterwarnings);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> attemptedAt =
      GeneratedColumn<int>(
        'attempted_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ParseAttemptsTable.$converterattemptedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    messageId,
    parserName,
    parserVersion,
    status,
    warnings,
    attemptedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'parse_attempts';
  @override
  VerificationContext validateIntegrity(
    Insertable<ParseAttempt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('message_id')) {
      context.handle(
        _messageIdMeta,
        messageId.isAcceptableOrUnknown(data['message_id']!, _messageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_messageIdMeta);
    }
    if (data.containsKey('parser_name')) {
      context.handle(
        _parserNameMeta,
        parserName.isAcceptableOrUnknown(data['parser_name']!, _parserNameMeta),
      );
    } else if (isInserting) {
      context.missing(_parserNameMeta);
    }
    if (data.containsKey('parser_version')) {
      context.handle(
        _parserVersionMeta,
        parserVersion.isAcceptableOrUnknown(
          data['parser_version']!,
          _parserVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_parserVersionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ParseAttempt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ParseAttempt(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      messageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message_id'],
      )!,
      parserName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parser_name'],
      )!,
      parserVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parser_version'],
      )!,
      status: $ParseAttemptsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      warnings: $ParseAttemptsTable.$converterwarnings.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}warnings'],
        )!,
      ),
      attemptedAt: $ParseAttemptsTable.$converterattemptedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}attempted_at'],
        )!,
      ),
    );
  }

  @override
  $ParseAttemptsTable createAlias(String alias) {
    return $ParseAttemptsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ParseStatus, String, String> $converterstatus =
      const EnumNameConverter<ParseStatus>(ParseStatus.values);
  static TypeConverter<List<String>, String> $converterwarnings =
      const StringListConverter();
  static TypeConverter<DateTime, int> $converterattemptedAt =
      const DateTimeMillisConverter();
}

class ParseAttempt extends DataClass implements Insertable<ParseAttempt> {
  final String id;
  final String messageId;
  final String parserName;
  final String parserVersion;
  final ParseStatus status;
  final List<String> warnings;
  final DateTime attemptedAt;
  const ParseAttempt({
    required this.id,
    required this.messageId,
    required this.parserName,
    required this.parserVersion,
    required this.status,
    required this.warnings,
    required this.attemptedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['message_id'] = Variable<String>(messageId);
    map['parser_name'] = Variable<String>(parserName);
    map['parser_version'] = Variable<String>(parserVersion);
    {
      map['status'] = Variable<String>(
        $ParseAttemptsTable.$converterstatus.toSql(status),
      );
    }
    {
      map['warnings'] = Variable<String>(
        $ParseAttemptsTable.$converterwarnings.toSql(warnings),
      );
    }
    {
      map['attempted_at'] = Variable<int>(
        $ParseAttemptsTable.$converterattemptedAt.toSql(attemptedAt),
      );
    }
    return map;
  }

  ParseAttemptsCompanion toCompanion(bool nullToAbsent) {
    return ParseAttemptsCompanion(
      id: Value(id),
      messageId: Value(messageId),
      parserName: Value(parserName),
      parserVersion: Value(parserVersion),
      status: Value(status),
      warnings: Value(warnings),
      attemptedAt: Value(attemptedAt),
    );
  }

  factory ParseAttempt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ParseAttempt(
      id: serializer.fromJson<String>(json['id']),
      messageId: serializer.fromJson<String>(json['messageId']),
      parserName: serializer.fromJson<String>(json['parserName']),
      parserVersion: serializer.fromJson<String>(json['parserVersion']),
      status: $ParseAttemptsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      warnings: serializer.fromJson<List<String>>(json['warnings']),
      attemptedAt: serializer.fromJson<DateTime>(json['attemptedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'messageId': serializer.toJson<String>(messageId),
      'parserName': serializer.toJson<String>(parserName),
      'parserVersion': serializer.toJson<String>(parserVersion),
      'status': serializer.toJson<String>(
        $ParseAttemptsTable.$converterstatus.toJson(status),
      ),
      'warnings': serializer.toJson<List<String>>(warnings),
      'attemptedAt': serializer.toJson<DateTime>(attemptedAt),
    };
  }

  ParseAttempt copyWith({
    String? id,
    String? messageId,
    String? parserName,
    String? parserVersion,
    ParseStatus? status,
    List<String>? warnings,
    DateTime? attemptedAt,
  }) => ParseAttempt(
    id: id ?? this.id,
    messageId: messageId ?? this.messageId,
    parserName: parserName ?? this.parserName,
    parserVersion: parserVersion ?? this.parserVersion,
    status: status ?? this.status,
    warnings: warnings ?? this.warnings,
    attemptedAt: attemptedAt ?? this.attemptedAt,
  );
  ParseAttempt copyWithCompanion(ParseAttemptsCompanion data) {
    return ParseAttempt(
      id: data.id.present ? data.id.value : this.id,
      messageId: data.messageId.present ? data.messageId.value : this.messageId,
      parserName: data.parserName.present
          ? data.parserName.value
          : this.parserName,
      parserVersion: data.parserVersion.present
          ? data.parserVersion.value
          : this.parserVersion,
      status: data.status.present ? data.status.value : this.status,
      warnings: data.warnings.present ? data.warnings.value : this.warnings,
      attemptedAt: data.attemptedAt.present
          ? data.attemptedAt.value
          : this.attemptedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ParseAttempt(')
          ..write('id: $id, ')
          ..write('messageId: $messageId, ')
          ..write('parserName: $parserName, ')
          ..write('parserVersion: $parserVersion, ')
          ..write('status: $status, ')
          ..write('warnings: $warnings, ')
          ..write('attemptedAt: $attemptedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    messageId,
    parserName,
    parserVersion,
    status,
    warnings,
    attemptedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ParseAttempt &&
          other.id == this.id &&
          other.messageId == this.messageId &&
          other.parserName == this.parserName &&
          other.parserVersion == this.parserVersion &&
          other.status == this.status &&
          other.warnings == this.warnings &&
          other.attemptedAt == this.attemptedAt);
}

class ParseAttemptsCompanion extends UpdateCompanion<ParseAttempt> {
  final Value<String> id;
  final Value<String> messageId;
  final Value<String> parserName;
  final Value<String> parserVersion;
  final Value<ParseStatus> status;
  final Value<List<String>> warnings;
  final Value<DateTime> attemptedAt;
  final Value<int> rowid;
  const ParseAttemptsCompanion({
    this.id = const Value.absent(),
    this.messageId = const Value.absent(),
    this.parserName = const Value.absent(),
    this.parserVersion = const Value.absent(),
    this.status = const Value.absent(),
    this.warnings = const Value.absent(),
    this.attemptedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ParseAttemptsCompanion.insert({
    required String id,
    required String messageId,
    required String parserName,
    required String parserVersion,
    required ParseStatus status,
    this.warnings = const Value.absent(),
    required DateTime attemptedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       messageId = Value(messageId),
       parserName = Value(parserName),
       parserVersion = Value(parserVersion),
       status = Value(status),
       attemptedAt = Value(attemptedAt);
  static Insertable<ParseAttempt> custom({
    Expression<String>? id,
    Expression<String>? messageId,
    Expression<String>? parserName,
    Expression<String>? parserVersion,
    Expression<String>? status,
    Expression<String>? warnings,
    Expression<int>? attemptedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (messageId != null) 'message_id': messageId,
      if (parserName != null) 'parser_name': parserName,
      if (parserVersion != null) 'parser_version': parserVersion,
      if (status != null) 'status': status,
      if (warnings != null) 'warnings': warnings,
      if (attemptedAt != null) 'attempted_at': attemptedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ParseAttemptsCompanion copyWith({
    Value<String>? id,
    Value<String>? messageId,
    Value<String>? parserName,
    Value<String>? parserVersion,
    Value<ParseStatus>? status,
    Value<List<String>>? warnings,
    Value<DateTime>? attemptedAt,
    Value<int>? rowid,
  }) {
    return ParseAttemptsCompanion(
      id: id ?? this.id,
      messageId: messageId ?? this.messageId,
      parserName: parserName ?? this.parserName,
      parserVersion: parserVersion ?? this.parserVersion,
      status: status ?? this.status,
      warnings: warnings ?? this.warnings,
      attemptedAt: attemptedAt ?? this.attemptedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (messageId.present) {
      map['message_id'] = Variable<String>(messageId.value);
    }
    if (parserName.present) {
      map['parser_name'] = Variable<String>(parserName.value);
    }
    if (parserVersion.present) {
      map['parser_version'] = Variable<String>(parserVersion.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $ParseAttemptsTable.$converterstatus.toSql(status.value),
      );
    }
    if (warnings.present) {
      map['warnings'] = Variable<String>(
        $ParseAttemptsTable.$converterwarnings.toSql(warnings.value),
      );
    }
    if (attemptedAt.present) {
      map['attempted_at'] = Variable<int>(
        $ParseAttemptsTable.$converterattemptedAt.toSql(attemptedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ParseAttemptsCompanion(')
          ..write('id: $id, ')
          ..write('messageId: $messageId, ')
          ..write('parserName: $parserName, ')
          ..write('parserVersion: $parserVersion, ')
          ..write('status: $status, ')
          ..write('warnings: $warnings, ')
          ..write('attemptedAt: $attemptedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TrustedSendersTable extends TrustedSenders
    with TableInfo<$TrustedSendersTable, TrustedSender> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrustedSendersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ProviderType, String> provider =
      GeneratedColumn<String>(
        'provider',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ProviderType>($TrustedSendersTable.$converterprovider);
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TrustedSendersTable.$convertercreatedAt);
  @override
  List<GeneratedColumn> get $columns => [address, provider, label, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trusted_senders';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrustedSender> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    } else if (isInserting) {
      context.missing(_addressMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {address};
  @override
  TrustedSender map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrustedSender(
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      )!,
      provider: $TrustedSendersTable.$converterprovider.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}provider'],
        )!,
      ),
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      ),
      createdAt: $TrustedSendersTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
    );
  }

  @override
  $TrustedSendersTable createAlias(String alias) {
    return $TrustedSendersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ProviderType, String, String> $converterprovider =
      const EnumNameConverter<ProviderType>(ProviderType.values);
  static TypeConverter<DateTime, int> $convertercreatedAt =
      const DateTimeMillisConverter();
}

class TrustedSender extends DataClass implements Insertable<TrustedSender> {
  /// The normalised address. Primary key, so adding a known sender twice is
  /// simply an update.
  final String address;
  final ProviderType provider;

  /// What the user called it, for the list in settings.
  final String? label;
  final DateTime createdAt;
  const TrustedSender({
    required this.address,
    required this.provider,
    this.label,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['address'] = Variable<String>(address);
    {
      map['provider'] = Variable<String>(
        $TrustedSendersTable.$converterprovider.toSql(provider),
      );
    }
    if (!nullToAbsent || label != null) {
      map['label'] = Variable<String>(label);
    }
    {
      map['created_at'] = Variable<int>(
        $TrustedSendersTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    return map;
  }

  TrustedSendersCompanion toCompanion(bool nullToAbsent) {
    return TrustedSendersCompanion(
      address: Value(address),
      provider: Value(provider),
      label: label == null && nullToAbsent
          ? const Value.absent()
          : Value(label),
      createdAt: Value(createdAt),
    );
  }

  factory TrustedSender.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrustedSender(
      address: serializer.fromJson<String>(json['address']),
      provider: $TrustedSendersTable.$converterprovider.fromJson(
        serializer.fromJson<String>(json['provider']),
      ),
      label: serializer.fromJson<String?>(json['label']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'address': serializer.toJson<String>(address),
      'provider': serializer.toJson<String>(
        $TrustedSendersTable.$converterprovider.toJson(provider),
      ),
      'label': serializer.toJson<String?>(label),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  TrustedSender copyWith({
    String? address,
    ProviderType? provider,
    Value<String?> label = const Value.absent(),
    DateTime? createdAt,
  }) => TrustedSender(
    address: address ?? this.address,
    provider: provider ?? this.provider,
    label: label.present ? label.value : this.label,
    createdAt: createdAt ?? this.createdAt,
  );
  TrustedSender copyWithCompanion(TrustedSendersCompanion data) {
    return TrustedSender(
      address: data.address.present ? data.address.value : this.address,
      provider: data.provider.present ? data.provider.value : this.provider,
      label: data.label.present ? data.label.value : this.label,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrustedSender(')
          ..write('address: $address, ')
          ..write('provider: $provider, ')
          ..write('label: $label, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(address, provider, label, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrustedSender &&
          other.address == this.address &&
          other.provider == this.provider &&
          other.label == this.label &&
          other.createdAt == this.createdAt);
}

class TrustedSendersCompanion extends UpdateCompanion<TrustedSender> {
  final Value<String> address;
  final Value<ProviderType> provider;
  final Value<String?> label;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const TrustedSendersCompanion({
    this.address = const Value.absent(),
    this.provider = const Value.absent(),
    this.label = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrustedSendersCompanion.insert({
    required String address,
    required ProviderType provider,
    this.label = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : address = Value(address),
       provider = Value(provider),
       createdAt = Value(createdAt);
  static Insertable<TrustedSender> custom({
    Expression<String>? address,
    Expression<String>? provider,
    Expression<String>? label,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (address != null) 'address': address,
      if (provider != null) 'provider': provider,
      if (label != null) 'label': label,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrustedSendersCompanion copyWith({
    Value<String>? address,
    Value<ProviderType>? provider,
    Value<String?>? label,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return TrustedSendersCompanion(
      address: address ?? this.address,
      provider: provider ?? this.provider,
      label: label ?? this.label,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (provider.present) {
      map['provider'] = Variable<String>(
        $TrustedSendersTable.$converterprovider.toSql(provider.value),
      );
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $TrustedSendersTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrustedSendersCompanion(')
          ..write('address: $address, ')
          ..write('provider: $provider, ')
          ..write('label: $label, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProfilesTable extends Profiles with TableInfo<$ProfilesTable, Profile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfilesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _primaryPhoneMeta = const VerificationMeta(
    'primaryPhone',
  );
  @override
  late final GeneratedColumn<String> primaryPhone = GeneratedColumn<String>(
    'primary_phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> onboardedAt =
      GeneratedColumn<int>(
        'onboarded_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ProfilesTable.$converteronboardedAt);
  @override
  List<GeneratedColumn> get $columns => [id, name, primaryPhone, onboardedAt];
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
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('primary_phone')) {
      context.handle(
        _primaryPhoneMeta,
        primaryPhone.isAcceptableOrUnknown(
          data['primary_phone']!,
          _primaryPhoneMeta,
        ),
      );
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
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      primaryPhone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}primary_phone'],
      ),
      onboardedAt: $ProfilesTable.$converteronboardedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}onboarded_at'],
        )!,
      ),
    );
  }

  @override
  $ProfilesTable createAlias(String alias) {
    return $ProfilesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converteronboardedAt =
      const DateTimeMillisConverter();
}

class Profile extends DataClass implements Insertable<Profile> {
  /// Always 1. A person has one profile.
  final int id;
  final String name;

  /// The user's own number, so the app can tell a top-up bought for
  /// themselves from one bought for someone else. Optional: it is a
  /// convenience, not a requirement.
  final String? primaryPhone;
  final DateTime onboardedAt;
  const Profile({
    required this.id,
    required this.name,
    this.primaryPhone,
    required this.onboardedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || primaryPhone != null) {
      map['primary_phone'] = Variable<String>(primaryPhone);
    }
    {
      map['onboarded_at'] = Variable<int>(
        $ProfilesTable.$converteronboardedAt.toSql(onboardedAt),
      );
    }
    return map;
  }

  ProfilesCompanion toCompanion(bool nullToAbsent) {
    return ProfilesCompanion(
      id: Value(id),
      name: Value(name),
      primaryPhone: primaryPhone == null && nullToAbsent
          ? const Value.absent()
          : Value(primaryPhone),
      onboardedAt: Value(onboardedAt),
    );
  }

  factory Profile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Profile(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      primaryPhone: serializer.fromJson<String?>(json['primaryPhone']),
      onboardedAt: serializer.fromJson<DateTime>(json['onboardedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'primaryPhone': serializer.toJson<String?>(primaryPhone),
      'onboardedAt': serializer.toJson<DateTime>(onboardedAt),
    };
  }

  Profile copyWith({
    int? id,
    String? name,
    Value<String?> primaryPhone = const Value.absent(),
    DateTime? onboardedAt,
  }) => Profile(
    id: id ?? this.id,
    name: name ?? this.name,
    primaryPhone: primaryPhone.present ? primaryPhone.value : this.primaryPhone,
    onboardedAt: onboardedAt ?? this.onboardedAt,
  );
  Profile copyWithCompanion(ProfilesCompanion data) {
    return Profile(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      primaryPhone: data.primaryPhone.present
          ? data.primaryPhone.value
          : this.primaryPhone,
      onboardedAt: data.onboardedAt.present
          ? data.onboardedAt.value
          : this.onboardedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Profile(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('primaryPhone: $primaryPhone, ')
          ..write('onboardedAt: $onboardedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, primaryPhone, onboardedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Profile &&
          other.id == this.id &&
          other.name == this.name &&
          other.primaryPhone == this.primaryPhone &&
          other.onboardedAt == this.onboardedAt);
}

class ProfilesCompanion extends UpdateCompanion<Profile> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> primaryPhone;
  final Value<DateTime> onboardedAt;
  const ProfilesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.primaryPhone = const Value.absent(),
    this.onboardedAt = const Value.absent(),
  });
  ProfilesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.primaryPhone = const Value.absent(),
    required DateTime onboardedAt,
  }) : name = Value(name),
       onboardedAt = Value(onboardedAt);
  static Insertable<Profile> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? primaryPhone,
    Expression<int>? onboardedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (primaryPhone != null) 'primary_phone': primaryPhone,
      if (onboardedAt != null) 'onboarded_at': onboardedAt,
    });
  }

  ProfilesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? primaryPhone,
    Value<DateTime>? onboardedAt,
  }) {
    return ProfilesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      primaryPhone: primaryPhone ?? this.primaryPhone,
      onboardedAt: onboardedAt ?? this.onboardedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (primaryPhone.present) {
      map['primary_phone'] = Variable<String>(primaryPhone.value);
    }
    if (onboardedAt.present) {
      map['onboarded_at'] = Variable<int>(
        $ProfilesTable.$converteronboardedAt.toSql(onboardedAt.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfilesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('primaryPhone: $primaryPhone, ')
          ..write('onboardedAt: $onboardedAt')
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
  static const VerificationMeta _transactionAlertsMeta = const VerificationMeta(
    'transactionAlerts',
  );
  @override
  late final GeneratedColumn<bool> transactionAlerts = GeneratedColumn<bool>(
    'transaction_alerts',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("transaction_alerts" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _expiryRemindersMeta = const VerificationMeta(
    'expiryReminders',
  );
  @override
  late final GeneratedColumn<bool> expiryReminders = GeneratedColumn<bool>(
    'expiry_reminders',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("expiry_reminders" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _hideAmountsInNotificationsMeta =
      const VerificationMeta('hideAmountsInNotifications');
  @override
  late final GeneratedColumn<bool> hideAmountsInNotifications =
      GeneratedColumn<bool>(
        'hide_amounts_in_notifications',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("hide_amounts_in_notifications" IN (0, 1))',
        ),
        defaultValue: const Constant(true),
      );
  static const VerificationMeta _quietHoursEnabledMeta = const VerificationMeta(
    'quietHoursEnabled',
  );
  @override
  late final GeneratedColumn<bool> quietHoursEnabled = GeneratedColumn<bool>(
    'quiet_hours_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("quiet_hours_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _quietHoursStartMinuteMeta =
      const VerificationMeta('quietHoursStartMinute');
  @override
  late final GeneratedColumn<int> quietHoursStartMinute = GeneratedColumn<int>(
    'quiet_hours_start_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(22 * 60),
  );
  static const VerificationMeta _quietHoursEndMinuteMeta =
      const VerificationMeta('quietHoursEndMinute');
  @override
  late final GeneratedColumn<int> quietHoursEndMinute = GeneratedColumn<int>(
    'quiet_hours_end_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(7 * 60),
  );
  static const VerificationMeta _themeModeMeta = const VerificationMeta(
    'themeMode',
  );
  @override
  late final GeneratedColumn<String> themeMode = GeneratedColumn<String>(
    'theme_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('system'),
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
  static const VerificationMeta _lockAfterMinutesMeta = const VerificationMeta(
    'lockAfterMinutes',
  );
  @override
  late final GeneratedColumn<int> lockAfterMinutes = GeneratedColumn<int>(
    'lock_after_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _monthlyLimitMinorMeta = const VerificationMeta(
    'monthlyLimitMinor',
  );
  @override
  late final GeneratedColumn<int> monthlyLimitMinor = GeneratedColumn<int>(
    'monthly_limit_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastNotifiedAtMillisMeta =
      const VerificationMeta('lastNotifiedAtMillis');
  @override
  late final GeneratedColumn<int> lastNotifiedAtMillis = GeneratedColumn<int>(
    'last_notified_at_millis',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    transactionAlerts,
    expiryReminders,
    hideAmountsInNotifications,
    quietHoursEnabled,
    quietHoursStartMinute,
    quietHoursEndMinute,
    themeMode,
    pinHash,
    pinSalt,
    lockAfterMinutes,
    monthlyLimitMinor,
    lastNotifiedAtMillis,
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
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('transaction_alerts')) {
      context.handle(
        _transactionAlertsMeta,
        transactionAlerts.isAcceptableOrUnknown(
          data['transaction_alerts']!,
          _transactionAlertsMeta,
        ),
      );
    }
    if (data.containsKey('expiry_reminders')) {
      context.handle(
        _expiryRemindersMeta,
        expiryReminders.isAcceptableOrUnknown(
          data['expiry_reminders']!,
          _expiryRemindersMeta,
        ),
      );
    }
    if (data.containsKey('hide_amounts_in_notifications')) {
      context.handle(
        _hideAmountsInNotificationsMeta,
        hideAmountsInNotifications.isAcceptableOrUnknown(
          data['hide_amounts_in_notifications']!,
          _hideAmountsInNotificationsMeta,
        ),
      );
    }
    if (data.containsKey('quiet_hours_enabled')) {
      context.handle(
        _quietHoursEnabledMeta,
        quietHoursEnabled.isAcceptableOrUnknown(
          data['quiet_hours_enabled']!,
          _quietHoursEnabledMeta,
        ),
      );
    }
    if (data.containsKey('quiet_hours_start_minute')) {
      context.handle(
        _quietHoursStartMinuteMeta,
        quietHoursStartMinute.isAcceptableOrUnknown(
          data['quiet_hours_start_minute']!,
          _quietHoursStartMinuteMeta,
        ),
      );
    }
    if (data.containsKey('quiet_hours_end_minute')) {
      context.handle(
        _quietHoursEndMinuteMeta,
        quietHoursEndMinute.isAcceptableOrUnknown(
          data['quiet_hours_end_minute']!,
          _quietHoursEndMinuteMeta,
        ),
      );
    }
    if (data.containsKey('theme_mode')) {
      context.handle(
        _themeModeMeta,
        themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta),
      );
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
    if (data.containsKey('lock_after_minutes')) {
      context.handle(
        _lockAfterMinutesMeta,
        lockAfterMinutes.isAcceptableOrUnknown(
          data['lock_after_minutes']!,
          _lockAfterMinutesMeta,
        ),
      );
    }
    if (data.containsKey('monthly_limit_minor')) {
      context.handle(
        _monthlyLimitMinorMeta,
        monthlyLimitMinor.isAcceptableOrUnknown(
          data['monthly_limit_minor']!,
          _monthlyLimitMinorMeta,
        ),
      );
    }
    if (data.containsKey('last_notified_at_millis')) {
      context.handle(
        _lastNotifiedAtMillisMeta,
        lastNotifiedAtMillis.isAcceptableOrUnknown(
          data['last_notified_at_millis']!,
          _lastNotifiedAtMillisMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Preference map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Preference(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      transactionAlerts: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}transaction_alerts'],
      )!,
      expiryReminders: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}expiry_reminders'],
      )!,
      hideAmountsInNotifications: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hide_amounts_in_notifications'],
      )!,
      quietHoursEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}quiet_hours_enabled'],
      )!,
      quietHoursStartMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quiet_hours_start_minute'],
      )!,
      quietHoursEndMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quiet_hours_end_minute'],
      )!,
      themeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_mode'],
      )!,
      pinHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pin_hash'],
      ),
      pinSalt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pin_salt'],
      ),
      lockAfterMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lock_after_minutes'],
      )!,
      monthlyLimitMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_limit_minor'],
      ),
      lastNotifiedAtMillis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_notified_at_millis'],
      ),
    );
  }

  @override
  $PreferencesTable createAlias(String alias) {
    return $PreferencesTable(attachedDatabase, alias);
  }
}

class Preference extends DataClass implements Insertable<Preference> {
  /// Always 1.
  final int id;
  final bool transactionAlerts;
  final bool expiryReminders;

  /// Whether a notification may show amounts and counterparties.
  ///
  /// Defaults to hiding them: a notification is readable by anyone glancing
  /// at the phone, so the private option is the one that should not need
  /// choosing.
  final bool hideAmountsInNotifications;
  final bool quietHoursEnabled;

  /// Minutes from midnight, local time.
  final int quietHoursStartMinute;
  final int quietHoursEndMinute;

  /// "system", "light" or "dark". Following the system is the default,
  /// because most people set this once for the whole phone.
  final String themeMode;

  /// The app lock, if one is set.
  ///
  /// Only a hash and its salt are kept; the PIN itself is never stored, so
  /// reading this table does not reveal it.
  final String? pinHash;
  final String? pinSalt;

  /// How long the app may stay open in the background before locking again.
  final int lockAfterMinutes;

  /// What the user decided they want to keep the month's spending under,
  /// in minor units. Null means they have not set one, which the app must
  /// treat as "no opinion" rather than as a limit of zero.
  final int? monthlyLimitMinor;

  /// The newest alert already announced, as epoch milliseconds.
  ///
  /// Without it a restart would re-notify everything in the table, which is
  /// how an app ends up buzzing twenty times after being reopened.
  final int? lastNotifiedAtMillis;
  const Preference({
    required this.id,
    required this.transactionAlerts,
    required this.expiryReminders,
    required this.hideAmountsInNotifications,
    required this.quietHoursEnabled,
    required this.quietHoursStartMinute,
    required this.quietHoursEndMinute,
    required this.themeMode,
    this.pinHash,
    this.pinSalt,
    required this.lockAfterMinutes,
    this.monthlyLimitMinor,
    this.lastNotifiedAtMillis,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['transaction_alerts'] = Variable<bool>(transactionAlerts);
    map['expiry_reminders'] = Variable<bool>(expiryReminders);
    map['hide_amounts_in_notifications'] = Variable<bool>(
      hideAmountsInNotifications,
    );
    map['quiet_hours_enabled'] = Variable<bool>(quietHoursEnabled);
    map['quiet_hours_start_minute'] = Variable<int>(quietHoursStartMinute);
    map['quiet_hours_end_minute'] = Variable<int>(quietHoursEndMinute);
    map['theme_mode'] = Variable<String>(themeMode);
    if (!nullToAbsent || pinHash != null) {
      map['pin_hash'] = Variable<String>(pinHash);
    }
    if (!nullToAbsent || pinSalt != null) {
      map['pin_salt'] = Variable<String>(pinSalt);
    }
    map['lock_after_minutes'] = Variable<int>(lockAfterMinutes);
    if (!nullToAbsent || monthlyLimitMinor != null) {
      map['monthly_limit_minor'] = Variable<int>(monthlyLimitMinor);
    }
    if (!nullToAbsent || lastNotifiedAtMillis != null) {
      map['last_notified_at_millis'] = Variable<int>(lastNotifiedAtMillis);
    }
    return map;
  }

  PreferencesCompanion toCompanion(bool nullToAbsent) {
    return PreferencesCompanion(
      id: Value(id),
      transactionAlerts: Value(transactionAlerts),
      expiryReminders: Value(expiryReminders),
      hideAmountsInNotifications: Value(hideAmountsInNotifications),
      quietHoursEnabled: Value(quietHoursEnabled),
      quietHoursStartMinute: Value(quietHoursStartMinute),
      quietHoursEndMinute: Value(quietHoursEndMinute),
      themeMode: Value(themeMode),
      pinHash: pinHash == null && nullToAbsent
          ? const Value.absent()
          : Value(pinHash),
      pinSalt: pinSalt == null && nullToAbsent
          ? const Value.absent()
          : Value(pinSalt),
      lockAfterMinutes: Value(lockAfterMinutes),
      monthlyLimitMinor: monthlyLimitMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(monthlyLimitMinor),
      lastNotifiedAtMillis: lastNotifiedAtMillis == null && nullToAbsent
          ? const Value.absent()
          : Value(lastNotifiedAtMillis),
    );
  }

  factory Preference.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Preference(
      id: serializer.fromJson<int>(json['id']),
      transactionAlerts: serializer.fromJson<bool>(json['transactionAlerts']),
      expiryReminders: serializer.fromJson<bool>(json['expiryReminders']),
      hideAmountsInNotifications: serializer.fromJson<bool>(
        json['hideAmountsInNotifications'],
      ),
      quietHoursEnabled: serializer.fromJson<bool>(json['quietHoursEnabled']),
      quietHoursStartMinute: serializer.fromJson<int>(
        json['quietHoursStartMinute'],
      ),
      quietHoursEndMinute: serializer.fromJson<int>(
        json['quietHoursEndMinute'],
      ),
      themeMode: serializer.fromJson<String>(json['themeMode']),
      pinHash: serializer.fromJson<String?>(json['pinHash']),
      pinSalt: serializer.fromJson<String?>(json['pinSalt']),
      lockAfterMinutes: serializer.fromJson<int>(json['lockAfterMinutes']),
      monthlyLimitMinor: serializer.fromJson<int?>(json['monthlyLimitMinor']),
      lastNotifiedAtMillis: serializer.fromJson<int?>(
        json['lastNotifiedAtMillis'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'transactionAlerts': serializer.toJson<bool>(transactionAlerts),
      'expiryReminders': serializer.toJson<bool>(expiryReminders),
      'hideAmountsInNotifications': serializer.toJson<bool>(
        hideAmountsInNotifications,
      ),
      'quietHoursEnabled': serializer.toJson<bool>(quietHoursEnabled),
      'quietHoursStartMinute': serializer.toJson<int>(quietHoursStartMinute),
      'quietHoursEndMinute': serializer.toJson<int>(quietHoursEndMinute),
      'themeMode': serializer.toJson<String>(themeMode),
      'pinHash': serializer.toJson<String?>(pinHash),
      'pinSalt': serializer.toJson<String?>(pinSalt),
      'lockAfterMinutes': serializer.toJson<int>(lockAfterMinutes),
      'monthlyLimitMinor': serializer.toJson<int?>(monthlyLimitMinor),
      'lastNotifiedAtMillis': serializer.toJson<int?>(lastNotifiedAtMillis),
    };
  }

  Preference copyWith({
    int? id,
    bool? transactionAlerts,
    bool? expiryReminders,
    bool? hideAmountsInNotifications,
    bool? quietHoursEnabled,
    int? quietHoursStartMinute,
    int? quietHoursEndMinute,
    String? themeMode,
    Value<String?> pinHash = const Value.absent(),
    Value<String?> pinSalt = const Value.absent(),
    int? lockAfterMinutes,
    Value<int?> monthlyLimitMinor = const Value.absent(),
    Value<int?> lastNotifiedAtMillis = const Value.absent(),
  }) => Preference(
    id: id ?? this.id,
    transactionAlerts: transactionAlerts ?? this.transactionAlerts,
    expiryReminders: expiryReminders ?? this.expiryReminders,
    hideAmountsInNotifications:
        hideAmountsInNotifications ?? this.hideAmountsInNotifications,
    quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
    quietHoursStartMinute: quietHoursStartMinute ?? this.quietHoursStartMinute,
    quietHoursEndMinute: quietHoursEndMinute ?? this.quietHoursEndMinute,
    themeMode: themeMode ?? this.themeMode,
    pinHash: pinHash.present ? pinHash.value : this.pinHash,
    pinSalt: pinSalt.present ? pinSalt.value : this.pinSalt,
    lockAfterMinutes: lockAfterMinutes ?? this.lockAfterMinutes,
    monthlyLimitMinor: monthlyLimitMinor.present
        ? monthlyLimitMinor.value
        : this.monthlyLimitMinor,
    lastNotifiedAtMillis: lastNotifiedAtMillis.present
        ? lastNotifiedAtMillis.value
        : this.lastNotifiedAtMillis,
  );
  Preference copyWithCompanion(PreferencesCompanion data) {
    return Preference(
      id: data.id.present ? data.id.value : this.id,
      transactionAlerts: data.transactionAlerts.present
          ? data.transactionAlerts.value
          : this.transactionAlerts,
      expiryReminders: data.expiryReminders.present
          ? data.expiryReminders.value
          : this.expiryReminders,
      hideAmountsInNotifications: data.hideAmountsInNotifications.present
          ? data.hideAmountsInNotifications.value
          : this.hideAmountsInNotifications,
      quietHoursEnabled: data.quietHoursEnabled.present
          ? data.quietHoursEnabled.value
          : this.quietHoursEnabled,
      quietHoursStartMinute: data.quietHoursStartMinute.present
          ? data.quietHoursStartMinute.value
          : this.quietHoursStartMinute,
      quietHoursEndMinute: data.quietHoursEndMinute.present
          ? data.quietHoursEndMinute.value
          : this.quietHoursEndMinute,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      pinHash: data.pinHash.present ? data.pinHash.value : this.pinHash,
      pinSalt: data.pinSalt.present ? data.pinSalt.value : this.pinSalt,
      lockAfterMinutes: data.lockAfterMinutes.present
          ? data.lockAfterMinutes.value
          : this.lockAfterMinutes,
      monthlyLimitMinor: data.monthlyLimitMinor.present
          ? data.monthlyLimitMinor.value
          : this.monthlyLimitMinor,
      lastNotifiedAtMillis: data.lastNotifiedAtMillis.present
          ? data.lastNotifiedAtMillis.value
          : this.lastNotifiedAtMillis,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Preference(')
          ..write('id: $id, ')
          ..write('transactionAlerts: $transactionAlerts, ')
          ..write('expiryReminders: $expiryReminders, ')
          ..write('hideAmountsInNotifications: $hideAmountsInNotifications, ')
          ..write('quietHoursEnabled: $quietHoursEnabled, ')
          ..write('quietHoursStartMinute: $quietHoursStartMinute, ')
          ..write('quietHoursEndMinute: $quietHoursEndMinute, ')
          ..write('themeMode: $themeMode, ')
          ..write('pinHash: $pinHash, ')
          ..write('pinSalt: $pinSalt, ')
          ..write('lockAfterMinutes: $lockAfterMinutes, ')
          ..write('monthlyLimitMinor: $monthlyLimitMinor, ')
          ..write('lastNotifiedAtMillis: $lastNotifiedAtMillis')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    transactionAlerts,
    expiryReminders,
    hideAmountsInNotifications,
    quietHoursEnabled,
    quietHoursStartMinute,
    quietHoursEndMinute,
    themeMode,
    pinHash,
    pinSalt,
    lockAfterMinutes,
    monthlyLimitMinor,
    lastNotifiedAtMillis,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Preference &&
          other.id == this.id &&
          other.transactionAlerts == this.transactionAlerts &&
          other.expiryReminders == this.expiryReminders &&
          other.hideAmountsInNotifications == this.hideAmountsInNotifications &&
          other.quietHoursEnabled == this.quietHoursEnabled &&
          other.quietHoursStartMinute == this.quietHoursStartMinute &&
          other.quietHoursEndMinute == this.quietHoursEndMinute &&
          other.themeMode == this.themeMode &&
          other.pinHash == this.pinHash &&
          other.pinSalt == this.pinSalt &&
          other.lockAfterMinutes == this.lockAfterMinutes &&
          other.monthlyLimitMinor == this.monthlyLimitMinor &&
          other.lastNotifiedAtMillis == this.lastNotifiedAtMillis);
}

class PreferencesCompanion extends UpdateCompanion<Preference> {
  final Value<int> id;
  final Value<bool> transactionAlerts;
  final Value<bool> expiryReminders;
  final Value<bool> hideAmountsInNotifications;
  final Value<bool> quietHoursEnabled;
  final Value<int> quietHoursStartMinute;
  final Value<int> quietHoursEndMinute;
  final Value<String> themeMode;
  final Value<String?> pinHash;
  final Value<String?> pinSalt;
  final Value<int> lockAfterMinutes;
  final Value<int?> monthlyLimitMinor;
  final Value<int?> lastNotifiedAtMillis;
  const PreferencesCompanion({
    this.id = const Value.absent(),
    this.transactionAlerts = const Value.absent(),
    this.expiryReminders = const Value.absent(),
    this.hideAmountsInNotifications = const Value.absent(),
    this.quietHoursEnabled = const Value.absent(),
    this.quietHoursStartMinute = const Value.absent(),
    this.quietHoursEndMinute = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.pinHash = const Value.absent(),
    this.pinSalt = const Value.absent(),
    this.lockAfterMinutes = const Value.absent(),
    this.monthlyLimitMinor = const Value.absent(),
    this.lastNotifiedAtMillis = const Value.absent(),
  });
  PreferencesCompanion.insert({
    this.id = const Value.absent(),
    this.transactionAlerts = const Value.absent(),
    this.expiryReminders = const Value.absent(),
    this.hideAmountsInNotifications = const Value.absent(),
    this.quietHoursEnabled = const Value.absent(),
    this.quietHoursStartMinute = const Value.absent(),
    this.quietHoursEndMinute = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.pinHash = const Value.absent(),
    this.pinSalt = const Value.absent(),
    this.lockAfterMinutes = const Value.absent(),
    this.monthlyLimitMinor = const Value.absent(),
    this.lastNotifiedAtMillis = const Value.absent(),
  });
  static Insertable<Preference> custom({
    Expression<int>? id,
    Expression<bool>? transactionAlerts,
    Expression<bool>? expiryReminders,
    Expression<bool>? hideAmountsInNotifications,
    Expression<bool>? quietHoursEnabled,
    Expression<int>? quietHoursStartMinute,
    Expression<int>? quietHoursEndMinute,
    Expression<String>? themeMode,
    Expression<String>? pinHash,
    Expression<String>? pinSalt,
    Expression<int>? lockAfterMinutes,
    Expression<int>? monthlyLimitMinor,
    Expression<int>? lastNotifiedAtMillis,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (transactionAlerts != null) 'transaction_alerts': transactionAlerts,
      if (expiryReminders != null) 'expiry_reminders': expiryReminders,
      if (hideAmountsInNotifications != null)
        'hide_amounts_in_notifications': hideAmountsInNotifications,
      if (quietHoursEnabled != null) 'quiet_hours_enabled': quietHoursEnabled,
      if (quietHoursStartMinute != null)
        'quiet_hours_start_minute': quietHoursStartMinute,
      if (quietHoursEndMinute != null)
        'quiet_hours_end_minute': quietHoursEndMinute,
      if (themeMode != null) 'theme_mode': themeMode,
      if (pinHash != null) 'pin_hash': pinHash,
      if (pinSalt != null) 'pin_salt': pinSalt,
      if (lockAfterMinutes != null) 'lock_after_minutes': lockAfterMinutes,
      if (monthlyLimitMinor != null) 'monthly_limit_minor': monthlyLimitMinor,
      if (lastNotifiedAtMillis != null)
        'last_notified_at_millis': lastNotifiedAtMillis,
    });
  }

  PreferencesCompanion copyWith({
    Value<int>? id,
    Value<bool>? transactionAlerts,
    Value<bool>? expiryReminders,
    Value<bool>? hideAmountsInNotifications,
    Value<bool>? quietHoursEnabled,
    Value<int>? quietHoursStartMinute,
    Value<int>? quietHoursEndMinute,
    Value<String>? themeMode,
    Value<String?>? pinHash,
    Value<String?>? pinSalt,
    Value<int>? lockAfterMinutes,
    Value<int?>? monthlyLimitMinor,
    Value<int?>? lastNotifiedAtMillis,
  }) {
    return PreferencesCompanion(
      id: id ?? this.id,
      transactionAlerts: transactionAlerts ?? this.transactionAlerts,
      expiryReminders: expiryReminders ?? this.expiryReminders,
      hideAmountsInNotifications:
          hideAmountsInNotifications ?? this.hideAmountsInNotifications,
      quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
      quietHoursStartMinute:
          quietHoursStartMinute ?? this.quietHoursStartMinute,
      quietHoursEndMinute: quietHoursEndMinute ?? this.quietHoursEndMinute,
      themeMode: themeMode ?? this.themeMode,
      pinHash: pinHash ?? this.pinHash,
      pinSalt: pinSalt ?? this.pinSalt,
      lockAfterMinutes: lockAfterMinutes ?? this.lockAfterMinutes,
      monthlyLimitMinor: monthlyLimitMinor ?? this.monthlyLimitMinor,
      lastNotifiedAtMillis: lastNotifiedAtMillis ?? this.lastNotifiedAtMillis,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (transactionAlerts.present) {
      map['transaction_alerts'] = Variable<bool>(transactionAlerts.value);
    }
    if (expiryReminders.present) {
      map['expiry_reminders'] = Variable<bool>(expiryReminders.value);
    }
    if (hideAmountsInNotifications.present) {
      map['hide_amounts_in_notifications'] = Variable<bool>(
        hideAmountsInNotifications.value,
      );
    }
    if (quietHoursEnabled.present) {
      map['quiet_hours_enabled'] = Variable<bool>(quietHoursEnabled.value);
    }
    if (quietHoursStartMinute.present) {
      map['quiet_hours_start_minute'] = Variable<int>(
        quietHoursStartMinute.value,
      );
    }
    if (quietHoursEndMinute.present) {
      map['quiet_hours_end_minute'] = Variable<int>(quietHoursEndMinute.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(themeMode.value);
    }
    if (pinHash.present) {
      map['pin_hash'] = Variable<String>(pinHash.value);
    }
    if (pinSalt.present) {
      map['pin_salt'] = Variable<String>(pinSalt.value);
    }
    if (lockAfterMinutes.present) {
      map['lock_after_minutes'] = Variable<int>(lockAfterMinutes.value);
    }
    if (monthlyLimitMinor.present) {
      map['monthly_limit_minor'] = Variable<int>(monthlyLimitMinor.value);
    }
    if (lastNotifiedAtMillis.present) {
      map['last_notified_at_millis'] = Variable<int>(
        lastNotifiedAtMillis.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PreferencesCompanion(')
          ..write('id: $id, ')
          ..write('transactionAlerts: $transactionAlerts, ')
          ..write('expiryReminders: $expiryReminders, ')
          ..write('hideAmountsInNotifications: $hideAmountsInNotifications, ')
          ..write('quietHoursEnabled: $quietHoursEnabled, ')
          ..write('quietHoursStartMinute: $quietHoursStartMinute, ')
          ..write('quietHoursEndMinute: $quietHoursEndMinute, ')
          ..write('themeMode: $themeMode, ')
          ..write('pinHash: $pinHash, ')
          ..write('pinSalt: $pinSalt, ')
          ..write('lockAfterMinutes: $lockAfterMinutes, ')
          ..write('monthlyLimitMinor: $monthlyLimitMinor, ')
          ..write('lastNotifiedAtMillis: $lastNotifiedAtMillis')
          ..write(')'))
        .toString();
  }
}

class $CategoryRulesTable extends CategoryRules
    with TableInfo<$CategoryRulesTable, CategoryRule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoryRulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _matchKeyMeta = const VerificationMeta(
    'matchKey',
  );
  @override
  late final GeneratedColumn<String> matchKey = GeneratedColumn<String>(
    'match_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($CategoryRulesTable.$convertercreatedAt);
  @override
  List<GeneratedColumn> get $columns => [id, matchKey, categoryId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'category_rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoryRule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('match_key')) {
      context.handle(
        _matchKeyMeta,
        matchKey.isAcceptableOrUnknown(data['match_key']!, _matchKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_matchKeyMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CategoryRule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryRule(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      matchKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}match_key'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      createdAt: $CategoryRulesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
    );
  }

  @override
  $CategoryRulesTable createAlias(String alias) {
    return $CategoryRulesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const DateTimeMillisConverter();
}

class CategoryRule extends DataClass implements Insertable<CategoryRule> {
  final String id;

  /// The counterparty name, lowercased and with its spacing collapsed, so a
  /// rule still fires when the bank writes the same name differently.
  final String matchKey;
  final String categoryId;
  final DateTime createdAt;
  const CategoryRule({
    required this.id,
    required this.matchKey,
    required this.categoryId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['match_key'] = Variable<String>(matchKey);
    map['category_id'] = Variable<String>(categoryId);
    {
      map['created_at'] = Variable<int>(
        $CategoryRulesTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    return map;
  }

  CategoryRulesCompanion toCompanion(bool nullToAbsent) {
    return CategoryRulesCompanion(
      id: Value(id),
      matchKey: Value(matchKey),
      categoryId: Value(categoryId),
      createdAt: Value(createdAt),
    );
  }

  factory CategoryRule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryRule(
      id: serializer.fromJson<String>(json['id']),
      matchKey: serializer.fromJson<String>(json['matchKey']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'matchKey': serializer.toJson<String>(matchKey),
      'categoryId': serializer.toJson<String>(categoryId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  CategoryRule copyWith({
    String? id,
    String? matchKey,
    String? categoryId,
    DateTime? createdAt,
  }) => CategoryRule(
    id: id ?? this.id,
    matchKey: matchKey ?? this.matchKey,
    categoryId: categoryId ?? this.categoryId,
    createdAt: createdAt ?? this.createdAt,
  );
  CategoryRule copyWithCompanion(CategoryRulesCompanion data) {
    return CategoryRule(
      id: data.id.present ? data.id.value : this.id,
      matchKey: data.matchKey.present ? data.matchKey.value : this.matchKey,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryRule(')
          ..write('id: $id, ')
          ..write('matchKey: $matchKey, ')
          ..write('categoryId: $categoryId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, matchKey, categoryId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryRule &&
          other.id == this.id &&
          other.matchKey == this.matchKey &&
          other.categoryId == this.categoryId &&
          other.createdAt == this.createdAt);
}

class CategoryRulesCompanion extends UpdateCompanion<CategoryRule> {
  final Value<String> id;
  final Value<String> matchKey;
  final Value<String> categoryId;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const CategoryRulesCompanion({
    this.id = const Value.absent(),
    this.matchKey = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoryRulesCompanion.insert({
    required String id,
    required String matchKey,
    required String categoryId,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       matchKey = Value(matchKey),
       categoryId = Value(categoryId),
       createdAt = Value(createdAt);
  static Insertable<CategoryRule> custom({
    Expression<String>? id,
    Expression<String>? matchKey,
    Expression<String>? categoryId,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (matchKey != null) 'match_key': matchKey,
      if (categoryId != null) 'category_id': categoryId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoryRulesCompanion copyWith({
    Value<String>? id,
    Value<String>? matchKey,
    Value<String>? categoryId,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return CategoryRulesCompanion(
      id: id ?? this.id,
      matchKey: matchKey ?? this.matchKey,
      categoryId: categoryId ?? this.categoryId,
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
    if (matchKey.present) {
      map['match_key'] = Variable<String>(matchKey.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $CategoryRulesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoryRulesCompanion(')
          ..write('id: $id, ')
          ..write('matchKey: $matchKey, ')
          ..write('categoryId: $categoryId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $MessagesTable messages = $MessagesTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $TransactionsTable transactions = $TransactionsTable(this);
  late final $PackageInstancesTable packageInstances = $PackageInstancesTable(
    this,
  );
  late final $PackageBalancesTable packageBalances = $PackageBalancesTable(
    this,
  );
  late final $AlertsTable alerts = $AlertsTable(this);
  late final $ParseAttemptsTable parseAttempts = $ParseAttemptsTable(this);
  late final $TrustedSendersTable trustedSenders = $TrustedSendersTable(this);
  late final $ProfilesTable profiles = $ProfilesTable(this);
  late final $PreferencesTable preferences = $PreferencesTable(this);
  late final $CategoryRulesTable categoryRules = $CategoryRulesTable(this);
  late final Index idxMessagesReceivedAt = Index(
    'idx_messages_received_at',
    'CREATE INDEX idx_messages_received_at ON messages (received_at)',
  );
  late final Index idxMessagesProviderCategory = Index(
    'idx_messages_provider_category',
    'CREATE INDEX idx_messages_provider_category ON messages (provider, category)',
  );
  late final Index idxMessagesProcessingStatus = Index(
    'idx_messages_processing_status',
    'CREATE INDEX idx_messages_processing_status ON messages (processing_status)',
  );
  late final Index idxTransactionsOccurredAt = Index(
    'idx_transactions_occurred_at',
    'CREATE INDEX idx_transactions_occurred_at ON transactions (transaction_at)',
  );
  late final Index idxTransactionsType = Index(
    'idx_transactions_type',
    'CREATE INDEX idx_transactions_type ON transactions (transaction_type)',
  );
  late final Index idxTransactionsProviderReference = Index(
    'idx_transactions_provider_reference',
    'CREATE INDEX idx_transactions_provider_reference ON transactions (provider, reference)',
  );
  late final Index idxTransactionsCategory = Index(
    'idx_transactions_category',
    'CREATE INDEX idx_transactions_category ON transactions (category_id)',
  );
  late final Index idxPackageInstancesExpiry = Index(
    'idx_package_instances_expiry',
    'CREATE INDEX idx_package_instances_expiry ON package_instances (expires_at)',
  );
  late final Index idxPackageBalancesTypeObserved = Index(
    'idx_package_balances_type_observed',
    'CREATE INDEX idx_package_balances_type_observed ON package_balances (resource_type, observed_at)',
  );
  late final Index idxPackageBalancesExpiry = Index(
    'idx_package_balances_expiry',
    'CREATE INDEX idx_package_balances_expiry ON package_balances (expires_at)',
  );
  late final Index idxAlertsUnread = Index(
    'idx_alerts_unread',
    'CREATE INDEX idx_alerts_unread ON alerts (is_read, created_at)',
  );
  late final Index idxParseAttemptsMessage = Index(
    'idx_parse_attempts_message',
    'CREATE INDEX idx_parse_attempts_message ON parse_attempts (message_id)',
  );
  late final Index idxTrustedSendersProvider = Index(
    'idx_trusted_senders_provider',
    'CREATE INDEX idx_trusted_senders_provider ON trusted_senders (provider)',
  );
  late final Index idxCategoryRulesMatch = Index(
    'idx_category_rules_match',
    'CREATE UNIQUE INDEX idx_category_rules_match ON category_rules (match_key)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    messages,
    categories,
    transactions,
    packageInstances,
    packageBalances,
    alerts,
    parseAttempts,
    trustedSenders,
    profiles,
    preferences,
    categoryRules,
    idxMessagesReceivedAt,
    idxMessagesProviderCategory,
    idxMessagesProcessingStatus,
    idxTransactionsOccurredAt,
    idxTransactionsType,
    idxTransactionsProviderReference,
    idxTransactionsCategory,
    idxPackageInstancesExpiry,
    idxPackageBalancesTypeObserved,
    idxPackageBalancesExpiry,
    idxAlertsUnread,
    idxParseAttemptsMessage,
    idxTrustedSendersProvider,
    idxCategoryRulesMatch,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'messages',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('transactions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categories',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('transactions', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'package_instances',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('package_balances', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'messages',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('package_balances', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'messages',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('alerts', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'messages',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('parse_attempts', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categories',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('category_rules', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$MessagesTableCreateCompanionBuilder = MessagesCompanion Function({
  required String id,
  Value<String?> sender,
  required String body,
  required DateTime receivedAt,
  required ProviderType provider,
  required MessageCategory category,
  required MessageType messageType,
  required ParseStatus processingStatus,
  required MessageSource source,
  required ProviderConfidence providerConfidence,
  Value<DateTime?> bodyDeletedAt,
  Value<String?> parserVersion,
  required String fingerprint,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$MessagesTableUpdateCompanionBuilder = MessagesCompanion Function({
  Value<String> id,
  Value<String?> sender,
  Value<String> body,
  Value<DateTime> receivedAt,
  Value<ProviderType> provider,
  Value<MessageCategory> category,
  Value<MessageType> messageType,
  Value<ParseStatus> processingStatus,
  Value<MessageSource> source,
  Value<ProviderConfidence> providerConfidence,
  Value<DateTime?> bodyDeletedAt,
  Value<String?> parserVersion,
  Value<String> fingerprint,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$MessagesTableReferences
    extends BaseReferences<_$AppDatabase, $MessagesTable, Message> {
  $$MessagesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TransactionsTable, List<Transaction>>
  _transactionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.transactions,
    aliasName: 'messages__id__transactions__message_id',
  );

  $$TransactionsTableProcessedTableManager get transactionsRefs {
    final manager = $$TransactionsTableTableManager(
      $_db,
      $_db.transactions,
    ).filter((f) => f.messageId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_transactionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PackageBalancesTable, List<PackageBalance>>
  _packageBalancesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.packageBalances,
    aliasName: 'messages__id__package_balances__message_id',
  );

  $$PackageBalancesTableProcessedTableManager get packageBalancesRefs {
    final manager = $$PackageBalancesTableTableManager(
      $_db,
      $_db.packageBalances,
    ).filter((f) => f.messageId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _packageBalancesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AlertsTable, List<Alert>> _alertsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.alerts,
    aliasName: 'messages__id__alerts__message_id',
  );

  $$AlertsTableProcessedTableManager get alertsRefs {
    final manager = $$AlertsTableTableManager(
      $_db,
      $_db.alerts,
    ).filter((f) => f.messageId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_alertsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ParseAttemptsTable, List<ParseAttempt>>
  _parseAttemptsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.parseAttempts,
    aliasName: 'messages__id__parse_attempts__message_id',
  );

  $$ParseAttemptsTableProcessedTableManager get parseAttemptsRefs {
    final manager = $$ParseAttemptsTableTableManager(
      $_db,
      $_db.parseAttempts,
    ).filter((f) => f.messageId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_parseAttemptsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MessagesTableFilterComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableFilterComposer({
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

  ColumnFilters<String> get sender => $composableBuilder(
    column: $table.sender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get receivedAt =>
      $composableBuilder(
        column: $table.receivedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<ProviderType, ProviderType, String>
  get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<MessageCategory, MessageCategory, String>
  get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<MessageType, MessageType, String>
  get messageType => $composableBuilder(
    column: $table.messageType,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<ParseStatus, ParseStatus, String>
  get processingStatus => $composableBuilder(
    column: $table.processingStatus,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<MessageSource, MessageSource, String>
  get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<ProviderConfidence, ProviderConfidence, String>
  get providerConfidence => $composableBuilder(
    column: $table.providerConfidence,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get bodyDeletedAt =>
      $composableBuilder(
        column: $table.bodyDeletedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get parserVersion => $composableBuilder(
    column: $table.parserVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  Expression<bool> transactionsRefs(
    Expression<bool> Function($$TransactionsTableFilterComposer f) f,
  ) {
    final $$TransactionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.messageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableFilterComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> packageBalancesRefs(
    Expression<bool> Function($$PackageBalancesTableFilterComposer f) f,
  ) {
    final $$PackageBalancesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.packageBalances,
      getReferencedColumn: (t) => t.messageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PackageBalancesTableFilterComposer(
            $db: $db,
            $table: $db.packageBalances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> alertsRefs(
    Expression<bool> Function($$AlertsTableFilterComposer f) f,
  ) {
    final $$AlertsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.alerts,
      getReferencedColumn: (t) => t.messageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlertsTableFilterComposer(
            $db: $db,
            $table: $db.alerts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> parseAttemptsRefs(
    Expression<bool> Function($$ParseAttemptsTableFilterComposer f) f,
  ) {
    final $$ParseAttemptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.parseAttempts,
      getReferencedColumn: (t) => t.messageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParseAttemptsTableFilterComposer(
            $db: $db,
            $table: $db.parseAttempts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MessagesTableOrderingComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableOrderingComposer({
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

  ColumnOrderings<String> get sender => $composableBuilder(
    column: $table.sender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get messageType => $composableBuilder(
    column: $table.messageType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get processingStatus => $composableBuilder(
    column: $table.processingStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get providerConfidence => $composableBuilder(
    column: $table.providerConfidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bodyDeletedAt => $composableBuilder(
    column: $table.bodyDeletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parserVersion => $composableBuilder(
    column: $table.parserVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MessagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sender =>
      $composableBuilder(column: $table.sender, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get receivedAt =>
      $composableBuilder(
        column: $table.receivedAt,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<ProviderType, String> get provider =>
      $composableBuilder(column: $table.provider, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MessageCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MessageType, String> get messageType =>
      $composableBuilder(
        column: $table.messageType,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<ParseStatus, String> get processingStatus =>
      $composableBuilder(
        column: $table.processingStatus,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<MessageSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ProviderConfidence, String>
  get providerConfidence => $composableBuilder(
    column: $table.providerConfidence,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime?, int> get bodyDeletedAt =>
      $composableBuilder(
        column: $table.bodyDeletedAt,
        builder: (column) => column,
      );

  GeneratedColumn<String> get parserVersion => $composableBuilder(
    column: $table.parserVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> transactionsRefs<T extends Object>(
    Expression<T> Function($$TransactionsTableAnnotationComposer a) f,
  ) {
    final $$TransactionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.messageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableAnnotationComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> packageBalancesRefs<T extends Object>(
    Expression<T> Function($$PackageBalancesTableAnnotationComposer a) f,
  ) {
    final $$PackageBalancesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.packageBalances,
      getReferencedColumn: (t) => t.messageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PackageBalancesTableAnnotationComposer(
            $db: $db,
            $table: $db.packageBalances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> alertsRefs<T extends Object>(
    Expression<T> Function($$AlertsTableAnnotationComposer a) f,
  ) {
    final $$AlertsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.alerts,
      getReferencedColumn: (t) => t.messageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlertsTableAnnotationComposer(
            $db: $db,
            $table: $db.alerts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> parseAttemptsRefs<T extends Object>(
    Expression<T> Function($$ParseAttemptsTableAnnotationComposer a) f,
  ) {
    final $$ParseAttemptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.parseAttempts,
      getReferencedColumn: (t) => t.messageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParseAttemptsTableAnnotationComposer(
            $db: $db,
            $table: $db.parseAttempts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MessagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MessagesTable,
          Message,
          $$MessagesTableFilterComposer,
          $$MessagesTableOrderingComposer,
          $$MessagesTableAnnotationComposer,
          $$MessagesTableCreateCompanionBuilder,
          $$MessagesTableUpdateCompanionBuilder,
          (Message, $$MessagesTableReferences),
          Message,
          PrefetchHooks Function({
            bool transactionsRefs,
            bool packageBalancesRefs,
            bool alertsRefs,
            bool parseAttemptsRefs,
          })
        > {
  $$MessagesTableTableManager(_$AppDatabase db, $MessagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MessagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> sender = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<DateTime> receivedAt = const Value.absent(),
                Value<ProviderType> provider = const Value.absent(),
                Value<MessageCategory> category = const Value.absent(),
                Value<MessageType> messageType = const Value.absent(),
                Value<ParseStatus> processingStatus = const Value.absent(),
                Value<MessageSource> source = const Value.absent(),
                Value<ProviderConfidence> providerConfidence =
                    const Value.absent(),
                Value<DateTime?> bodyDeletedAt = const Value.absent(),
                Value<String?> parserVersion = const Value.absent(),
                Value<String> fingerprint = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MessagesCompanion(
                id: id,
                sender: sender,
                body: body,
                receivedAt: receivedAt,
                provider: provider,
                category: category,
                messageType: messageType,
                processingStatus: processingStatus,
                source: source,
                providerConfidence: providerConfidence,
                bodyDeletedAt: bodyDeletedAt,
                parserVersion: parserVersion,
                fingerprint: fingerprint,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> sender = const Value.absent(),
                required String body,
                required DateTime receivedAt,
                required ProviderType provider,
                required MessageCategory category,
                required MessageType messageType,
                required ParseStatus processingStatus,
                required MessageSource source,
                required ProviderConfidence providerConfidence,
                Value<DateTime?> bodyDeletedAt = const Value.absent(),
                Value<String?> parserVersion = const Value.absent(),
                required String fingerprint,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => MessagesCompanion.insert(
                id: id,
                sender: sender,
                body: body,
                receivedAt: receivedAt,
                provider: provider,
                category: category,
                messageType: messageType,
                processingStatus: processingStatus,
                source: source,
                providerConfidence: providerConfidence,
                bodyDeletedAt: bodyDeletedAt,
                parserVersion: parserVersion,
                fingerprint: fingerprint,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MessagesTable, Message>(table),
                  $$MessagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                transactionsRefs = false,
                packageBalancesRefs = false,
                alertsRefs = false,
                parseAttemptsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (transactionsRefs) db.transactions,
                    if (packageBalancesRefs) db.packageBalances,
                    if (alertsRefs) db.alerts,
                    if (parseAttemptsRefs) db.parseAttempts,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (transactionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Message,
                          $MessagesTable,
                          Transaction,
                          $TransactionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MessagesTableReferences
                              ._transactionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MessagesTableReferences(
                                db,
                                table,
                                p0,
                              ).transactionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'message_id',
                          typedResults: items,
                        ),
                      if (packageBalancesRefs)
                        await $_getPrefetchedDataByColumns<
                          Message,
                          $MessagesTable,
                          PackageBalance,
                          $PackageBalancesTable
                        >(
                          currentTable: table,
                          referencedTable: $$MessagesTableReferences
                              ._packageBalancesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MessagesTableReferences(
                                db,
                                table,
                                p0,
                              ).packageBalancesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'message_id',
                          typedResults: items,
                        ),
                      if (alertsRefs)
                        await $_getPrefetchedDataByColumns<
                          Message,
                          $MessagesTable,
                          Alert,
                          $AlertsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MessagesTableReferences
                              ._alertsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MessagesTableReferences(
                                db,
                                table,
                                p0,
                              ).alertsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'message_id',
                          typedResults: items,
                        ),
                      if (parseAttemptsRefs)
                        await $_getPrefetchedDataByColumns<
                          Message,
                          $MessagesTable,
                          ParseAttempt,
                          $ParseAttemptsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MessagesTableReferences
                              ._parseAttemptsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MessagesTableReferences(
                                db,
                                table,
                                p0,
                              ).parseAttemptsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'message_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MessagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MessagesTable,
      Message,
      $$MessagesTableFilterComposer,
      $$MessagesTableOrderingComposer,
      $$MessagesTableAnnotationComposer,
      $$MessagesTableCreateCompanionBuilder,
      $$MessagesTableUpdateCompanionBuilder,
      (Message, $$MessagesTableReferences),
      Message,
      PrefetchHooks Function({
        bool transactionsRefs,
        bool packageBalancesRefs,
        bool alertsRefs,
        bool parseAttemptsRefs,
      })
    >;
typedef $$CategoriesTableCreateCompanionBuilder = CategoriesCompanion Function({
  required String id,
  required String name,
  required CategoryKind kind,
  required String iconKey,
  required int colorValue,
  Value<bool> isBuiltIn,
  Value<int> sortOrder,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$CategoriesTableUpdateCompanionBuilder = CategoriesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<CategoryKind> kind,
  Value<String> iconKey,
  Value<int> colorValue,
  Value<bool> isBuiltIn,
  Value<int> sortOrder,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$CategoriesTableReferences
    extends BaseReferences<_$AppDatabase, $CategoriesTable, Category> {
  $$CategoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TransactionsTable, List<Transaction>>
  _transactionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.transactions,
    aliasName: 'categories__id__transactions__category_id',
  );

  $$TransactionsTableProcessedTableManager get transactionsRefs {
    final manager = $$TransactionsTableTableManager(
      $_db,
      $_db.transactions,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_transactionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CategoryRulesTable, List<CategoryRule>>
  _categoryRulesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.categoryRules,
    aliasName: 'categories__id__category_rules__category_id',
  );

  $$CategoryRulesTableProcessedTableManager get categoryRulesRefs {
    final manager = $$CategoryRulesTableTableManager(
      $_db,
      $_db.categoryRules,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_categoryRulesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<CategoryKind, CategoryKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBuiltIn => $composableBuilder(
    column: $table.isBuiltIn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  Expression<bool> transactionsRefs(
    Expression<bool> Function($$TransactionsTableFilterComposer f) f,
  ) {
    final $$TransactionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableFilterComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> categoryRulesRefs(
    Expression<bool> Function($$CategoryRulesTableFilterComposer f) f,
  ) {
    final $$CategoryRulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.categoryRules,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoryRulesTableFilterComposer(
            $db: $db,
            $table: $db.categoryRules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBuiltIn => $composableBuilder(
    column: $table.isBuiltIn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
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

  GeneratedColumnWithTypeConverter<CategoryKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get iconKey =>
      $composableBuilder(column: $table.iconKey, builder: (column) => column);

  GeneratedColumn<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isBuiltIn =>
      $composableBuilder(column: $table.isBuiltIn, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> transactionsRefs<T extends Object>(
    Expression<T> Function($$TransactionsTableAnnotationComposer a) f,
  ) {
    final $$TransactionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableAnnotationComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> categoryRulesRefs<T extends Object>(
    Expression<T> Function($$CategoryRulesTableAnnotationComposer a) f,
  ) {
    final $$CategoryRulesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.categoryRules,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoryRulesTableAnnotationComposer(
            $db: $db,
            $table: $db.categoryRules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTable,
          Category,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (Category, $$CategoriesTableReferences),
          Category,
          PrefetchHooks Function({
            bool transactionsRefs,
            bool categoryRulesRefs,
          })
        > {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<CategoryKind> kind = const Value.absent(),
                Value<String> iconKey = const Value.absent(),
                Value<int> colorValue = const Value.absent(),
                Value<bool> isBuiltIn = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion(
                id: id,
                name: name,
                kind: kind,
                iconKey: iconKey,
                colorValue: colorValue,
                isBuiltIn: isBuiltIn,
                sortOrder: sortOrder,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required CategoryKind kind,
                required String iconKey,
                required int colorValue,
                Value<bool> isBuiltIn = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                name: name,
                kind: kind,
                iconKey: iconKey,
                colorValue: colorValue,
                isBuiltIn: isBuiltIn,
                sortOrder: sortOrder,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriesTable, Category>(table),
                  $$CategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({transactionsRefs = false, categoryRulesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (transactionsRefs) db.transactions,
                    if (categoryRulesRefs) db.categoryRules,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (transactionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Category,
                          $CategoriesTable,
                          Transaction,
                          $TransactionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableReferences
                              ._transactionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).transactionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'category_id',
                          typedResults: items,
                        ),
                      if (categoryRulesRefs)
                        await $_getPrefetchedDataByColumns<
                          Category,
                          $CategoriesTable,
                          CategoryRule,
                          $CategoryRulesTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableReferences
                              ._categoryRulesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).categoryRulesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'category_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTable,
      Category,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (Category, $$CategoriesTableReferences),
      Category,
      PrefetchHooks Function({bool transactionsRefs, bool categoryRulesRefs})
    >;
typedef $$TransactionsTableCreateCompanionBuilder =
    TransactionsCompanion Function({
      required String id,
      required String messageId,
      required ProviderType provider,
      required TransactionDirection transactionType,
      required int amountMinor,
      Value<String> currency,
      Value<int?> feeMinor,
      Value<int?> taxMinor,
      Value<int?> otherChargesMinor,
      Value<int?> totalDebitMinor,
      Value<String?> counterpartyName,
      Value<String?> counterpartyPhone,
      Value<String?> accountRef,
      Value<int?> reportedBalanceMinor,
      Value<DateTime?> transactionAt,
      Value<String?> reference,
      Value<String?> categoryId,
      Value<String?> remark,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$TransactionsTableUpdateCompanionBuilder =
    TransactionsCompanion Function({
      Value<String> id,
      Value<String> messageId,
      Value<ProviderType> provider,
      Value<TransactionDirection> transactionType,
      Value<int> amountMinor,
      Value<String> currency,
      Value<int?> feeMinor,
      Value<int?> taxMinor,
      Value<int?> otherChargesMinor,
      Value<int?> totalDebitMinor,
      Value<String?> counterpartyName,
      Value<String?> counterpartyPhone,
      Value<String?> accountRef,
      Value<int?> reportedBalanceMinor,
      Value<DateTime?> transactionAt,
      Value<String?> reference,
      Value<String?> categoryId,
      Value<String?> remark,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$TransactionsTableReferences
    extends BaseReferences<_$AppDatabase, $TransactionsTable, Transaction> {
  $$TransactionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MessagesTable _messageIdTable(_$AppDatabase db) =>
      db.messages.createAlias('transactions__message_id__messages__id');

  $$MessagesTableProcessedTableManager get messageId {
    final $_column = $_itemColumn<String>('message_id')!;

    final manager = $$MessagesTableTableManager(
      $_db,
      $_db.messages,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_messageIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) =>
      db.categories.createAlias('transactions__category_id__categories__id');

  $$CategoriesTableProcessedTableManager? get categoryId {
    final $_column = $_itemColumn<String>('category_id');
    if ($_column == null) return null;
    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<ProviderType, ProviderType, String>
  get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<
    TransactionDirection,
    TransactionDirection,
    String
  >
  get transactionType => $composableBuilder(
    column: $table.transactionType,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get feeMinor => $composableBuilder(
    column: $table.feeMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get taxMinor => $composableBuilder(
    column: $table.taxMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get otherChargesMinor => $composableBuilder(
    column: $table.otherChargesMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalDebitMinor => $composableBuilder(
    column: $table.totalDebitMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get counterpartyName => $composableBuilder(
    column: $table.counterpartyName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get counterpartyPhone => $composableBuilder(
    column: $table.counterpartyPhone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountRef => $composableBuilder(
    column: $table.accountRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reportedBalanceMinor => $composableBuilder(
    column: $table.reportedBalanceMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get transactionAt =>
      $composableBuilder(
        column: $table.transactionAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remark => $composableBuilder(
    column: $table.remark,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$MessagesTableFilterComposer get messageId {
    final $$MessagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.messageId,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableFilterComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableOrderingComposer({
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

  ColumnOrderings<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transactionType => $composableBuilder(
    column: $table.transactionType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get feeMinor => $composableBuilder(
    column: $table.feeMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get taxMinor => $composableBuilder(
    column: $table.taxMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get otherChargesMinor => $composableBuilder(
    column: $table.otherChargesMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalDebitMinor => $composableBuilder(
    column: $table.totalDebitMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get counterpartyName => $composableBuilder(
    column: $table.counterpartyName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get counterpartyPhone => $composableBuilder(
    column: $table.counterpartyPhone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountRef => $composableBuilder(
    column: $table.accountRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reportedBalanceMinor => $composableBuilder(
    column: $table.reportedBalanceMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get transactionAt => $composableBuilder(
    column: $table.transactionAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remark => $composableBuilder(
    column: $table.remark,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$MessagesTableOrderingComposer get messageId {
    final $$MessagesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.messageId,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableOrderingComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ProviderType, String> get provider =>
      $composableBuilder(column: $table.provider, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TransactionDirection, String>
  get transactionType => $composableBuilder(
    column: $table.transactionType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<int> get feeMinor =>
      $composableBuilder(column: $table.feeMinor, builder: (column) => column);

  GeneratedColumn<int> get taxMinor =>
      $composableBuilder(column: $table.taxMinor, builder: (column) => column);

  GeneratedColumn<int> get otherChargesMinor => $composableBuilder(
    column: $table.otherChargesMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalDebitMinor => $composableBuilder(
    column: $table.totalDebitMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get counterpartyName => $composableBuilder(
    column: $table.counterpartyName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get counterpartyPhone => $composableBuilder(
    column: $table.counterpartyPhone,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accountRef => $composableBuilder(
    column: $table.accountRef,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reportedBalanceMinor => $composableBuilder(
    column: $table.reportedBalanceMinor,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime?, int> get transactionAt =>
      $composableBuilder(
        column: $table.transactionAt,
        builder: (column) => column,
      );

  GeneratedColumn<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => column);

  GeneratedColumn<String> get remark =>
      $composableBuilder(column: $table.remark, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$MessagesTableAnnotationComposer get messageId {
    final $$MessagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.messageId,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableAnnotationComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransactionsTable,
          Transaction,
          $$TransactionsTableFilterComposer,
          $$TransactionsTableOrderingComposer,
          $$TransactionsTableAnnotationComposer,
          $$TransactionsTableCreateCompanionBuilder,
          $$TransactionsTableUpdateCompanionBuilder,
          (Transaction, $$TransactionsTableReferences),
          Transaction,
          PrefetchHooks Function({bool messageId, bool categoryId})
        > {
  $$TransactionsTableTableManager(_$AppDatabase db, $TransactionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> messageId = const Value.absent(),
                Value<ProviderType> provider = const Value.absent(),
                Value<TransactionDirection> transactionType =
                    const Value.absent(),
                Value<int> amountMinor = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int?> feeMinor = const Value.absent(),
                Value<int?> taxMinor = const Value.absent(),
                Value<int?> otherChargesMinor = const Value.absent(),
                Value<int?> totalDebitMinor = const Value.absent(),
                Value<String?> counterpartyName = const Value.absent(),
                Value<String?> counterpartyPhone = const Value.absent(),
                Value<String?> accountRef = const Value.absent(),
                Value<int?> reportedBalanceMinor = const Value.absent(),
                Value<DateTime?> transactionAt = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String?> remark = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionsCompanion(
                id: id,
                messageId: messageId,
                provider: provider,
                transactionType: transactionType,
                amountMinor: amountMinor,
                currency: currency,
                feeMinor: feeMinor,
                taxMinor: taxMinor,
                otherChargesMinor: otherChargesMinor,
                totalDebitMinor: totalDebitMinor,
                counterpartyName: counterpartyName,
                counterpartyPhone: counterpartyPhone,
                accountRef: accountRef,
                reportedBalanceMinor: reportedBalanceMinor,
                transactionAt: transactionAt,
                reference: reference,
                categoryId: categoryId,
                remark: remark,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String messageId,
                required ProviderType provider,
                required TransactionDirection transactionType,
                required int amountMinor,
                Value<String> currency = const Value.absent(),
                Value<int?> feeMinor = const Value.absent(),
                Value<int?> taxMinor = const Value.absent(),
                Value<int?> otherChargesMinor = const Value.absent(),
                Value<int?> totalDebitMinor = const Value.absent(),
                Value<String?> counterpartyName = const Value.absent(),
                Value<String?> counterpartyPhone = const Value.absent(),
                Value<String?> accountRef = const Value.absent(),
                Value<int?> reportedBalanceMinor = const Value.absent(),
                Value<DateTime?> transactionAt = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String?> remark = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => TransactionsCompanion.insert(
                id: id,
                messageId: messageId,
                provider: provider,
                transactionType: transactionType,
                amountMinor: amountMinor,
                currency: currency,
                feeMinor: feeMinor,
                taxMinor: taxMinor,
                otherChargesMinor: otherChargesMinor,
                totalDebitMinor: totalDebitMinor,
                counterpartyName: counterpartyName,
                counterpartyPhone: counterpartyPhone,
                accountRef: accountRef,
                reportedBalanceMinor: reportedBalanceMinor,
                transactionAt: transactionAt,
                reference: reference,
                categoryId: categoryId,
                remark: remark,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TransactionsTable, Transaction>(table),
                  $$TransactionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({messageId = false, categoryId = false}) {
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
                    if (messageId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.messageId,
                        referencedTable: $$TransactionsTableReferences
                            ._messageIdTable(db),
                        referencedColumn: $$TransactionsTableReferences
                            ._messageIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (categoryId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.categoryId,
                        referencedTable: $$TransactionsTableReferences
                            ._categoryIdTable(db),
                        referencedColumn: $$TransactionsTableReferences
                            ._categoryIdTable(db)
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

typedef $$TransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransactionsTable,
      Transaction,
      $$TransactionsTableFilterComposer,
      $$TransactionsTableOrderingComposer,
      $$TransactionsTableAnnotationComposer,
      $$TransactionsTableCreateCompanionBuilder,
      $$TransactionsTableUpdateCompanionBuilder,
      (Transaction, $$TransactionsTableReferences),
      Transaction,
      PrefetchHooks Function({bool messageId, bool categoryId})
    >;
typedef $$PackageInstancesTableCreateCompanionBuilder =
    PackageInstancesCompanion Function({
      required String id,
      required ProviderType provider,
      Value<String?> packageName,
      Value<DateTime?> activatedAt,
      Value<DateTime?> expiresAt,
      required PackageStatus status,
      Value<int?> initialAmountThousandths,
      Value<String?> unit,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$PackageInstancesTableUpdateCompanionBuilder =
    PackageInstancesCompanion Function({
      Value<String> id,
      Value<ProviderType> provider,
      Value<String?> packageName,
      Value<DateTime?> activatedAt,
      Value<DateTime?> expiresAt,
      Value<PackageStatus> status,
      Value<int?> initialAmountThousandths,
      Value<String?> unit,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$PackageInstancesTableReferences
    extends
        BaseReferences<_$AppDatabase, $PackageInstancesTable, PackageInstance> {
  $$PackageInstancesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$PackageBalancesTable, List<PackageBalance>>
  _packageBalancesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.packageBalances,
    aliasName: 'package_instances__id__package_balances__package_instance_id',
  );

  $$PackageBalancesTableProcessedTableManager get packageBalancesRefs {
    final manager =
        $$PackageBalancesTableTableManager($_db, $_db.packageBalances).filter(
          (f) => f.packageInstanceId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _packageBalancesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PackageInstancesTableFilterComposer
    extends Composer<_$AppDatabase, $PackageInstancesTable> {
  $$PackageInstancesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<ProviderType, ProviderType, String>
  get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get activatedAt =>
      $composableBuilder(
        column: $table.activatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get expiresAt =>
      $composableBuilder(
        column: $table.expiresAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<PackageStatus, PackageStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get initialAmountThousandths => $composableBuilder(
    column: $table.initialAmountThousandths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  Expression<bool> packageBalancesRefs(
    Expression<bool> Function($$PackageBalancesTableFilterComposer f) f,
  ) {
    final $$PackageBalancesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.packageBalances,
      getReferencedColumn: (t) => t.packageInstanceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PackageBalancesTableFilterComposer(
            $db: $db,
            $table: $db.packageBalances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PackageInstancesTableOrderingComposer
    extends Composer<_$AppDatabase, $PackageInstancesTable> {
  $$PackageInstancesTableOrderingComposer({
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

  ColumnOrderings<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get activatedAt => $composableBuilder(
    column: $table.activatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get initialAmountThousandths => $composableBuilder(
    column: $table.initialAmountThousandths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PackageInstancesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PackageInstancesTable> {
  $$PackageInstancesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ProviderType, String> get provider =>
      $composableBuilder(column: $table.provider, builder: (column) => column);

  GeneratedColumn<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime?, int> get activatedAt =>
      $composableBuilder(
        column: $table.activatedAt,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DateTime?, int> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PackageStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get initialAmountThousandths => $composableBuilder(
    column: $table.initialAmountThousandths,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> packageBalancesRefs<T extends Object>(
    Expression<T> Function($$PackageBalancesTableAnnotationComposer a) f,
  ) {
    final $$PackageBalancesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.packageBalances,
      getReferencedColumn: (t) => t.packageInstanceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PackageBalancesTableAnnotationComposer(
            $db: $db,
            $table: $db.packageBalances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PackageInstancesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PackageInstancesTable,
          PackageInstance,
          $$PackageInstancesTableFilterComposer,
          $$PackageInstancesTableOrderingComposer,
          $$PackageInstancesTableAnnotationComposer,
          $$PackageInstancesTableCreateCompanionBuilder,
          $$PackageInstancesTableUpdateCompanionBuilder,
          (PackageInstance, $$PackageInstancesTableReferences),
          PackageInstance,
          PrefetchHooks Function({bool packageBalancesRefs})
        > {
  $$PackageInstancesTableTableManager(
    _$AppDatabase db,
    $PackageInstancesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PackageInstancesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PackageInstancesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PackageInstancesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<ProviderType> provider = const Value.absent(),
                Value<String?> packageName = const Value.absent(),
                Value<DateTime?> activatedAt = const Value.absent(),
                Value<DateTime?> expiresAt = const Value.absent(),
                Value<PackageStatus> status = const Value.absent(),
                Value<int?> initialAmountThousandths = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PackageInstancesCompanion(
                id: id,
                provider: provider,
                packageName: packageName,
                activatedAt: activatedAt,
                expiresAt: expiresAt,
                status: status,
                initialAmountThousandths: initialAmountThousandths,
                unit: unit,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required ProviderType provider,
                Value<String?> packageName = const Value.absent(),
                Value<DateTime?> activatedAt = const Value.absent(),
                Value<DateTime?> expiresAt = const Value.absent(),
                required PackageStatus status,
                Value<int?> initialAmountThousandths = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => PackageInstancesCompanion.insert(
                id: id,
                provider: provider,
                packageName: packageName,
                activatedAt: activatedAt,
                expiresAt: expiresAt,
                status: status,
                initialAmountThousandths: initialAmountThousandths,
                unit: unit,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PackageInstancesTable, PackageInstance>(table),
                  $$PackageInstancesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({packageBalancesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (packageBalancesRefs) db.packageBalances,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (packageBalancesRefs)
                    await $_getPrefetchedDataByColumns<
                      PackageInstance,
                      $PackageInstancesTable,
                      PackageBalance,
                      $PackageBalancesTable
                    >(
                      currentTable: table,
                      referencedTable: $$PackageInstancesTableReferences
                          ._packageBalancesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$PackageInstancesTableReferences(
                            db,
                            table,
                            p0,
                          ).packageBalancesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'package_instance_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PackageInstancesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PackageInstancesTable,
      PackageInstance,
      $$PackageInstancesTableFilterComposer,
      $$PackageInstancesTableOrderingComposer,
      $$PackageInstancesTableAnnotationComposer,
      $$PackageInstancesTableCreateCompanionBuilder,
      $$PackageInstancesTableUpdateCompanionBuilder,
      (PackageInstance, $$PackageInstancesTableReferences),
      PackageInstance,
      PrefetchHooks Function({bool packageBalancesRefs})
    >;
typedef $$PackageBalancesTableCreateCompanionBuilder =
    PackageBalancesCompanion Function({
      required String id,
      Value<String?> packageInstanceId,
      required String messageId,
      required ResourceType resourceType,
      required int remainingThousandths,
      required String unit,
      required DateTime observedAt,
      Value<DateTime?> expiresAt,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$PackageBalancesTableUpdateCompanionBuilder =
    PackageBalancesCompanion Function({
      Value<String> id,
      Value<String?> packageInstanceId,
      Value<String> messageId,
      Value<ResourceType> resourceType,
      Value<int> remainingThousandths,
      Value<String> unit,
      Value<DateTime> observedAt,
      Value<DateTime?> expiresAt,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$PackageBalancesTableReferences
    extends
        BaseReferences<_$AppDatabase, $PackageBalancesTable, PackageBalance> {
  $$PackageBalancesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PackageInstancesTable _packageInstanceIdTable(_$AppDatabase db) =>
      db.packageInstances.createAlias(
        'package_balances__package_instance_id__package_instances__id',
      );

  $$PackageInstancesTableProcessedTableManager? get packageInstanceId {
    final $_column = $_itemColumn<String>('package_instance_id');
    if ($_column == null) return null;
    final manager = $$PackageInstancesTableTableManager(
      $_db,
      $_db.packageInstances,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_packageInstanceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MessagesTable _messageIdTable(_$AppDatabase db) =>
      db.messages.createAlias('package_balances__message_id__messages__id');

  $$MessagesTableProcessedTableManager get messageId {
    final $_column = $_itemColumn<String>('message_id')!;

    final manager = $$MessagesTableTableManager(
      $_db,
      $_db.messages,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_messageIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PackageBalancesTableFilterComposer
    extends Composer<_$AppDatabase, $PackageBalancesTable> {
  $$PackageBalancesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<ResourceType, ResourceType, String>
  get resourceType => $composableBuilder(
    column: $table.resourceType,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get remainingThousandths => $composableBuilder(
    column: $table.remainingThousandths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get observedAt =>
      $composableBuilder(
        column: $table.observedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get expiresAt =>
      $composableBuilder(
        column: $table.expiresAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$PackageInstancesTableFilterComposer get packageInstanceId {
    final $$PackageInstancesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageInstanceId,
      referencedTable: $db.packageInstances,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PackageInstancesTableFilterComposer(
            $db: $db,
            $table: $db.packageInstances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MessagesTableFilterComposer get messageId {
    final $$MessagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.messageId,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableFilterComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PackageBalancesTableOrderingComposer
    extends Composer<_$AppDatabase, $PackageBalancesTable> {
  $$PackageBalancesTableOrderingComposer({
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

  ColumnOrderings<String> get resourceType => $composableBuilder(
    column: $table.resourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remainingThousandths => $composableBuilder(
    column: $table.remainingThousandths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get observedAt => $composableBuilder(
    column: $table.observedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PackageInstancesTableOrderingComposer get packageInstanceId {
    final $$PackageInstancesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageInstanceId,
      referencedTable: $db.packageInstances,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PackageInstancesTableOrderingComposer(
            $db: $db,
            $table: $db.packageInstances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MessagesTableOrderingComposer get messageId {
    final $$MessagesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.messageId,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableOrderingComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PackageBalancesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PackageBalancesTable> {
  $$PackageBalancesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ResourceType, String> get resourceType =>
      $composableBuilder(
        column: $table.resourceType,
        builder: (column) => column,
      );

  GeneratedColumn<int> get remainingThousandths => $composableBuilder(
    column: $table.remainingThousandths,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get observedAt =>
      $composableBuilder(
        column: $table.observedAt,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DateTime?, int> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$PackageInstancesTableAnnotationComposer get packageInstanceId {
    final $$PackageInstancesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageInstanceId,
      referencedTable: $db.packageInstances,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PackageInstancesTableAnnotationComposer(
            $db: $db,
            $table: $db.packageInstances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MessagesTableAnnotationComposer get messageId {
    final $$MessagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.messageId,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableAnnotationComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PackageBalancesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PackageBalancesTable,
          PackageBalance,
          $$PackageBalancesTableFilterComposer,
          $$PackageBalancesTableOrderingComposer,
          $$PackageBalancesTableAnnotationComposer,
          $$PackageBalancesTableCreateCompanionBuilder,
          $$PackageBalancesTableUpdateCompanionBuilder,
          (PackageBalance, $$PackageBalancesTableReferences),
          PackageBalance,
          PrefetchHooks Function({bool packageInstanceId, bool messageId})
        > {
  $$PackageBalancesTableTableManager(
    _$AppDatabase db,
    $PackageBalancesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PackageBalancesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PackageBalancesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PackageBalancesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> packageInstanceId = const Value.absent(),
                Value<String> messageId = const Value.absent(),
                Value<ResourceType> resourceType = const Value.absent(),
                Value<int> remainingThousandths = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<DateTime> observedAt = const Value.absent(),
                Value<DateTime?> expiresAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PackageBalancesCompanion(
                id: id,
                packageInstanceId: packageInstanceId,
                messageId: messageId,
                resourceType: resourceType,
                remainingThousandths: remainingThousandths,
                unit: unit,
                observedAt: observedAt,
                expiresAt: expiresAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> packageInstanceId = const Value.absent(),
                required String messageId,
                required ResourceType resourceType,
                required int remainingThousandths,
                required String unit,
                required DateTime observedAt,
                Value<DateTime?> expiresAt = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => PackageBalancesCompanion.insert(
                id: id,
                packageInstanceId: packageInstanceId,
                messageId: messageId,
                resourceType: resourceType,
                remainingThousandths: remainingThousandths,
                unit: unit,
                observedAt: observedAt,
                expiresAt: expiresAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PackageBalancesTable, PackageBalance>(table),
                  $$PackageBalancesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({packageInstanceId = false, messageId = false}) {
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
                        if (packageInstanceId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.packageInstanceId,
                            referencedTable: $$PackageBalancesTableReferences
                                ._packageInstanceIdTable(db),
                            referencedColumn: $$PackageBalancesTableReferences
                                ._packageInstanceIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (messageId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.messageId,
                            referencedTable: $$PackageBalancesTableReferences
                                ._messageIdTable(db),
                            referencedColumn: $$PackageBalancesTableReferences
                                ._messageIdTable(db)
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

typedef $$PackageBalancesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PackageBalancesTable,
      PackageBalance,
      $$PackageBalancesTableFilterComposer,
      $$PackageBalancesTableOrderingComposer,
      $$PackageBalancesTableAnnotationComposer,
      $$PackageBalancesTableCreateCompanionBuilder,
      $$PackageBalancesTableUpdateCompanionBuilder,
      (PackageBalance, $$PackageBalancesTableReferences),
      PackageBalance,
      PrefetchHooks Function({bool packageInstanceId, bool messageId})
    >;
typedef $$AlertsTableCreateCompanionBuilder = AlertsCompanion Function({
  required String id,
  Value<String?> messageId,
  required AlertType alertType,
  required String title,
  required String description,
  required int priority,
  Value<bool> isRead,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$AlertsTableUpdateCompanionBuilder = AlertsCompanion Function({
  Value<String> id,
  Value<String?> messageId,
  Value<AlertType> alertType,
  Value<String> title,
  Value<String> description,
  Value<int> priority,
  Value<bool> isRead,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$AlertsTableReferences
    extends BaseReferences<_$AppDatabase, $AlertsTable, Alert> {
  $$AlertsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MessagesTable _messageIdTable(_$AppDatabase db) =>
      db.messages.createAlias('alerts__message_id__messages__id');

  $$MessagesTableProcessedTableManager? get messageId {
    final $_column = $_itemColumn<String>('message_id');
    if ($_column == null) return null;
    final manager = $$MessagesTableTableManager(
      $_db,
      $_db.messages,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_messageIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AlertsTableFilterComposer
    extends Composer<_$AppDatabase, $AlertsTable> {
  $$AlertsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<AlertType, AlertType, String> get alertType =>
      $composableBuilder(
        column: $table.alertType,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRead => $composableBuilder(
    column: $table.isRead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$MessagesTableFilterComposer get messageId {
    final $$MessagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.messageId,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableFilterComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlertsTableOrderingComposer
    extends Composer<_$AppDatabase, $AlertsTable> {
  $$AlertsTableOrderingComposer({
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

  ColumnOrderings<String> get alertType => $composableBuilder(
    column: $table.alertType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRead => $composableBuilder(
    column: $table.isRead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$MessagesTableOrderingComposer get messageId {
    final $$MessagesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.messageId,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableOrderingComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlertsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AlertsTable> {
  $$AlertsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AlertType, String> get alertType =>
      $composableBuilder(column: $table.alertType, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<bool> get isRead =>
      $composableBuilder(column: $table.isRead, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$MessagesTableAnnotationComposer get messageId {
    final $$MessagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.messageId,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableAnnotationComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlertsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AlertsTable,
          Alert,
          $$AlertsTableFilterComposer,
          $$AlertsTableOrderingComposer,
          $$AlertsTableAnnotationComposer,
          $$AlertsTableCreateCompanionBuilder,
          $$AlertsTableUpdateCompanionBuilder,
          (Alert, $$AlertsTableReferences),
          Alert,
          PrefetchHooks Function({bool messageId})
        > {
  $$AlertsTableTableManager(_$AppDatabase db, $AlertsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AlertsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AlertsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AlertsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> messageId = const Value.absent(),
                Value<AlertType> alertType = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<bool> isRead = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlertsCompanion(
                id: id,
                messageId: messageId,
                alertType: alertType,
                title: title,
                description: description,
                priority: priority,
                isRead: isRead,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> messageId = const Value.absent(),
                required AlertType alertType,
                required String title,
                required String description,
                required int priority,
                Value<bool> isRead = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => AlertsCompanion.insert(
                id: id,
                messageId: messageId,
                alertType: alertType,
                title: title,
                description: description,
                priority: priority,
                isRead: isRead,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AlertsTable, Alert>(table),
                  $$AlertsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({messageId = false}) {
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
                    if (messageId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.messageId,
                        referencedTable: $$AlertsTableReferences
                            ._messageIdTable(db),
                        referencedColumn: $$AlertsTableReferences
                            ._messageIdTable(db)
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

typedef $$AlertsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AlertsTable,
      Alert,
      $$AlertsTableFilterComposer,
      $$AlertsTableOrderingComposer,
      $$AlertsTableAnnotationComposer,
      $$AlertsTableCreateCompanionBuilder,
      $$AlertsTableUpdateCompanionBuilder,
      (Alert, $$AlertsTableReferences),
      Alert,
      PrefetchHooks Function({bool messageId})
    >;
typedef $$ParseAttemptsTableCreateCompanionBuilder =
    ParseAttemptsCompanion Function({
      required String id,
      required String messageId,
      required String parserName,
      required String parserVersion,
      required ParseStatus status,
      Value<List<String>> warnings,
      required DateTime attemptedAt,
      Value<int> rowid,
    });
typedef $$ParseAttemptsTableUpdateCompanionBuilder =
    ParseAttemptsCompanion Function({
      Value<String> id,
      Value<String> messageId,
      Value<String> parserName,
      Value<String> parserVersion,
      Value<ParseStatus> status,
      Value<List<String>> warnings,
      Value<DateTime> attemptedAt,
      Value<int> rowid,
    });

final class $$ParseAttemptsTableReferences
    extends BaseReferences<_$AppDatabase, $ParseAttemptsTable, ParseAttempt> {
  $$ParseAttemptsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MessagesTable _messageIdTable(_$AppDatabase db) =>
      db.messages.createAlias('parse_attempts__message_id__messages__id');

  $$MessagesTableProcessedTableManager get messageId {
    final $_column = $_itemColumn<String>('message_id')!;

    final manager = $$MessagesTableTableManager(
      $_db,
      $_db.messages,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_messageIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ParseAttemptsTableFilterComposer
    extends Composer<_$AppDatabase, $ParseAttemptsTable> {
  $$ParseAttemptsTableFilterComposer({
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

  ColumnFilters<String> get parserName => $composableBuilder(
    column: $table.parserName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parserVersion => $composableBuilder(
    column: $table.parserVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ParseStatus, ParseStatus, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get warnings => $composableBuilder(
    column: $table.warnings,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get attemptedAt =>
      $composableBuilder(
        column: $table.attemptedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$MessagesTableFilterComposer get messageId {
    final $$MessagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.messageId,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableFilterComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ParseAttemptsTableOrderingComposer
    extends Composer<_$AppDatabase, $ParseAttemptsTable> {
  $$ParseAttemptsTableOrderingComposer({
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

  ColumnOrderings<String> get parserName => $composableBuilder(
    column: $table.parserName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parserVersion => $composableBuilder(
    column: $table.parserVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get warnings => $composableBuilder(
    column: $table.warnings,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attemptedAt => $composableBuilder(
    column: $table.attemptedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$MessagesTableOrderingComposer get messageId {
    final $$MessagesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.messageId,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableOrderingComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ParseAttemptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ParseAttemptsTable> {
  $$ParseAttemptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get parserName => $composableBuilder(
    column: $table.parserName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get parserVersion => $composableBuilder(
    column: $table.parserVersion,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ParseStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get warnings =>
      $composableBuilder(column: $table.warnings, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get attemptedAt =>
      $composableBuilder(
        column: $table.attemptedAt,
        builder: (column) => column,
      );

  $$MessagesTableAnnotationComposer get messageId {
    final $$MessagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.messageId,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableAnnotationComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ParseAttemptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ParseAttemptsTable,
          ParseAttempt,
          $$ParseAttemptsTableFilterComposer,
          $$ParseAttemptsTableOrderingComposer,
          $$ParseAttemptsTableAnnotationComposer,
          $$ParseAttemptsTableCreateCompanionBuilder,
          $$ParseAttemptsTableUpdateCompanionBuilder,
          (ParseAttempt, $$ParseAttemptsTableReferences),
          ParseAttempt,
          PrefetchHooks Function({bool messageId})
        > {
  $$ParseAttemptsTableTableManager(_$AppDatabase db, $ParseAttemptsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ParseAttemptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ParseAttemptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ParseAttemptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> messageId = const Value.absent(),
                Value<String> parserName = const Value.absent(),
                Value<String> parserVersion = const Value.absent(),
                Value<ParseStatus> status = const Value.absent(),
                Value<List<String>> warnings = const Value.absent(),
                Value<DateTime> attemptedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ParseAttemptsCompanion(
                id: id,
                messageId: messageId,
                parserName: parserName,
                parserVersion: parserVersion,
                status: status,
                warnings: warnings,
                attemptedAt: attemptedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String messageId,
                required String parserName,
                required String parserVersion,
                required ParseStatus status,
                Value<List<String>> warnings = const Value.absent(),
                required DateTime attemptedAt,
                Value<int> rowid = const Value.absent(),
              }) => ParseAttemptsCompanion.insert(
                id: id,
                messageId: messageId,
                parserName: parserName,
                parserVersion: parserVersion,
                status: status,
                warnings: warnings,
                attemptedAt: attemptedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ParseAttemptsTable, ParseAttempt>(table),
                  $$ParseAttemptsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({messageId = false}) {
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
                    if (messageId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.messageId,
                        referencedTable: $$ParseAttemptsTableReferences
                            ._messageIdTable(db),
                        referencedColumn: $$ParseAttemptsTableReferences
                            ._messageIdTable(db)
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

typedef $$ParseAttemptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ParseAttemptsTable,
      ParseAttempt,
      $$ParseAttemptsTableFilterComposer,
      $$ParseAttemptsTableOrderingComposer,
      $$ParseAttemptsTableAnnotationComposer,
      $$ParseAttemptsTableCreateCompanionBuilder,
      $$ParseAttemptsTableUpdateCompanionBuilder,
      (ParseAttempt, $$ParseAttemptsTableReferences),
      ParseAttempt,
      PrefetchHooks Function({bool messageId})
    >;
typedef $$TrustedSendersTableCreateCompanionBuilder =
    TrustedSendersCompanion Function({
      required String address,
      required ProviderType provider,
      Value<String?> label,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$TrustedSendersTableUpdateCompanionBuilder =
    TrustedSendersCompanion Function({
      Value<String> address,
      Value<ProviderType> provider,
      Value<String?> label,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$TrustedSendersTableFilterComposer
    extends Composer<_$AppDatabase, $TrustedSendersTable> {
  $$TrustedSendersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ProviderType, ProviderType, String>
  get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$TrustedSendersTableOrderingComposer
    extends Composer<_$AppDatabase, $TrustedSendersTable> {
  $$TrustedSendersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TrustedSendersTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrustedSendersTable> {
  $$TrustedSendersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ProviderType, String> get provider =>
      $composableBuilder(column: $table.provider, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$TrustedSendersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TrustedSendersTable,
          TrustedSender,
          $$TrustedSendersTableFilterComposer,
          $$TrustedSendersTableOrderingComposer,
          $$TrustedSendersTableAnnotationComposer,
          $$TrustedSendersTableCreateCompanionBuilder,
          $$TrustedSendersTableUpdateCompanionBuilder,
          (
            TrustedSender,
            BaseReferences<_$AppDatabase, $TrustedSendersTable, TrustedSender>,
          ),
          TrustedSender,
          PrefetchHooks Function()
        > {
  $$TrustedSendersTableTableManager(
    _$AppDatabase db,
    $TrustedSendersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrustedSendersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrustedSendersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrustedSendersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> address = const Value.absent(),
                Value<ProviderType> provider = const Value.absent(),
                Value<String?> label = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrustedSendersCompanion(
                address: address,
                provider: provider,
                label: label,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String address,
                required ProviderType provider,
                Value<String?> label = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => TrustedSendersCompanion.insert(
                address: address,
                provider: provider,
                label: label,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrustedSendersTable, TrustedSender>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $TrustedSendersTable,
                    TrustedSender
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TrustedSendersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TrustedSendersTable,
      TrustedSender,
      $$TrustedSendersTableFilterComposer,
      $$TrustedSendersTableOrderingComposer,
      $$TrustedSendersTableAnnotationComposer,
      $$TrustedSendersTableCreateCompanionBuilder,
      $$TrustedSendersTableUpdateCompanionBuilder,
      (
        TrustedSender,
        BaseReferences<_$AppDatabase, $TrustedSendersTable, TrustedSender>,
      ),
      TrustedSender,
      PrefetchHooks Function()
    >;
typedef $$ProfilesTableCreateCompanionBuilder = ProfilesCompanion Function({
  Value<int> id,
  required String name,
  Value<String?> primaryPhone,
  required DateTime onboardedAt,
});
typedef $$ProfilesTableUpdateCompanionBuilder = ProfilesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String?> primaryPhone,
  Value<DateTime> onboardedAt,
});

class $$ProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get primaryPhone => $composableBuilder(
    column: $table.primaryPhone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get onboardedAt =>
      $composableBuilder(
        column: $table.onboardedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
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
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get primaryPhone => $composableBuilder(
    column: $table.primaryPhone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get onboardedAt => $composableBuilder(
    column: $table.onboardedAt,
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
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get primaryPhone => $composableBuilder(
    column: $table.primaryPhone,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get onboardedAt =>
      $composableBuilder(
        column: $table.onboardedAt,
        builder: (column) => column,
      );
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
          (Profile, BaseReferences<_$AppDatabase, $ProfilesTable, Profile>),
          Profile,
          PrefetchHooks Function()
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
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> primaryPhone = const Value.absent(),
                Value<DateTime> onboardedAt = const Value.absent(),
              }) => ProfilesCompanion(
                id: id,
                name: name,
                primaryPhone: primaryPhone,
                onboardedAt: onboardedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String?> primaryPhone = const Value.absent(),
                required DateTime onboardedAt,
              }) => ProfilesCompanion.insert(
                id: id,
                name: name,
                primaryPhone: primaryPhone,
                onboardedAt: onboardedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProfilesTable, Profile>(table),
                  BaseReferences<_$AppDatabase, $ProfilesTable, Profile>(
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
      (Profile, BaseReferences<_$AppDatabase, $ProfilesTable, Profile>),
      Profile,
      PrefetchHooks Function()
    >;
typedef $$PreferencesTableCreateCompanionBuilder =
    PreferencesCompanion Function({
      Value<int> id,
      Value<bool> transactionAlerts,
      Value<bool> expiryReminders,
      Value<bool> hideAmountsInNotifications,
      Value<bool> quietHoursEnabled,
      Value<int> quietHoursStartMinute,
      Value<int> quietHoursEndMinute,
      Value<String> themeMode,
      Value<String?> pinHash,
      Value<String?> pinSalt,
      Value<int> lockAfterMinutes,
      Value<int?> monthlyLimitMinor,
      Value<int?> lastNotifiedAtMillis,
    });
typedef $$PreferencesTableUpdateCompanionBuilder =
    PreferencesCompanion Function({
      Value<int> id,
      Value<bool> transactionAlerts,
      Value<bool> expiryReminders,
      Value<bool> hideAmountsInNotifications,
      Value<bool> quietHoursEnabled,
      Value<int> quietHoursStartMinute,
      Value<int> quietHoursEndMinute,
      Value<String> themeMode,
      Value<String?> pinHash,
      Value<String?> pinSalt,
      Value<int> lockAfterMinutes,
      Value<int?> monthlyLimitMinor,
      Value<int?> lastNotifiedAtMillis,
    });

class $$PreferencesTableFilterComposer
    extends Composer<_$AppDatabase, $PreferencesTable> {
  $$PreferencesTableFilterComposer({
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

  ColumnFilters<bool> get transactionAlerts => $composableBuilder(
    column: $table.transactionAlerts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get expiryReminders => $composableBuilder(
    column: $table.expiryReminders,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hideAmountsInNotifications => $composableBuilder(
    column: $table.hideAmountsInNotifications,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get quietHoursEnabled => $composableBuilder(
    column: $table.quietHoursEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quietHoursStartMinute => $composableBuilder(
    column: $table.quietHoursStartMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quietHoursEndMinute => $composableBuilder(
    column: $table.quietHoursEndMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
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

  ColumnFilters<int> get lockAfterMinutes => $composableBuilder(
    column: $table.lockAfterMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monthlyLimitMinor => $composableBuilder(
    column: $table.monthlyLimitMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastNotifiedAtMillis => $composableBuilder(
    column: $table.lastNotifiedAtMillis,
    builder: (column) => ColumnFilters(column),
  );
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
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get transactionAlerts => $composableBuilder(
    column: $table.transactionAlerts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get expiryReminders => $composableBuilder(
    column: $table.expiryReminders,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hideAmountsInNotifications => $composableBuilder(
    column: $table.hideAmountsInNotifications,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get quietHoursEnabled => $composableBuilder(
    column: $table.quietHoursEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quietHoursStartMinute => $composableBuilder(
    column: $table.quietHoursStartMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quietHoursEndMinute => $composableBuilder(
    column: $table.quietHoursEndMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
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

  ColumnOrderings<int> get lockAfterMinutes => $composableBuilder(
    column: $table.lockAfterMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monthlyLimitMinor => $composableBuilder(
    column: $table.monthlyLimitMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastNotifiedAtMillis => $composableBuilder(
    column: $table.lastNotifiedAtMillis,
    builder: (column) => ColumnOrderings(column),
  );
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
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get transactionAlerts => $composableBuilder(
    column: $table.transactionAlerts,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get expiryReminders => $composableBuilder(
    column: $table.expiryReminders,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hideAmountsInNotifications => $composableBuilder(
    column: $table.hideAmountsInNotifications,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get quietHoursEnabled => $composableBuilder(
    column: $table.quietHoursEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get quietHoursStartMinute => $composableBuilder(
    column: $table.quietHoursStartMinute,
    builder: (column) => column,
  );

  GeneratedColumn<int> get quietHoursEndMinute => $composableBuilder(
    column: $table.quietHoursEndMinute,
    builder: (column) => column,
  );

  GeneratedColumn<String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<String> get pinHash =>
      $composableBuilder(column: $table.pinHash, builder: (column) => column);

  GeneratedColumn<String> get pinSalt =>
      $composableBuilder(column: $table.pinSalt, builder: (column) => column);

  GeneratedColumn<int> get lockAfterMinutes => $composableBuilder(
    column: $table.lockAfterMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get monthlyLimitMinor => $composableBuilder(
    column: $table.monthlyLimitMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastNotifiedAtMillis => $composableBuilder(
    column: $table.lastNotifiedAtMillis,
    builder: (column) => column,
  );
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
          (
            Preference,
            BaseReferences<_$AppDatabase, $PreferencesTable, Preference>,
          ),
          Preference,
          PrefetchHooks Function()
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
                Value<int> id = const Value.absent(),
                Value<bool> transactionAlerts = const Value.absent(),
                Value<bool> expiryReminders = const Value.absent(),
                Value<bool> hideAmountsInNotifications = const Value.absent(),
                Value<bool> quietHoursEnabled = const Value.absent(),
                Value<int> quietHoursStartMinute = const Value.absent(),
                Value<int> quietHoursEndMinute = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<String?> pinHash = const Value.absent(),
                Value<String?> pinSalt = const Value.absent(),
                Value<int> lockAfterMinutes = const Value.absent(),
                Value<int?> monthlyLimitMinor = const Value.absent(),
                Value<int?> lastNotifiedAtMillis = const Value.absent(),
              }) => PreferencesCompanion(
                id: id,
                transactionAlerts: transactionAlerts,
                expiryReminders: expiryReminders,
                hideAmountsInNotifications: hideAmountsInNotifications,
                quietHoursEnabled: quietHoursEnabled,
                quietHoursStartMinute: quietHoursStartMinute,
                quietHoursEndMinute: quietHoursEndMinute,
                themeMode: themeMode,
                pinHash: pinHash,
                pinSalt: pinSalt,
                lockAfterMinutes: lockAfterMinutes,
                monthlyLimitMinor: monthlyLimitMinor,
                lastNotifiedAtMillis: lastNotifiedAtMillis,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> transactionAlerts = const Value.absent(),
                Value<bool> expiryReminders = const Value.absent(),
                Value<bool> hideAmountsInNotifications = const Value.absent(),
                Value<bool> quietHoursEnabled = const Value.absent(),
                Value<int> quietHoursStartMinute = const Value.absent(),
                Value<int> quietHoursEndMinute = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<String?> pinHash = const Value.absent(),
                Value<String?> pinSalt = const Value.absent(),
                Value<int> lockAfterMinutes = const Value.absent(),
                Value<int?> monthlyLimitMinor = const Value.absent(),
                Value<int?> lastNotifiedAtMillis = const Value.absent(),
              }) => PreferencesCompanion.insert(
                id: id,
                transactionAlerts: transactionAlerts,
                expiryReminders: expiryReminders,
                hideAmountsInNotifications: hideAmountsInNotifications,
                quietHoursEnabled: quietHoursEnabled,
                quietHoursStartMinute: quietHoursStartMinute,
                quietHoursEndMinute: quietHoursEndMinute,
                themeMode: themeMode,
                pinHash: pinHash,
                pinSalt: pinSalt,
                lockAfterMinutes: lockAfterMinutes,
                monthlyLimitMinor: monthlyLimitMinor,
                lastNotifiedAtMillis: lastNotifiedAtMillis,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PreferencesTable, Preference>(table),
                  BaseReferences<_$AppDatabase, $PreferencesTable, Preference>(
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
      (
        Preference,
        BaseReferences<_$AppDatabase, $PreferencesTable, Preference>,
      ),
      Preference,
      PrefetchHooks Function()
    >;
typedef $$CategoryRulesTableCreateCompanionBuilder =
    CategoryRulesCompanion Function({
      required String id,
      required String matchKey,
      required String categoryId,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$CategoryRulesTableUpdateCompanionBuilder =
    CategoryRulesCompanion Function({
      Value<String> id,
      Value<String> matchKey,
      Value<String> categoryId,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$CategoryRulesTableReferences
    extends BaseReferences<_$AppDatabase, $CategoryRulesTable, CategoryRule> {
  $$CategoryRulesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) =>
      db.categories.createAlias('category_rules__category_id__categories__id');

  $$CategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<String>('category_id')!;

    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CategoryRulesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoryRulesTable> {
  $$CategoryRulesTableFilterComposer({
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

  ColumnFilters<String> get matchKey => $composableBuilder(
    column: $table.matchKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CategoryRulesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoryRulesTable> {
  $$CategoryRulesTableOrderingComposer({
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

  ColumnOrderings<String> get matchKey => $composableBuilder(
    column: $table.matchKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CategoryRulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoryRulesTable> {
  $$CategoryRulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get matchKey =>
      $composableBuilder(column: $table.matchKey, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CategoryRulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoryRulesTable,
          CategoryRule,
          $$CategoryRulesTableFilterComposer,
          $$CategoryRulesTableOrderingComposer,
          $$CategoryRulesTableAnnotationComposer,
          $$CategoryRulesTableCreateCompanionBuilder,
          $$CategoryRulesTableUpdateCompanionBuilder,
          (CategoryRule, $$CategoryRulesTableReferences),
          CategoryRule,
          PrefetchHooks Function({bool categoryId})
        > {
  $$CategoryRulesTableTableManager(_$AppDatabase db, $CategoryRulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoryRulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoryRulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoryRulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> matchKey = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoryRulesCompanion(
                id: id,
                matchKey: matchKey,
                categoryId: categoryId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String matchKey,
                required String categoryId,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CategoryRulesCompanion.insert(
                id: id,
                matchKey: matchKey,
                categoryId: categoryId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoryRulesTable, CategoryRule>(table),
                  $$CategoryRulesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({categoryId = false}) {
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
                    if (categoryId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.categoryId,
                        referencedTable: $$CategoryRulesTableReferences
                            ._categoryIdTable(db),
                        referencedColumn: $$CategoryRulesTableReferences
                            ._categoryIdTable(db)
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

typedef $$CategoryRulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoryRulesTable,
      CategoryRule,
      $$CategoryRulesTableFilterComposer,
      $$CategoryRulesTableOrderingComposer,
      $$CategoryRulesTableAnnotationComposer,
      $$CategoryRulesTableCreateCompanionBuilder,
      $$CategoryRulesTableUpdateCompanionBuilder,
      (CategoryRule, $$CategoryRulesTableReferences),
      CategoryRule,
      PrefetchHooks Function({bool categoryId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$MessagesTableTableManager get messages =>
      $$MessagesTableTableManager(_db, _db.messages);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$TransactionsTableTableManager get transactions =>
      $$TransactionsTableTableManager(_db, _db.transactions);
  $$PackageInstancesTableTableManager get packageInstances =>
      $$PackageInstancesTableTableManager(_db, _db.packageInstances);
  $$PackageBalancesTableTableManager get packageBalances =>
      $$PackageBalancesTableTableManager(_db, _db.packageBalances);
  $$AlertsTableTableManager get alerts =>
      $$AlertsTableTableManager(_db, _db.alerts);
  $$ParseAttemptsTableTableManager get parseAttempts =>
      $$ParseAttemptsTableTableManager(_db, _db.parseAttempts);
  $$TrustedSendersTableTableManager get trustedSenders =>
      $$TrustedSendersTableTableManager(_db, _db.trustedSenders);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db, _db.profiles);
  $$PreferencesTableTableManager get preferences =>
      $$PreferencesTableTableManager(_db, _db.preferences);
  $$CategoryRulesTableTableManager get categoryRules =>
      $$CategoryRulesTableTableManager(_db, _db.categoryRules);
}
