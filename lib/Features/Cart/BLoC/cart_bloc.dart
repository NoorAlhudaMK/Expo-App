import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../Data/ProductModel.dart';
import 'cart_event.dart';
import 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(CartState()) {
    on<AddToCart>((event, emit) {
      final newItems = Map<String, int>.from(state.items);
      final newProducts = List<Product>.from(state.products);

      if (!newItems.containsKey(event.product.id)) {
        newProducts.add(event.product);
      }
      newItems[event.product.id] = (newItems[event.product.id] ?? 0) + 1;
      emit(CartState(items: newItems, products: newProducts));
    });

    on<DecrementItem>((event, emit) {
      final newItems = Map<String, int>.from(state.items);
      if (newItems.containsKey(event.product.id) && newItems[event.product.id]! > 1) {
        newItems[event.product.id] = newItems[event.product.id]! - 1;
        emit(CartState(items: newItems, products: state.products));
      } else {
        add(RemoveFromCart(event.product));
      }
    });

    on<RemoveFromCart>((event, emit) {
      final newItems = Map<String, int>.from(state.items)..remove(event.product.id);
      final newProducts = state.products.where((p) => p.id != event.product.id).toList();
      emit(CartState(items: newItems, products: newProducts));
    });

    on<ClearCart>((event, emit) {
      emit(CartState(items: {}, products: [], subTotalValue: 0));
    });
  }
}