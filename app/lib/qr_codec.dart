import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'models.dart';

/// Заказ в QR без интернета.
///
/// Строка: `BSH1.<данные>.<подпись>`. Данные: заказ в JSON (base64url).
/// Подпись: HMAC-SHA256 общим ключом, который вшит в оба приложения; второй телефон
/// пересчитывает подпись и отклоняет изменённый или чужой код.
/// Код выдачи (4 цифры) выводится из подписи, поэтому на обоих телефонах он одинаковый.
///
/// Ограничение демо: ключ лежит внутри приложения, поэтому его можно достать.
/// Для настоящего магазина подпись должен ставить сервер.
class QrCodec {
  static const prefix = 'BSH1';
  static const _demoKey = 'bashkha-offline-demo-key-2026';
  final List<int> _key;
  QrCodec([String key = _demoKey]) : _key = utf8.encode(key);

  String _mac(String text) => Hmac(sha256, _key).convert(utf8.encode(text)).toString();

  /// QR-строка и код выдачи для заказа.
  ({String qr, String code}) encode(Order o) {
    final data = base64Url.encode(utf8.encode(jsonEncode({
      'n': o.no,
      't': o.at.millisecondsSinceEpoch ~/ 1000,
      'c': o.customer,
      'd': o.delivery ? 1 : 0,
      'p': o.paidOnline ? 1 : 0,
      'pl': o.place,
      'sl': o.slot,
      'w': o.swap ? 1 : 0,
      'i': [for (final l in o.lines) l.toWire()],
    }))).replaceAll('=', '');
    final head = '$prefix.$data';
    final sig = _mac(head).substring(0, 20);
    return (qr: '$head.$sig', code: codeFor(sig));
  }

  /// Четыре цифры из подписи.
  static String codeFor(String sig) => (int.parse(sig.substring(0, 8), radix: 16) % 10000).toString().padLeft(4, '0');

  /// Проверяет строку из QR. null: код не наш или изменён.
  Order? decode(String raw) {
    final parts = raw.trim().split('.');
    if (parts.length != 3 || parts[0] != prefix) return null;
    final head = '${parts[0]}.${parts[1]}';
    final want = _mac(head).substring(0, 20);
    if (!_same(want, parts[2])) return null;
    try {
      final padded = parts[1].padRight((parts[1].length + 3) ~/ 4 * 4, '=');
      final j = jsonDecode(utf8.decode(base64Url.decode(padded))) as Map<String, dynamic>;
      final lines = [for (final w in j['i'] as List) OrderLine.fromWire(w as List)];
      if (lines.isEmpty) return null;
      return Order(
        no: (j['n'] as num).toInt(),
        at: DateTime.fromMillisecondsSinceEpoch((j['t'] as num).toInt() * 1000),
        customer: j['c'] as String,
        lines: lines,
        delivery: j['d'] == 1,
        paidOnline: j['p'] == 1,
        place: (j['pl'] ?? '') as String,
        slot: (j['sl'] ?? '') as String,
        swap: j['w'] != 0,
        code: codeFor(parts[2]),
        qr: raw.trim(),
      );
    } catch (_) {
      return null;
    }
  }

  static bool _same(String a, String b) {
    if (a.length != b.length) return false;
    var d = 0;
    for (var i = 0; i < a.length; i++) {
      d |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return d == 0;
  }
}
