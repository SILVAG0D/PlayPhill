import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../cubit/audio_player_cubit.dart';
import '../cubit/audio_player_state.dart';
import '../widgets/audio_progress_widget.dart';
import '../widgets/player_controls_widget.dart';
import '../widgets/speed_selector_widget.dart';

class AudioPlayerPage extends StatefulWidget {
  const AudioPlayerPage({super.key});

  @override
  State<AudioPlayerPage> createState() => _AudioPlayerPageState();
}

class _AudioPlayerPageState extends State<AudioPlayerPage> {
  // Captured in initState while the element is still active.
  // dispose() must NOT call context.read<>() — the element is already
  // deactivated at that point and ancestor lookups throw an assertion.
  late final AudioPlayerCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<AudioPlayerCubit>();
  }

  @override
  void dispose() {
    // Pause as soon as this page leaves the screen, regardless of how the
    // user navigated away (back button, swipe, or programmatic pop).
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
            child: Column(
              children: [
                Expanded(child: _AlbumArtSection(state: state)),
                _TrackInfoSection(state: state),
                const SizedBox(height: 8),
                const AudioProgressWidget(),
                const SizedBox(height: 16),
                const PlayerControlsWidget(),
                const SizedBox(height: 24),
                _SpeedSection(state: state),
                const SizedBox(height: 32),
              ],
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
        width: 240,
        height: 240,
        margin: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: AppTheme.pyWhite,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppTheme.pyRed.withValues(alpha: 0.15),
              blurRadius: 32,
              offset: const Offset(0, 10),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const Icon(
          Icons.headphones,
          size: 96,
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
    final name =
        state is AudioPlayerLoaded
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
        const SizedBox(height: 12),
        const SpeedSelectorWidget(),
      ],
    );
  }
}
