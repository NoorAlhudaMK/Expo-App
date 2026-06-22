import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(AuthInitial()) {
    on<PhoneTextChanged>((event, emit) {
      final text = event.phoneNumber.trim();
      bool isValid = false;

      if (text.startsWith('0')) {
        isValid = text.length == 11;
      } else {
        isValid = text.length == 10;
      }

      if (isValid) {
        emit(AuthPhoneValid(text));
      } else {
        emit(AuthPhoneInvalid());
      }
    });

    on<SendOtpRequested>((event, emit) async {
      emit(AuthLoading());
      await Future.delayed(const Duration(seconds: 1));
      emit(AuthOtpSentSuccess(event.phoneNumber));
    });

    on<VerifyOtpRequested>((event, emit) async {
      emit(AuthLoading());
      await Future.delayed(const Duration(seconds: 1));
      if (event.code == "123456") {
        emit(AuthOtpVerifiedSuccess());
      } else {
        emit(AuthFailure("كود التحقق غير صحيح، جرب 123456"));
      }
    });

    on<SavePersonalInfoRequested>((event, emit) async {
      emit(AuthLoading());
      await Future.delayed(const Duration(seconds: 1));
      emit(AuthRegistrationSuccess());
    });

    on<RegisterVehicleRequested>((event, emit) async {
      emit(AuthLoading());

      try {
        await Future.delayed(const Duration(seconds: 1));
        emit(AuthRegistrationSuccess());
      } catch (e) {
        emit(AuthFailure("فشل حفظ بيانات المركبة، حاول مجدداً"));
      }
    });


    on<BackToPersonalInfoRequested>((event, emit) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!isClosed) {
          emit(AuthPersonalInfoSavedSuccess());
        }
      });

      on<LogoutRequested>((event, emit) {
        emit(AuthInitial());
      });
    });
  }
}
