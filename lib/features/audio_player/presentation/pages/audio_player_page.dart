import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../features/notes/presentation/cubit/notes_cubit.dart';
import '../../../../features/notes/presentation/widgets/notes_section_widget.dart';
import '../cubit/audio_player_cubit.dart';
import '../cubit/audio_player_state.dart';
import '../widgets/audio_progress_widget.dart';
import '../widgets/player_controls_widget.dart';
import '../widgets/speed_selector_widget.dart';

class AudioPlayerPage extends StatefulWidget {
  /// Provided when navigating from a saved audio on the home page.
  final int? savedAudioId;

  const AudioPlayerPage({super.key, this.savedAudioId});

  @override
  State<AudioPlayerPage> createState() => _AudioPlayerPageState();
}

class _AudioPlayerPageState extends State<AudioPlayerPage> {
  late final AudioPlayerCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<AudioPlayerCubit>();

    final notesCubit = context.read<NotesCubit>();
    if (widget.savedAudioId != null) {
      notesCubit.initForSavedAudio(widget.savedAudioId!);
    } else {
      notesCubit.clearCurrentAudio();
    }
  }

  @override
  void dispose() {
    _cubit.pause();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Now Playing')),
      body: BlocConsumer<AudioPlayerCubit, AudioPlayerState>(
        listener: (context, state) {
          if (state is AudioPlayerError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          return SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // ── Compact player section ──────────────────────────
                  _AlbumArtSection(state: state),
                  _TrackInfoSection(state: state),
                  const SizedBox(height: 8),
                  const AudioProgressWidget(),
                  const SizedBox(height: 12),
                  const PlayerControlsWidget(),
                  const SizedBox(height: 16),
                  _SpeedSection(state: state),
                  const SizedBox(height: 12),

                  // ── Notes section ───────────────────────────────────
                  const Divider(height: 1, color: AppTheme.pyLightGray),
                  const NotesSectionWidget(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AlbumArtSection extends StatelessWidget {
  final AudioPlayerState state;

  const _AlbumArtSection({required this.state});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 120,
        height: 120,
        margin: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: AppTheme.pyWhite,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppTheme.pyRed.withValues(alpha: 0.15),
              blurRadius: 28,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const Icon(
          Icons.headphones,
          size: 52,
          color: AppTheme.pyRed,
        ),
      ),
    );
  }
}

class _TrackInfoSection extends StatelessWidget {
  final AudioPlayerState state;

  const _TrackInfoSection({required this.state});

  @override
  Widget build(BuildContext context) {
    final name = state is AudioPlayerLoaded
        ? (state as AudioPlayerLoaded).audio.name
        : 'No track selected';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Text(
        name,
        style: Theme.of(context).textTheme.titleLarge,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _SpeedSection extends StatelessWidget {
  final AudioPlayerState state;

  const _SpeedSection({required this.state});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'Playback Speed',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        const SpeedSelectorWidget(),
      ],
    );
  }
}
