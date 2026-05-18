import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../Data/OrderModel.dart';
import 'previous_orders_event.dart';
import 'previous_orders_state.dart';

class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  OrdersBloc() : super(OrdersInitial()) {
    on<LoadOrders>((event, emit) {
      emit(
        OrdersLoaded([
          OrderModel(
            id: "1641#",
            date: DateTime(2026, 5, 2),
            status: "تم الاستلام",
            driverName: "علي محمد",
            totalPrice: 22500,
            items: [OrderItem(name: "شاي أحمر", quantity: 6)],
          ),
          OrderModel(
            id: "ple1#",
            date: DateTime(2026, 4, 30),
            status: "تم التوصيل",
            driverName: "أحمد حسين",
            totalPrice: 30000,
            items: [
              OrderItem(name: "رز بسمتي", quantity: 2),
              OrderItem(name: "طماطم طازجة", quantity: 1),
              OrderItem(name: "دجاج كامل", quantity: 1),
            ],
          ),
          OrderModel(
            id: "ple1#",
            date: DateTime(2026, 4, 30),
            status: "تم التوصيل",
            driverName: "أحمد حسين",
            totalPrice: 30000,
            items: [
              OrderItem(name: "رز بسمتي", quantity: 2),
              OrderItem(name: "طماطم طازجة", quantity: 5),
              OrderItem(name: "دجاج كامل", quantity: 1),
              OrderItem(name: "شاي أحمر", quantity: 6),
              OrderItem(name: "تفاح أحمر", quantity: 3),
              OrderItem(name: "برتقال عراقي", quantity: 4),
            ],
          ),
        ]),
      );
    });

    on<AddOrder>((event, emit) {
      if (state is OrdersLoaded) {
        final currentOrders = (state as OrdersLoaded).orders;
        emit(OrdersLoaded([event.order, ...currentOrders]));
      }
    });
  }
}
