import '../models.dart';

/// Демо-каталог. Одинаковый на обоих телефонах (вариант А владельца).
/// Фото: Pexels, свободная лицензия (список в design/PHOTOS.md).
const demoCategories = <Category>[
  Category('veg', 'Овощи и фрукты', 'apples'),
  Category('milk', 'Молочное', 'milk'),
  Category('meat', 'Мясо и птица', 'chicken'),
  Category('bread', 'Хлеб', 'loaf'),
  Category('drinks', 'Напитки', 'juice'),
  Category('grocery', 'Бакалея', 'buckwheat'),
  Category('sweets', 'Сладости', 'choc'),
  Category('home', 'Для дома', 'soap'),
];

const demoProducts = <Product>[
  Product(id: 'banana', cat: 'veg', name: 'Бананы', image: 'banana', byKg: true, price: 139, oldPrice: 165, hit: true, desc: 'Спелые бананы из Эквадора.'),
  Product(id: 'apples', cat: 'veg', name: 'Яблоки красные', image: 'apples', byKg: true, price: 119, oldPrice: 149, desc: 'Сладкие, хрустящие.'),
  Product(id: 'tomato', cat: 'veg', name: 'Помидоры', image: 'tomato', byKg: true, price: 229, oldPrice: 279, desc: 'Розовые, тепличные.'),
  Product(id: 'cucumber', cat: 'veg', name: 'Огурцы', image: 'cucumber', byKg: true, price: 159, desc: 'Гладкие, короткоплодные.'),
  Product(id: 'potato', cat: 'veg', name: 'Картофель', image: 'potato', byKg: true, price: 49, desc: 'Молодой картофель.'),
  Product(id: 'orange', cat: 'veg', name: 'Апельсины', image: 'orange', byKg: true, price: 149, oldPrice: 179, desc: 'Сочные апельсины.'),
  Product(id: 'milk', cat: 'milk', name: 'Молоко 3,2%', size: '1 л', image: 'milk', price: 89, hit: true, desc: 'Пастеризованное.'),
  Product(id: 'kefir', cat: 'milk', name: 'Кефир 2,5%', size: '900 мл', image: 'kefir', price: 79),
  Product(id: 'cheese', cat: 'milk', name: 'Сыр Российский', size: '200 г', image: 'cheese', price: 219, oldPrice: 259, hit: true),
  Product(id: 'eggs', cat: 'milk', name: 'Яйца С1', size: '10 шт', image: 'eggs', price: 119),
  Product(id: 'butter', cat: 'milk', name: 'Масло сливочное 82,5%', size: '180 г', image: 'butter', price: 189),
  Product(id: 'yogurt', cat: 'milk', name: 'Йогурт натуральный', size: '350 г', image: 'yogurt', price: 99),
  Product(id: 'chicken', cat: 'meat', name: 'Филе куриное', image: 'chicken', byKg: true, price: 399, hit: true, desc: 'Охлаждённое.'),
  Product(id: 'mince', cat: 'meat', name: 'Фарш домашний', size: '500 г', image: 'mince', price: 289),
  Product(id: 'beef', cat: 'meat', name: 'Говядина вырезка', image: 'beef', byKg: true, price: 899),
  Product(id: 'rye', cat: 'bread', name: 'Хлеб ржаной', size: '400 г', image: 'rye', price: 59),
  Product(id: 'loaf', cat: 'bread', name: 'Батон нарезной', size: '350 г', image: 'loaf', price: 49, hit: true),
  Product(id: 'croissant', cat: 'bread', name: 'Круассан', size: '70 г', image: 'croissant', price: 69),
  Product(id: 'juice', cat: 'drinks', name: 'Сок апельсиновый', size: '1 л', image: 'juice', price: 129, oldPrice: 159),
  Product(id: 'coffee', cat: 'drinks', name: 'Кофе молотый', size: '250 г', image: 'coffee', price: 459),
  Product(id: 'tea', cat: 'drinks', name: 'Чай чёрный', size: '100 г', image: 'tea', price: 149),
  Product(id: 'buckwheat', cat: 'grocery', name: 'Гречка', size: '900 г', image: 'buckwheat', price: 99),
  Product(id: 'rice', cat: 'grocery', name: 'Рис круглый', size: '900 г', image: 'rice', price: 109),
  Product(id: 'pasta', cat: 'grocery', name: 'Макароны', size: '450 г', image: 'pasta', price: 79),
  Product(id: 'oil', cat: 'grocery', name: 'Масло подсолнечное', size: '1 л', image: 'oil', price: 149),
  Product(id: 'choc', cat: 'sweets', name: 'Шоколад тёмный', size: '90 г', image: 'choc', price: 119, oldPrice: 139),
  Product(id: 'cookies', cat: 'sweets', name: 'Печенье овсяное', size: '300 г', image: 'cookies', price: 99),
  Product(id: 'soap', cat: 'home', name: 'Мыло жидкое', size: '500 мл', image: 'soap', price: 159),
  Product(id: 'tissue', cat: 'home', name: 'Салфетки бумажные', size: '100 шт', image: 'tissue', price: 69),
];

/// Заказы, которые магазин «уже принял» до демонстрации: чтобы у админа не было пусто.
List<Order> demoShopOrders() {
  final now = DateTime.now();
  return [
    Order(
      no: 1019,
      at: now.subtract(const Duration(hours: 3)),
      customer: 'Анна',
      lines: const [
        OrderLine(id: 'milk', name: 'Молоко 3,2%', price: 89, qty: 2),
        OrderLine(id: 'loaf', name: 'Батон нарезной', price: 49, qty: 1),
        OrderLine(id: 'banana', name: 'Бананы', price: 139, qty: 1.2, byKg: true),
      ],
      delivery: true,
      paidOnline: true,
      place: 'ул. Мира, 7, кв. 3',
      code: '3307',
      status: ShopStatus.given,
    ),
    Order(
      no: 1021,
      at: now.subtract(const Duration(hours: 1)),
      customer: 'Илья',
      lines: const [
        OrderLine(id: 'chicken', name: 'Филе куриное', price: 399, qty: 1.5, byKg: true),
        OrderLine(id: 'buckwheat', name: 'Гречка', price: 99, qty: 2),
        OrderLine(id: 'cheese', name: 'Сыр Российский', price: 219, qty: 1),
      ],
      delivery: false,
      paidOnline: false,
      place: 'Башха, ул. Гагарина, 8',
      code: '5190',
      status: ShopStatus.picking,
    ),
  ];
}
