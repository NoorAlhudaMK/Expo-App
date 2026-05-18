import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../Data/CategoryModel.dart';
import 'products_event.dart';
import 'products_state.dart';

class ProductsBloc extends Bloc<ProductsEvent, ProductsState> {
  ProductsBloc() : super(ProductsInitial()) {
    on<LoadProducts>((event, emit) {
      emit(ProductsLoaded(mockCategories));
    });

    on<SelectCategory>((event, emit) {
      if (state is ProductsLoaded) {
        final currentState = state as ProductsLoaded;

        final newSelection = currentState.selectedCategoryName == event.categoryName
            ? null
            : event.categoryName;

        emit(ProductsLoaded(
          currentState.categories,
          selectedCategoryName: newSelection,
        ));
      }
    });
  }
}