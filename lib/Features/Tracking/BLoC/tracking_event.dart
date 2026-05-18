abstract class TrackingEvent {}
class GetTrackingDetails extends TrackingEvent {
  final String orderId;
  GetTrackingDetails(this.orderId);
}