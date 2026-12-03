/// One trusted time for the whole app.
/// The app never trusts the phone clock directly: it measures how far the
/// phone is from the server and corrects every time it asks "what time is it?".
class ServerClock {
  Duration _offset = Duration.zero;

  /// Current time in UTC, corrected to server time.
  DateTime now() => DateTime.now().toUtc().add(_offset);

  /// Cristian-style sync: offset = serverTime + (round trip / 2) - phone time at reply.
  Future<void> sync() async {
    final t0 = DateTime.now().toUtc();
    final serverTime = await _fetchServerTime();
    final t1 = DateTime.now().toUtc();
    final roundTrip = t1.difference(t0);
    final serverNowEstimate = serverTime.add(roundTrip ~/ 2);
    _offset = serverNowEstimate.difference(t1);
  }

  /// TODO: replace with a real call to your backend, for example:
  ///   final res = await http.get(Uri.parse('https://api.yourdomain.com/time'));
  ///   return DateTime.parse(jsonDecode(res.body)['utc']);
  /// For now it pretends the server agrees with the phone.
  Future<DateTime> _fetchServerTime() async {
    await Future.delayed(const Duration(milliseconds: 80));
    return DateTime.now().toUtc();
  }
}

/// "12 s ago", "3 min ago" ... always computed from server-corrected time.
String timeAgo(DateTime t, DateTime now) {
  final d = now.difference(t);
  if (d.inSeconds < 5) return 'just now';
  if (d.inSeconds < 60) return '${d.inSeconds} s ago';
  if (d.inMinutes < 60) return '${d.inMinutes} min ago';
  return '${d.inHours} h ago';
}