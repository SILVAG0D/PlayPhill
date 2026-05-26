import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/dependency_injection/injection.dart';
import 'core/theme/app_theme.dart';
import 'features/audio_player/presentation/cubit/audio_player_cubit.dart';
import 'features/audio_player/presentation/pages/home_page.dart';
import 'features/notes/presentation/cubit/notes_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  await _configureAudioSession();
  runApp(const PlayPhillApp());
}

Future<void> _configureAudioSession() async {
  try {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
  } catch (_) {}
}

class PlayPhillApp extends StatelessWidget {
  const PlayPhillApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<AudioPlayerCubit>()),
        BlocProvider(create: (_) => getIt<NotesCubit>()),
      ],
      child: MaterialApp(
        title: 'PlayPhill',
        theme: AppTheme.light,
        home: const HomePage(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
