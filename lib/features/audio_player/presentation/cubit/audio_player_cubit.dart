import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/exceptions.dart';

import '../../../../features/notes/domain/entities/saved_audio_entity.dart';
import '../../domain/repositories/audio_repository.dart';
import '../../domain/usecases/change_speed_use_case.dart';
import '../../domain/usecases/import_audio_use_case.dart';
import '../../domain/usecases/pause_audio_use_case.dart';
import '../../domain/usecases/play_audio_use_case.dart';
import 'audio_player_state.dart';

@injectable
class AudioPlayerCubit extends Cubit<AudioPlayerState> {
  final ImportAudioUseCase _importAudio;
  final PlayAudioUseCase _playAudio;
  final PauseAudioUseCase _pauseAudio;
  final ChangeSpeedUseCase _changeSpeed;
  final AudioRepository _repository;

  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<bool>? _playingSubscription;

  AudioPlayerCubit(
    this._importAudio,
    this._playAudio,
    this._pauseAudio,
    this._changeSpeed,
    this._repository,
  ) : super(const AudioPlayerInitial());

  Future<void> loadFromSavedAudio(SavedAudioEntity savedAudio) async {
    try {
      emit(const AudioPlayerLoading());
      final audio = await _repository.loadFromPath(
        savedAudio.localPath,
        savedAudio.name,
        savedAudio.duration,
      );
      emit(AudioPlayerLoaded(audio: audio));
      _listenToStreams();
    } catch (e) {
      emit(AudioPlayerError(e.toString()));
    }
  }

  Future<void> importAudioFile() async {
    try {
      emit(const AudioPlayerLoading());
      final audio = await _importAudio();
      emit(AudioPlayerLoaded(audio: audio));
      _listenToStreams();
    } on AudioImportException catch (e) {
      if (e.message == 'No file selected') {
        emit(const AudioPlayerInitial());
      } else {
        emit(AudioPlayerError(e.message));
      }
    } catch (e) {
      emit(AudioPlayerError(e.toString()));
    }
  }

  Future<void> play() async {
    if (state is! AudioPlayerLoaded) return;

    try {
      // Just resumes the already-loaded player — does not reload the file.
      await _playAudio();
    } catch (e) {
      emit(AudioPlayerError(e.toString()));
    }
  }

  Future<void> pause() async {
    if (state is! AudioPlayerLoaded) return;

    try {
      await _pauseAudio();
    } catch (e) {
      emit(AudioPlayerError(e.toString()));
    }
  }

  Future<void> seekTo(Duration position) async {
    if (state is! AudioPlayerLoaded) return;

    try {
      await _repository.seekTo(position);
    } catch (e) {
      emit(AudioPlayerError(e.toString()));
    }
  }

  Future<void> changePlaybackSpeed(double speed) async {
    final current = state;
    if (current is! AudioPlayerLoaded) return;

    try {
      await _changeSpeed(speed);
      emit(current.copyWith(speed: speed));
    } catch (e) {
      emit(AudioPlayerError(e.toString()));
    }
  }

  void _listenToStreams() {
    _positionSubscription?.cancel();
    _playingSubscription?.cancel();

    _positionSubscription = _repository.positionStream.listen(
      (position) {
        final current = state;
        if (current is AudioPlayerLoaded) {
          emit(current.copyWith(position: position));
        }
      },
      // Without onError an audio-session interruption (e.g. the simulator
      // changing its audio route) throws an unhandled exception and crashes
      // the app. We catch it here and surface it as a recoverable error state.
      onError: (Object error) {
        emit(AudioPlayerError(error.toString()));
      },
      cancelOnError: false,
    );

    _playingSubscription = _repository.playingStream.listen(
      (isPlaying) {
        final current = state;
        if (current is AudioPlayerLoaded) {
          emit(current.copyWith(isPlaying: isPlaying));
        }
      },
      onError: (Object error) {
        emit(AudioPlayerError(error.toString()));
      },
      cancelOnError: false,
    );
  }

  @override
  Future<void> close() {
    _positionSubscription?.cancel();
    _playingSubscription?.cancel();
    return super.close();
  }
}
