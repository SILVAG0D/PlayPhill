import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/dependency_injection/injection.dart';
import 'core/theme/app_theme.dart';
import 'features/audio_player/presentation/cubit/audio_player_cubit.dart';
import 'features/audio_player/presentation/pages/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  await _configureAudioSession();
  runApp(const PlayPhillApp());
}

/// Sets the iOS audio session category to [playback].
/// Without this the OS defaults to [soloAmbient], which only routes audio
/// to headphones / Bluetooth and silences playback when the device is locked.
/// [playback] routes to the built-in speaker when no external device is
/// connected and keeps audio alive in the background.
Future<void> _configureAudioSession() async {
  try {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
  } catch (_) {
    // Audio session configuration is a best-effort initialisation.
    // It can fail in the simulator or on platforms where AVAudioSession
    // is unavailable; the app remains fully functional without it.
  }
}

class PlayPhillApp extends StatelessWidget {
  const PlayPhillApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AudioPlayerCubit>(),
      child: MaterialApp(
        title: 'PlayPhill',
        theme: AppTheme.light,
        home: const HomePage(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
