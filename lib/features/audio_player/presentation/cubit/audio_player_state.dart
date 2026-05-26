import 'package:equatable/equatable.dart';

import '../../domain/entities/audio_entity.dart';

abstract class AudioPlayerState extends Equatable {
  const AudioPlayerState();

  @override
  List<Object?> get props => [];
}

class AudioPlayerInitial extends AudioPlayerState {
  const AudioPlayerInitial();
}

class AudioPlayerLoading extends AudioPlayerState {
  const AudioPlayerLoading();
}

class AudioPlayerLoaded extends AudioPlayerState {
  final AudioEntity audio;
  final Duration position;
  final double speed;
  final bool isPlaying;

  const AudioPlayerLoaded({
    required this.audio,
    this.position = Duration.zero,
    this.speed = 1.0,
    this.isPlaying = false,
  });

  AudioPlayerLoaded copyWith({
    AudioEntity? audio,
    Duration? position,
    double? speed,
    bool? isPlaying,
  }) =>
      AudioPlayerLoaded(
        audio: audio ?? this.audio,
        position: position ?? this.position,
        speed: speed ?? this.speed,
        isPlaying: isPlaying ?? this.isPlaying,
      );

  @override
  List<Object?> get props => [audio, position, speed, isPlaying];
}

class AudioPlayerError extends AudioPlayerState {
  final String message;

  const AudioPlayerError(this.message);

  @override
  List<Object?> get props => [message];
}
