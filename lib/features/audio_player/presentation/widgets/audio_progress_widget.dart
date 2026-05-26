import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/duration_formatter.dart';
import '../cubit/audio_player_cubit.dart';
import '../cubit/audio_player_state.dart';

class AudioProgressWidget extends StatelessWidget {
  const AudioProgressWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AudioPlayerCubit, AudioPlayerState>(
      // Rebuild only when the state type changes or when the position moves
      // by at least one full second — the Slider doesn't need sub-second
      // precision and this cuts rebuilds from ~10/s down to ~1/s.
      buildWhen: (previous, current) {
        if (previous.runtimeType != current.runtimeType) return true;
        if (previous is AudioPlayerLoaded && current is AudioPlayerLoaded) {
          return previous.audio != current.audio ||
              previous.position.inSeconds != current.position.inSeconds;
        }
        return true;
      },
      builder: (context, state) {
        if (state is! AudioPlayerLoaded) return const SizedBox.shrink();

        final position = state.position;
        final total = state.audio.duration;
        final progress =
            total.inMilliseconds > 0
                ? position.inMilliseconds / total.inMilliseconds
                : 0.0;

        return Column(
          children: [
            Slider(
              value: progress.clamp(0.0, 1.0),
              onChanged: (value) {
                final seek = Duration(
                  milliseconds: (total.inMilliseconds * value).round(),
                );
                context.read<AudioPlayerCubit>().seekTo(seek);
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    formatDuration(position),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  Text(
                    formatDuration(total),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
