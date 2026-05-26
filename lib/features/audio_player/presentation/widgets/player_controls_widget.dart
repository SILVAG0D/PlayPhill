import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/audio_player_cubit.dart';
import '../cubit/audio_player_state.dart';

class PlayerControlsWidget extends StatelessWidget {
  const PlayerControlsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AudioPlayerCubit, AudioPlayerState>(
      // The controls only care whether there is a loaded track and whether
      // it is currently playing. Position updates must not trigger a rebuild.
      buildWhen: (previous, current) {
        if (previous.runtimeType != current.runtimeType) return true;
        if (previous is AudioPlayerLoaded && current is AudioPlayerLoaded) {
          return previous.isPlaying != current.isPlaying;
        }
        return true;
      },
      builder: (context, state) {
        final loaded = state is AudioPlayerLoaded ? state : null;
        final isPlaying = loaded?.isPlaying ?? false;

        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              iconSize: 40,
              icon: const Icon(Icons.replay_10),
              onPressed:
                  loaded != null
                      ? () {
                          final current =
                              context.read<AudioPlayerCubit>().state;
                          if (current is! AudioPlayerLoaded) return;
                          final seek =
                              current.position - const Duration(seconds: 10);
                          context.read<AudioPlayerCubit>().seekTo(
                            seek < Duration.zero ? Duration.zero : seek,
                          );
                        }
                      : null,
            ),
            const SizedBox(width: 16),
            _PlayPauseButton(isPlaying: isPlaying, isEnabled: loaded != null),
            const SizedBox(width: 16),
            IconButton(
              iconSize: 40,
              icon: const Icon(Icons.forward_10),
              onPressed:
                  loaded != null
                      ? () {
                          final current =
                              context.read<AudioPlayerCubit>().state;
                          if (current is! AudioPlayerLoaded) return;
                          final seek =
                              current.position + const Duration(seconds: 10);
                          context.read<AudioPlayerCubit>().seekTo(seek);
                        }
                      : null,
            ),
          ],
        );
      },
    );
  }
}

class _PlayPauseButton extends StatelessWidget {
  final bool isPlaying;
  final bool isEnabled;

  const _PlayPauseButton({required this.isPlaying, required this.isEnabled});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap:
          isEnabled
              ? () {
                  final cubit = context.read<AudioPlayerCubit>();
                  isPlaying ? cubit.pause() : cubit.play();
                }
              : null,
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          shape: BoxShape.circle,
        ),
        child: Icon(
          isPlaying ? Icons.pause : Icons.play_arrow,
          size: 40,
          color: Colors.white,
        ),
      ),
    );
  }
}
