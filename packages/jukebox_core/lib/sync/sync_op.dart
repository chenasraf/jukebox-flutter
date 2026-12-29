/// The kind of record an op changes, named by a stable string so a queue
/// persisted by one build still loads in the next. Each kind the app syncs
/// registers a handler with [SyncExecutor.register] under its own name.
extension type const SyncEntity(String name) {}

enum SyncOpKind {
  create,
  update,
  delete,
  toggle,
  reorder,
  restore,
  permanentDelete,
  emptyTrash,
  archive,
  unarchive,

  /// Something that happened to the record, delivered as it was and in order.
  /// Never merged: each one is a fact the server keeps.
  event,

  /// Where the record stands right now. Only the newest of a run matters, so
  /// one followed by another for the same record, with nothing else for it in
  /// between, is dropped.
  snapshot,
}

class SyncOp {
  final String uuid;
  final SyncEntity entity;
  final SyncOpKind op;
  final int? entityId;
  final int? tempEntityId;
  final int? parentId;
  final Map<String, dynamic> body;
  final int createdAt;
  final int attemptCount;
  final String? lastError;

  const SyncOp({
    required this.uuid,
    required this.entity,
    required this.op,
    this.entityId,
    this.tempEntityId,
    this.parentId,
    this.body = const {},
    required this.createdAt,
    this.attemptCount = 0,
    this.lastError,
  });

  SyncOp copyWith({
    int? entityId,
    int? tempEntityId,
    int? parentId,
    Map<String, dynamic>? body,
    int? attemptCount,
    String? lastError,
  }) => SyncOp(
    uuid: uuid,
    entity: entity,
    op: op,
    entityId: entityId ?? this.entityId,
    tempEntityId: tempEntityId ?? this.tempEntityId,
    parentId: parentId ?? this.parentId,
    body: body ?? this.body,
    createdAt: createdAt,
    attemptCount: attemptCount ?? this.attemptCount,
    lastError: lastError ?? this.lastError,
  );

  Map<String, dynamic> toJson() => {
    'uuid': uuid,
    'entity': entity.name,
    'op': op.name,
    if (entityId != null) 'entityId': entityId,
    if (tempEntityId != null) 'tempEntityId': tempEntityId,
    if (parentId != null) 'parentId': parentId,
    'body': body,
    'createdAt': createdAt,
    'attemptCount': attemptCount,
    if (lastError != null) 'lastError': lastError,
  };

  static SyncOp fromJson(Map<String, dynamic> json) => SyncOp(
    uuid: json['uuid'] as String,
    entity: SyncEntity(json['entity'] as String),
    op: SyncOpKind.values.byName(json['op'] as String),
    entityId: json['entityId'] as int?,
    tempEntityId: json['tempEntityId'] as int?,
    parentId: json['parentId'] as int?,
    body: (json['body'] as Map?)?.cast<String, dynamic>() ?? const {},
    createdAt: json['createdAt'] as int,
    attemptCount: json['attemptCount'] as int? ?? 0,
    lastError: json['lastError'] as String?,
  );

  /// Returns the id used to address this op's entity at dispatch time —
  /// the real server id if known, otherwise the temp negative id used for
  /// optimistic UI. Always non-null for ops that target a specific record.
  int? get effectiveEntityId => entityId ?? tempEntityId;
}
