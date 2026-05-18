import '../../../Data/CategoryModel.dart';

abstract class ProductsState {}
class ProductsInitial extends ProductsState {}

class ProductsLoaded extends ProductsState {
  final List<Category> categories;
  final String? selectedCategoryName;

  ProductsLoaded(this.categories, {this.selectedCategoryName});
}