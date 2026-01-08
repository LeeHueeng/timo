String formatHms(int seconds) {
  final s = seconds.clamp(0, 1 << 31);
  final h = s ~/ 3600;
  final m = (s % 3600) ~/ 60;
  final sec = s % 60;
  if (h > 0) return '${h}h ${m}m';
  if (m > 0) return '${m}m';
  return '${sec}s';
}

String formatHm(int minutes) {
  final m = minutes.clamp(0, 1 << 31);
  final h = m ~/ 60;
  final r = m % 60;
  if (h > 0 && r > 0) return '${h}h ${r}m';
  if (h > 0) return '${h}h';
  return '${r}m';
}

String formatDurationByMode({required int seconds, required String mode}) {
  switch (mode) {
    case 'seconds':
      return '${seconds.clamp(0, 1 << 31)}s';
    case 'minutes':
      return formatHm((seconds / 60).round());
    case 'auto':
    default:
      // auto: show h/m; under 1m show seconds
      if (seconds < 60) return '${seconds.clamp(0, 1 << 31)}s';
      return formatHm((seconds / 60).round());
  }
}
