import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../store.dart';
import '../theme.dart';

/// Доступ к Store из любого экрана.
class StoreScope extends InheritedNotifier<Store> {
  const StoreScope({super.key, required Store store, required super.child}) : super(notifier: store);
}

extension StoreContext on BuildContext {
  /// С подпиской: экран перерисуется при изменении.
  Store get store => dependOnInheritedWidgetOfExactType<StoreScope>()!.notifier!;

  /// Без подписки: для кнопок.
  Store get act => getInheritedWidgetOfExactType<StoreScope>()!.notifier!;
}

// ---------- фото товара ----------
class ProductImage extends StatelessWidget {
  final String image;
  final double radius;
  final BoxFit fit;
  const ProductImage(this.image, {super.key, this.radius = 16, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    Widget empty() => Container(
          color: p.card2,
          alignment: Alignment.center,
          child: Icon(Icons.shopping_basket_outlined, color: p.off, size: 32),
        );
    Widget img;
    if (image.isEmpty) {
      img = empty();
    } else if (image.startsWith('/')) {
      img = Image.file(File(image), fit: fit, errorBuilder: (_, _, _) => empty());
    } else {
      img = Image.asset('assets/products/$image.jpg', fit: fit, errorBuilder: (_, _, _) => empty());
    }
    return ClipRRect(borderRadius: BorderRadius.circular(radius), child: img);
  }
}

// ---------- кнопки ----------
class BigButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final Color? color, textColor;
  final bool outline;
  final IconData? icon;
  final double height;
  const BigButton(this.label, {super.key, this.onTap, this.color, this.textColor, this.outline = false, this.icon, this.height = 56});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final bg = outline ? p.card : (color ?? p.accent);
    final fg = textColor ?? (outline ? p.ink : p.onAccent);
    return Opacity(
      opacity: onTap == null ? .45 : 1,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Container(
            height: height,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: outline ? BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: p.line)) : null,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (icon != null) ...[Icon(icon, color: fg, size: 20), const SizedBox(width: 8)],
              Flexible(
                child: Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: fg, fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Маленькая кнопка «+ слово» справа сверху.
class AddPill extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const AddPill(this.label, {super.key, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Material(
      color: p.accent,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text('+ $label', style: TextStyle(color: p.onAccent, fontWeight: FontWeight.w700, fontSize: 14)),
        ),
      ),
    );
  }
}

class RoundIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final Color? color, bg;
  final double size;
  const RoundIcon(this.icon, {super.key, this.onTap, this.color, this.bg, this.size = 44});
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Material(
      color: bg ?? p.card,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(width: size, height: size, child: Icon(icon, color: color ?? p.ink, size: size * .5)),
      ),
    );
  }
}

// ---------- выбор из 2–3 вариантов ----------
class Seg<T> extends StatelessWidget {
  final List<(T, String)> items;
  final T value;
  final ValueChanged<T> onChanged;
  final Color? bg;
  const Seg({super.key, required this.items, required this.value, required this.onChanged, this.bg});
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: bg ?? p.card2, borderRadius: BorderRadius.circular(16)),
      child: Row(children: [
        for (final (v, label) in items)
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(v),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  color: v == value ? p.card : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: v == value ? [BoxShadow(color: p.ink.withValues(alpha: .06), blurRadius: 8, offset: const Offset(0, 2))] : null,
                ),
                alignment: Alignment.center,
                child: Text(label,
                    style: TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 14, color: v == value ? p.ink : p.mut)),
              ),
            ),
          ),
      ]),
    );
  }
}

// ---------- количество ----------
class QtyStepper extends StatelessWidget {
  final Product product;
  final bool big;
  const QtyStepper(this.product, {super.key, this.big = false});
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final s = context.store;
    final q = s.qty(product.id);
    final h = big ? 52.0 : 36.0;
    Widget btn(IconData i, VoidCallback f) => InkWell(
          onTap: f,
          borderRadius: BorderRadius.circular(h),
          child: SizedBox(width: h, height: h, child: Icon(i, size: big ? 22 : 18, color: p.onAccent)),
        );
    return Container(
      height: h,
      decoration: BoxDecoration(color: p.accent, borderRadius: BorderRadius.circular(h)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        btn(Icons.remove_rounded, () => s.dec(product)),
        ConstrainedBox(
          constraints: BoxConstraints(minWidth: big ? 64 : 40),
          child: Text(product.qtyText(q),
              textAlign: TextAlign.center,
              style: TextStyle(color: p.onAccent, fontWeight: FontWeight.w800, fontSize: big ? 16 : 13)),
        ),
        btn(Icons.add_rounded, () => s.add(product, product.byKg ? 0.1 : 1)),
      ]),
    );
  }
}

// ---------- метки ----------
class Badge2 extends StatelessWidget {
  final String text;
  final Color bg, fg;
  const Badge2(this.text, {super.key, required this.bg, required this.fg});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
        child: Text(text, style: TextStyle(color: fg, fontWeight: FontWeight.w800, fontSize: 11)),
      );
}

class StatusChip extends StatelessWidget {
  final String text;
  final Color color;
  const StatusChip(this.text, this.color, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(20)),
        child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
      );
}

Color shopStatusColor(Pal p, ShopStatus s) => switch (s) {
      ShopStatus.accepted => p.info,
      ShopStatus.picking => p.run,
      ShopStatus.ready => p.accent,
      ShopStatus.onWay => p.plan,
      ShopStatus.given => p.mut,
    };

// ---------- карточка-обёртка ----------
class CardBox extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? color;
  const CardBox({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.onTap, this.color});
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Material(
      color: color ?? p.card,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const SectionTitle(this.text, {super.key, this.trailing});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
        child: Row(children: [
          Expanded(
              child: Text(text, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: context.pal.ink))),
          ?trailing,
        ]),
      );
}

// ---------- всплывающие сообщения ----------
OverlayEntry? _toast;
Timer? _toastTimer;

void showToast(BuildContext context, String text, {bool bad = false}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  final p = context.pal;
  _toastTimer?.cancel();
  _toast?.remove();
  final entry = OverlayEntry(
    builder: (c) => Positioned(
      left: 24,
      right: 24,
      bottom: MediaQuery.of(c).padding.bottom + 110,
      child: IgnorePointer(
        child: Material(
          color: Colors.transparent,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                color: bad ? p.bad : p.ink,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: p.ink.withValues(alpha: .2), blurRadius: 16, offset: const Offset(0, 6))],
              ),
              child: Text(text,
                  textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            ),
          ),
        ),
      ),
    ),
  );
  _toast = entry;
  overlay.insert(entry);
  _toastTimer = Timer(const Duration(milliseconds: 2200), () {
    if (_toast == entry) {
      entry.remove();
      _toast = null;
    }
  });
}

/// Плавающее окно с крестиком.
Future<T?> showFloat<T>(BuildContext context, {required String title, required Widget Function(BuildContext) body}) {
  final p = context.pal;
  return showDialog<T>(
    context: context,
    builder: (c) => Dialog(
      backgroundColor: p.card,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 10, 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: p.ink))),
            IconButton(
                onPressed: () => Navigator.of(c).pop(),
                icon: Icon(Icons.close_rounded, color: p.mut),
                tooltip: 'Закрыть'),
          ]),
          const SizedBox(height: 6),
          Padding(padding: const EdgeInsets.only(right: 10), child: body(c)),
        ]),
      ),
    ),
  );
}

Future<bool> confirm(BuildContext context, String title, String text, {String ok = 'Да', bool danger = false}) async {
  final p = context.pal;
  final r = await showFloat<bool>(
    context,
    title: title,
    body: (c) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(text, style: TextStyle(color: p.mut, fontSize: 15)),
      const SizedBox(height: 18),
      BigButton(ok, color: danger ? p.bad : p.accent, onTap: () => Navigator.of(c).pop(true), height: 50),
      const SizedBox(height: 8),
      BigButton('Отмена', outline: true, onTap: () => Navigator.of(c).pop(false), height: 50),
    ]),
  );
  return r ?? false;
}

String timeText(DateTime t) {
  String two(int v) => v.toString().padLeft(2, '0');
  final now = DateTime.now();
  final day = t.year == now.year && t.month == now.month && t.day == now.day ? 'Сегодня' : '${two(t.day)}.${two(t.month)}';
  return '$day, ${two(t.hour)}:${two(t.minute)}';
}

String ordersWord(int n) => _plural(n, 'заказ', 'заказа', 'заказов');

String _plural(int n, String one, String few, String many) {
  final a = n % 100, b = n % 10;
  if (a >= 11 && a <= 14) return '$n $many';
  if (b == 1) return '$n $one';
  if (b >= 2 && b <= 4) return '$n $few';
  return '$n $many';
}

String goodsWord(int n) {
  final a = n % 100, b = n % 10;
  if (a >= 11 && a <= 14) return '$n товаров';
  if (b == 1) return '$n товар';
  if (b >= 2 && b <= 4) return '$n товара';
  return '$n товаров';
}
