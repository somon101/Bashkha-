import 'package:material_ui/material_ui.dart';

import '../../models.dart';
import '../../theme.dart';
import '../kit.dart';
import 'product_tiles.dart';

class ProductScreen extends StatelessWidget {
  final String id;
  const ProductScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final s = context.store;
    final pr = s.byId(id);
    if (pr == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('Товар удалён')));
    }
    final q = s.qty(pr.id);
    final cat = s.products.where((x) => x.cat == pr.cat && x.id != pr.id).take(6).toList();
    final top = MediaQuery.of(context).padding.top;
    return Scaffold(
      body: Column(children: [
        Expanded(
          child: ListView(padding: EdgeInsets.zero, children: [
            Stack(children: [
              AspectRatio(aspectRatio: 1, child: ProductImage(pr.image, radius: 0)),
              Positioned(
                top: top + 8,
                left: 12,
                child: RoundIcon(Icons.arrow_back_rounded, onTap: () => Navigator.of(context).pop()),
              ),
              Positioned(
                top: top + 8,
                right: 12,
                child: RoundIcon(
                  s.isFav(pr.id) ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: s.isFav(pr.id) ? p.bad : p.ink,
                  onTap: () => context.act.toggleFav(pr.id),
                ),
              ),
              if (pr.onSale)
                Positioned(left: 16, bottom: 16, child: Badge2('−${pr.salePercent}%', bg: p.sale, fg: p.ink)),
            ]),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (pr.hit) ...[Badge2('Хит продаж', bg: p.tint, fg: p.accentDark), const SizedBox(height: 10)],
                Text(pr.name, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: p.ink, height: 1.15)),
                const SizedBox(height: 4),
                Text(pr.byKg ? 'Весовой товар · шаг 100 г' : pr.size, style: TextStyle(color: p.mut, fontSize: 15)),
                const SizedBox(height: 14),
                PriceLine(pr, size: 24),
                if (pr.desc.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(pr.desc, style: TextStyle(color: p.ink, fontSize: 15, height: 1.4)),
                ],
                const SizedBox(height: 10),
                Text(pr.stock > 0 ? 'В наличии: ${pr.qtyText(pr.stock)}' : 'Нет в наличии',
                    style: TextStyle(color: pr.stock > 0 ? p.accentDark : p.bad, fontWeight: FontWeight.w600)),
              ]),
            ),
            if (cat.isNotEmpty) ...[
              const SectionTitle('Похожие товары'),
              SizedBox(
                height: 290,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: cat.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (c, i) => SizedBox(width: 170, child: ProductTile(cat[i])),
                ),
              ),
            ],
            const SizedBox(height: 24),
          ]),
        ),
        Container(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + MediaQuery.of(context).padding.bottom),
          decoration: BoxDecoration(color: p.card, boxShadow: [BoxShadow(color: p.ink.withValues(alpha: .06), blurRadius: 16)]),
          child: q > 0
              ? Row(children: [
                  QtyStepper(pr, big: true),
                  const SizedBox(width: 12),
                  Expanded(
                    child: BigButton('Итого ${rub(pr.price * q)}', height: 52, outline: true, onTap: () => Navigator.of(context).pop()),
                  ),
                ])
              : BigButton('В корзину · ${pr.priceText}',
                  key: const Key('toCart'), height: 52, onTap: pr.stock > 0 ? () => context.act.add(pr) : null),
        ),
      ]),
    );
  }
}
