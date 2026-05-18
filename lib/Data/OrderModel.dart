class OrderModel {
  final String id;
  final DateTime date;
  final String status;
  final List<OrderItem> items;
  final String driverName;
  final double totalPrice;

  OrderModel({
    required this.id,
    required this.date,
    required this.status,
    required this.items,
    required this.driverName,
    required this.totalPrice,
  });
}

class OrderItem {
  final String name;
  final int quantity;

  OrderItem({required this.name, required this.quantity});
}