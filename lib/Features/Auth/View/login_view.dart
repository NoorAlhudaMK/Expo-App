import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../Core/Colors/app_colors.dart';
import '../BLoC/auth_bloc.dart';
import '../BLoC/auth_event.dart';
import '../BLoC/auth_state.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final colors = AppColors();

  final _phoneController = TextEditingController();
  String _currentPhone = "";

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: colors.scaffoldBackground,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),

                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        color: colors.primary,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Center(
                        child: Text(
                          "و",
                          style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                    const Positioned(
                      bottom: 5,
                      right: 5,
                      child: CircleAvatar(
                        radius: 14,
                        backgroundColor: Color(0xFF4285F4),
                        child: Icon(Icons.navigation, size: 14, color: Colors.white),
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 24),

                Text(
                  "وياك",
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: colors.textMain),
                ),
                const SizedBox(height: 8),
                Text(
                  "نـفتر السوق بـمكانك.. ونجيبلك الأفضل لـبابك",
                  style: TextStyle(fontSize: 14, color: colors.textSecondary),
                ),

                const Spacer(),

                Align(
                  alignment: Alignment.centerRight,
                  child: Text("رقم الهاتف", style: TextStyle(color: colors.textSecondary, fontSize: 14)),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      decoration: BoxDecoration(
                        color: colors.primary.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text("+964 IQ", style: TextStyle(color: colors.textMain, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        style: TextStyle(color: colors.textMain),
                        onChanged: (value) {
                          _currentPhone = value.trim();
                          context.read<AuthBloc>().add(PhoneTextChanged(value));
                        },
                        decoration: InputDecoration(
                          hintText: "07XX XXX XXXX",
                          hintStyle: TextStyle(color: colors.textSecondary),
                          filled: true,
                          fillColor: colors.inputBorder.withOpacity(0.2),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: colors.primary, width: 1),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    final isButtonValid = state is AuthPhoneValid;
                    final isLoading = state is AuthLoading;

                    return SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isButtonValid ? colors.primary : colors.inputBorder,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: isButtonValid ? 4 : 0,
                        ),
                        onPressed: isLoading
                            ? null
                            : () {
                          if (isButtonValid) {
                            context.read<AuthBloc>().add(SendOtpRequested(_currentPhone));
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("الرجاء إدخال رقم هاتف صالح مكون من 10 أو 11 مرتبة"),
                                backgroundColor: Colors.amber,
                                duration: Duration(seconds: 2),
                              ),
                            );
                          }
                        },
                        child: isLoading
                            ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2),
                        )
                            : Text(
                          "إرسال رمز التحقق",
                          style: TextStyle(
                            color: isButtonValid ? Colors.black : colors.textSecondary,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const Spacer(),

                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    text: "بالمتابعة توافق على ",
                    style: TextStyle(color: colors.textSecondary, fontSize: 12),
                    children: [
                      TextSpan(text: "شروط الاستخدام ", style: TextStyle(color: colors.primary)),
                      const TextSpan(text: "و "),
                      TextSpan(text: "سياسة الخصوصية", style: TextStyle(color: colors.primary)),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}