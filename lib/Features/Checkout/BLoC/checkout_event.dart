import 'package:equatable/equatable.dart';

abstract class CheckoutEvent extends Equatable {
  const CheckoutEvent();

  @override
  List<Object?> get props => [];
}

// الحدث المسؤول عن خزن تفاصيل العنوان من صفحة الخريطة
class SaveAddressEvent extends CheckoutEvent {
  final String addressName;     // مثل: البيت، العمل
  final String buildingName;    // اسم المبنى
  final String apartmentNumber; // رقم الشقة
  final String buildingNumber;  // رقم العمارة
  final String nearestLandmark; // أقرب نقطة دالة
  final double latitude;
  final double longitude;

  const SaveAddressEvent({
    required this.addressName,
    required this.buildingName,
    required this.apartmentNumber,
    required this.buildingNumber,
    required this.nearestLandmark,
    required this.latitude,
    required this.longitude,
  });

  @override
  List<Object?> get props => [
    addressName,
    buildingName,
    apartmentNumber,
    buildingNumber,
    nearestLandmark,
    latitude,
    longitude,
  ];
}