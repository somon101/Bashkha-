import 'package:bashkha/models.dart';
import 'package:bashkha/qr_codec.dart';
import 'package:bashkha/store.dart';
import 'package:flutter_test/flutter_test.dart';

Order sample({int no = 1024}) => Order(
      no: no,
      at: DateTime(2026, 12, 10, 14, 30),
      customer: 'Сомон',
      lines: const [
        OrderLine(id: 'milk', name: 'Молоко 3,2%', price: 89, qty: 2),
        OrderLine(id: 'banana', name: 'Бананы', price: 139, qty: 1.2, byKg: true),
      ],
      delivery: false,
      paidOnline: true,
      place: 'Башха, ул. Гагарина, 8',
      slot: 'Через 30 минут',
    );

void main() {
  test('рубли с пробелами', () {
    expect(rub(89), '89 ₽');
    expect(rub(1250), '1 250 ₽');
    expect(rub(1234567), '1 234 567 ₽');
    expect(rub(0), '0 ₽');
  });

  test('QR: подпись проходит, код одинаковый на двух телефонах', () {
    final phone1 = QrCodec(), phone2 = QrCodec();
    final e = phone1.encode(sample());
    expect(e.qr, startsWith('BSH1.'));
    expect(e.code, matches(RegExp(r'^\d{4}$')));
    final o = phone2.decode(e.qr)!;
    expect(o.no, 1024);
    expect(o.code, e.code);
    expect(o.customer, 'Сомон');
    expect(o.lines.length, 2);
    expect(o.lines[1].qty, 1.2);
    expect(o.lines[1].byKg, true);
    expect(o.total, sample().total);
    expect(o.paidOnline, true);
    expect(o.slot, 'Через 30 минут');
  });

  test('QR: подделка и чужой ключ отклоняются', () {
    final qr = QrCodec().encode(sample()).qr;
    final parts = qr.split('.');
    final d = parts[1];
    final bad = '${parts[0]}.${d.substring(0, 5)}${d[5] == 'A' ? 'B' : 'A'}${d.substring(6)}.${parts[2]}';
    expect(QrCodec().decode(bad), isNull);
    expect(QrCodec('other-key').decode(qr), isNull);
    expect(QrCodec().decode('hello'), isNull);
    expect(QrCodec().decode(''), isNull);
  });

  test('разные заказы дают разные QR', () {
    final a = QrCodec().encode(sample(no: 1)), b = QrCodec().encode(sample(no: 2));
    expect(a.qr == b.qr, false);
  });

  test('вход: только демо-логины', () {
    expect(checkLogin(Role.buyer, 'Сомон', '123456'), Role.buyer);
    expect(checkLogin(Role.buyer, ' сомон ', '123456'), Role.buyer);
    expect(checkLogin(Role.admin, 'admin', 'admin'), Role.admin);
    expect(checkLogin(Role.admin, 'Сомон', '123456'), isNull);
    expect(checkLogin(Role.buyer, 'admin', 'admin'), isNull);
    expect(checkLogin(Role.buyer, 'Сомон', '12345'), isNull);
  });

  test('корзина: весовой товар, суммы, доставка', () {
    final s = Store.memory();
    final banana = s.byId('banana')!, milk = s.byId('milk')!;
    s.add(banana); // 0,5 кг
    s.add(banana, 0.1); // 0,6 кг
    s.add(milk);
    s.add(milk);
    expect(s.qty('banana'), 0.6);
    expect(s.cartSum, (139 * 0.6).round() + 89 * 2);
    expect(s.deliveryFee(true), 99);
    expect(s.deliveryFee(false), 0);
    expect(s.cartSaving, ((165 - 139) * 0.6).round());
    s.dec(milk);
    s.dec(milk);
    expect(s.qty('milk'), 0);
    expect(s.cartCount, 1);
  });

  test('бесплатная доставка от 1500 ₽', () {
    final s = Store.memory();
    s.setQty(s.byId('beef')!, 2); // 1798 ₽
    expect(s.deliveryFee(true), 0);
  });

  test('полный путь: телефон 1 заказывает, телефон 2 сканирует и выдаёт', () {
    final buyer = Store.memory()..login(Role.buyer, 'Сомон', '123456');
    buyer.add(buyer.byId('cheese')!);
    final o = buyer.placeOrder(delivery: false, paidOnline: true, slot: 'Через 30 минут', swap: true);
    expect(buyer.cartCount, 0);
    expect(buyer.myOrders.first.no, 1024);

    final admin = Store.memory()..login(Role.admin, 'admin', 'admin');
    final r = admin.scan(o.qr);
    expect(r.kind, ScanKind.fresh);
    expect(r.order!.code, o.code);
    admin.putShopOrder(r.order!, ShopStatus.picking);
    expect(admin.scan(o.qr).kind, ScanKind.known);
    admin.advance(admin.shopOrders.first);
    expect(admin.shopOrders.first.status, ShopStatus.ready);
    admin.advance(admin.shopOrders.first);
    expect(admin.shopOrders.first.status, ShopStatus.given);

    buyer.markReceived(o.no);
    expect(buyer.myOrders.first.received, true);
  });

  test('повтор заказа и товары админа', () {
    final s = Store.memory();
    s.add(s.byId('rye')!);
    final o = s.placeOrder(delivery: true, paidOnline: false, slot: '', swap: false);
    expect(s.repeat(o), 1);
    expect(s.qty('rye'), 1);

    final id = s.newProductId();
    s.saveProduct(Product(id: id, cat: 'veg', name: 'Лук', price: 39, byKg: true));
    expect(s.byId(id)!.name, 'Лук');
    s.toggleHit(id);
    expect(s.byId(id)!.hit, true);
    s.deleteProduct(id);
    expect(s.byId(id), isNull);
  });

  test('заказ и товар переживают сохранение', () {
    final o = sample().copyWith(code: '1234', status: ShopStatus.onWay);
    final back = Order.fromJson(o.toJson());
    expect(back.no, o.no);
    expect(back.total, o.total);
    expect(back.status, ShopStatus.onWay);
    final p = Product(id: 'x', cat: 'veg', name: 'Лук', price: 39, oldPrice: 49, byKg: true);
    final pb = Product.fromJson(p.toJson());
    expect(pb.salePercent, 20);
    expect(pb.byKg, true);
  });
}
