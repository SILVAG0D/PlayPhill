import 'package:injectable/injectable.dart';

import '../repositories/audio_repository.dart';

@injectable
class PlayAudioUseCase {
  final AudioRepository _repository;

  const PlayAudioUseCase(this._repository);

  Future<void> call() => _repository.playAudio();
}
