import '../../../Data/OrderModel.dart';

abstract class OrdersEvent {}
class LoadOrders extends OrdersEvent {}
class AddOrder extends OrdersEvent {
  final OrderModel order;
  AddOrder(this.order);
}