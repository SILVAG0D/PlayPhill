import '../../domain/entities/saved_audio_entity.dart';
import 'note_model.dart';

class SavedAudioModel extends SavedAudioEntity {
  const SavedAudioModel({
    required super.id,
    required super.localPath,
    required super.name,
    required super.duration,
    required super.createdAt,
    super.notes,
  });

  factory SavedAudioModel.fromMap(
    Map<String, dynamic> map, {
    List<NoteModel> notes = const [],
  }) =>
      SavedAudioModel(
        id: map['id'] as int,
        localPath: map['local_path'] as String,
        name: map['name'] as String,
        duration: Duration(milliseconds: map['duration_ms'] as int),
        createdAt: DateTime.fromMillisecondsSinceEpoch(
          map['created_at'] as int,
        ),
        notes: notes,
      );

  Map<String, dynamic> toInsertMap() => {
        'local_path': localPath,
        'name': name,
        'duration_ms': duration.inMilliseconds,
        'created_at': createdAt.millisecondsSinceEpoch,
      };
}
