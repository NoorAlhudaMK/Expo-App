import '../../../Data/ProductModel.dart';

class CartState {
  final Map<String, int> items;
  final List<Product> products;
  // أضفنا هذا المتغير ليكون قابلاً للاستقبال في الـ Bloc
  final double subTotalValue;

  CartState({
    this.items = const {},
    this.products = const [],
    this.subTotalValue = 0, // قيمة افتراضية
  });

  int get totalCount => items.values.fold(0, (sum, q) => sum + q);

  // نعدل الـ Getter ليأخذ القيمة المحسوبة إذا لم تُمرر قيمة صريحة
  double get subTotal => subTotalValue > 0
      ? subTotalValue
      : products.fold(0, (sum, p) => sum + (p.price * (items[p.id] ?? 0)));
}