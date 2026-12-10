import 'package:material_ui/material_ui.dart';

import '../../models.dart';
import '../../store.dart';
import '../../theme.dart';
import '../kit.dart';
import 'scan_screen.dart';

class AdminOrders extends StatelessWidget {
  final VoidCallback onProducts;
  const AdminOrders({super.key, required this.onProducts});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final s = context.store;
    return ListView(padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 12, 16, MediaQuery.of(context).padding.bottom + 16), children: [
      Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 12),
        child: Text('Заказы магазина', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: p.ink)),
      ),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: p.accentDark, borderRadius: BorderRadius.circular(24)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Выручка по заказам', style: TextStyle(color: Colors.white.withValues(alpha: .8))),
          const SizedBox(height: 4),
          Text(rub(s.shopRevenue),
              key: const Key('revenue'), style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900)),
          Text('${ordersWord(s.shopOrders.length)} · в работе ${s.shopActive}',
              style: TextStyle(color: Colors.white.withValues(alpha: .85))),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              flex: 3,
              child: BigButton('Сканировать',
                  key: const Key('scan'),
                  height: 48,
                  icon: Icons.qr_code_scanner_rounded,
                  color: p.sale,
                  textColor: p.ink,
                  onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ScanScreen()))),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: BigButton('Товары',
                  height: 48, icon: Icons.inventory_2_outlined, color: Colors.white.withValues(alpha: .15), onTap: onProducts),
            ),
          ]),
        ]),
      ),
      const SizedBox(height: 10),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: Text('Заказ попадает сюда, когда вы сканируете QR покупателя.', style: TextStyle(color: p.mut, fontSize: 13)),
      ),
      for (final o in s.shopOrders) ...[ShopOrderCard(o), const SizedBox(height: 12)],
    ]);
  }
}

String nextLabel(ShopStatus n) => switch (n) {
      ShopStatus.picking => 'Собрать',
      ShopStatus.ready => 'Готов к выдаче',
      ShopStatus.onWay => 'Отправить',
      ShopStatus.given => 'Выдать',
      ShopStatus.accepted => '',
    };

class ShopOrderCard extends StatelessWidget {
  final Order o;
  const ShopOrderCard(this.o, {super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final next = Store.nextOf(o);
    return CardBox(
      onTap: () => showShopOrder(context, o),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text('№${o.no} · ${o.customer}', style: TextStyle(fontWeight: FontWeight.w800, color: p.ink, fontSize: 16)),
          ),
          StatusChip(o.status.label, shopStatusColor(p, o.status)),
        ]),
        const SizedBox(height: 4),
        Text('${timeText(o.at)} · ${o.delivery ? 'Доставка' : 'Самовывоз'} · ${o.paidOnline ? 'оплачен' : 'оплата при получении'}',
            style: TextStyle(color: p.mut, fontSize: 13)),
        const SizedBox(height: 4),
        Text(o.lines.map((l) => '${l.name} ${l.qtyText}').join(', '),
            maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.ink, fontSize: 13)),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(rub(o.total), style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: p.ink)),
              Text('код ${o.code}', style: TextStyle(color: p.mut, fontWeight: FontWeight.w600, fontSize: 13)),
            ]),
          ),
          if (next != null)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 170),
              child: BigButton(nextLabel(next), height: 42, onTap: () {
                context.act.advance(o);
                showToast(context, '№${o.no}: ${next.label.toLowerCase()}');
              }),
            ),
        ]),
      ]),
    );
  }
}

void showShopOrder(BuildContext context, Order o) {
  final p = context.pal;
  showFloat<void>(
    context,
    title: 'Заказ №${o.no}',
    body: (c) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('${o.customer} · ${o.delivery ? 'Доставка' : 'Самовывоз'}', style: TextStyle(color: p.ink, fontWeight: FontWeight.w700)),
      Text(o.place, style: TextStyle(color: p.mut)),
      if (o.slot.isNotEmpty) Text(o.slot, style: TextStyle(color: p.mut)),
      const SizedBox(height: 10),
      for (final l in o.lines)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(children: [
            Expanded(child: Text(l.name, style: TextStyle(color: p.ink))),
            Text(l.qtyText, style: TextStyle(color: p.mut)),
            const SizedBox(width: 10),
            Text(rub(l.sum), style: TextStyle(color: p.ink, fontWeight: FontWeight.w700)),
          ]),
        ),
      Divider(color: p.line),
      Row(children: [
        Expanded(child: Text('Итого', style: TextStyle(fontWeight: FontWeight.w900, color: p.ink))),
        Text(rub(o.total), style: TextStyle(fontWeight: FontWeight.w900, color: p.ink)),
      ]),
      const SizedBox(height: 6),
      Text(o.paidOnline ? 'Оплачен онлайн' : 'Взять оплату при выдаче', style: TextStyle(color: o.paidOnline ? p.accent : p.run, fontWeight: FontWeight.w700)),
      if (o.swap) Text('Можно заменить похожим', style: TextStyle(color: p.mut, fontSize: 13)),
    ]),
  );
}
