import 'package:injectable/injectable.dart';

import '../../domain/entities/audio_entity.dart';
import '../../domain/repositories/audio_repository.dart';
import '../datasources/audio_local_datasource.dart';

@LazySingleton(as: AudioRepository)
class AudioRepositoryImpl implements AudioRepository {
  final AudioLocalDatasource _datasource;

  const AudioRepositoryImpl(this._datasource);

  @override
  Future<AudioEntity> importAudio() => _datasource.pickAndLoadAudio();

  @override
  Future<AudioEntity> loadFromPath(
    String path,
    String name,
    Duration duration,
  ) =>
      _datasource.loadFromPath(path, name, duration);

  @override
  Future<void> playAudio() => _datasource.play();

  @override
  Future<void> pauseAudio() => _datasource.pause();

  @override
  Future<void> resumeAudio() => _datasource.resume();

  @override
  Future<void> stopAudio() => _datasource.stop();

  @override
  Future<void> seekTo(Duration position) => _datasource.seek(position);

  @override
  Future<void> changePlaybackSpeed(double speed) =>
      _datasource.setSpeed(speed);

  @override
  Stream<Duration> get positionStream => _datasource.positionStream;

  @override
  Stream<Duration?> get durationStream => _datasource.durationStream;

  @override
  Stream<bool> get playingStream => _datasource.playingStream;
}
