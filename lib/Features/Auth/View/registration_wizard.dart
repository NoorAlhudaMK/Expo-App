import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../MainPage/View/main_home_page.dart';
import '../BLoC/auth_bloc.dart';
import '../BLoC/auth_state.dart';
import 'login_view.dart';
import 'otp_verification_view.dart';
import 'personal_info_view.dart';
import 'vehicle_details_view.dart';

class RegistrationWizard extends StatefulWidget {
  const RegistrationWizard({super.key});

  @override
  State<RegistrationWizard> createState() => _RegistrationWizardState();
}

class _RegistrationWizardState extends State<RegistrationWizard> {
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AuthBloc(),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: const Color(0xFF090D14),
        body: BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthFailure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.errorMessage), backgroundColor: Colors.red),
              );
            }

            if (state is AuthOtpSentSuccess) {
              _pageController.animateToPage(
                1,
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeInOut,
              );
            }

            if (state is AuthOtpVerifiedSuccess) {
              _pageController.animateToPage(
                2,
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeInOut,
              );
            }

            if (state is AuthPersonalInfoSavedSuccess) {
              // بدلاً من الانتقال لصفحة 3، ننتقل مباشرة للرئيسية
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => MainHomePage()),
              );
            }

            if (state is AuthBackToPersonalInfo) {
              if (_pageController.hasClients && _pageController.page == 3) {
                _pageController.animateToPage(
                  2,
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeInOut,
                );
              }
            }

            if (state is AuthRegistrationSuccess) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => MainHomePage(),
                ),
              );
            }

            if (state is AuthInitial) {
              _pageController.animateToPage(
                0,
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeInOut,
              );
            }
          },
          child: PageView(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              const LoginView(),
              BlocBuilder<AuthBloc, AuthState>(
                builder: (context, state) {
                  String phone = "";
                  if (state is AuthOtpSentSuccess) phone = state.phoneNumber;
                  return OtpVerificationView(phoneNumber: phone);
                },
              ),
              const PersonalInfoView(),
            ],
          ),
        ),
      ),
    );
  }
}