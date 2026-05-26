import '../../domain/entities/audio_entity.dart';

class AudioModel extends AudioEntity {
  const AudioModel({
    required super.path,
    required super.name,
    required super.duration,
  });

  factory AudioModel.fromEntity(AudioEntity entity) => AudioModel(
        path: entity.path,
        name: entity.name,
        duration: entity.duration,
      );
}
