import '../../domain/entities/note_entity.dart';
import '../../domain/entities/saved_audio_entity.dart';
import '../../domain/repositories/notes_repository.dart';
import '../datasources/notes_local_datasource.dart';

class NotesRepositoryImpl implements NotesRepository {
  final NotesLocalDatasource _datasource;

  const NotesRepositoryImpl(this._datasource);

  @override
  Future<NoteEntity> createNote({
    required String audioPath,
    required String audioName,
    required Duration audioDuration,
    required String content,
    required Duration audioPosition,
  }) async {
    final savedAudio = await _datasource.getOrCreateSavedAudio(
      audioPath: audioPath,
      audioName: audioName,
      audioDuration: audioDuration,
    );
    return _datasource.createNote(
      audioId: savedAudio.id,
      content: content,
      audioPosition: audioPosition,
    );
  }

  @override
  Future<int> getOrCreateSavedAudioId({
    required String audioPath,
    required String audioName,
    required Duration audioDuration,
  }) async {
    final saved = await _datasource.getOrCreateSavedAudio(
      audioPath: audioPath,
      audioName: audioName,
      audioDuration: audioDuration,
    );
    return saved.id;
  }

  @override
  Future<List<SavedAudioEntity>> getSavedAudios() =>
      _datasource.getSavedAudios();

  @override
  Future<List<NoteEntity>> getNotesForAudio(int audioId) =>
      _datasource.getNotesForAudio(audioId);

  @override
  Future<void> deleteNote(int noteId) => _datasource.deleteNote(noteId);
}
