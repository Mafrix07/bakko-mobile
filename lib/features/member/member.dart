enum OrderStatus { sent, accepted, ready, done, cancelled }

class OrderLine {
  const OrderLine({required this.productId, required this.name, required this.icon, required this.price, required this.qty});

  final String productId;
  final String name;
  final String icon;
  final int price;
  final int qty;

  factory OrderLine.fromJson(Map<String, dynamic> j) => OrderLine(
        productId: j['productId'] as String? ?? j['product_id'] as String? ?? '',
        name: j['name'] as String,
        icon: j['icon'] as String? ?? 'Package',
        price: j['price'] as int,
        qty: j['qty'] as int,
      );
}

class Order {
  const Order({
    required this.id,
    required this.number,
    required this.merchantId,
    required this.lines,
    required this.deliveryFee,
    required this.total,
    required this.cashback,
    required this.delivery,
    required this.payment,
    required this.address,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final int number;
  final String merchantId;
  final List<OrderLine> lines;
  final int deliveryFee;
  final int total;
  final int cashback;
  final bool delivery;
  final String payment;
  final String? address;
  final OrderStatus status;
  final DateTime createdAt;

  factory Order.fromJson(Map<String, dynamic> j) => Order(
        id: j['id'] as String,
        number: j['number'] as int,
        merchantId: j['merchant_id'] as String,
        lines: [for (final l in j['lines'] as List? ?? const []) OrderLine.fromJson(l as Map<String, dynamic>)],
        deliveryFee: j['delivery_fee'] as int? ?? 0,
        total: j['total'] as int,
        cashback: j['cashback'] as int,
        delivery: j['mode'] == 'delivery',
        payment: j['payment'] as String,
        address: j['address'] as String?,
        status: OrderStatus.values.asNameMap()[j['status']] ?? OrderStatus.sent,
        createdAt: DateTime.parse(j['created_at'] as String),
      );
}

class Notice {
  const Notice({required this.id, required this.kind, required this.title, required this.body, required this.createdAt, required this.read, this.link});

  final String id;
  final String kind;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool read;
  final String? link;

  Notice get asRead => Notice(id: id, kind: kind, title: title, body: body, createdAt: createdAt, read: true, link: link);

  factory Notice.fromJson(Map<String, dynamic> j) => Notice(
        id: j['id'] as String,
        kind: j['kind'] as String,
        title: j['title'] as String,
        body: j['body'] as String,
        createdAt: DateTime.parse(j['created_at'] as String),
        read: j['read'] == true,
        link: j['link'] as String?,
      );
}

class Member {
  const Member({this.orders, this.notices, this.favorites = const []});

  /// null : jamais chargées.
  final List<Order>? orders;
  final List<Notice>? notices;
  final List<String> favorites;

  int get unread => notices?.where((n) => !n.read).length ?? 0;

  Order? order(String id) => orders?.where((o) => o.id == id).firstOrNull;

  Member copyWith({List<Order>? orders, List<Notice>? notices, List<String>? favorites}) =>
      Member(orders: orders ?? this.orders, notices: notices ?? this.notices, favorites: favorites ?? this.favorites);
}
