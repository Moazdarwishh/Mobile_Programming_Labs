// No Flutter, no Firebase: a plain function that turns milliseconds into words.
String lastSeenText(int? millis, {DateTime? now}) {
  if (millis == null) return 'never seen';
  final current = now ?? DateTime.now();
  final diff =
      current.difference(DateTime.fromMillisecondsSinceEpoch(millis));
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inHours < 1) return '${diff.inMinutes} min ago';
  if (diff.inDays < 1) return '${diff.inHours} h ago';
  return '${diff.inDays} d ago';
}
