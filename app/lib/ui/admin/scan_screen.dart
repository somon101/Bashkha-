import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../models.dart';
import '../../store.dart';
import '../../theme.dart';
import '../kit.dart';

/// Сканер QR покупателя. Без интернета: подпись проверяется на этом телефоне.
class ScanScreen extends StatefulWidget {
  /// В тестах камеры нет.
  final bool camera;
  const ScanScreen({super.key, this.camera = true});
  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  MobileScannerController? cam;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    if (widget.camera) cam = MobileScannerController(formats: const [BarcodeFormat.qrCode]);
  }

  @override
  void dispose() {
    cam?.dispose();
    super.dispose();
  }

  Future<void> handle(String raw) async {
    if (busy) return;
    busy = true;
    await showScanResult(context, raw);
    busy = false;
  }

  /// Пример заказа для показа на одном телефоне.
  String demoQr() {
    final o = Order(
      no: 1024,
      at: DateTime.now(),
      customer: demoBuyerLogin,
      lines: const [
        OrderLine(id: 'milk', name: 'Молоко 3,2%', price: 89, qty: 2),
        OrderLine(id: 'banana', name: 'Бананы', price: 139, qty: 1.2, byKg: true),
        OrderLine(id: 'cheese', name: 'Сыр Российский', price: 219, qty: 1),
      ],
      delivery: false,
      paidOnline: true,
      place: pickupPlace,
      slot: pickupSlots.first,
    );
    return context.act.codec.encode(o).qr;
  }

  String fakeQr() {
    final q = demoQr().split('.');
    final data = q[1];
    final i = data.length ~/ 2;
    final ch = data[i] == 'A' ? 'B' : 'A';
    return '${q[0]}.${data.substring(0, i)}$ch${data.substring(i + 1)}.${q[2]}';
  }

  Future<void> manual() async {
    final c = TextEditingController();
    final r = await showFloat<String>(
      context,
      title: 'Ввести код вручную',
      body: (ctx) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TextField(controller: c, maxLines: 3, decoration: const InputDecoration(hintText: 'Текст из QR (начинается с BSH1)')),
        const SizedBox(height: 14),
        BigButton('Проверить', height: 50, onTap: () => Navigator.of(ctx).pop(c.text)),
      ]),
    );
    if (r != null && r.trim().isNotEmpty && mounted) await handle(r);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Scaffold(
      backgroundColor: const Color(0xFF0E1511),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: const Text('Сканировать QR', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Column(children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: p.accent, width: 3),
                    color: Colors.black,
                  ),
                  child: cam == null
                      ? const Center(child: Icon(Icons.qr_code_scanner_rounded, color: Colors.white38, size: 80))
                      : MobileScanner(
                          controller: cam,
                          onDetect: (cap) {
                            final v = cap.barcodes.isEmpty ? null : cap.barcodes.first.rawValue;
                            if (v != null) handle(v);
                          },
                          errorBuilder: (c, e) => const Padding(
                            padding: EdgeInsets.all(20),
                            child: Center(
                              child: Text('Нет доступа к камере. Разрешите камеру в настройках телефона или введите код вручную.',
                                  textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
                            ),
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
        const Text('Наведите камеру на QR в телефоне покупателя', style: TextStyle(color: Colors.white70)),
        Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + MediaQuery.of(context).padding.bottom),
          child: Column(children: [
            BigButton('Ввести код вручную', height: 48, color: Colors.white.withValues(alpha: .12), onTap: manual),
            const SizedBox(height: 10),
            Text('Нет второго телефона? Проверка на примере:', style: TextStyle(color: Colors.white.withValues(alpha: .6), fontSize: 13)),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: BigButton('Демо: заказ',
                    key: const Key('demoQr'), height: 44, color: Colors.white.withValues(alpha: .12), onTap: () => handle(demoQr())),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: BigButton('Демо: подделка',
                    key: const Key('fakeQr'), height: 44, color: Colors.white.withValues(alpha: .12), onTap: () => handle(fakeQr())),
              ),
            ]),
          ]),
        ),
      ]),
    );
  }
}

Future<void> showScanResult(BuildContext context, String raw) async {
  final p = context.pal;
  final r = context.act.scan(raw);
  if (r.kind == ScanKind.bad) {
    await showFloat<void>(
      context,
      title: 'QR не прошёл проверку',
      body: (c) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Icon(Icons.gpp_bad_rounded, color: p.bad, size: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Text('Код изменён или не из «Башхи». Не выдавать заказ.',
                key: const Key('badQr'), style: TextStyle(color: p.bad, fontWeight: FontWeight.w700)),
          ),
        ]),
        const SizedBox(height: 16),
        BigButton('Понятно', height: 50, outline: true, onTap: () => Navigator.of(c).pop()),
      ]),
    );
    return;
  }
  final o = r.order!;
  final given = r.kind == ScanKind.known && o.status == ShopStatus.given;
  await showFloat<void>(
    context,
    title: 'Подпись верна',
    body: (c) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Icon(Icons.verified_rounded, color: p.accent, size: 22),
        const SizedBox(width: 6),
        Expanded(
          child: Text('№${o.no} · ${o.customer} · ${o.delivery ? 'доставка' : 'самовывоз'}',
              style: TextStyle(color: p.ink, fontWeight: FontWeight.w700)),
        ),
      ]),
      const SizedBox(height: 8),
      for (final l in o.lines)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(children: [
            Expanded(child: Text(l.name, style: TextStyle(color: p.ink))),
            Text(l.qtyText, style: TextStyle(color: p.mut)),
          ]),
        ),
      const SizedBox(height: 6),
      Text('${rub(o.total)} · ${o.paidOnline ? 'оплачен онлайн' : 'взять оплату при выдаче'}',
          style: TextStyle(fontWeight: FontWeight.w800, color: o.paidOnline ? p.accentDark : p.run)),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(color: p.tint, borderRadius: BorderRadius.circular(16)),
        child: Column(children: [
          Text('Код выдачи', style: TextStyle(color: p.accentDark)),
          Text(o.code,
              key: const Key('scanCode'),
              style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, letterSpacing: 8, color: p.ink)),
          Text('Сверьте с кодом на телефоне покупателя', style: TextStyle(color: p.mut, fontSize: 12)),
        ]),
      ),
      const SizedBox(height: 14),
      if (given)
        Text('Этот заказ уже выдан.', textAlign: TextAlign.center, style: TextStyle(color: p.run, fontWeight: FontWeight.w700))
      else ...[
        BigButton('Код совпал · Выдать', key: const Key('giveOut'), height: 50, onTap: () {
          context.act.putShopOrder(o, ShopStatus.given);
          Navigator.of(c).pop();
          showToast(context, 'Заказ №${o.no} выдан');
        }),
        if (r.kind == ScanKind.fresh) ...[
          const SizedBox(height: 8),
          BigButton(o.delivery ? 'Принять: собрать и отправить' : 'Принять: собрать к выдаче',
              key: const Key('accept'), height: 50, outline: true, onTap: () {
            context.act.putShopOrder(o, ShopStatus.picking);
            Navigator.of(c).pop();
            showToast(context, 'Заказ №${o.no} принят в сборку');
          }),
        ],
      ],
    ]),
  );
}
