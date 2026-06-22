abstract class AuthEvent {}

class PhoneTextChanged extends AuthEvent {
  final String phoneNumber;
  PhoneTextChanged(this.phoneNumber);
}

class SendOtpRequested extends AuthEvent {
  final String phoneNumber;
  SendOtpRequested(this.phoneNumber);
}

class VerifyOtpRequested extends AuthEvent {
  final String code;
  VerifyOtpRequested(this.code);
}

class SavePersonalInfoRequested extends AuthEvent {
  final String fullName;
  final String nationalId;
  SavePersonalInfoRequested({required this.fullName, required this.nationalId});
}

class RegisterVehicleRequested extends AuthEvent {
  final String plateNumber;
  final String vehicleType;

  RegisterVehicleRequested({
    required this.plateNumber,
    required this.vehicleType,
  });
}

class BackToPersonalInfoRequested extends AuthEvent {}
class LogoutRequested extends AuthEvent {}