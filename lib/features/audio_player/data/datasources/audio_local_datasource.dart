import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:injectable/injectable.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../../core/errors/exceptions.dart';
import '../models/audio_model.dart';

abstract class AudioLocalDatasource {
  Future<AudioModel> pickAndLoadAudio();
  Future<AudioModel> loadFromPath(String path, String name, Duration duration);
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

  // Copy any source file into {docs}/audio/ immediately so we always hold
  // a permanent, stable path — iOS temp/inbox paths expire unpredictably.
  Future<String> _copyToPermanentStorage(
    String sourcePath,
    String originalName,
  ) async {
    final dir = await getApplicationDocumentsDirectory();
    final audioDir = Directory(p.join(dir.path, 'audio'));
    if (!await audioDir.exists()) {
      await audioDir.create(recursive: true);
    }
    final ext = p.extension(originalName);
    final destName = '${DateTime.now().millisecondsSinceEpoch}$ext';
    final destPath = p.join(audioDir.path, destName);
    await File(sourcePath).copy(destPath);
    return destPath;
  }

  @override
  Future<AudioModel> loadFromPath(
    String path,
    String name,
    Duration duration,
  ) async {
    try {
      final loaded = await _player.setFilePath(path) ?? duration;
      return AudioModel(path: path, name: name, duration: loaded);
    } catch (e) {
      throw AudioPlaybackException(e.toString());
    }
  }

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
    final sourcePath = file.path;

    if (sourcePath == null) {
      throw const AudioImportException('Could not resolve file path');
    }

    // Copy to permanent storage before the picker's temp file expires.
    final permanentPath =
        await _copyToPermanentStorage(sourcePath, file.name);

    final duration = await _player.setFilePath(permanentPath) ?? Duration.zero;

    return AudioModel(
      path: permanentPath,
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
