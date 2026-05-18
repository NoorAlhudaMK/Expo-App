import 'package:flutter_bloc/flutter_bloc.dart';

import 'tracking_event.dart';
import 'tracking_state.dart';

class TrackingBloc extends Bloc<TrackingEvent, TrackingState> {
  TrackingBloc() : super(TrackingInitial()) {
    on<GetTrackingDetails>((event, emit) async {
      emit(TrackingLoading());
      await Future.delayed(const Duration(seconds: 1));
      emit(TrackingLoaded(currentStep: 0, driverName: "علي محمد"));
    });
  }
}