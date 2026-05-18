import 'package:flutter_bloc/flutter_bloc.dart';
import 'checkout_event.dart';
import 'checkout_state.dart';

class CheckoutBloc extends Bloc<CheckoutEvent, CheckoutState> {
  CheckoutBloc() : super(CheckoutInitial()) {
    on<SaveAddressEvent>(_onSaveAddress);
  }

  void _onSaveAddress(SaveAddressEvent event, Emitter<CheckoutState> emit) {
    emit(CheckoutLoading());
    try {
      // صياغة النص الكامل الذي سيظهر للمستخدم في الفاتورة والطلب
      final String label = "${event.addressName} - عمارة ${event.buildingNumber}";
      final String details = "مبنى: ${event.buildingName}، شقة: ${event.apartmentNumber}، نقطة دالة: ${event.nearestLandmark}";

      // خزن البيانات وتمريرها للـ State
      emit(AddressSavedSuccess(
        fullAddressLabel: label,
        detailedAddress: details,
        latitude: event.latitude,
        longitude: event.longitude,
      ));
    } catch (e) {
      emit(const CheckoutError("فشل في حفظ تفاصيل العنوان"));
    }
  }
}