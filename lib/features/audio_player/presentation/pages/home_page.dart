import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/duration_formatter.dart';
import '../../../../features/notes/domain/entities/saved_audio_entity.dart';
import '../../../../features/notes/presentation/cubit/notes_cubit.dart';
import '../../../../features/notes/presentation/cubit/notes_state.dart';
import '../cubit/audio_player_cubit.dart';
import '../cubit/audio_player_state.dart';
import 'audio_player_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Holds the savedAudioId we want to pass to AudioPlayerPage when navigation
  // fires through the BlocListener below.
  int? _pendingSavedAudioId;

  @override
  void initState() {
    super.initState();
    context.read<NotesCubit>().loadSavedAudios();
  }

  void _onSavedAudioTap(BuildContext context, SavedAudioEntity savedAudio) {
    _pendingSavedAudioId = savedAudio.id;
    context.read<AudioPlayerCubit>().loadFromSavedAudio(savedAudio);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PlayPhill')),
      body: BlocListener<AudioPlayerCubit, AudioPlayerState>(
        listenWhen: (previous, current) =>
            (previous is AudioPlayerLoading && current is AudioPlayerLoaded) ||
            current is AudioPlayerError,
        listener: (context, state) {
          if (state is AudioPlayerLoaded) {
            final savedId = _pendingSavedAudioId;
            _pendingSavedAudioId = null;
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AudioPlayerPage(savedAudioId: savedId),
              ),
            );
          } else if (state is AudioPlayerError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        child: Column(
          children: [
            // ── Brand header ─────────────────────────────────────────
            _BrandHeader(),

            // ── Saved sessions list ──────────────────────────────────
            Expanded(
              child: BlocBuilder<NotesCubit, NotesState>(
                builder: (context, notesState) {
                  if (notesState.savedAudios.isEmpty) {
                    return const _EmptySessionsPlaceholder();
                  }
                  return _SavedAudiosList(
                    audios: notesState.savedAudios,
                    onTap: (audio) => _onSavedAudioTap(context, audio),
                  );
                },
              ),
            ),

            // ── Import button ─────────────────────────────────────────
            _ImportButton(),
          ],
        ),
      ),
    );
  }
}

// ── Brand header ───────────────────────────────────────────────────────────

class _BrandHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 24, 0, 16),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppTheme.pyRed,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.pyRed.withValues(alpha: 0.30),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(
              Icons.headphones,
              size: 36,
              color: AppTheme.pyWhite,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'PlayPhill',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontSize: 26,
                  color: AppTheme.pyRed,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            "Phil Young's English School",
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 12,
                  letterSpacing: 0.4,
                ),
          ),
        ],
      ),
    );
  }
}

// ── Empty state ────────────────────────────────────────────────────────────

class _EmptySessionsPlaceholder extends StatelessWidget {
  const _EmptySessionsPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.folder_open_outlined,
            size: 48,
            color: AppTheme.pyLightGray,
          ),
          const SizedBox(height: 10),
          const Text(
            'No saved sessions yet',
            style: TextStyle(color: AppTheme.pyGray, fontSize: 14),
          ),
          const SizedBox(height: 4),
          const Text(
            'Import an audio and add notes to save a session.',
            style: TextStyle(color: AppTheme.pyLightGray, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ── Saved audios list ──────────────────────────────────────────────────────

class _SavedAudiosList extends StatelessWidget {
  final List<SavedAudioEntity> audios;
  final void Function(SavedAudioEntity) onTap;

  const _SavedAudiosList({required this.audios, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Text(
            'Saved Sessions',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.pyGray,
                  letterSpacing: 0.5,
                ),
          ),
        ),
        const Divider(height: 1, color: AppTheme.pyLightGray),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 4),
            itemCount: audios.length,
            separatorBuilder: (_, __) => const Divider(
              height: 1,
              indent: 20,
              endIndent: 20,
              color: AppTheme.pyLightGray,
            ),
            itemBuilder: (context, index) {
              final audio = audios[index];
              return _SavedAudioTile(audio: audio, onTap: () => onTap(audio));
            },
          ),
        ),
      ],
    );
  }
}

class _SavedAudioTile extends StatelessWidget {
  final SavedAudioEntity audio;
  final VoidCallback onTap;

  const _SavedAudioTile({required this.audio, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final noteCount = audio.notes.length;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppTheme.pyRed.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.headphones, color: AppTheme.pyRed, size: 22),
      ),
      title: Text(
        audio.name,
        style: const TextStyle(
          color: AppTheme.pyDark,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Row(
        children: [
          Text(
            formatDuration(audio.duration),
            style: const TextStyle(color: AppTheme.pyGray, fontSize: 12),
          ),
          const SizedBox(width: 10),
          const Icon(Icons.notes, size: 12, color: AppTheme.pyGray),
          const SizedBox(width: 3),
          Text(
            '$noteCount ${noteCount == 1 ? 'note' : 'notes'}',
            style: const TextStyle(color: AppTheme.pyGray, fontSize: 12),
          ),
        ],
      ),
      trailing: const Icon(
        Icons.play_circle_outline,
        color: AppTheme.pyRed,
        size: 28,
      ),
      onTap: onTap,
    );
  }
}

// ── Import button ──────────────────────────────────────────────────────────

class _ImportButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
      child: BlocBuilder<AudioPlayerCubit, AudioPlayerState>(
        buildWhen: (p, c) => p.runtimeType != c.runtimeType,
        builder: (context, state) {
          final isLoading = state is AudioPlayerLoading;
          return SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: isLoading
                  ? null
                  : () =>
                      context.read<AudioPlayerCubit>().importAudioFile(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.pyRed,
                foregroundColor: AppTheme.pyWhite,
                disabledBackgroundColor:
                    AppTheme.pyRed.withValues(alpha: 0.55),
                disabledForegroundColor: AppTheme.pyWhite,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(32),
                ),
                elevation: 0,
              ),
              icon: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppTheme.pyWhite,
                      ),
                    )
                  : const Icon(Icons.audio_file),
              label: Text(
                isLoading ? 'Loading…' : 'Import Audio',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
