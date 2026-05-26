import '../entities/note_entity.dart';
import '../repositories/notes_repository.dart';

class GetNotesForAudioUseCase {
  final NotesRepository _repository;

  const GetNotesForAudioUseCase(this._repository);

  Future<List<NoteEntity>> call(int audioId) =>
      _repository.getNotesForAudio(audioId);
}
