import 'package:material_ui/material_ui.dart';

import '../../data/catalog.dart';
import '../../models.dart';
import '../../store.dart';
import '../../theme.dart';
import '../kit.dart';
import 'product_tiles.dart';

class HomeTab extends StatefulWidget {
  final VoidCallback onProfile;
  const HomeTab({super.key, required this.onProfile});
  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final q = TextEditingController();

  @override
  void dispose() {
    q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final s = context.store;
    final searching = q.text.trim().isNotEmpty;
    final found = s.search(q.text);
    return CustomScrollView(slivers: [
      SliverToBoxAdapter(
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('ДОСТАВКА ЗА 30–60 МИН',
                      style: TextStyle(color: p.accent, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: .6)),
                  const SizedBox(height: 2),
                  Row(children: [
                    Flexible(
                      child: Text(s.address.split(',').take(2).join(','),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: p.ink)),
                    ),
                    Icon(Icons.keyboard_arrow_down_rounded, color: p.ink),
                  ]),
                ]),
              ),
              GestureDetector(
                onTap: widget.onProfile,
                child: CircleAvatar(
                  radius: 22,
                  backgroundColor: p.tint,
                  child: Text(s.userName.isEmpty ? 'С' : s.userName.characters.first,
                      style: TextStyle(color: p.accentDark, fontWeight: FontWeight.w900, fontSize: 18)),
                ),
              ),
            ]),
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          child: TextField(
            key: const Key('search'),
            controller: q,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Найти продукты',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: searching
                  ? IconButton(
                      onPressed: () => setState(q.clear),
                      icon: const Icon(Icons.close_rounded),
                    )
                  : null,
            ),
          ),
        ),
      ),
      if (searching) ...[
        SliverToBoxAdapter(child: SectionTitle(found.isEmpty ? 'Ничего не нашлось' : 'Найдено: ${found.length}')),
        ProductGrid(found),
      ] else ...[
        SliverToBoxAdapter(child: _Banner(onTap: () => openCategory(context, demoCategories.first))),
        const SliverToBoxAdapter(child: SectionTitle('Категории')),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 112,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: demoCategories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (c, i) => _CatTile(demoCategories[i]),
            ),
          ),
        ),
        if (s.hits.isNotEmpty) ...[
          const SliverToBoxAdapter(child: SectionTitle('Хиты и акции')),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 290,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: s.hits.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (c, i) => SizedBox(width: 170, child: ProductTile(s.hits[i])),
              ),
            ),
          ),
        ],
        const SliverToBoxAdapter(child: SectionTitle('Все товары')),
        ProductGrid(s.products),
      ],
      SliverToBoxAdapter(child: SizedBox(height: MediaQuery.of(context).padding.bottom + 16)),
    ]);
  }
}

class _Banner extends StatelessWidget {
  final VoidCallback onTap;
  const _Banner({required this.onTap});
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 150,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(color: p.accentDark, borderRadius: BorderRadius.circular(24)),
          child: Stack(children: [
            Positioned(
              right: -20,
              top: 0,
              bottom: 0,
              width: 190,
              child: ShaderMask(
                shaderCallback: (r) => const LinearGradient(colors: [Colors.transparent, Colors.black], stops: [0, .35]).createShader(r),
                blendMode: BlendMode.dstIn,
                child: Image.asset('assets/products/banner.jpg', fit: BoxFit.cover, errorBuilder: (_, _, _) => const SizedBox()),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('−20% на овощи\nи фрукты',
                    style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, height: 1.15)),
                const SizedBox(height: 4),
                Text('Только до воскресенья', style: TextStyle(color: Colors.white.withValues(alpha: .8), fontSize: 13)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(color: p.sale, borderRadius: BorderRadius.circular(20)),
                  child: Text('Смотреть', style: TextStyle(color: p.ink, fontWeight: FontWeight.w800, fontSize: 13)),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _CatTile extends StatelessWidget {
  final Category c;
  const _CatTile(this.c);
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return GestureDetector(
      onTap: () => openCategory(context, c),
      child: SizedBox(
        width: 84,
        child: Column(children: [
          Container(
            width: 76,
            height: 76,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(22)),
            child: ProductImage(c.image, radius: 16),
          ),
          const SizedBox(height: 6),
          Text(c.name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: p.ink, height: 1.1)),
        ]),
      ),
    );
  }
}

/// Какая вкладка покупателя открыта (чтобы полоса корзины могла открыть «Корзину» с любого экрана).
final buyerTab = ValueNotifier<int>(0);

void openCategory(BuildContext context, Category c) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => CategoryScreen(cat: c)));

class CategoryScreen extends StatelessWidget {
  final Category cat;
  const CategoryScreen({super.key, required this.cat});
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    final items = s.inCat(cat.id);
    return Scaffold(
      appBar: AppBar(title: Text(cat.name, style: const TextStyle(fontWeight: FontWeight.w800))),
      body: Stack(children: [
        CustomScrollView(slivers: [
          const SliverToBoxAdapter(child: SizedBox(height: 8)),
          if (items.isEmpty)
            const SliverToBoxAdapter(child: Padding(padding: EdgeInsets.all(40), child: Center(child: Text('Пока нет товаров')))),
          ProductGrid(items),
          const SliverToBoxAdapter(child: SizedBox(height: 110)),
        ]),
        const Positioned(left: 0, right: 0, bottom: 0, child: CartBar(standalone: true)),
      ]),
    );
  }
}

/// Зелёная полоса корзины над нижним меню.
class CartBar extends StatelessWidget {
  final bool standalone;
  final VoidCallback? onOpen;
  const CartBar({super.key, this.standalone = false, this.onOpen});
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final s = context.store;
    if (s.cartCount == 0) return const SizedBox.shrink();
    return SafeArea(
      top: false,
      bottom: standalone,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: Material(
          color: p.accent,
          borderRadius: BorderRadius.circular(20),
          elevation: 6,
          shadowColor: p.accent.withValues(alpha: .4),
          child: InkWell(
            key: const Key('cartBar'),
            borderRadius: BorderRadius.circular(20),
            onTap: onOpen ??
                () {
                  buyerTab.value = 2;
                  Navigator.of(context).popUntil((r) => r.isFirst);
                },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${goodsWord(s.cartCount)} · ${rub(s.cartSum)}',
                        style: TextStyle(color: p.onAccent, fontWeight: FontWeight.w800, fontSize: 15)),
                    Text(
                      s.cartSaving > 0
                          ? 'Экономия ${rub(s.cartSaving)}'
                          : s.cartSum >= freeDeliveryFrom
                              ? 'Доставка бесплатно'
                              : 'До бесплатной доставки ${rub(freeDeliveryFrom - s.cartSum)}',
                      style: TextStyle(color: p.onAccent.withValues(alpha: .85), fontSize: 12),
                    ),
                  ]),
                ),
                Text('Корзина', style: TextStyle(color: p.onAccent, fontWeight: FontWeight.w800, fontSize: 15)),
                Icon(Icons.chevron_right_rounded, color: p.onAccent),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
