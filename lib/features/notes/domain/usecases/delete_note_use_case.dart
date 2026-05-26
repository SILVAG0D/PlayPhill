import '../repositories/notes_repository.dart';

class DeleteNoteUseCase {
  final NotesRepository _repository;

  const DeleteNoteUseCase(this._repository);

  Future<void> call(int noteId) => _repository.deleteNote(noteId);
}
