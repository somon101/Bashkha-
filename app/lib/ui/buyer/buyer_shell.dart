import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../kit.dart';
import 'cart_tab.dart';
import 'home_tab.dart';
import 'tabs.dart';

class BuyerShell extends StatefulWidget {
  const BuyerShell({super.key});
  @override
  State<BuyerShell> createState() => _BuyerShellState();
}

class _BuyerShellState extends State<BuyerShell> {
  @override
  void initState() {
    super.initState();
    buyerTab.value = 0;
  }

  void go(int i) => buyerTab.value = i;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: buyerTab,
      builder: (context, tab, _) {
        final pages = [
          HomeTab(onProfile: () => go(4)),
          FavTab(onShop: () => go(0)),
          CartTab(onShop: () => go(0)),
          OrdersTab(onCart: () => go(2)),
          const ProfileTab(),
        ];
        return Scaffold(
          extendBody: true,
          backgroundColor: context.pal.bg,
          body: IndexedStack(index: tab, children: pages),
          bottomNavigationBar: SafeArea(
                top: false,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  if (tab == 0 || tab == 1) CartBar(onOpen: () => go(2)),
                  BottomNav(
                    tab: tab,
                    onTap: go,
                    items: const [
                      (Icons.home_rounded, 'Главная'),
                      (Icons.favorite_rounded, 'Избранное'),
                      (Icons.shopping_cart_rounded, 'Корзина'),
                      (Icons.receipt_long_rounded, 'Заказы'),
                      (Icons.person_rounded, 'Профиль'),
                    ],
                    badge: {2: context.store.cartCount},
                  ),
                ]),
              ),
        );
      },
    );
  }
}

/// Плавающее белое меню снизу; активный пункт в зелёном круге.
class BottomNav extends StatelessWidget {
  final int tab;
  final ValueChanged<int> onTap;
  final List<(IconData, String)> items;
  final Map<int, int> badge;
  const BottomNav({super.key, required this.tab, required this.onTap, required this.items, this.badge = const {}});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(color: p.ink.withValues(alpha: .10), blurRadius: 24, offset: const Offset(0, 8))],
      ),
      child: Row(children: [
        for (final (i, (icon, label)) in items.indexed)
          Expanded(
            child: GestureDetector(
              key: Key('nav$i'),
              behavior: HitTestBehavior.opaque,
              onTap: () => onTap(i),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Stack(clipBehavior: Clip.none, children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(color: i == tab ? p.accent : Colors.transparent, shape: BoxShape.circle),
                    child: Icon(icon, size: 22, color: i == tab ? p.onAccent : p.mut),
                  ),
                  if ((badge[i] ?? 0) > 0)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        constraints: const BoxConstraints(minWidth: 18),
                        decoration: BoxDecoration(color: p.sale, borderRadius: BorderRadius.circular(10)),
                        child: Text('${badge[i]}',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: p.ink, fontSize: 11, fontWeight: FontWeight.w800)),
                      ),
                    ),
                ]),
                const SizedBox(height: 2),
                Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: i == tab ? p.accentDark : p.mut)),
              ]),
            ),
          ),
      ]),
    );
  }
}
