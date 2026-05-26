import '../../../audio_player/domain/entities/audio_entity.dart';
import '../entities/note_entity.dart';
import '../repositories/notes_repository.dart';

class CreateNoteUseCase {
  final NotesRepository _repository;

  const CreateNoteUseCase(this._repository);

  Future<NoteEntity> call({
    required AudioEntity audio,
    required String content,
    required Duration audioPosition,
  }) =>
      _repository.createNote(
        audioPath: audio.path,
        audioName: audio.name,
        audioDuration: audio.duration,
        content: content,
        audioPosition: audioPosition,
      );
}
