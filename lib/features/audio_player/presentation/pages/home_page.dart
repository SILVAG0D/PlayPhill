import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../cubit/audio_player_cubit.dart';
import '../cubit/audio_player_state.dart';
import 'audio_player_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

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
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AudioPlayerPage()),
            );
          } else if (state is AudioPlayerError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ── Logo area ─────────────────────────────────────────
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppTheme.pyRed,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.pyRed.withValues(alpha: 0.30),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.headphones,
                  size: 56,
                  color: AppTheme.pyWhite,
                ),
              ),
              const SizedBox(height: 28),

              // ── Brand name ────────────────────────────────────────
              Text(
                'PlayPhill',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontSize: 34,
                  color: AppTheme.pyRed,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "Phil Young's English School",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 13,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 56),

              // ── Import button ─────────────────────────────────────
              BlocBuilder<AudioPlayerCubit, AudioPlayerState>(
                buildWhen: (p, c) => p.runtimeType != c.runtimeType,
                builder: (context, state) {
                  final isLoading = state is AudioPlayerLoading;
                  return ElevatedButton.icon(
                    onPressed: isLoading
                        ? null
                        : () => context
                            .read<AudioPlayerCubit>()
                            .importAudioFile(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.pyRed,
                      foregroundColor: AppTheme.pyWhite,
                      disabledBackgroundColor:
                          AppTheme.pyRed.withValues(alpha: 0.55),
                      disabledForegroundColor: AppTheme.pyWhite,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 36,
                        vertical: 18,
                      ),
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
                      isLoading ? 'Loading...' : 'Import Audio',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
