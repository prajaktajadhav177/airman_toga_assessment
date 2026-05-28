import 'package:airman_toga_assessment/features/auth/data/models/notification_item.dart';
import 'package:airman_toga_assessment/features/auth/data/models/study_note.dart';
import 'package:airman_toga_assessment/features/auth/data/models/study_subject.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:airman_toga_assessment/core/utils/status_utils.dart';


void main() {
  // ── Test 1: Progress to status logic ──────────────────────────
  group('StatusUtils - progressToStatus', () {
    test('0% returns Not Started', () {
      expect(StatusUtils.progressToStatus(0), 'Not Started');
    });

    test('1% returns In Progress', () {
      expect(StatusUtils.progressToStatus(1), 'In Progress');
    });

    test('50% returns In Progress', () {
      expect(StatusUtils.progressToStatus(50), 'In Progress');
    });

    test('99% returns In Progress', () {
      expect(StatusUtils.progressToStatus(99), 'In Progress');
    });

    test('100% returns Completed', () {
      expect(StatusUtils.progressToStatus(100), 'Completed');
    });
  });

  // ── Test 2: Invalid progress > 100 is handled ─────────────────
  group('StatusUtils - invalid progress', () {
    test('Progress > 100 is invalid', () {
      expect(StatusUtils.isValidProgress(101), false);
    });

    test('Progress < 0 is invalid', () {
      expect(StatusUtils.isValidProgress(-1), false);
    });

    test('Progress 0-100 is valid', () {
      expect(StatusUtils.isValidProgress(0), true);
      expect(StatusUtils.isValidProgress(100), true);
      expect(StatusUtils.isValidProgress(64), true);
    });
  });

  // ── Test 3: StudyNote sync status changes ──────────────────────
  group('StudyNote - sync status', () {
    test('copyWith changes syncStatus correctly', () {
      final note = StudyNote(
        id: 'test_001',
        title: 'Test Note',
        content: 'Test content',
        subject: 'Navigation',
        createdAt: DateTime.now(),
        syncStatus: SyncStatus.pendingSync,
      );

      final syncing = note.copyWith(syncStatus: SyncStatus.syncing);
      expect(syncing.syncStatus, SyncStatus.syncing);

      final synced = note.copyWith(syncStatus: SyncStatus.synced);
      expect(synced.syncStatus, SyncStatus.synced);

      final failed = note.copyWith(syncStatus: SyncStatus.failed);
      expect(failed.syncStatus, SyncStatus.failed);
    });

    test('Failed sync does not affect original note', () {
      final note = StudyNote(
        id: 'test_002',
        title: 'Test',
        content: 'Content',
        subject: 'Meteorology',
        createdAt: DateTime.now(),
        syncStatus: SyncStatus.pendingSync,
      );
      final failed = note.copyWith(syncStatus: SyncStatus.failed);
      // Original is unchanged
      expect(note.syncStatus, SyncStatus.pendingSync);
      expect(failed.syncStatus, SyncStatus.failed);
    });
  });

  // ── Test 4: Notification read/unread logic ─────────────────────
  group('NotificationItem - read/unread', () {
    test('Notification starts unread', () {
      final notif = NotificationItem(
        id: 'n_001',
        title: 'Test',
        message: 'Message',
        type: NotificationType.studyReminder,
        time: DateTime.now(),
        isRead: false,
      );
      expect(notif.isRead, false);
    });

    test('copyWith marks as read', () {
      final notif = NotificationItem(
        id: 'n_002',
        title: 'Test',
        message: 'Message',
        type: NotificationType.flightReminder,
        time: DateTime.now(),
        isRead: false,
      );
      final read = notif.copyWith(isRead: true);
      expect(read.isRead, true);
      // Original unchanged
      expect(notif.isRead, false);
    });

    test('Read notification stays read after copyWith', () {
      final notif = NotificationItem(
        id: 'n_003',
        title: 'Test',
        message: 'Message',
        type: NotificationType.ftoUpdate,
        time: DateTime.now(),
        isRead: true,
      );
      final same = notif.copyWith(isRead: true);
      expect(same.isRead, true);
    });
  });

  // ── Test 5: StudySubject fromJson / toJson ─────────────────────
  group('StudySubject - fromJson / toJson', () {
    final json = {
      'id': 'sub_001',
      'subject': 'Meteorology',
      'progress': 72,
      'lessons_completed': 18,
      'total_lessons': 25,
      'quiz_score': 81,
      'status': 'In Progress',
      'chapters': [
        {'chapter': 'Atmosphere', 'completed': true},
        {'chapter': 'Pressure Systems', 'completed': false},
      ],
    };

    test('fromJson parses correctly', () {
      final subject = StudySubject.fromJson(json);
      expect(subject.id, 'sub_001');
      expect(subject.subject, 'Meteorology');
      expect(subject.progress, 72);
      expect(subject.lessonsCompleted, 18);
      expect(subject.totalLessons, 25);
      expect(subject.quizScore, 81);
      expect(subject.status, 'In Progress');
      expect(subject.chapters.length, 2);
    });

    test('toJson serializes correctly', () {
      final subject = StudySubject.fromJson(json);
      final output = subject.toJson();
      expect(output['subject'], 'Meteorology');
      expect(output['progress'], 72);
      expect(output['quiz_score'], 81);
    });

    test('Progress clamped to 100 if over 100', () {
      final badJson = {...json, 'progress': 150};
      final subject = StudySubject.fromJson(badJson);
      expect(subject.progress, 100);
    });

    test('Status derived from progress not json', () {
      final zeroJson = {...json, 'progress': 0, 'status': 'In Progress'};
      final subject = StudySubject.fromJson(zeroJson);
      expect(subject.status, 'Not Started');
    });
  });

  // ── Test 6: StudyNote fromJson / toJson ────────────────────────
  group('StudyNote - fromJson / toJson', () {
    final json = {
      'id': 'note_001',
      'title': 'VOR Navigation',
      'content': 'VOR stands for VHF Omnidirectional Range...',
      'subject': 'Navigation',
      'created_at': '2026-05-27T10:00:00.000',
      'sync_status': 'pendingSync',
    };

    test('fromJson parses correctly', () {
      final note = StudyNote.fromJson(json);
      expect(note.id, 'note_001');
      expect(note.title, 'VOR Navigation');
      expect(note.subject, 'Navigation');
      expect(note.syncStatus, SyncStatus.pendingSync);
    });

    test('toJson serializes correctly', () {
      final note = StudyNote.fromJson(json);
      final output = note.toJson();
      expect(output['id'], 'note_001');
      expect(output['title'], 'VOR Navigation');
      expect(output['subject'], 'Navigation');
    });

    test('Synced status serializes correctly', () {
      final note = StudyNote.fromJson({...json, 'sync_status': 'synced'});
      expect(note.syncStatus, SyncStatus.synced);
    });
  });
}