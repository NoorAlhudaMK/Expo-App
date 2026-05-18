import '../../../Data/ProductModel.dart';

abstract class CartEvent {}
class AddToCart extends CartEvent { final Product product; AddToCart(this.product); }
class RemoveFromCart extends CartEvent { final Product product; RemoveFromCart(this.product); }
class DecrementItem extends CartEvent { final Product product; DecrementItem(this.product); }
class ClearCart extends CartEvent {}