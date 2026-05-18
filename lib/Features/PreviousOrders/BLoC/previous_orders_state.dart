import '../../../Data/OrderModel.dart';

abstract class OrdersState {}
class OrdersInitial extends OrdersState {}
class OrdersLoaded extends OrdersState {
  final List<OrderModel> orders;
  OrdersLoaded(this.orders);
}