import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../Core/Colors/app_colors.dart';
import '../BLoC/auth_bloc.dart';
import '../BLoC/auth_event.dart';

class PersonalInfoView extends StatefulWidget {
  const PersonalInfoView({super.key});

  @override
  State<PersonalInfoView> createState() => _PersonalInfoViewState();
}

class _PersonalInfoViewState extends State<PersonalInfoView> {
  final colors = AppColors();
  final _nameController = TextEditingController();
  final _idController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _idController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: colors.scaffoldBackground,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                // مؤشر التقدم العلوي
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "إعداد الملف الشخصي",
                      style: TextStyle(
                        color: colors.textMain,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                // const SizedBox(height: 8),
                // LinearProgressIndicator(
                //   value: 0.5,
                //   backgroundColor: colors.inputFill,
                //   color: colors.primary,
                // ),
                const SizedBox(height: 40),
                Text(
                  "هويتك الشخصية",
                  style: TextStyle(
                    color: colors.textMain,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                // const SizedBox(height: 4),
                // Text(
                //   "ستظهر هذه المعلومات للعملاء عند استلام طلبهم",
                //   style: TextStyle(color: colors.textSecondary, fontSize: 13),
                // ),
                const SizedBox(height: 24),

                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          color: colors.primary,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const Center(
                          child: Text(
                            "ك",
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _colorDot(colors.primary, isSelected: true),
                          _colorDot(Colors.blue),
                          _colorDot(Colors.orange),
                          _colorDot(Colors.purpleAccent),
                          _colorDot(Colors.pinkAccent),
                        ],
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // حقل الاسم الكامل
                Text("   الاسم الكامل *", style: TextStyle(color: colors.textSecondary)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nameController,
                  style: TextStyle(color: colors.textMain),
                  decoration: InputDecoration(
                    hintText: "مثال: أحمد محمد الجميلي",
                    hintStyle: TextStyle(color: colors.textSecondary),
                    filled: true,
                    fillColor: colors.inputFill,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                Text(
                  "البريد الاكتروني",
                  style: TextStyle(color: colors.textSecondary),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _idController,
                  style: TextStyle(color: colors.textMain),
                  decoration: InputDecoration(
                    hintText: "test@user.com",
                    hintStyle: TextStyle(color: colors.textSecondary),
                    filled: true,
                    fillColor: colors.inputFill,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                // 🛠️ تم استبدال الـ Spacer بمسافة ثابتة وآمنة لحل مشكلة الشاشة السوداء نهائياً
                const SizedBox(height: 48),

                // زر التالي
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    onPressed: () {
                      if (_nameController.text.trim().isEmpty || _idController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("يرجى ملء جميع الحقول أولاً")),
                        );
                        return;
                      }
                      context.read<AuthBloc>().add(SavePersonalInfoRequested(
                        fullName: _nameController.text.trim(),
                        nationalId: _idController.text.trim(),
                      ));
                    },
                    child: const Text(
                      "التالي",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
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

  Widget _colorDot(Color color, {bool isSelected = false}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6),
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: isSelected ? Border.all(color: Colors.white, width: 2) : null,
      ),
    );
  }
}