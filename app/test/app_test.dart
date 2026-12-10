import 'package:bashkha/main.dart';
import 'package:bashkha/models.dart';
import 'package:bashkha/store.dart';
import 'package:bashkha/ui/admin/scan_screen.dart';
import 'package:bashkha/ui/kit.dart';
import 'package:bashkha/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> tall(WidgetTester t) async {
  t.view.physicalSize = const Size(1080, 2340);
  t.view.devicePixelRatio = 2.75;
  addTearDown(t.view.reset);
}

void main() {
  testWidgets('вход: ошибка при неверном пароле, затем покупатель', (t) async {
    await tall(t);
    final s = Store.memory();
    await t.pumpWidget(BashkhaApp(store: s));
    expect(find.text('Башха'), findsOneWidget);
    await t.enterText(find.byKey(const Key('login')), 'Сомон');
    await t.enterText(find.byKey(const Key('pass')), '000');
    await t.tap(find.byKey(const Key('enter')));
    await t.pump();
    expect(find.text('Неверный логин или пароль'), findsOneWidget);

    await t.tap(find.text('Подставить'));
    await t.pump();
    await t.tap(find.byKey(const Key('enter')));
    await t.pumpAndSettle();
    expect(s.role, Role.buyer);
    expect(find.text('Хиты и акции'), findsOneWidget);
    expect(find.text('ДОСТАВКА ЗА 30–60 МИН'), findsOneWidget);
  });

  testWidgets('покупатель: в корзину, самовывоз, оплата при получении, QR', (t) async {
    await tall(t);
    final s = Store.memory()..login(Role.buyer, 'Сомон', '123456');
    s.add(s.byId('milk')!);
    await t.pumpWidget(BashkhaApp(store: s));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('cartBar')), findsOneWidget);
    await t.tap(find.byKey(const Key('cartBar')));
    await t.pumpAndSettle();
    expect(find.text('Корзина'), findsWidgets);
    await t.tap(find.text('Самовывоз'));
    await t.pump();
    await t.scrollUntilVisible(find.text('При получении'), 200, scrollable: find.byType(Scrollable).first);
    await t.tap(find.text('При получении'));
    await t.pump();
    await t.tap(find.byKey(const Key('checkout')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('orderQr')), findsOneWidget);
    final code = s.myOrders.first.code;
    expect(find.text(code), findsOneWidget);
    await t.scrollUntilVisible(find.byKey(const Key('gotIt')), 200, scrollable: find.byType(Scrollable).first);
    await t.tap(find.byKey(const Key('gotIt')));
    await t.pump();
    expect(s.myOrders.first.received, true);
    await t.pump(const Duration(seconds: 3));
  });

  testWidgets('онлайн-оплата: «Оплачено успешно»', (t) async {
    await tall(t);
    final s = Store.memory()..login(Role.buyer, 'Сомон', '123456');
    s.add(s.byId('cheese')!);
    await t.pumpWidget(BashkhaApp(store: s));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('nav2')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('checkout')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('payNow')));
    await t.pump(const Duration(milliseconds: 1300));
    expect(find.text('Оплачено успешно'), findsOneWidget);
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    expect(s.myOrders.first.paidOnline, true);
    expect(find.byKey(const Key('orderQr')), findsOneWidget);
  });

  testWidgets('админ: подделка отклонена, демо-заказ выдан', (t) async {
    await tall(t);
    final s = Store.memory()..login(Role.admin, 'admin', 'admin');
    await t.pumpWidget(StoreScope(
      store: s,
      child: MaterialApp(theme: themeFor(Pal.light), home: const ScanScreen(camera: false)),
    ));
    await t.tap(find.byKey(const Key('fakeQr')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('badQr')), findsOneWidget);
    await t.tap(find.text('Понятно'));
    await t.pumpAndSettle();

    final before = s.shopOrders.length;
    await t.tap(find.byKey(const Key('demoQr')));
    await t.pumpAndSettle();
    expect(find.text('Подпись верна'), findsOneWidget);
    await t.tap(find.byKey(const Key('giveOut')));
    await t.pumpAndSettle();
    expect(s.shopOrders.length, before + 1);
    expect(s.shopOrders.first.status, ShopStatus.given);
    await t.pump(const Duration(seconds: 3));
  });

  testWidgets('админ: новый товар появляется в каталоге', (t) async {
    await tall(t);
    final s = Store.memory()..login(Role.admin, 'admin', 'admin');
    await t.pumpWidget(BashkhaApp(store: s));
    await t.pumpAndSettle();
    expect(find.text('Заказы магазина'), findsOneWidget);
    await t.tap(find.byKey(const Key('nav1')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('addProduct')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('pName')), 'Лук репчатый');
    await t.enterText(find.byKey(const Key('pPrice')), '39');
    await t.pump();
    await t.scrollUntilVisible(find.byKey(const Key('pSave')), 300, scrollable: find.byType(Scrollable).first);
    await t.tap(find.byKey(const Key('pSave')));
    await t.pumpAndSettle();
    expect(s.products.first.name, 'Лук репчатый');
    expect(s.products.first.price, 39);
    await t.pump(const Duration(seconds: 3));
  });
}
