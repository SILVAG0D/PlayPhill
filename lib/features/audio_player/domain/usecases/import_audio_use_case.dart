import 'package:injectable/injectable.dart';

import '../entities/audio_entity.dart';
import '../repositories/audio_repository.dart';

@injectable
class ImportAudioUseCase {
  final AudioRepository _repository;

  const ImportAudioUseCase(this._repository);

  Future<AudioEntity> call() => _repository.importAudio();
}
