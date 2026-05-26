class AudioImportException implements Exception {
  final String message;
  const AudioImportException(this.message);
}

class AudioPlaybackException implements Exception {
  final String message;
  const AudioPlaybackException(this.message);
}

class PermissionException implements Exception {
  final String message;
  const PermissionException(this.message);
}
