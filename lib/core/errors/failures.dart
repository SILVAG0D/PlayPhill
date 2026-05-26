import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

class AudioImportFailure extends Failure {
  const AudioImportFailure(super.message);
}

class AudioPlaybackFailure extends Failure {
  const AudioPlaybackFailure(super.message);
}

class PermissionFailure extends Failure {
  const PermissionFailure(super.message);
}
