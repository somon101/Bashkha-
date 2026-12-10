import 'package:material_ui/material_ui.dart';

import '../../models.dart';
import '../../theme.dart';
import '../kit.dart';
import 'product_screen.dart';

void openProduct(BuildContext context, Product p) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ProductScreen(id: p.id)));

class PriceLine extends StatelessWidget {
  final Product product;
  final double size;
  const PriceLine(this.product, {super.key, this.size = 16});
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Wrap(crossAxisAlignment: WrapCrossAlignment.end, spacing: 6, children: [
      Text(product.priceText, style: TextStyle(fontSize: size, fontWeight: FontWeight.w800, color: product.onSale ? p.bad : p.ink)),
      if (product.onSale)
        Text(rub(product.oldPrice!),
            style: TextStyle(fontSize: size * .75, color: p.mut, decoration: TextDecoration.lineThrough)),
    ]);
  }
}

/// Плитка товара для сетки и ряда хитов.
class ProductTile extends StatelessWidget {
  final Product product;
  const ProductTile(this.product, {super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final s = context.store;
    final pr = product;
    final inCart = s.qty(pr.id) > 0;
    return CardBox(
      padding: const EdgeInsets.all(10),
      onTap: () => openProduct(context, pr),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        AspectRatio(
          aspectRatio: 1.2,
          child: Stack(fit: StackFit.expand, children: [
            ProductImage(pr.image, radius: 16),
            Positioned(
              left: 6,
              top: 6,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (pr.onSale) Badge2('−${pr.salePercent}%', bg: p.sale, fg: p.ink),
                if (pr.hit) ...[
                  if (pr.onSale) const SizedBox(height: 4),
                  Badge2('Хит', bg: p.accent, fg: p.onAccent),
                ],
              ]),
            ),
            Positioned(
              right: 4,
              top: 4,
              child: RoundIcon(
                s.isFav(pr.id) ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                size: 32,
                color: s.isFav(pr.id) ? p.bad : p.mut,
                bg: p.card.withValues(alpha: .9),
                onTap: () => context.act.toggleFav(pr.id),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ClipRect(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Flexible(
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Flexible(
                    child: Text(pr.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontWeight: FontWeight.w700, color: p.ink, height: 1.2)),
                  ),
                  Text(pr.byKg ? 'цена за 1 кг' : pr.size,
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.mut, fontSize: 12)),
                ]),
              ),
              PriceLine(pr, size: 15),
            ]),
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 36,
          child: inCart
              ? Center(child: QtyStepper(pr))
              : Material(
                  color: p.tint,
                  borderRadius: BorderRadius.circular(36),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(36),
                    onTap: () => context.act.add(pr),
                    child: Center(
                      child: Text('+ В корзину', style: TextStyle(color: p.accentDark, fontWeight: FontWeight.w800, fontSize: 13)),
                    ),
                  ),
                ),
        ),
      ]),
    );
  }
}

class ProductGrid extends StatelessWidget {
  final List<Product> items;
  const ProductGrid(this.items, {super.key});
  @override
  Widget build(BuildContext context) => SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: 290,
          ),
          delegate: SliverChildBuilderDelegate((c, i) => ProductTile(items[i]), childCount: items.length),
        ),
      );
}
