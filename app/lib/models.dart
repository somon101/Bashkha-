/// Данные приложения. Деньги в рублях, целыми числами.
library;

String rub(num v) {
  final n = v.round();
  final s = n.abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(' ');
    b.write(s[i]);
  }
  return '${n < 0 ? '−' : ''}$b ₽';
}

/// 1.5 → «1,5»; 2.0 → «2».
String qtyNum(double q) {
  final r = (q * 10).round() / 10;
  return r == r.roundToDouble() ? r.toInt().toString() : r.toString().replaceAll('.', ',');
}

class Category {
  final String id, name, image;
  const Category(this.id, this.name, this.image);
}

class Product {
  final String id, cat, name, size, image, desc;
  final bool byKg, hit;
  final int price;
  final int? oldPrice;
  final double stock;

  const Product({
    required this.id,
    required this.cat,
    required this.name,
    required this.price,
    this.size = '',
    this.image = '',
    this.desc = '',
    this.byKg = false,
    this.hit = false,
    this.oldPrice,
    this.stock = 50,
  });

  bool get onSale => oldPrice != null && oldPrice! > price;
  int get salePercent => onSale ? ((1 - price / oldPrice!) * 100).round() : 0;
  double get step => byKg ? 0.1 : 1;
  String get unit => byKg ? 'кг' : 'шт';
  String get priceText => byKg ? '${rub(price)} / кг' : rub(price);
  String qtyText(double q) => '${qtyNum(q)} $unit';

  Product copyWith({String? cat, String? name, String? size, String? image, String? desc, bool? byKg, bool? hit, int? price, int? oldPrice, bool clearOld = false, double? stock}) =>
      Product(
        id: id,
        cat: cat ?? this.cat,
        name: name ?? this.name,
        size: size ?? this.size,
        image: image ?? this.image,
        desc: desc ?? this.desc,
        byKg: byKg ?? this.byKg,
        hit: hit ?? this.hit,
        price: price ?? this.price,
        oldPrice: clearOld ? null : (oldPrice ?? this.oldPrice),
        stock: stock ?? this.stock,
      );

  Map<String, dynamic> toJson() => {
        'id': id, 'cat': cat, 'name': name, 'size': size, 'image': image, 'desc': desc,
        'kg': byKg, 'hit': hit, 'price': price, 'old': oldPrice, 'stock': stock,
      };

  factory Product.fromJson(Map<String, dynamic> j) => Product(
        id: j['id'] as String,
        cat: j['cat'] as String,
        name: j['name'] as String,
        size: (j['size'] ?? '') as String,
        image: (j['image'] ?? '') as String,
        desc: (j['desc'] ?? '') as String,
        byKg: (j['kg'] ?? false) as bool,
        hit: (j['hit'] ?? false) as bool,
        price: (j['price'] as num).toInt(),
        oldPrice: (j['old'] as num?)?.toInt(),
        stock: ((j['stock'] ?? 0) as num).toDouble(),
      );
}

/// Строка заказа: всё, что нужно второму телефону без каталога.
class OrderLine {
  final String id, name;
  final int price;
  final double qty;
  final bool byKg;
  const OrderLine({required this.id, required this.name, required this.price, required this.qty, this.byKg = false});
  int get sum => (price * qty).round();
  String get qtyText => '${qtyNum(qty)} ${byKg ? 'кг' : 'шт'}';
  List<Object> toWire() => [id, name, price, qty, byKg ? 1 : 0];
  factory OrderLine.fromWire(List<dynamic> w) => OrderLine(
        id: w[0] as String,
        name: w[1] as String,
        price: (w[2] as num).toInt(),
        qty: (w[3] as num).toDouble(),
        byKg: (w.length > 4 ? w[4] as num : 0) == 1,
      );
}

/// Состояния заказа у магазина (у админа).
enum ShopStatus { accepted, picking, ready, onWay, given }

extension ShopStatusText on ShopStatus {
  String get label => switch (this) {
        ShopStatus.accepted => 'Новый',
        ShopStatus.picking => 'Собирается',
        ShopStatus.ready => 'Готов к выдаче',
        ShopStatus.onWay => 'Едет',
        ShopStatus.given => 'Выдан',
      };
}

class Order {
  final int no;
  final DateTime at;
  final String customer;
  final List<OrderLine> lines;
  final bool delivery, paidOnline;
  final String place;
  final String slot; // время доставки или самовывоза
  final bool swap; // если товара нет: заменить похожим
  final String code;
  final String qr;
  final bool received; // покупатель нажал «Я получил»
  final ShopStatus status; // у админа

  const Order({
    required this.no,
    required this.at,
    required this.customer,
    required this.lines,
    required this.delivery,
    required this.paidOnline,
    required this.place,
    this.slot = '',
    this.swap = true,
    this.code = '',
    this.qr = '',
    this.received = false,
    this.status = ShopStatus.accepted,
  });

  int get total => lines.fold(0, (a, l) => a + l.sum) + deliveryFee;
  int get goods => lines.fold(0, (a, l) => a + l.sum);
  int get deliveryFee => delivery && goods < 1500 ? 99 : 0;
  int get count => lines.length;

  Order copyWith({bool? received, ShopStatus? status, String? code, String? qr}) => Order(
        no: no, at: at, customer: customer, lines: lines, delivery: delivery, paidOnline: paidOnline, place: place,
        slot: slot, swap: swap, code: code ?? this.code, qr: qr ?? this.qr, received: received ?? this.received, status: status ?? this.status,
      );

  Map<String, dynamic> toJson() => {
        'no': no, 'at': at.millisecondsSinceEpoch, 'c': customer, 'l': [for (final l in lines) l.toWire()],
        'd': delivery, 'p': paidOnline, 'pl': place, 'sl': slot, 'w': swap, 'code': code, 'qr': qr, 'r': received, 's': status.name,
      };

  factory Order.fromJson(Map<String, dynamic> j) => Order(
        no: (j['no'] as num).toInt(),
        at: DateTime.fromMillisecondsSinceEpoch((j['at'] as num).toInt()),
        customer: j['c'] as String,
        lines: [for (final w in j['l'] as List) OrderLine.fromWire(w as List)],
        delivery: j['d'] as bool,
        paidOnline: j['p'] as bool,
        place: j['pl'] as String,
        slot: (j['sl'] ?? '') as String,
        swap: (j['w'] ?? true) as bool,
        code: (j['code'] ?? '') as String,
        qr: (j['qr'] ?? '') as String,
        received: (j['r'] ?? false) as bool,
        status: ShopStatus.values.firstWhere((s) => s.name == j['s'], orElse: () => ShopStatus.accepted),
      );
}
