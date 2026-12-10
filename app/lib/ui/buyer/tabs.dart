import 'package:material_ui/material_ui.dart';

import '../../models.dart';
import '../../theme.dart';
import '../kit.dart';
import 'order_screen.dart';
import 'product_tiles.dart';

class FavTab extends StatelessWidget {
  final VoidCallback onShop;
  const FavTab({super.key, required this.onShop});
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final s = context.store;
    final items = [for (final p in s.products) if (s.isFav(p.id)) p];
    return CustomScrollView(slivers: [
      SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 12, 20, 12),
          child: Text('Избранное', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: p.ink)),
        ),
      ),
      if (items.isEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(children: [
              Icon(Icons.favorite_border_rounded, size: 56, color: p.off),
              const SizedBox(height: 12),
              Text('Нажмите на сердечко у товара, и он появится здесь',
                  textAlign: TextAlign.center, style: TextStyle(color: p.mut)),
              const SizedBox(height: 18),
              BigButton('За покупками', onTap: onShop, height: 50),
            ]),
          ),
        )
      else
        ProductGrid(items),
      SliverToBoxAdapter(child: SizedBox(height: MediaQuery.of(context).padding.bottom + 16)),
    ]);
  }
}

class OrdersTab extends StatelessWidget {
  final VoidCallback onCart;
  const OrdersTab({super.key, required this.onCart});
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final s = context.store;
    return ListView(padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 12, 16, MediaQuery.of(context).padding.bottom + 16), children: [
      Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 12),
        child: Text('Мои заказы', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: p.ink)),
      ),
      if (s.myOrders.isEmpty)
        Padding(
          padding: const EdgeInsets.all(32),
          child: Column(children: [
            Icon(Icons.receipt_long_outlined, size: 56, color: p.off),
            const SizedBox(height: 12),
            Text('Заказов пока нет', style: TextStyle(color: p.mut)),
          ]),
        ),
      for (final o in s.myOrders) ...[
        CardBox(
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => OrderScreen(no: o.no))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text('№${o.no} · ${timeText(o.at)}', style: TextStyle(fontWeight: FontWeight.w800, color: p.ink, fontSize: 15)),
              ),
              o.received
                  ? StatusChip('Получен', p.mut)
                  : StatusChip(o.delivery ? 'Ждёт доставки' : 'Ждёт выдачи', p.accent),
            ]),
            const SizedBox(height: 4),
            Text('${o.delivery ? 'Доставка' : 'Самовывоз'} · ${o.paidOnline ? 'оплачен онлайн' : 'оплата при получении'}',
                style: TextStyle(color: p.mut, fontSize: 13)),
            const SizedBox(height: 10),
            SizedBox(
              height: 48,
              child: Row(children: [
                for (final l in o.lines.take(5))
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: SizedBox(width: 48, height: 48, child: ProductImage(s.byId(l.id)?.image ?? '', radius: 12)),
                  ),
                if (o.lines.length > 5)
                  Text('+${o.lines.length - 5}', style: TextStyle(color: p.mut, fontWeight: FontWeight.w700)),
                const Spacer(),
                Text(rub(o.total), style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: p.ink)),
              ]),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: BigButton('QR и код', height: 44, outline: true, icon: Icons.qr_code_2_rounded, onTap: () {
                  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => OrderScreen(no: o.no)));
                }),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: BigButton('Повторить', height: 44, color: p.tint, textColor: p.accentDark, icon: Icons.replay_rounded, onTap: () {
                  final n = context.act.repeat(o);
                  showToast(context, n == 0 ? 'Этих товаров больше нет' : 'Добавлено в корзину: ${goodsWord(n)}');
                  if (n > 0) onCart();
                }),
              ),
            ]),
          ]),
        ),
        const SizedBox(height: 12),
      ],
    ]);
  }
}

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});
  @override
  Widget build(BuildContext context) => ProfileBody(
        title: context.store.userName,
        sub: 'Покупатель',
      );
}

/// Профиль: общий для покупателя и админа.
class ProfileBody extends StatelessWidget {
  final String title, sub;
  const ProfileBody({super.key, required this.title, required this.sub});
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final s = context.store;
    return ListView(padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 20, 16, MediaQuery.of(context).padding.bottom + 16), children: [
      Row(children: [
        CircleAvatar(
          radius: 32,
          backgroundColor: p.tint,
          child: Text(title.isEmpty ? '?' : title.characters.first,
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: p.accentDark)),
        ),
        const SizedBox(width: 14),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: p.ink)),
          Text(sub, style: TextStyle(color: p.mut)),
        ]),
      ]),
      const SizedBox(height: 20),
      CardBox(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Как это работает', style: TextStyle(fontWeight: FontWeight.w800, color: p.ink, fontSize: 16)),
          const SizedBox(height: 6),
          Text(
            'Приложение работает без интернета. Заказ покупателя превращается в QR-код с подписью. '
            'Админ сканирует его на своём телефоне: подпись проверяется, код выдачи совпадает на обоих телефонах.',
            style: TextStyle(color: p.mut, height: 1.4),
          ),
        ]),
      ),
      const SizedBox(height: 12),
      CardBox(
        onTap: () async {
          if (await confirm(context, 'Сбросить демо?', 'Каталог, заказы и корзина вернутся к начальному виду.', ok: 'Сбросить')) {
            if (context.mounted) {
              context.act.resetDemo();
              showToast(context, 'Демо сброшено');
            }
          }
        },
        child: Row(children: [
          Icon(Icons.restart_alt_rounded, color: p.ink),
          const SizedBox(width: 12),
          Expanded(child: Text('Сбросить демо-данные', style: TextStyle(fontWeight: FontWeight.w700, color: p.ink))),
          Icon(Icons.chevron_right_rounded, color: p.mut),
        ]),
      ),
      const SizedBox(height: 12),
      BigButton('Выйти', key: const Key('logout'), outline: true, icon: Icons.logout_rounded, onTap: s.logout),
    ]);
  }
}
