import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// How this device locks the app. Never synced and never in a backup file.
class LockSettings {
  static const shortest = 4, longest = 8;

  /// How long the app may be away, in minutes.
  static const afters = [0, 1, 5];

  static const _freeTries = 5;
  static const _firstWait = Duration(seconds: 30);
  static const _longestWait = Duration(minutes: 15);

  static const off = LockSettings._();

  final String? _hash;
  final String _salt;
  final int _rounds;

  final int after;

  /// The phone's fingerprint, face, PIN or pattern opens the app too.
  final bool phone;

  /// Wrong PINs since the app was last opened, and until when no other is taken.
  final int wrong;
  final DateTime? waitUntil;

  /// They were told that the phone has no lock of its own any more.
  final bool toldNoPhone;

  const LockSettings._({
    this._hash,
    this._salt = '',
    this._rounds = 0,
    this.after = 1,
    this.phone = false,
    this.wrong = 0,
    this.waitUntil,
    this.toldNoPhone = false,
  });

  bool get on => _hash != null;

  LockSettings withPin((String salt, String hash, int rounds) made) =>
      _with(salt: made.$1, hash: made.$2, rounds: made.$3, wrong: 0, waitUntil: () => null);

  LockSettings copyWith({int? after, bool? phone, bool? toldNoPhone}) =>
      _with(after: after, phone: phone, toldNoPhone: toldNoPhone);

  LockSettings opened() => _with(wrong: 0, waitUntil: () => null);

  LockSettings missed(DateTime now) {
    final n = wrong + 1;
    final wait = _waitAfter(n);
    return _with(wrong: n, waitUntil: () => wait == null ? null : now.add(wait));
  }

  int get triesLeft => max(0, _freeTries - wrong);

  /// Five wrong PINs, then twice as long for each one more.
  static Duration? _waitAfter(int wrong) {
    if (wrong < _freeTries) return null;
    final wait = _firstWait * pow(2, min(wrong - _freeTries, 10)).toInt();
    return wait > _longestWait ? _longestWait : wait;
  }

  /// A phone clock that was set back must not make the wait longer than it was.
  Duration waitLeft(DateTime now) {
    final until = waitUntil;
    if (until == null || !until.isAfter(now)) return Duration.zero;
    final left = until.difference(now), most = _waitAfter(wrong) ?? Duration.zero;
    return left > most ? most : left;
  }

  static (String, int) newSalt() {
    final random = Random.secure();
    return (base64.encode([for (var i = 0; i < 16; i++) random.nextInt(256)]), hashRounds);
  }

  (String pin, String salt, int rounds) question(String pin) => (pin, _salt, _rounds);
  bool isRight(String hash) => hash == _hash;

  static LockSettings read(String? text) {
    if (text == null) return off;
    try {
      final j = jsonDecode(text) as Map<String, dynamic>;
      final until = j['wait_until'] as int?;
      return LockSettings._(
        hash: j['hash'] as String,
        salt: j['salt'] as String,
        rounds: j['rounds'] as int,
        after: j['after'] as int? ?? 1,
        phone: j['phone'] as bool? ?? false,
        wrong: j['wrong'] as int? ?? 0,
        waitUntil: until == null ? null : DateTime.fromMillisecondsSinceEpoch(until),
        toldNoPhone: j['told_no_phone'] as bool? ?? false,
      );
    } catch (_) {
      // Unreadable: no PIN could open it, and the lock is not worth a book.
      return off;
    }
  }

  String? write() => !on
      ? null
      : jsonEncode({
          'hash': _hash,
          'salt': _salt,
          'rounds': _rounds,
          'after': after,
          'phone': phone,
          'wrong': wrong,
          'wait_until': ?waitUntil?.millisecondsSinceEpoch,
          'told_no_phone': toldNoPhone,
        });

  LockSettings _with({
    String? hash,
    String? salt,
    int? rounds,
    int? after,
    bool? phone,
    int? wrong,
    DateTime? Function()? waitUntil,
    bool? toldNoPhone,
  }) => LockSettings._(
    hash: hash ?? _hash,
    salt: salt ?? _salt,
    rounds: rounds ?? _rounds,
    after: after ?? this.after,
    phone: phone ?? this.phone,
    wrong: wrong ?? this.wrong,
    waitUntil: waitUntil == null ? this.waitUntil : waitUntil(),
    toldNoPhone: toldNoPhone ?? this.toldNoPhone,
  );
}

const hashRounds = 20000;

/// PBKDF2 with HMAC-SHA256, one block. The rounds make each guess slow for someone who has copied the file.
String hashPin((String pin, String salt, int rounds) of) {
  final (pin, salt, rounds) = of;
  final mac = Hmac(sha256, utf8.encode(pin));
  var block = mac.convert([...base64.decode(salt), 0, 0, 0, 1]).bytes;
  final out = Uint8List.fromList(block);
  for (var i = 1; i < rounds; i++) {
    block = mac.convert(block).bytes;
    for (var b = 0; b < out.length; b++) {
      out[b] ^= block[b];
    }
  }
  return base64.encode(out);
}
