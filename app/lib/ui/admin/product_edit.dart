import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../../data/catalog.dart';
import '../../models.dart';
import '../../theme.dart';
import '../buyer/product_tiles.dart' show ProductTile;
import '../kit.dart';

class ProductEditScreen extends StatefulWidget {
  final String? id;
  const ProductEditScreen({super.key, this.id});
  @override
  State<ProductEditScreen> createState() => _ProductEditScreenState();
}

class _ProductEditScreenState extends State<ProductEditScreen> {
  late final Product base;
  late final bool isNew;
  final name = TextEditingController(), size = TextEditingController(), price = TextEditingController();
  final old = TextEditingController(), desc = TextEditingController();
  late String cat, image;
  late bool byKg, hit;
  late double stock;
  bool init = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (init) return;
    init = true;
    final s = context.act;
    final found = widget.id == null ? null : s.byId(widget.id!);
    isNew = found == null;
    base = found ?? Product(id: s.newProductId(), cat: demoCategories.first.id, name: '', price: 0, stock: 20);
    name.text = base.name;
    size.text = base.size;
    price.text = base.price == 0 ? '' : '${base.price}';
    old.text = base.oldPrice == null ? '' : '${base.oldPrice}';
    desc.text = base.desc;
    cat = base.cat;
    image = base.image;
    byKg = base.byKg;
    hit = base.hit;
    stock = base.stock;
  }

  @override
  void dispose() {
    for (final c in [name, size, price, old, desc]) {
      c.dispose();
    }
    super.dispose();
  }

  Product get draft {
    final pr = int.tryParse(price.text.replaceAll(' ', '')) ?? 0;
    final op = int.tryParse(old.text.replaceAll(' ', ''));
    return Product(
      id: base.id,
      cat: cat,
      name: name.text.trim(),
      size: byKg ? '' : size.text.trim(),
      image: image,
      desc: desc.text.trim(),
      byKg: byKg,
      hit: hit,
      price: pr,
      oldPrice: op != null && op > pr ? op : null,
      stock: stock,
    );
  }

  Future<void> pick(ImageSource src) async {
    try {
      final f = await ImagePicker().pickImage(source: src, maxWidth: 900, imageQuality: 82);
      if (f == null) return;
      final dir = await getApplicationDocumentsDirectory();
      final path = '${dir.path}/product_${base.id}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await File(f.path).copy(path);
      if (mounted) setState(() => image = path);
    } catch (_) {
      if (mounted) showToast(context, src == ImageSource.camera ? 'Камера недоступна. Откройте один раз «Сканировать» и разрешите камеру' : 'Не удалось взять фото', bad: true);
    }
  }

  void save() {
    final d = draft;
    if (d.name.isEmpty) return showToast(context, 'Введите название', bad: true);
    if (d.price <= 0) return showToast(context, 'Введите цену', bad: true);
    context.act.saveProduct(d);
    Navigator.of(context).pop();
    showToast(context, isNew ? 'Товар добавлен' : 'Сохранено');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final d = draft;
    InputDecoration dec(String hint, {String? suffix}) => InputDecoration(hintText: hint, suffixText: suffix, fillColor: p.card2);
    Widget label(String t) => Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 6, left: 4),
          child: Text(t, style: TextStyle(color: p.mut, fontWeight: FontWeight.w600, fontSize: 13)),
        );
    return Scaffold(
      appBar: AppBar(title: Text(isNew ? 'Новый товар' : 'Изменить товар', style: const TextStyle(fontWeight: FontWeight.w800))),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
        CardBox(
          child: Row(children: [
            SizedBox(width: 96, height: 96, child: ProductImage(image, radius: 18)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                BigButton('Камера', height: 42, icon: Icons.photo_camera_outlined, color: p.tint, textColor: p.accentDark,
                    onTap: () => pick(ImageSource.camera)),
                const SizedBox(height: 8),
                BigButton('Галерея', height: 42, icon: Icons.photo_library_outlined, outline: true,
                    onTap: () => pick(ImageSource.gallery)),
              ]),
            ),
          ]),
        ),
        label('Название'),
        TextField(
          key: const Key('pName'),
          controller: name,
          onChanged: (_) => setState(() {}),
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: p.ink),
          decoration: dec('Например, Молоко 3,2%'),
        ),
        label('Цена'),
        CardBox(
          child: Column(children: [
            Seg<bool>(
              items: const [(false, 'за штуку'), (true, 'за кг')],
              value: byKg,
              onChanged: (v) => setState(() => byKg = v),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: TextField(
                  key: const Key('pPrice'),
                  controller: price,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: dec('Цена', suffix: '₽'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: old,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: dec('Старая цена', suffix: '₽'),
                ),
              ),
            ]),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(d.onSale ? 'Скидка −${d.salePercent}%' : 'Старая цена выше новой — будет скидка',
                  style: TextStyle(color: d.onSale ? p.accentDark : p.mut, fontSize: 12)),
            ),
            if (!byKg) ...[
              const SizedBox(height: 10),
              TextField(controller: size, onChanged: (_) => setState(() {}), decoration: dec('Объём или вес: 1 л, 400 г')),
            ],
          ]),
        ),
        label('Категория'),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final c in demoCategories)
            ChoiceChip(
              label: Text(c.name),
              selected: cat == c.id,
              showCheckmark: false,
              selectedColor: p.accent,
              backgroundColor: p.card,
              side: BorderSide.none,
              labelStyle: TextStyle(color: cat == c.id ? p.onAccent : p.ink, fontWeight: FontWeight.w600),
              onSelected: (_) => setState(() => cat = c.id),
            ),
        ]),
        label('Остаток на складе'),
        CardBox(
          child: Row(children: [
            Expanded(child: Text(d.qtyText(stock), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: p.ink))),
            RoundIcon(Icons.remove_rounded, bg: p.card2, onTap: () => setState(() => stock = (stock - (byKg ? 1 : 5)).clamp(0, 9999))),
            const SizedBox(width: 8),
            RoundIcon(Icons.add_rounded, bg: p.card2, onTap: () => setState(() => stock += byKg ? 1 : 5)),
          ]),
        ),
        const SizedBox(height: 12),
        CardBox(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: hit,
            activeThumbColor: p.accent,
            onChanged: (v) => setState(() => hit = v),
            title: Text('Хит продаж', style: TextStyle(fontWeight: FontWeight.w700, color: p.ink)),
            subtitle: Text('Показывать вверху главной', style: TextStyle(color: p.mut, fontSize: 12)),
          ),
        ),
        label('Описание'),
        TextField(controller: desc, maxLines: 3, decoration: dec('Пара слов о товаре')),
        label('Покупатель увидит так'),
        if (d.name.isNotEmpty && d.price > 0)
          Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(width: 180, height: 290, child: IgnorePointer(child: ProductTile(d))),
          )
        else
          Text('Введите название и цену', style: TextStyle(color: p.mut)),
        const SizedBox(height: 20),
        BigButton('Сохранить', key: const Key('pSave'), onTap: save),
      ]),
    );
  }
}
