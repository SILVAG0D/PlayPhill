import '../entities/note_entity.dart';
import '../entities/saved_audio_entity.dart';

abstract class NotesRepository {
  Future<NoteEntity> createNote({
    required String audioPath,
    required String audioName,
    required Duration audioDuration,
    required String content,
    required Duration audioPosition,
  });

  Future<int> getOrCreateSavedAudioId({
    required String audioPath,
    required String audioName,
    required Duration audioDuration,
  });

  Future<List<SavedAudioEntity>> getSavedAudios();

  Future<List<NoteEntity>> getNotesForAudio(int audioId);

  Future<void> deleteNote(int noteId);
}
