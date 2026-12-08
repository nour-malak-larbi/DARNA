import 'dart:math';

final _random = Random();

/// A new unique text id such as `bill-m4x2k9a1-7qz3`: the time in base 36
/// plus random characters, so two quick saves never collide.
String newId(String prefix) {
  const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
  final time = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
  final tail =
      List.generate(4, (_) => chars[_random.nextInt(chars.length)]).join();
  return '$prefix-$time-$tail';
}
