import 'package:equatable/equatable.dart';

abstract class CheckoutState extends Equatable {
  const CheckoutState();

  @override
  List<Object?> get props => [];
}

// الحالة الابتدائية
class CheckoutInitial extends CheckoutState {}

// حالة جاري حفظ العنوان أو معالجة الطلب
class CheckoutLoading extends CheckoutState {}

// الحالة عند تحديث أو خزن العنوان بنجاح واختياره
class AddressSavedSuccess extends CheckoutState {
  final String fullAddressLabel; // الاسم الكامل المختصر للعرض (مثال: البيت - الكرادة)
  final String detailedAddress;  // التفاصيل الكاملة (البناية، الشقة، النقطة الدالة)
  final double? latitude;
  final double? longitude;

  const AddressSavedSuccess({
    required this.fullAddressLabel,
    required this.detailedAddress,
    this.latitude,
    this.longitude,
  });

  @override
  List<Object?> get props => [fullAddressLabel, detailedAddress, latitude, longitude];
}

class CheckoutError extends CheckoutState {
  final String message;
  const CheckoutError(this.message);

  @override
  List<Object?> get props => [message];
}

