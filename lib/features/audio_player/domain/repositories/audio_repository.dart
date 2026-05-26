import '../entities/audio_entity.dart';

abstract class AudioRepository {
  Future<AudioEntity> importAudio();
  Future<AudioEntity> loadFromPath(String path, String name, Duration duration);
  Future<void> playAudio();
  Future<void> pauseAudio();
  Future<void> resumeAudio();
  Future<void> stopAudio();
  Future<void> seekTo(Duration position);
  Future<void> changePlaybackSpeed(double speed);
  Stream<Duration> get positionStream;
  Stream<Duration?> get durationStream;
  Stream<bool> get playingStream;
}
