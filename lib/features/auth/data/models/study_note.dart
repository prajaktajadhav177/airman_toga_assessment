enum SyncStatus { pendingSync, syncing, synced, failed }

extension SyncStatusExtension on SyncStatus {
  String get label {
    switch (this) {
      case SyncStatus.pendingSync:
        return 'Pending Sync';
      case SyncStatus.syncing:
        return 'Syncing';
      case SyncStatus.synced:
        return 'Synced';
      case SyncStatus.failed:
        return 'Failed';
    }
  }

  static SyncStatus fromString(String value) {
    switch (value) {
      case 'syncing':
        return SyncStatus.syncing;
      case 'synced':
        return SyncStatus.synced;
      case 'failed':
        return SyncStatus.failed;
      default:
        return SyncStatus.pendingSync;
    }
  }
}

class StudyNote {
  final String id;
  final String title;
  final String content;
  final String subject;
  final DateTime createdAt;
  final SyncStatus syncStatus;

  const StudyNote({
    required this.id,
    required this.title,
    required this.content,
    required this.subject,
    required this.createdAt,
    required this.syncStatus,
  });

  factory StudyNote.fromJson(Map<String, dynamic> json) => StudyNote(
        id: json['id'] as String,
        title: json['title'] as String,
        content: json['content'] as String,
        subject: json['subject'] as String,
        createdAt: DateTime.parse(json['created_at'] as String),
        syncStatus: SyncStatusExtension.fromString(
          json['sync_status'] as String? ?? 'pendingSync',
        ),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'subject': subject,
        'created_at': createdAt.toIso8601String(),
        'sync_status': syncStatus.name,
      };

  StudyNote copyWith({SyncStatus? syncStatus, String? content}) => StudyNote(
        id: id,
        title: title,
        content: content ?? this.content,
        subject: subject,
        createdAt: createdAt,
        syncStatus: syncStatus ?? this.syncStatus,
      );
}