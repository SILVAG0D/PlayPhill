import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../audio_player/domain/entities/audio_entity.dart';
import '../../domain/usecases/create_note_use_case.dart';
import '../../domain/usecases/delete_note_use_case.dart';
import '../../domain/usecases/get_notes_for_audio_use_case.dart';
import '../../domain/usecases/get_saved_audios_use_case.dart';
import 'notes_state.dart';

class NotesCubit extends Cubit<NotesState> {
  final CreateNoteUseCase _createNote;
  final GetSavedAudiosUseCase _getSavedAudios;
  final GetNotesForAudioUseCase _getNotesForAudio;
  final DeleteNoteUseCase _deleteNote;

  NotesCubit(
    this._createNote,
    this._getSavedAudios,
    this._getNotesForAudio,
    this._deleteNote,
  ) : super(const NotesState());

  Future<void> loadSavedAudios() async {
    try {
      emit(state.copyWith(isLoading: true, clearError: true));
      final audios = await _getSavedAudios();
      emit(state.copyWith(savedAudios: audios, isLoading: false));
    } catch (e) {
      emit(state.copyWith(error: e.toString(), isLoading: false));
    }
  }

  /// Called when the player opens for a previously saved audio (from home page).
  Future<void> initForSavedAudio(int savedAudioId) async {
    try {
      emit(state.copyWith(
        currentSavedAudioId: savedAudioId,
        currentNotes: [],
        isLoading: true,
        clearError: true,
      ));
      final notes = await _getNotesForAudio(savedAudioId);
      emit(state.copyWith(currentNotes: notes, isLoading: false));
    } catch (e) {
      emit(state.copyWith(error: e.toString(), isLoading: false));
    }
  }

  /// Called when the player opens for a freshly imported audio.
  void clearCurrentAudio() {
    emit(state.copyWith(
      currentNotes: [],
      clearSavedAudioId: true,
      clearError: true,
    ));
  }

  Future<void> createNote({
    required AudioEntity audio,
    required String content,
    required Duration audioPosition,
  }) async {
    try {
      final note = await _createNote(
        audio: audio,
        content: content,
        audioPosition: audioPosition,
      );

      final updated = [...state.currentNotes, note]
        ..sort((a, b) => a.audioPosition.compareTo(b.audioPosition));

      emit(state.copyWith(
        currentNotes: updated,
        currentSavedAudioId: note.audioId,
        clearError: true,
      ));

      await loadSavedAudios();
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> deleteNote(int noteId) async {
    try {
      await _deleteNote(noteId);
      final updated =
          state.currentNotes.where((n) => n.id != noteId).toList();
      emit(state.copyWith(currentNotes: updated, clearError: true));
      await loadSavedAudios();
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }
}
