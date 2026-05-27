import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/duration_formatter.dart';
import '../../../audio_player/domain/entities/audio_entity.dart';
import '../../../audio_player/presentation/cubit/audio_player_cubit.dart';
import '../../../audio_player/presentation/cubit/audio_player_state.dart';
import '../cubit/notes_cubit.dart';
import '../cubit/notes_state.dart';
import 'add_note_dialog.dart';

class NotesSectionWidget extends StatelessWidget {
  const NotesSectionWidget({super.key});

  Future<void> _showAddNoteDialog(
    BuildContext context,
    AudioEntity audio,
    Duration position,
  ) async {
    final content = await showDialog<String>(
      context: context,
      builder: (_) => AddNoteDialog(currentPosition: position),
    );
    if (content != null && context.mounted) {
      context.read<NotesCubit>().createNote(
            audio: audio,
            content: content,
            audioPosition: position,
          );
    }
  }

  void _guardedShowAddNote(BuildContext context) {
    final playerState = context.read<AudioPlayerCubit>().state;
    if (playerState is! AudioPlayerLoaded) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please insert audio to continue'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    _showAddNoteDialog(context, playerState.audio, playerState.position);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AudioPlayerCubit, AudioPlayerState>(
      builder: (context, playerState) {
        if (playerState is! AudioPlayerLoaded) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.music_off_outlined,
                  size: 48,
                  color: AppTheme.pyLightGray,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Please insert audio to continue',
                  style: TextStyle(color: AppTheme.pyGray, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        return BlocBuilder<NotesCubit, NotesState>(
          builder: (context, notesState) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 12, 8),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.notes,
                        size: 18,
                        color: AppTheme.pyRed,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Notes',
                        style:
                            Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                      ),
                      if (notesState.currentNotes.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: AppTheme.pyRed,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${notesState.currentNotes.length}',
                            style: const TextStyle(
                              color: AppTheme.pyWhite,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                      const Spacer(),
                      TextButton.icon(
                        onPressed: () => _guardedShowAddNote(context),
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Add'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppTheme.pyRed,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                        ),
                      ),
                    ],
                  ),
                ),

                const Divider(height: 1, color: AppTheme.pyLightGray),

                // Notes list or empty state
                if (notesState.currentNotes.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: _EmptyNotes(
                      onAdd: () => _guardedShowAddNote(context),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    itemCount: notesState.currentNotes.length,
                    separatorBuilder: (_, __) => const Divider(
                      height: 1,
                      indent: 20,
                      endIndent: 20,
                      color: AppTheme.pyLightGray,
                    ),
                    itemBuilder: (context, index) {
                      final note = notesState.currentNotes[index];
                      return _NoteItem(
                        content: note.content,
                        position: note.audioPosition,
                        onDelete: () =>
                            context.read<NotesCubit>().deleteNote(note.id),
                        onSeek: () => context
                            .read<AudioPlayerCubit>()
                            .seekTo(note.audioPosition),
                      );
                    },
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

class _EmptyNotes extends StatelessWidget {
  final VoidCallback onAdd;

  const _EmptyNotes({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.sticky_note_2_outlined,
            size: 36,
            color: AppTheme.pyLightGray,
          ),
          const SizedBox(height: 8),
          const Text(
            'No notes yet',
            style: TextStyle(color: AppTheme.pyGray, fontSize: 13),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: onAdd,
            style: TextButton.styleFrom(foregroundColor: AppTheme.pyRed),
            child: const Text('Add your first note'),
          ),
        ],
      ),
    );
  }
}

class _NoteItem extends StatelessWidget {
  final String content;
  final Duration position;
  final VoidCallback onDelete;
  final VoidCallback onSeek;

  const _NoteItem({
    required this.content,
    required this.position,
    required this.onDelete,
    required this.onSeek,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onSeek,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Timestamp chip
            GestureDetector(
              onTap: onSeek,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.pyRed.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  formatDuration(position),
                  style: const TextStyle(
                    color: AppTheme.pyRed,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            // Note content
            Expanded(
              child: Text(
                content,
                style: const TextStyle(
                  color: AppTheme.pyDark,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ),
            // Delete button
            GestureDetector(
              onTap: onDelete,
              child: const Padding(
                padding: EdgeInsets.only(left: 8),
                child: Icon(
                  Icons.delete_outline,
                  size: 18,
                  color: AppTheme.pyGray,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
