import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../models.dart';
import '../../theme.dart';
import '../kit.dart';

/// Заказ покупателя: QR, код выдачи, состав.
class OrderScreen extends StatelessWidget {
  final int no;
  final bool fresh;
  const OrderScreen({super.key, required this.no, this.fresh = false});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final s = context.store;
    final o = s.myOrders.where((x) => x.no == no).firstOrNull;
    if (o == null) return Scaffold(appBar: AppBar(), body: const Center(child: Text('Заказ не найден')));
    return Scaffold(
      appBar: AppBar(title: Text('Заказ №${o.no}', style: const TextStyle(fontWeight: FontWeight.w800))),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
        if (fresh)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: CardBox(
              color: p.tint,
              child: Row(children: [
                Icon(Icons.check_circle_rounded, color: p.accent, size: 30),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(o.paidOnline ? 'Оплачено успешно. Заказ оформлен' : 'Заказ оформлен. Оплата при получении',
                      style: TextStyle(fontWeight: FontWeight.w800, color: p.accentDark, fontSize: 15)),
                ),
              ]),
            ),
          ),
        CardBox(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            Text(o.received ? 'Заказ получен' : (o.delivery ? 'Покажите курьеру' : 'Покажите на кассе выдачи'),
                style: TextStyle(color: p.mut, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Opacity(
              opacity: o.received ? .3 : 1,
              child: QrImageView(
                key: const Key('orderQr'),
                data: o.qr,
                size: 230,
                backgroundColor: Colors.white,
                eyeStyle: QrEyeStyle(eyeShape: QrEyeShape.square, color: p.ink),
                dataModuleStyle: QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: p.ink),
              ),
            ),
            const SizedBox(height: 14),
            Text('Код выдачи', style: TextStyle(color: p.mut)),
            Text(o.code,
                key: const Key('orderCode'),
                style: TextStyle(fontSize: 40, fontWeight: FontWeight.w900, letterSpacing: 8, color: p.ink)),
            Text('Сотрудник увидит такой же', style: TextStyle(color: p.accentDark, fontWeight: FontWeight.w600)),
          ]),
        ),
        const SizedBox(height: 12),
        CardBox(
          child: Column(children: [
            _Step('Заказ оформлен', timeText(o.at), true),
            _Step(o.paidOnline ? 'Оплачен онлайн' : 'Оплата при получении', rub(o.total), o.paidOnline),
            _Step(o.delivery ? 'Доставка: ${o.slot}' : 'Самовывоз: ${o.slot}', o.place, false),
            _Step('Получен', o.received ? 'Спасибо за покупку!' : 'После сканирования QR', o.received, last: true),
          ]),
        ),
        const SizedBox(height: 12),
        CardBox(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Состав', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: p.ink)),
            const SizedBox(height: 6),
            for (final l in o.lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(children: [
                  Expanded(child: Text(l.name, style: TextStyle(color: p.ink))),
                  Text(l.qtyText, style: TextStyle(color: p.mut)),
                  const SizedBox(width: 12),
                  SizedBox(width: 80, child: Text(rub(l.sum), textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.w700, color: p.ink))),
                ]),
              ),
            if (o.deliveryFee > 0)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(children: [
                  Expanded(child: Text('Доставка', style: TextStyle(color: p.ink))),
                  Text(rub(o.deliveryFee), style: TextStyle(fontWeight: FontWeight.w700, color: p.ink)),
                ]),
              ),
            Divider(color: p.line),
            Row(children: [
              Expanded(child: Text('Итого', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: p.ink))),
              Text(rub(o.total), style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: p.ink)),
            ]),
            if (o.swap) ...[
              const SizedBox(height: 6),
              Text('Если товара нет — заменят похожим', style: TextStyle(color: p.mut, fontSize: 12)),
            ],
          ]),
        ),
        const SizedBox(height: 16),
        if (!o.received)
          BigButton('Я получил заказ', key: const Key('gotIt'), onTap: () {
            context.act.markReceived(o.no);
            showToast(context, 'Спасибо! Заказ №${o.no} получен');
          }),
      ]),
    );
  }
}

class _Step extends StatelessWidget {
  final String title, sub;
  final bool done, last;
  const _Step(this.title, this.sub, this.done, {this.last = false});
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Column(children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(color: done ? p.accent : p.card2, shape: BoxShape.circle),
            child: done ? Icon(Icons.check_rounded, size: 15, color: p.onAccent) : null,
          ),
          if (!last) Expanded(child: Container(width: 2, color: p.card2)),
        ]),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.w700, color: p.ink)),
              Text(sub, style: TextStyle(color: p.mut, fontSize: 13)),
            ]),
          ),
        ),
      ]),
    );
  }
}
