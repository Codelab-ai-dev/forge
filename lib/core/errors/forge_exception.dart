/// A domain or persistence rule was violated. [message] is for logs and
/// developers; the UI shows its own localized text.
class ForgeException implements Exception {
  const ForgeException(this.message);

  final String message;

  @override
  String toString() => 'ForgeException: $message';
}
