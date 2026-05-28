import 'package:airman_toga_assessment/features/auth/data/models/study_note.dart';
import 'package:airman_toga_assessment/features/auth/providers/notes_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_utils.dart';

import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../../../shared/widgets/toga_app_bar.dart';

class NotesScreen extends ConsumerWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(notesProvider);

    return Scaffold(
      appBar: const TogaAppBar(
        title: 'Study Notes',
        showBack: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddNoteSheet(context, ref),
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Note'),
      ),
      body: notes.isEmpty
          ? const EmptyStateWidget(
              icon: Icons.note_alt_outlined,
              title: 'No notes yet',
              subtitle:
                  'Tap the button below to create your first offline study note.',
            )
          : ListView.separated(
              padding:
                  const EdgeInsets.fromLTRB(20, 20, 20, 100),
              itemCount: notes.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: 12),
              itemBuilder: (context, index) =>
                  _NoteCard(note: notes[index]),
            ),
    );
  }

  void _showAddNoteSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddNoteSheet(ref: ref),
    );
  }
}

// ── Note Card ──────────────────────────────────────────────────────────────────
class _NoteCard extends ConsumerWidget {
  final StudyNote note;
  const _NoteCard({required this.note});

  Color get _syncColor {
    switch (note.syncStatus) {
      case SyncStatus.synced:
        return AppColors.synced;
      case SyncStatus.syncing:
        return AppColors.syncing;
      case SyncStatus.failed:
        return AppColors.failedSync;
      default:
        return AppColors.pendingSync;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSyncing = note.syncStatus == SyncStatus.syncing;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: note.syncStatus == SyncStatus.failed
              ? AppColors.failedSync.withOpacity(0.4)
              : AppColors.divider,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      note.title,
                      style: AppTextStyles.subtitle.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.menu_book_rounded,
                            size: 12,
                            color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          note.subject,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.accent,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Icon(Icons.access_time_rounded,
                            size: 12,
                            color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          AppDateUtils.timeAgo(note.createdAt),
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              StatusBadge(
                status: note.syncStatus.label,
                small: true,
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Content preview
          Text(
            note.content,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.body.copyWith(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          const Divider(color: AppColors.divider, height: 1),
          const SizedBox(height: 12),
          // Action row
          Row(
            children: [
              // Sync button
              if (note.syncStatus != SyncStatus.synced)
                Expanded(
                  child: GestureDetector(
                    onTap: isSyncing
                        ? null
                        : () => ref
                            .read(notesProvider.notifier)
                            .syncNote(note.id),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 8),
                      decoration: BoxDecoration(
                        color: _syncColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: _syncColor.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        children: [
                          isSyncing
                              ? SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: _syncColor,
                                  ),
                                )
                              : Icon(
                                  note.syncStatus ==
                                          SyncStatus.failed
                                      ? Icons.refresh_rounded
                                      : Icons
                                          .cloud_upload_rounded,
                                  size: 14,
                                  color: _syncColor,
                                ),
                          const SizedBox(width: 6),
                          Text(
                            isSyncing
                                ? 'Syncing...'
                                : note.syncStatus ==
                                        SyncStatus.failed
                                    ? 'Retry Sync'
                                    : 'Sync Now',
                            style: AppTextStyles.caption
                                .copyWith(color: _syncColor),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              if (note.syncStatus != SyncStatus.synced)
                const SizedBox(width: 10),
              // Delete button
              GestureDetector(
                onTap: () => _confirmDelete(context, ref),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      vertical: 8, horizontal: 14),
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: AppColors.error.withOpacity(0.2)),
                  ),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    size: 16,
                    color: AppColors.error,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Delete Note',
            style: TextStyle(color: AppColors.textPrimary)),
        content: const Text(
          'Are you sure you want to delete this note? This cannot be undone.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ref
                  .read(notesProvider.notifier)
                  .deleteNote(note.id);
            },
            child: const Text('Delete',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

// ── Add Note Bottom Sheet ──────────────────────────────────────────────────────
class _AddNoteSheet extends StatefulWidget {
  final WidgetRef ref;
  const _AddNoteSheet({required this.ref});

  @override
  State<_AddNoteSheet> createState() => _AddNoteSheetState();
}

class _AddNoteSheetState extends State<_AddNoteSheet> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  String _selectedSubject = 'Air Regulations';
  bool _isSaving = false;

  static const _subjects = [
    'Air Regulations',
    'Meteorology',
    'Navigation',
    'Technical General',
    'Technical Specific',
    'Air Navigation',
    'RTR / Communication',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_titleController.text.trim().isEmpty ||
        _contentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields.')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final result = await widget.ref
        .read(notesProvider.notifier)
        .addNote(
          title: _titleController.text.trim(),
          content: _contentController.text.trim(),
          subject: _selectedSubject,
        );

    if (mounted) {
      setState(() => _isSaving = false);
      if (result.isSuccess) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Note saved offline. Tap Sync Now to upload.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomInset),
      decoration: const BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'New Study Note',
              style: AppTextStyles.heading3
                  .copyWith(color: AppColors.textPrimary),
            ),
            const SizedBox(height: 4),
            Text(
              'Saved offline · Sync when ready',
              style: AppTextStyles.caption
                  .copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),
            // Subject dropdown
            DropdownButtonFormField<String>(
              value: _selectedSubject,
              dropdownColor: AppColors.surface,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                labelText: 'Subject',
                prefixIcon: const Icon(Icons.menu_book_rounded,
                    color: AppColors.textSecondary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppColors.divider),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppColors.divider),
                ),
                filled: true,
                fillColor: AppColors.surface,
              ),
              items: _subjects
                  .map((s) => DropdownMenuItem(
                        value: s,
                        child: Text(s),
                      ))
                  .toList(),
              onChanged: (v) =>
                  setState(() => _selectedSubject = v!),
            ),
            const SizedBox(height: 14),
            // Title
            TextField(
              controller: _titleController,
              style:
                  const TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                labelText: 'Note Title',
                prefixIcon: const Icon(Icons.title_rounded,
                    color: AppColors.textSecondary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppColors.divider),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppColors.divider),
                ),
                filled: true,
                fillColor: AppColors.surface,
              ),
            ),
            const SizedBox(height: 14),
            // Content
            TextField(
              controller: _contentController,
              maxLines: 5,
              style:
                  const TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                labelText: 'Note Content',
                alignLabelWithHint: true,
                prefixIcon: const Padding(
                  padding: EdgeInsets.only(bottom: 80),
                  child: Icon(Icons.notes_rounded,
                      color: AppColors.textSecondary),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppColors.divider),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppColors.divider),
                ),
                filled: true,
                fillColor: AppColors.surface,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      )
                    : const Icon(Icons.save_rounded),
                label: Text(
                    _isSaving ? 'Saving...' : 'Save Offline'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}