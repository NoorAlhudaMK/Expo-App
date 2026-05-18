import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../Core/Colors/app_colors.dart';
import '../../../Core/Radius/AppRadius.dart';
import '../BLoC/checkout_bloc.dart';
import '../BLoC/checkout_event.dart';

class SelectAddressView extends StatefulWidget {
  const SelectAddressView({super.key});

  @override
  State<SelectAddressView> createState() => _SelectAddressViewState();
}

class _SelectAddressViewState extends State<SelectAddressView> {
  final AppColors colors = AppColors();

  // التحكم بالحقول
  final _addressNameController = TextEditingController();
  final _buildingNameController = TextEditingController();
  final _apartmentController = TextEditingController();
  final _buildingNumController = TextEditingController();
  final _landmarkController = TextEditingController();

  @override
  void dispose() {
    _addressNameController.dispose();
    _buildingNameController.dispose();
    _apartmentController.dispose();
    _buildingNumController.dispose();
    _landmarkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: colors.scaffoldBackground,
        appBar: AppBar(
          backgroundColor: colors.scaffoldBackground,
          elevation: 0,
          title: Text("تحديد العنوان على الخريطة", style: TextStyle(color: colors.textMain, fontSize: 18, fontWeight: FontWeight.bold)),
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios_new, color: colors.textMain, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Column(
          children: [
            // الجزء العلوي: محاكي الخريطة (Map Placeholder)
            Expanded(
              flex: 4,
              child: Container(
                width: double.infinity,
                color: colors.primary.withValues(alpha: 0.08),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.map_outlined, size: 48, color: colors.primary),
                      const SizedBox(height: AppSizes.paddingSm),
                      Text("هنا يتم عرض الخريطة (Google Maps)", style: TextStyle(color: colors.textSecondary, fontSize: 13)),
                    ],
                  ),
                ),
              ),
            ),

            // الجزء السفلي: فورم إدخال البيانات بالتفصيل داخل شيت منبثق مدمج ومريح للتدوين
            Expanded(
              flex: 6,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(AppSizes.radiusLg),
                    topRight: Radius.circular(AppSizes.radiusLg),
                  ),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -3))],
                ),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(AppSizes.paddingMd),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("تفاصيل العنوان الإضافية", style: TextStyle(fontWeight: FontWeight.bold, color: colors.textMain, fontSize: 15)),
                      const SizedBox(height: AppSizes.paddingMd),

                      _buildInputField(_addressNameController, "اسم العنوان (مثال: البيت، العمل)", Icons.bookmark_border),
                      const SizedBox(height: AppSizes.paddingSm),

                      Row(
                        children: [
                          Expanded(child: _buildInputField(_buildingNameController, "اسم المبنى", Icons.apartment)),
                          const SizedBox(width: AppSizes.paddingSm),
                          Expanded(child: _buildInputField(_buildingNumController, "رقم العمارة", Icons.numbers)),
                        ],
                      ),
                      const SizedBox(height: AppSizes.paddingSm),

                      _buildInputField(_apartmentController, "رقم الشقة / الطابق", Icons.door_front_door_outlined),
                      const SizedBox(height: AppSizes.paddingSm),

                      _buildInputField(_landmarkController, "أقرب نقطة دالة للموقع", Icons.assistant_navigation),
                      const SizedBox(height: AppSizes.paddingMd),

                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.primary,
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.radiusMd)),
                          elevation: 0,
                        ),
                        onPressed: _submitAddress,
                        child: const Text("حفظ وتأكيد العنوان", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                      ),
                    ],
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(TextEditingController controller, String hint, IconData icon) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
        prefixIcon: Icon(icon, size: 18, color: colors.textSecondary),
        filled: true,
        fillColor: colors.scaffoldBackground.withValues(alpha: 0.5),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSizes.radiusMd), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingMd, vertical: AppSizes.paddingSm),
      ),
    );
  }

  void _submitAddress() {
    if (_addressNameController.text.isEmpty || _landmarkController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("الرجاء ملء اسم العنوان والنقطة الدالة على الأقل")));
      return;
    }

    // إرسال البيانات للـ BLoC (قيم الـ Lat/Lng افتراضية للمثال)
    context.read<CheckoutBloc>().add(SaveAddressEvent(
      addressName: _addressNameController.text,
      buildingName: _buildingNameController.text,
      apartmentNumber: _apartmentController.text,
      buildingNumber: _buildingNumController.text,
      nearestLandmark: _landmarkController.text,
      latitude: 33.3152,
      longitude: 44.3661,
    ));

    Navigator.pop(context); // العودة التلقائية لصفحة الخروج
  }
}