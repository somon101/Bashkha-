import 'package:material_ui/material_ui.dart';

import '../../data/catalog.dart';
import '../../models.dart';
import '../../theme.dart';
import '../kit.dart';
import 'product_edit.dart';

class AdminProducts extends StatefulWidget {
  const AdminProducts({super.key});
  @override
  State<AdminProducts> createState() => _AdminProductsState();
}

class _AdminProductsState extends State<AdminProducts> {
  final q = TextEditingController();
  String cat = '';

  @override
  void dispose() {
    q.dispose();
    super.dispose();
  }

  void edit(Product? p) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ProductEditScreen(id: p?.id)));

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final s = context.store;
    final items = [for (final x in s.search(q.text)) if (cat.isEmpty || x.cat == cat) x];
    return ListView(padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 12, 16, MediaQuery.of(context).padding.bottom + 16), children: [
      Row(children: [
        Expanded(child: Text('Товары', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: p.ink))),
        AddPill('Товар', key: const Key('addProduct'), onTap: () => edit(null)),
      ]),
      const SizedBox(height: 12),
      TextField(
        controller: q,
        onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(hintText: 'Поиск по названию', prefixIcon: Icon(Icons.search_rounded)),
      ),
      const SizedBox(height: 10),
      SizedBox(
        height: 40,
        child: ListView(scrollDirection: Axis.horizontal, children: [
          for (final (id, name) in [('', 'Все'), for (final c in demoCategories) (c.id, c.name)])
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(name),
                selected: cat == id,
                showCheckmark: false,
                selectedColor: p.accent,
                backgroundColor: p.card,
                side: BorderSide.none,
                labelStyle: TextStyle(color: cat == id ? p.onAccent : p.ink, fontWeight: FontWeight.w600),
                onSelected: (_) => setState(() => cat = id),
              ),
            ),
        ]),
      ),
      const SizedBox(height: 10),
      Text('Всего: ${items.length}', style: TextStyle(color: p.mut, fontSize: 13)),
      const SizedBox(height: 8),
      for (final x in items) ...[
        CardBox(
          padding: const EdgeInsets.fromLTRB(10, 10, 0, 10),
          onTap: () => edit(x),
          child: Row(children: [
            SizedBox(width: 60, height: 60, child: ProductImage(x.image, radius: 14)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(
                    child: Text(x.name,
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w700, color: p.ink)),
                  ),
                  if (x.hit) ...[const SizedBox(width: 6), Badge2('Хит', bg: p.tint, fg: p.accentDark)],
                ]),
                const SizedBox(height: 2),
                Text('${x.priceText}${x.onSale ? ' · −${x.salePercent}%' : ''}',
                    style: TextStyle(color: x.onSale ? p.bad : p.ink, fontWeight: FontWeight.w600, fontSize: 13)),
                Text('Остаток: ${x.qtyText(x.stock)}', style: TextStyle(color: x.stock > 0 ? p.mut : p.bad, fontSize: 12)),
              ]),
            ),
            PopupMenuButton<String>(
              tooltip: '',
              icon: Icon(Icons.more_vert_rounded, color: p.mut),
              color: p.card,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              onSelected: (v) async {
                final st = context.act;
                if (v == 'edit') edit(x);
                if (v == 'hit') {
                  st.toggleHit(x.id);
                  showToast(context, x.hit ? 'Убрано из хитов' : 'Теперь это хит');
                }
                if (v == 'del' && await confirm(context, 'Удалить товар?', '«${x.name}» исчезнет из каталога.', ok: 'Удалить', danger: true)) {
                  st.deleteProduct(x.id);
                  if (context.mounted) showToast(context, 'Товар удалён');
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'edit', child: Text('Изменить')),
                PopupMenuItem(value: 'hit', child: Text(x.hit ? 'Убрать из хитов' : 'Сделать хитом')),
                PopupMenuItem(value: 'del', child: Text('Удалить', style: TextStyle(color: p.bad))),
              ],
            ),
          ]),
        ),
        const SizedBox(height: 10),
      ],
    ]);
  }
}
