import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../Core/Colors/app_colors.dart'; // تأكد من صحة مسار الـ Import
import '../BLoC/auth_bloc.dart';
import '../BLoC/auth_event.dart';
import '../BLoC/auth_state.dart';

class OtpVerificationView extends StatefulWidget {
  final String phoneNumber;
  const OtpVerificationView({super.key, required this.phoneNumber});

  @override
  State<OtpVerificationView> createState() => _OtpVerificationViewState();
}

class _OtpVerificationViewState extends State<OtpVerificationView> {
  final colors = AppColors();
  final _otpController = TextEditingController();
  String _currentOtp = "";

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: colors.scaffoldBackground,
        body: SafeArea(
          // 💡 الحل الجذري: استخدام LayoutBuilder و SingleChildScrollView معاً
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: ConstrainedBox(
                  // 💡 إجبار المحتوى على أخذ كامل الارتفاع المتاح على الأقل لضمان عمل الـ Spacer
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        // زر العودة
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
                          onPressed: () {
                            BlocProvider.of<AuthBloc>(context).add(LogoutRequested());
                          },
                        ),

                        // أيقونة الوثيقة الخضراء
                        const Center(child: SizedBox(height: 40)),
                        Center(
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: colors.inputBorder,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(Icons.description_outlined, color: colors.primary, size: 32),
                          ),
                        ),

                        const SizedBox(height: 24),
                        // نصوص العنوان
                        Center(
                          child: Text(
                            "تحقق من هويتك",
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: colors.textMain),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Center(
                          child: Text(
                            "أرسلنا رمز مكون من 6 أرقام إلى",
                            style: TextStyle(color: colors.textSecondary, fontSize: 14),
                          ),
                        ),
                        Center(
                          child: Text(
                            widget.phoneNumber.isEmpty ? "07XX XXX XXXX" : widget.phoneNumber,
                            style: TextStyle(color: colors.textMain, fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Center(
                          child: Text(
                            "للتجربة: أدخل 123456",
                            style: TextStyle(color: colors.primary, fontSize: 12),
                          ),
                        ),
                        const SizedBox(height: 32),

                        // حقل إدخال الـ OTP (منع الـ Overflow هنا)
                        TextFormField(
                          controller: _otpController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          maxLength: 6,
                          style: TextStyle(
                            color: colors.textMain,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 8.0,
                          ),
                          onChanged: (value) {
                            setState(() {
                              _currentOtp = value.trim();
                            });
                          },
                          decoration: InputDecoration(
                            counterText: "",
                            hintText: "••••••",
                            hintStyle: TextStyle(color: colors.textSecondary, letterSpacing: 8.0),
                            filled: true,
                            fillColor: colors.inputBorder.withOpacity(0.2),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: colors.primary, width: 1),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // زر التأكيد المتفاعل
                        BlocBuilder<AuthBloc, AuthState>(
                          builder: (context, state) {
                            final isOtpComplete = _currentOtp.length == 6;
                            final isLoading = state is AuthLoading;

                            return SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isOtpComplete ? colors.primary : colors.inputBorder,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                  elevation: isOtpComplete ? 4 : 0,
                                ),
                                onPressed: isLoading
                                    ? null
                                    : () {
                                  if (isOtpComplete) {
                                    context.read<AuthBloc>().add(VerifyOtpRequested(_currentOtp));
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text("الرجاء إدخال رمز التحقق كاملاً المكون من 6 أرقام"),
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
                                  "تأكيد",
                                  style: TextStyle(
                                    color: isOtpComplete ? Colors.black : colors.textSecondary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),

                        // 💡 الـ Spacer سيعمل الآن بشكل صحيح بفضل IntrinsicHeight
                        const Spacer(),

                        // نص إعادة الإرسال في الأسفل
                        Center(
                          child: RichText(
                            text: TextSpan(
                              text: "لم تصلك الرسالة؟ ",
                              style: TextStyle(color: colors.textSecondary, fontSize: 13),
                              children: [
                                TextSpan(
                                  text: "إعادة الإرسال بعد 60s",
                                  style: TextStyle(color: colors.primary, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}