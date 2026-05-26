import '../entities/saved_audio_entity.dart';
import '../repositories/notes_repository.dart';

class GetSavedAudiosUseCase {
  final NotesRepository _repository;

  const GetSavedAudiosUseCase(this._repository);

  Future<List<SavedAudioEntity>> call() => _repository.getSavedAudios();
}
