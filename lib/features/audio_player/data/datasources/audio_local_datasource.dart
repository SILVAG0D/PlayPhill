import 'package:file_picker/file_picker.dart';
import 'package:injectable/injectable.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path/path.dart' as p;

import '../../../../core/errors/exceptions.dart';
import '../models/audio_model.dart';

abstract class AudioLocalDatasource {
  Future<AudioModel> pickAndLoadAudio();
  Future<void> play();
  Future<void> pause();
  Future<void> resume();
  Future<void> stop();
  Future<void> seek(Duration position);
  Future<void> setSpeed(double speed);
  Stream<Duration> get positionStream;
  Stream<Duration?> get durationStream;
  Stream<bool> get playingStream;
}

@LazySingleton(as: AudioLocalDatasource)
class AudioLocalDatasourceImpl implements AudioLocalDatasource {
  final AudioPlayer _player;

  AudioLocalDatasourceImpl() : _player = AudioPlayer();

  @override
  Future<AudioModel> pickAndLoadAudio() async {
    // FileType.custom + allowedExtensions forces the document picker on iOS,
    // which requires no permissions and works on the simulator.
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'wav', 'aac', 'm4a', 'flac', 'ogg'],
      allowMultiple: false,
    );

    if (result == null || result.files.isEmpty) {
      throw const AudioImportException('No file selected');
    }

    final file = result.files.first;
    final path = file.path;

    if (path == null) {
      throw const AudioImportException('Could not resolve file path');
    }

    final duration = await _player.setFilePath(path) ?? Duration.zero;

    return AudioModel(
      path: path,
      name: p.basenameWithoutExtension(file.name),
      duration: duration,
    );
  }

  @override
  Future<void> play() async {
    try {
      // If the track reached the end, seek back to the beginning before
      // resuming — otherwise just_audio ignores the play() call.
      if (_player.processingState == ProcessingState.completed) {
        await _player.seek(Duration.zero);
      }
      await _player.play();
    } catch (e) {
      throw AudioPlaybackException(e.toString());
    }
  }

  @override
  Future<void> pause() async {
    try {
      await _player.pause();
    } catch (e) {
      throw AudioPlaybackException(e.toString());
    }
  }

  @override
  Future<void> resume() async {
    try {
      await _player.play();
    } catch (e) {
      throw AudioPlaybackException(e.toString());
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _player.stop();
    } catch (e) {
      throw AudioPlaybackException(e.toString());
    }
  }

  @override
  Future<void> seek(Duration position) async {
    try {
      await _player.seek(position);
    } catch (e) {
      throw AudioPlaybackException(e.toString());
    }
  }

  @override
  Future<void> setSpeed(double speed) async {
    try {
      await _player.setSpeed(speed);
    } catch (e) {
      throw AudioPlaybackException(e.toString());
    }
  }

  @override
  Stream<Duration> get positionStream => _player.positionStream;

  @override
  Stream<Duration?> get durationStream => _player.durationStream;

  @override
  Stream<bool> get playingStream => _player.playingStream;
}
