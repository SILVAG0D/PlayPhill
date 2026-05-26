import 'package:equatable/equatable.dart';

class NoteEntity extends Equatable {
  final int id;
  final int audioId;
  final String content;
  final Duration audioPosition;
  final DateTime createdAt;

  const NoteEntity({
    required this.id,
    required this.audioId,
    required this.content,
    required this.audioPosition,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, audioId, content, audioPosition, createdAt];
}
