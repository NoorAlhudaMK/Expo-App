import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../Core/Colors/app_colors.dart';
import '../BLoC/auth_bloc.dart';
import '../BLoC/auth_event.dart';
import '../BLoC/auth_state.dart';

class VehicleDetailsView extends StatefulWidget {
  const VehicleDetailsView({super.key});

  @override
  State<VehicleDetailsView> createState() => _VehicleDetailsViewState();
}

class _VehicleDetailsViewState extends State<VehicleDetailsView> {
  final colors = AppColors();
  final _plateController = TextEditingController();
  String _selectedType = "سيارة خاصة";

  @override
  void dispose() {
    _plateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthRegistrationSuccess) {
            ///TODO: Change this line!!!
            Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
          } else if (state is AuthBackToPersonalInfo) {
            Navigator.pop(context);
          } else if (state is AuthFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage), backgroundColor: Colors.red),
            );
          }
        },
        child: Scaffold(
          backgroundColor: colors.scaffoldBackground,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("إعداد الملف الشخصي", style: TextStyle(color: colors.textMain, fontSize: 16, fontWeight: FontWeight.bold)),
                      Text("2/2", style: TextStyle(color: colors.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: 1.0,
                    backgroundColor: colors.primary,
                    color: colors.primary,
                  ),
                  const SizedBox(height: 40),

                  Text("تفاصيل المركبة", style: TextStyle(color: colors.textMain, fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text("معلومات مركبتك لتتمكن من استلام الطلبات", style: TextStyle(color: colors.textSecondary, fontSize: 13)),
                  const SizedBox(height: 32),

                  // حقل رقم اللوحة
                  Text("رقم اللوحة", style: TextStyle(color: colors.textSecondary)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _plateController,
                    style: TextStyle(color: colors.textMain),
                    decoration: InputDecoration(
                      hintText: "مثال: ب.م 1234",
                      hintStyle: TextStyle(color: colors.primary),
                      filled: true,
                      fillColor: colors.inputFill,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text("نوع المركبة", style: TextStyle(color: colors.textSecondary)),
                  const SizedBox(height: 12),

                  // شبكة أنواع المركبات الثابتة والآمنة
                  Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: _buildVehicleTypeCard("سيارة خاصة")),
                          const SizedBox(width: 12),
                          Expanded(child: _buildVehicleTypeCard("دراجة نارية")),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: _buildVehicleTypeCard("سيارة نقل خفيف")),
                          const SizedBox(width: 12),
                          Expanded(child: _buildVehicleTypeCard("سيارة SUV")),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0D1527),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.blue.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, color: Colors.blue, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            "ستخضع بياناتك للمراجعة من فريق وياك قبل تفعيل حسابك. قد تستغرق المراجعة 24 ساعة.",
                            style: TextStyle(color: Colors.blue.shade200, fontSize: 12, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // أزرار التحكم السفلية (إتمام التسجيل ورجوع)
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: SizedBox(
                          height: 56,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colors.primary,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                            ),
                            onPressed: () {
                              if (_plateController.text.trim().isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text("يرجى إدخال رقم اللوحة أولاً")),
                                );
                                return;
                              }
                              context.read<AuthBloc>().add(RegisterVehicleRequested(
                                plateNumber: _plateController.text.trim(),
                                vehicleType: _selectedType,
                              ));
                            },
                            child: const Text("إتمام التسجيل", style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 56,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: colors.primary, width: 1.5),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                            ),
                            onPressed: () {
                              context.read<AuthBloc>().add(BackToPersonalInfoRequested());
                            },
                            child: Text("رجوع", style: TextStyle(color: colors.textSecondary, fontSize: 16)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVehicleTypeCard(String type) {
    final isSelected = _selectedType == type;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedType = type;
        });
      },
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          color: colors.primary,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isSelected ? colors.primary : Colors.transparent, width: 2),
        ),
        child: Center(
          child: Text(
            type,
            style: TextStyle(
                color: isSelected ? colors.primary : colors.textSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal
            ),
          ),
        ),
      ),
    );
  }
}