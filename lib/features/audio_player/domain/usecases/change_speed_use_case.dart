import 'package:injectable/injectable.dart';

import '../repositories/audio_repository.dart';

@injectable
class ChangeSpeedUseCase {
  final AudioRepository _repository;

  const ChangeSpeedUseCase(this._repository);

  Future<void> call(double speed) => _repository.changePlaybackSpeed(speed);
}
