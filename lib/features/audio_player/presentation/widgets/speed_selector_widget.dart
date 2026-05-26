import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../cubit/audio_player_cubit.dart';
import '../cubit/audio_player_state.dart';

class SpeedSelectorWidget extends StatelessWidget {
  const SpeedSelectorWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AudioPlayerCubit, AudioPlayerState>(
      // Speed chips only need to repaint when the selected speed changes or
      // when a track is first loaded/unloaded — never on position ticks.
      buildWhen: (previous, current) {
        if (previous.runtimeType != current.runtimeType) return true;
        if (previous is AudioPlayerLoaded && current is AudioPlayerLoaded) {
          return previous.speed != current.speed;
        }
        return true;
      },
      builder: (context, state) {
        final currentSpeed =
            state is AudioPlayerLoaded ? state.speed : AppConstants.defaultPlaybackSpeed;
        final isEnabled = state is AudioPlayerLoaded;

        return Wrap(
          spacing: 8,
          children:
              AppConstants.playbackSpeeds.map((speed) {
                final isSelected = currentSpeed == speed;
                return ChoiceChip(
                  label: Text('${speed}x'),
                  selected: isSelected,
                  onSelected:
                      isEnabled
                          ? (_) =>
                              context
                                  .read<AudioPlayerCubit>()
                                  .changePlaybackSpeed(speed)
                          : null,
                  selectedColor: AppTheme.pyRed,
                  backgroundColor: AppTheme.pyWhite,
                  side: BorderSide(
                    color: isSelected ? AppTheme.pyRed : AppTheme.pyLightGray,
                  ),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppTheme.pyGray,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                );
              }).toList(),
        );
      },
    );
  }
}
