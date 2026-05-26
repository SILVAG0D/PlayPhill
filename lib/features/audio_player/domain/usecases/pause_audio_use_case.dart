import 'package:injectable/injectable.dart';

import '../repositories/audio_repository.dart';

@injectable
class PauseAudioUseCase {
  final AudioRepository _repository;

  const PauseAudioUseCase(this._repository);

  Future<void> call() => _repository.pauseAudio();
}
