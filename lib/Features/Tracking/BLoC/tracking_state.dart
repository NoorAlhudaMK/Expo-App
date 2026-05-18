abstract class TrackingState {}
class TrackingInitial extends TrackingState {}
class TrackingLoading extends TrackingState {}
class TrackingLoaded extends TrackingState {
  final int currentStep; // 0: تم الاستلام، 1: جاري الشراء، الخ..
  final String driverName;
  TrackingLoaded({required this.currentStep, required this.driverName});
}