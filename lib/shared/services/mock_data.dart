import 'package:airman_toga_assessment/features/auth/data/fto_info.dart';
import 'package:airman_toga_assessment/features/auth/data/models/logbook_summary.dart';
import 'package:airman_toga_assessment/features/auth/data/models/notification_item.dart';
import 'package:airman_toga_assessment/features/auth/data/models/study_subject.dart';

import '../../features/auth/data/models/cadet_profile.dart';
import '../../features/auth/data/models/instructor_info.dart';


class MockData {
  // ── Cadet Profile ──────────────────────────────────────────────
  static final CadetProfile cadetProfile = CadetProfile.fromJson({
    'id': 'cadet_001',
    'name': 'Arjun Menon',
    'role': 'Cadet',
    'course': 'PPL',
    'training_stage': 'Navigation Phase',
    'fto_name': 'AIRMAN Flight Academy',
    'instructor_name': 'Capt. R. Sharma',
    'base': 'Chennai',
    'token': 'mock.jwt.token.airman.toga',
  });

  // ── FTO Info ───────────────────────────────────────────────────
  static final FTOInfo ftoInfo = FTOInfo.fromJson({
    'id': 'fto_001',
    'name': 'AIRMAN Flight Academy',
    'location': 'Chennai, Tamil Nadu',
    'contact_email': 'ops@airmanacademy.aero',
    'approval_status': 'DGCA Approved',
  });

  // ── Instructor Info ────────────────────────────────────────────
  static final InstructorInfo instructorInfo = InstructorInfo.fromJson({
    'id': 'inst_001',
    'name': 'Capt. R. Sharma',
    'license_number': 'DGCA-FI-2019-0042',
    'specialization': 'Navigation & Instruments',
    'contact_email': 'r.sharma@airmanacademy.aero',
  });

  // ── Dashboard Data ─────────────────────────────────────────────
  static final Map<String, dynamic> dashboardData = {
    'cadet_name': 'Arjun Menon',
    'course': 'PPL',
    'training_stage': 'Navigation Phase',
    'assigned_fto': 'AIRMAN Flight Academy',
    'assigned_instructor': 'Capt. R. Sharma',
    'overall_study_progress': 64,
    'upcoming_flight': {
      'aircraft': 'Cessna 172',
      'date': '2026-05-28',
      'time': '07:30 AM',
      'lesson': 'Navigation Exercise',
    },
    'logbook': {
      'total_hours': 42.5,
      'solo_hours': 6.2,
      'last_flight': '2026-05-24',
    },
  };

  // ── Study Subjects ─────────────────────────────────────────────
  static final List<StudySubject> studySubjects = [
    StudySubject.fromJson({
      'id': 'sub_001',
      'subject': 'Air Regulations',
      'progress': 100,
      'lessons_completed': 30,
      'total_lessons': 30,
      'quiz_score': 92,
      'status': 'Completed',
      'chapters': [
        {'chapter': 'DGCA Overview', 'completed': true},
        {'chapter': 'Air Traffic Rules', 'completed': true},
        {'chapter': 'Flight Plans & ATC', 'completed': true},
        {'chapter': 'Airspace Classification', 'completed': true},
        {'chapter': 'Pilot Licensing', 'completed': true},
      ],
    }),
    StudySubject.fromJson({
      'id': 'sub_002',
      'subject': 'Meteorology',
      'progress': 72,
      'lessons_completed': 18,
      'total_lessons': 25,
      'quiz_score': 81,
      'status': 'In Progress',
      'chapters': [
        {'chapter': 'Atmosphere', 'completed': true},
        {'chapter': 'Pressure Systems', 'completed': true},
        {'chapter': 'Clouds and Precipitation', 'completed': false},
        {'chapter': 'Thunderstorms', 'completed': false},
        {'chapter': 'Wind Shear', 'completed': false},
      ],
    }),
    StudySubject.fromJson({
      'id': 'sub_003',
      'subject': 'Navigation',
      'progress': 85,
      'lessons_completed': 22,
      'total_lessons': 26,
      'quiz_score': 88,
      'status': 'In Progress',
      'chapters': [
        {'chapter': 'Map Reading', 'completed': true},
        {'chapter': 'Dead Reckoning', 'completed': true},
        {'chapter': 'VOR Navigation', 'completed': true},
        {'chapter': 'GPS Systems', 'completed': false},
        {'chapter': 'Flight Planning', 'completed': false},
      ],
    }),
    StudySubject.fromJson({
      'id': 'sub_004',
      'subject': 'Technical General',
      'progress': 45,
      'lessons_completed': 9,
      'total_lessons': 20,
      'quiz_score': 70,
      'status': 'In Progress',
      'chapters': [
        {'chapter': 'Aircraft Structure', 'completed': true},
        {'chapter': 'Engines & Propulsion', 'completed': true},
        {'chapter': 'Fuel Systems', 'completed': false},
        {'chapter': 'Hydraulics', 'completed': false},
        {'chapter': 'Electrical Systems', 'completed': false},
      ],
    }),
    StudySubject.fromJson({
      'id': 'sub_005',
      'subject': 'Technical Specific',
      'progress': 0,
      'lessons_completed': 0,
      'total_lessons': 18,
      'quiz_score': 0,
      'status': 'Not Started',
      'chapters': [
        {'chapter': 'Cessna 172 Systems', 'completed': false},
        {'chapter': 'POH Study', 'completed': false},
        {'chapter': 'Weight & Balance', 'completed': false},
        {'chapter': 'Performance Charts', 'completed': false},
      ],
    }),
    StudySubject.fromJson({
      'id': 'sub_006',
      'subject': 'Air Navigation',
      'progress': 60,
      'lessons_completed': 12,
      'total_lessons': 20,
      'quiz_score': 75,
      'status': 'In Progress',
      'chapters': [
        {'chapter': 'Aeronautical Charts', 'completed': true},
        {'chapter': 'Magnetic Variation', 'completed': true},
        {'chapter': 'Radio Navigation Aids', 'completed': false},
        {'chapter': 'Approach Procedures', 'completed': false},
      ],
    }),
    StudySubject.fromJson({
      'id': 'sub_007',
      'subject': 'RTR / Communication',
      'progress': 100,
      'lessons_completed': 15,
      'total_lessons': 15,
      'quiz_score': 95,
      'status': 'Completed',
      'chapters': [
        {'chapter': 'Radiotelephony Basics', 'completed': true},
        {'chapter': 'ATC Phraseology', 'completed': true},
        {'chapter': 'Emergency Calls', 'completed': true},
        {'chapter': 'SELCAL & ACARS', 'completed': true},
      ],
    }),
  ];

  // ── Logbook ────────────────────────────────────────────────────
  static final LogbookSummary logbookSummary = LogbookSummary.fromJson({
    'total_hours': 42.5,
    'dual_hours': 36.3,
    'solo_hours': 6.2,
    'last_flight': '2026-05-24',
    'recent_entries': [
      {
        'id': 'log_001',
        'date': '2026-05-24',
        'aircraft': 'C172',
        'route': 'VOMM - Training Area - VOMM',
        'duration': 1.2,
        'lesson': 'Navigation Exercise',
        'is_draft': false,
      },
      {
        'id': 'log_002',
        'date': '2026-05-20',
        'aircraft': 'C172',
        'route': 'VOMM - VOCB - VOMM',
        'duration': 2.1,
        'lesson': 'Cross Country',
        'is_draft': false,
      },
      {
        'id': 'log_003',
        'date': '2026-05-15',
        'aircraft': 'C172',
        'route': 'VOMM - Circuit - VOMM',
        'duration': 0.9,
        'lesson': 'Solo Circuit',
        'is_draft': false,
      },
      {
        'id': 'log_004',
        'date': '2026-05-10',
        'aircraft': 'C172',
        'route': 'VOMM - Training Area - VOMM',
        'duration': 1.5,
        'lesson': 'Stall Recovery',
        'is_draft': false,
      },
    ],
  });

  // ── Notifications ──────────────────────────────────────────────
  static final List<NotificationItem> notifications = [
    NotificationItem.fromJson({
      'id': 'notif_001',
      'title': 'Flight Tomorrow at 07:30 AM',
      'message': 'Cessna 172 — Navigation Exercise at VOMM. Report by 06:45 AM.',
      'type': 'flight_reminder',
      'time': '2026-05-27T18:00:00.000Z',
      'is_read': false,
    }),
    NotificationItem.fromJson({
      'id': 'notif_002',
      'title': 'Study Reminder: Meteorology',
      'message': 'You have 7 pending lessons in Meteorology. Target: complete by this week.',
      'type': 'study_reminder',
      'time': '2026-05-27T10:00:00.000Z',
      'is_read': false,
    }),
    NotificationItem.fromJson({
      'id': 'notif_003',
      'title': 'FTO Connection Updated',
      'message': 'AIRMAN Flight Academy has synced your latest training records with Skynet.',
      'type': 'fto_update',
      'time': '2026-05-26T14:30:00.000Z',
      'is_read': true,
    }),
    NotificationItem.fromJson({
      'id': 'notif_004',
      'title': 'Feedback from Capt. R. Sharma',
      'message': 'Good work on the cross-country. Work on altitude control during turns.',
      'type': 'instructor_feedback',
      'time': '2026-05-25T16:00:00.000Z',
      'is_read': false,
    }),
    NotificationItem.fromJson({
      'id': 'notif_005',
      'title': 'Notes Synced Successfully',
      'message': '3 offline study notes have been synced to your TOGA cloud account.',
      'type': 'sync_update',
      'time': '2026-05-24T09:15:00.000Z',
      'is_read': true,
    }),
  ];
}