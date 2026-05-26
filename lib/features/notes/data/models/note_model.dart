import '../../domain/entities/note_entity.dart';

class NoteModel extends NoteEntity {
  const NoteModel({
    required super.id,
    required super.audioId,
    required super.content,
    required super.audioPosition,
    required super.createdAt,
  });

  factory NoteModel.fromMap(Map<String, dynamic> map) => NoteModel(
        id: map['id'] as int,
        audioId: map['audio_id'] as int,
        content: map['content'] as String,
        audioPosition:
            Duration(milliseconds: map['audio_position_ms'] as int),
        createdAt: DateTime.fromMillisecondsSinceEpoch(
          map['created_at'] as int,
        ),
      );

  Map<String, dynamic> toInsertMap() => {
        'audio_id': audioId,
        'content': content,
        'audio_position_ms': audioPosition.inMilliseconds,
        'created_at': createdAt.millisecondsSinceEpoch,
      };
}
