import 'package:material_ui/material_ui.dart';

import '../../models.dart';
import '../../store.dart';
import '../../theme.dart';
import '../kit.dart';
import 'order_screen.dart';
import 'product_tiles.dart';

class CartTab extends StatefulWidget {
  final VoidCallback onShop;
  const CartTab({super.key, required this.onShop});
  @override
  State<CartTab> createState() => _CartTabState();
}

class _CartTabState extends State<CartTab> {
  bool delivery = true, online = true, swap = true;
  int slot = 0;

  Future<void> editAddress() async {
    final c = TextEditingController(text: context.act.address);
    final r = await showFloat<String>(
      context,
      title: 'Адрес доставки',
      body: (ctx) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TextField(controller: c, autofocus: true, decoration: const InputDecoration(hintText: 'Улица, дом, квартира')),
        const SizedBox(height: 14),
        BigButton('Сохранить', height: 50, onTap: () => Navigator.of(ctx).pop(c.text)),
      ]),
    );
    if (r != null && r.trim().isNotEmpty && mounted) context.act.setAddress(r);
  }

  Future<void> checkout() async {
    final s = context.act;
    final total = s.cartSum + s.deliveryFee(delivery);
    if (online) {
      final ok = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => PayScreen(total: total)));
      if (ok != true || !mounted) return;
    }
    final slots = delivery ? deliverySlots : pickupSlots;
    final o = s.placeOrder(delivery: delivery, paidOnline: online, slot: slots[slot], swap: swap);
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => OrderScreen(no: o.no, fresh: true)));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final s = context.store;
    final lines = s.cartLines;
    if (lines.isEmpty) {
      return SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(color: p.tint, shape: BoxShape.circle),
                child: Icon(Icons.shopping_cart_outlined, size: 44, color: p.accent),
              ),
              const SizedBox(height: 18),
              Text('Корзина пустая', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: p.ink)),
              const SizedBox(height: 6),
              Text('Добавьте товары с главной', style: TextStyle(color: p.mut)),
              const SizedBox(height: 20),
              BigButton('За покупками', onTap: widget.onShop, height: 50),
            ]),
          ),
        ),
      );
    }
    final fee = s.deliveryFee(delivery);
    final total = s.cartSum + fee;
    final slots = delivery ? deliverySlots : pickupSlots;
    if (slot >= slots.length) slot = 0;
    return Column(children: [
      Expanded(
        child: ListView(padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 12, 16, 16), children: [
          Row(children: [
            Expanded(child: Text('Корзина', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: p.ink))),
            TextButton(
              onPressed: () async {
                if (await confirm(context, 'Очистить корзину?', 'Все товары будут убраны из корзины.', ok: 'Очистить', danger: true)) {
                  if (context.mounted) context.act.clearCart();
                }
              },
              child: Text('Очистить', style: TextStyle(color: p.mut)),
            ),
          ]),
          const SizedBox(height: 8),
          CardBox(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(children: [
              for (final (i, l) in lines.indexed) ...[
                if (i > 0) Divider(height: 1, color: p.line),
                _CartLine(l),
              ],
            ]),
          ),
          const SizedBox(height: 16),
          Seg<bool>(
            items: const [(true, 'Доставка'), (false, 'Самовывоз')],
            value: delivery,
            bg: p.card,
            onChanged: (v) => setState(() {
              delivery = v;
              slot = 0;
            }),
          ),
          const SizedBox(height: 10),
          CardBox(
            onTap: delivery ? editAddress : null,
            child: Row(children: [
              Icon(delivery ? Icons.location_on_outlined : Icons.storefront_outlined, color: p.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(delivery ? 'Адрес' : 'Забрать в магазине', style: TextStyle(color: p.mut, fontSize: 12)),
                  Text(delivery ? s.address : pickupPlace,
                      style: TextStyle(fontWeight: FontWeight.w700, color: p.ink, fontSize: 15)),
                  if (!delivery) Text('Покажите QR на кассе выдачи', style: TextStyle(color: p.mut, fontSize: 12)),
                ]),
              ),
              if (delivery) Icon(Icons.edit_outlined, color: p.mut, size: 20),
            ]),
          ),
          const SizedBox(height: 10),
          CardBox(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(delivery ? 'Когда привезти' : 'Когда заберёте', style: TextStyle(color: p.mut, fontSize: 12)),
              const SizedBox(height: 6),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final (i, t) in slots.indexed)
                  ChoiceChip(
                    label: Text(t),
                    selected: slot == i,
                    showCheckmark: false,
                    selectedColor: p.tint,
                    backgroundColor: p.card2,
                    side: BorderSide(color: slot == i ? p.accent : Colors.transparent),
                    labelStyle: TextStyle(color: slot == i ? p.accentDark : p.ink, fontWeight: FontWeight.w600),
                    onSelected: (_) => setState(() => slot = i),
                  ),
              ]),
              const SizedBox(height: 4),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: swap,
                activeThumbColor: p.accent,
                onChanged: (v) => setState(() => swap = v),
                title: Text('Если товара нет — заменить похожим', style: TextStyle(fontSize: 14, color: p.ink)),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          Text('Оплата', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: p.ink)),
          const SizedBox(height: 8),
          Seg<bool>(
            items: const [(true, 'Онлайн картой'), (false, 'При получении')],
            value: online,
            bg: p.card,
            onChanged: (v) => setState(() => online = v),
          ),
          const SizedBox(height: 16),
          CardBox(
            child: Column(children: [
              _Sum('Товары', rub(s.cartSum)),
              if (s.cartSaving > 0) _Sum('Экономия', '−${rub(s.cartSaving)}', color: p.accent),
              if (delivery) _Sum('Доставка', fee == 0 ? 'Бесплатно' : rub(fee), color: fee == 0 ? p.accent : null),
              if (delivery && fee > 0)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Бесплатно от ${rub(freeDeliveryFrom)}', style: TextStyle(color: p.mut, fontSize: 12)),
                  ),
                ),
              Divider(color: p.line),
              _Sum('Итого', rub(total), bold: true),
            ]),
          ),
          const SizedBox(height: 16),
        ]),
      ),
      Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.of(context).padding.bottom + 10),
        child: BigButton(
          online ? 'Оплатить ${rub(total)}' : 'Оформить заказ · ${rub(total)}',
          key: const Key('checkout'),
          onTap: checkout,
        ),
      ),
    ]);
  }
}

class _Sum extends StatelessWidget {
  final String a, b;
  final bool bold;
  final Color? color;
  const _Sum(this.a, this.b, {this.bold = false, this.color});
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final st = TextStyle(fontSize: bold ? 18 : 15, fontWeight: bold ? FontWeight.w900 : FontWeight.w500, color: color ?? p.ink);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [Expanded(child: Text(a, style: st.copyWith(color: bold ? p.ink : p.mut))), Text(b, style: st)]),
    );
  }
}

class _CartLine extends StatelessWidget {
  final OrderLine l;
  const _CartLine(this.l);
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final pr = context.store.byId(l.id)!;
    return InkWell(
      onTap: () => openProduct(context, pr),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(children: [
          SizedBox(width: 64, height: 64, child: ProductImage(pr.image, radius: 14)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(pr.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w700, color: p.ink)),
              const SizedBox(height: 2),
              Text(pr.priceText, style: TextStyle(color: p.mut, fontSize: 12)),
              const SizedBox(height: 2),
              Text(rub(l.sum), style: TextStyle(fontWeight: FontWeight.w800, color: p.ink)),
            ]),
          ),
          QtyStepper(pr),
        ]),
      ),
    );
  }
}

/// Онлайн-оплата: в демо всегда «Оплачено успешно», без банка и без интернета.
class PayScreen extends StatefulWidget {
  final int total;
  const PayScreen({super.key, required this.total});
  @override
  State<PayScreen> createState() => _PayScreenState();
}

class _PayScreenState extends State<PayScreen> {
  int stage = 0; // 0 карта, 1 идёт оплата, 2 успешно

  Future<void> pay() async {
    setState(() => stage = 1);
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() => stage = 2);
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Scaffold(
      appBar: AppBar(title: const Text('Оплата картой', style: TextStyle(fontWeight: FontWeight.w800))),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: stage == 2
            ? Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(color: p.accent, shape: BoxShape.circle),
                    child: Icon(Icons.check_rounded, size: 56, color: p.onAccent),
                  ),
                  const SizedBox(height: 18),
                  Text('Оплачено успешно', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: p.ink)),
                  const SizedBox(height: 6),
                  Text(rub(widget.total), style: TextStyle(fontSize: 18, color: p.mut)),
                ]),
              )
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Container(
                  height: 190,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [p.accentDark, p.accent]),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      const Text('Демо-карта', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                      const Spacer(),
                      Icon(Icons.contactless_outlined, color: Colors.white.withValues(alpha: .9)),
                    ]),
                    const Spacer(),
                    const Text('•••• •••• •••• 4242',
                        style: TextStyle(color: Colors.white, fontSize: 22, letterSpacing: 2, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text('СОМОН · 12/29', style: TextStyle(color: Colors.white.withValues(alpha: .85))),
                  ]),
                ),
                const SizedBox(height: 16),
                CardBox(
                  color: p.tint,
                  child: Text('Это демонстрация: деньги не списываются, банк не нужен.',
                      style: TextStyle(color: p.accentDark)),
                ),
                const Spacer(),
                BigButton(
                  stage == 1 ? 'Проводим оплату…' : 'Оплатить ${rub(widget.total)}',
                  key: const Key('payNow'),
                  onTap: stage == 1 ? null : pay,
                ),
                SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
              ]),
      ),
    );
  }
}
