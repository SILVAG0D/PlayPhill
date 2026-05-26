import 'package:equatable/equatable.dart';

import 'note_entity.dart';

class SavedAudioEntity extends Equatable {
  final int id;
  final String localPath;
  final String name;
  final Duration duration;
  final DateTime createdAt;
  final List<NoteEntity> notes;

  const SavedAudioEntity({
    required this.id,
    required this.localPath,
    required this.name,
    required this.duration,
    required this.createdAt,
    this.notes = const [],
  });

  SavedAudioEntity copyWith({List<NoteEntity>? notes}) => SavedAudioEntity(
        id: id,
        localPath: localPath,
        name: name,
        duration: duration,
        createdAt: createdAt,
        notes: notes ?? this.notes,
      );

  @override
  List<Object?> get props => [id, localPath, name, duration, createdAt, notes];
}
