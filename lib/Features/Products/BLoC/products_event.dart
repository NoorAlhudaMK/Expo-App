abstract class ProductsEvent {}
class LoadProducts extends ProductsEvent {}

// الحدث الجديد لتغيير الفئة
class SelectCategory extends ProductsEvent {
  final String? categoryName;
  SelectCategory(this.categoryName);
}