import 'package:equatable/equatable.dart';

class AudioEntity extends Equatable {
  final String path;
  final String name;
  final Duration duration;

  const AudioEntity({
    required this.path,
    required this.name,
    required this.duration,
  });

  @override
  List<Object> get props => [path, name, duration];
}
