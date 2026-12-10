import 'dart:collection';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/catalog.dart';
import 'models.dart';
import 'qr_codec.dart';

enum Role { buyer, admin }

/// Демо-входы по прямому слову владельца. Слабые пароли: только для показа без интернета.
/// Перед Google Play заменить настоящим входом.
const demoBuyerLogin = 'Сомон', demoBuyerPass = '123456';
const demoAdminLogin = 'admin', demoAdminPass = 'admin';

Role? checkLogin(Role want, String login, String pass) {
  final l = login.trim(), p = pass.trim();
  if (want == Role.admin && l.toLowerCase() == demoAdminLogin && p == demoAdminPass) return Role.admin;
  if (want == Role.buyer && l.toLowerCase() == demoBuyerLogin.toLowerCase() && p == demoBuyerPass) return Role.buyer;
  return null;
}

enum ScanKind { bad, fresh, known }

class ScanResult {
  final ScanKind kind;
  final Order? order;
  const ScanResult(this.kind, [this.order]);
}

const pickupPlace = 'Башха, ул. Гагарина, 8';
const deliverySlots = ['Как можно скорее · 30–60 мин', 'Сегодня 18:00–20:00', 'Завтра 10:00–12:00'];
const pickupSlots = ['Через 30 минут', 'Сегодня до 21:00', 'Завтра до 21:00'];
const freeDeliveryFrom = 1500, deliveryPrice = 99;

/// Всё состояние приложения. Хранится только на этом телефоне.
class Store extends ChangeNotifier {
  static const _key = 'bashkha.v1';
  final SharedPreferences? _prefs;
  final QrCodec codec = QrCodec();

  Role? role;
  String userName = '';
  List<Product> products = [...demoProducts];
  final Set<String> favorites = {};
  final LinkedHashMap<String, double> cart = LinkedHashMap();
  List<Order> myOrders = [];
  List<Order> shopOrders = demoShopOrders();
  String address = 'ул. Ленина, 24, кв. 15';
  int nextNo = 1024;

  Store._(this._prefs);

  /// Для тестов: без диска.
  factory Store.memory() => Store._(null);

  static Future<Store> load() async {
    final prefs = await SharedPreferences.getInstance();
    final s = Store._(prefs);
    final raw = prefs.getString(_key);
    if (raw != null) {
      try {
        s._fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        // испорченные данные: начинаем с демо
      }
    }
    return s;
  }

  void _fromJson(Map<String, dynamic> j) {
    role = switch (j['role']) { 'buyer' => Role.buyer, 'admin' => Role.admin, _ => null };
    userName = (j['user'] ?? '') as String;
    products = [for (final p in j['products'] as List) Product.fromJson(p as Map<String, dynamic>)];
    favorites
      ..clear()
      ..addAll((j['fav'] as List).cast<String>());
    cart.clear();
    (j['cart'] as Map).forEach((k, v) => cart[k as String] = (v as num).toDouble());
    myOrders = [for (final o in j['my'] as List) Order.fromJson(o as Map<String, dynamic>)];
    shopOrders = [for (final o in j['shop'] as List) Order.fromJson(o as Map<String, dynamic>)];
    address = (j['addr'] ?? address) as String;
    nextNo = (j['next'] ?? nextNo) as int;
  }

  Map<String, dynamic> _toJson() => {
        'role': role?.name, 'user': userName,
        'products': [for (final p in products) p.toJson()],
        'fav': favorites.toList(), 'cart': cart,
        'my': [for (final o in myOrders) o.toJson()],
        'shop': [for (final o in shopOrders) o.toJson()],
        'addr': address, 'next': nextNo,
      };

  void _changed() {
    notifyListeners();
    _prefs?.setString(_key, jsonEncode(_toJson()));
  }

  // ---- вход ----
  bool login(Role want, String login, String pass) {
    final r = checkLogin(want, login, pass);
    if (r == null) return false;
    role = r;
    userName = r == Role.admin ? 'Администратор' : demoBuyerLogin;
    _changed();
    return true;
  }

  void logout() {
    role = null;
    _changed();
  }

  /// Вернуть всё как в начале показа (каталог, заказы, корзину).
  void resetDemo() {
    products = [...demoProducts];
    favorites.clear();
    cart.clear();
    myOrders = [];
    shopOrders = demoShopOrders();
    address = 'ул. Ленина, 24, кв. 15';
    nextNo = 1024;
    _changed();
  }

  // ---- каталог ----
  Product? byId(String id) {
    for (final p in products) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<Product> get hits => [for (final p in products) if (p.hit || p.onSale) p];
  List<Product> inCat(String cat) => [for (final p in products) if (p.cat == cat) p];

  List<Product> search(String q) {
    final t = q.trim().toLowerCase();
    if (t.isEmpty) return products;
    return [for (final p in products) if (p.name.toLowerCase().contains(t)) p];
  }

  void saveProduct(Product p) {
    final i = products.indexWhere((x) => x.id == p.id);
    if (i < 0) {
      products = [p, ...products];
    } else {
      products = [...products]..[i] = p;
    }
    _changed();
  }

  String newProductId() => 'p${DateTime.now().microsecondsSinceEpoch}';

  void deleteProduct(String id) {
    products = [for (final p in products) if (p.id != id) p];
    cart.remove(id);
    favorites.remove(id);
    _changed();
  }

  void toggleHit(String id) {
    final p = byId(id);
    if (p != null) saveProduct(p.copyWith(hit: !p.hit));
  }

  // ---- избранное ----
  bool isFav(String id) => favorites.contains(id);
  void toggleFav(String id) {
    if (!favorites.remove(id)) favorites.add(id);
    _changed();
  }

  // ---- корзина ----
  double qty(String id) => cart[id] ?? 0;

  void add(Product p, [double? by]) => setQty(p, qty(p.id) + (by ?? (p.byKg ? 0.5 : 1)));
  void dec(Product p) => setQty(p, qty(p.id) - (p.byKg ? 0.1 : 1));

  void setQty(Product p, double q) {
    final r = (q * 10).round() / 10;
    if (r <= 0.001) {
      cart.remove(p.id);
    } else {
      cart[p.id] = r;
    }
    _changed();
  }

  List<OrderLine> get cartLines => [
        for (final e in cart.entries)
          if (byId(e.key) case final p?) OrderLine(id: p.id, name: p.name, price: p.price, qty: e.value, byKg: p.byKg),
      ];

  int get cartSum => cartLines.fold(0, (a, l) => a + l.sum);
  int get cartSaving {
    var s = 0;
    for (final e in cart.entries) {
      final p = byId(e.key);
      if (p != null && p.onSale) s += ((p.oldPrice! - p.price) * e.value).round();
    }
    return s;
  }

  int get cartCount => cart.length;
  int deliveryFee(bool delivery) => delivery && cartSum < freeDeliveryFrom ? deliveryPrice : 0;

  void clearCart() {
    cart.clear();
    _changed();
  }

  void setAddress(String a) {
    address = a.trim();
    _changed();
  }

  /// Оформить заказ. Онлайн-оплата в демо всегда проходит.
  Order placeOrder({required bool delivery, required bool paidOnline, required String slot, required bool swap}) {
    var o = Order(
      no: nextNo,
      at: DateTime.now(),
      customer: userName.isEmpty ? demoBuyerLogin : userName,
      lines: cartLines,
      delivery: delivery,
      paidOnline: paidOnline,
      place: delivery ? address : pickupPlace,
      slot: slot,
      swap: swap,
    );
    final e = codec.encode(o);
    o = o.copyWith(qr: e.qr, code: e.code);
    nextNo++;
    myOrders = [o, ...myOrders];
    cart.clear();
    _changed();
    return o;
  }

  void markReceived(int no) {
    myOrders = [for (final o in myOrders) o.no == no ? o.copyWith(received: true) : o];
    _changed();
  }

  /// Положить товары старого заказа в корзину. Возвращает, сколько позиций нашлось.
  int repeat(Order o) {
    var n = 0;
    for (final l in o.lines) {
      final p = byId(l.id);
      if (p == null) continue;
      cart[p.id] = ((qty(p.id) + l.qty) * 10).round() / 10;
      n++;
    }
    _changed();
    return n;
  }

  // ---- магазин (админ) ----
  ScanResult scan(String raw) {
    final o = codec.decode(raw);
    if (o == null) return const ScanResult(ScanKind.bad);
    for (final s in shopOrders) {
      if (s.no == o.no && s.code == o.code) return ScanResult(ScanKind.known, s);
    }
    return ScanResult(ScanKind.fresh, o);
  }

  /// Записать отсканированный заказ к себе с нужным статусом.
  void putShopOrder(Order o, ShopStatus st) {
    final i = shopOrders.indexWhere((s) => s.no == o.no && s.code == o.code);
    if (i < 0) {
      shopOrders = [o.copyWith(status: st), ...shopOrders];
    } else {
      shopOrders = [...shopOrders]..[i] = shopOrders[i].copyWith(status: st);
    }
    _changed();
  }

  static ShopStatus? nextOf(Order o) => switch (o.status) {
        ShopStatus.accepted => ShopStatus.picking,
        ShopStatus.picking => o.delivery ? ShopStatus.onWay : ShopStatus.ready,
        ShopStatus.ready || ShopStatus.onWay => ShopStatus.given,
        ShopStatus.given => null,
      };

  void advance(Order o) {
    final n = nextOf(o);
    if (n != null) putShopOrder(o, n);
  }

  int get shopRevenue => shopOrders.fold(0, (a, o) => a + o.total);
  int get shopActive => shopOrders.where((o) => o.status != ShopStatus.given).length;
}
