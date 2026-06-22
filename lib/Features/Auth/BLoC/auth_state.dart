abstract class AuthState {}

class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}

class AuthPhoneInvalid extends AuthState {}
class AuthPhoneValid extends AuthState {
  final String phoneNumber;
  AuthPhoneValid(this.phoneNumber);
}

class AuthOtpSentSuccess extends AuthState {
  final String phoneNumber;
  AuthOtpSentSuccess(this.phoneNumber);
}

class AuthOtpVerifiedSuccess extends AuthState {}
class AuthPersonalInfoSavedSuccess extends AuthState {}

// الحالات الخاصة بالخطوة الأخيرة (المركبة) والرجوع
class AuthBackToPersonalInfo extends AuthState {} // للرجوع للخلف
class AuthRegistrationSuccess extends AuthState {} // للذهاب للهوم بيج

class AuthFailure extends AuthState {
  final String errorMessage;
  AuthFailure(this.errorMessage);
}