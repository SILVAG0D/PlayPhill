import 'package:equatable/equatable.dart';

import '../../domain/entities/note_entity.dart';
import '../../domain/entities/saved_audio_entity.dart';

class NotesState extends Equatable {
  final List<SavedAudioEntity> savedAudios;
  final List<NoteEntity> currentNotes;
  final int? currentSavedAudioId;
  final bool isLoading;
  final String? error;

  const NotesState({
    this.savedAudios = const [],
    this.currentNotes = const [],
    this.currentSavedAudioId,
    this.isLoading = false,
    this.error,
  });

  NotesState copyWith({
    List<SavedAudioEntity>? savedAudios,
    List<NoteEntity>? currentNotes,
    int? currentSavedAudioId,
    bool? isLoading,
    String? error,
    bool clearSavedAudioId = false,
    bool clearError = false,
  }) =>
      NotesState(
        savedAudios: savedAudios ?? this.savedAudios,
        currentNotes: currentNotes ?? this.currentNotes,
        currentSavedAudioId: clearSavedAudioId
            ? null
            : currentSavedAudioId ?? this.currentSavedAudioId,
        isLoading: isLoading ?? this.isLoading,
        error: clearError ? null : error ?? this.error,
      );

  @override
  List<Object?> get props =>
      [savedAudios, currentNotes, currentSavedAudioId, isLoading, error];
}
