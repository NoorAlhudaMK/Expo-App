import 'package:expo_app/Features/Checkout/View/select_address_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../Core/Colors/app_colors.dart';
import '../../../Core/Radius/AppRadius.dart';
import '../../../Data/OrderModel.dart';
import '../../Cart/BLoC/cart_bloc.dart';
import '../../Cart/BLoC/cart_event.dart';
import '../../MainPage/BLoC/home_bloc.dart';
import '../../MainPage/BLoC/home_event.dart';
import '../../MainPage/View/main_home_page.dart';
import '../../PreviousOrders/BLoC/previous_orders_bloc.dart';
import '../../PreviousOrders/BLoC/previous_orders_event.dart';
import '../../Tracking/View/tracking_view.dart';
import '../BLoC/checkout_bloc.dart';
import '../BLoC/checkout_state.dart';

class CheckoutView extends StatefulWidget {
  final double finalPrice; // استلام المجموع الكلي من صفحة السلة ليعرض هنا أيضاً

  const CheckoutView({super.key, required this.finalPrice});

  @override
  State<CheckoutView> createState() => _CheckoutViewState();
}

class _CheckoutViewState extends State<CheckoutView> {
  final AppColors colors = AppColors();

  // التحكم في الخيارات المدخلة
  String _selectedPayment = 'نقداً عند الاستلام';
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _promoController = TextEditingController();

  // متغيرات جديدة يتم تعريفها في أعلى كلاس _CheckoutViewState لإدارة التاريخ والوقت المحدد
  String _deliveryType = 'الآن'; // الخيار الافتراضي: 'الآن' أو 'وقت لاحق'
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  // متغير جديد يُعرف في أعلى كلاس _CheckoutViewState لإدارة طريقة الدفع المحددة
  String _selectedPaymentMethod = 'نقداً عند الاستلام'; // الخيار الافتراضي

  bool _isPromoApplied = false;

  @override
  void dispose() {
    _addressController.dispose();
    _promoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: colors.scaffoldBackground,
          appBar: AppBar(
            backgroundColor: colors.scaffoldBackground,
            elevation: 0,
            scrolledUnderElevation: 0,
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back_ios_new,
                color: colors.textMain,
                size: 20,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              "إتمام الطلب",
              style: TextStyle(
                color: colors.textMain,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            centerTitle: true,
          ),
          body: Stack(
            children: [
              CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.paddingMd,
                      vertical: AppSizes.paddingSm,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        // 1. قسم عنوان التوصيل
                        _buildSectionHeader(
                          "عنوان التوصيل",
                          Icons.location_on_outlined,
                        ),
                        const SizedBox(height: AppSizes.paddingSm),
                        _buildAddressField(),

                        const SizedBox(height: AppSizes.paddingMd),

                        // 2. قسم وقت الاستلام
                        _buildSectionHeader(
                          "وقت الاستلام المفضّل",
                          Icons.access_time,
                        ),
                        const SizedBox(height: AppSizes.paddingSm),
                        _buildTimeSlotSelector(),

                        const SizedBox(height: AppSizes.paddingMd),

                        // 3. قسم طريقة الدفع
                        _buildSectionHeader(
                          "طريقة الدفع",
                          Icons.payment_outlined,
                        ),
                        const SizedBox(height: AppSizes.paddingSm),
                        _buildPaymentMethodSelector(),

                        const SizedBox(height: AppSizes.paddingMd),

                        // 4. قسم البروموكود
                        _buildSectionHeader(
                          "هل لديك كود خصم؟",
                          Icons.card_giftcard,
                        ),
                        const SizedBox(height: AppSizes.paddingSm),
                        _buildPromoCodeField(),

                        // مساحة أمان سفلية لكي لا يختفي المحتوى خلف الزر الثابت
                        const SizedBox(height: 120),
                      ]),
                    ),
                  ),
                ],
              ),

              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: _buildBottomConfirmButton(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: colors.primary),
        const SizedBox(width: AppSizes.paddingSm),
        Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: colors.textMain,
          ),
        ),
      ],
    );
  }

  // داخل كلاس صفحة CheckoutView المستقرة، نقوم باستبدال دالة _buildAddressField القديمة بالتالي:

  Widget _buildAddressField() {
    return BlocBuilder<CheckoutBloc, CheckoutState>(
      builder: (context, state) {
        bool hasAddress = state is AddressSavedSuccess;
        String titleText = hasAddress
            ? state.fullAddressLabel
            : "تحديد عنوان التوصيل";
        String subText = hasAddress
            ? state.detailedAddress
            : "انقري هنا لتحديد موقعك بدقة على الخريطة وإدخال تفاصيل الدار...";

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const SelectAddressView(),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(AppSizes.paddingMd),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppSizes.radiusLg),
              border: Border.all(
                color: hasAddress
                    ? colors.primary.withValues(alpha: 0.5)
                    : Colors.grey.shade100,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 6),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSizes.paddingSm),
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    hasAddress ? Icons.location_on : Icons.map_outlined,
                    color: colors.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: AppSizes.paddingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titleText,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: colors.textMain,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subText,
                        style: TextStyle(
                          fontSize: 11,
                          color: colors.textSecondary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: colors.textSecondary,
                  size: 14,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // خيارات اختيار وقت الاستلام

  // دالة تفاعلية لعرض خيارات وقت الاستلام
  Widget _buildTimeSlotSelector() {
    final bool isLaterSelected = _deliveryType == 'وقت لاحق';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // الخيار الأول: التوصيل الآن
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _deliveryType = 'الآن'),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSizes.paddingMd,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                    border: Border.all(
                      color: _deliveryType == 'الآن'
                          ? colors.primary
                          : Colors.grey.shade100,
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.flash_on_outlined,
                        color: _deliveryType == 'الآن'
                            ? colors.primary
                            : colors.textSecondary,
                        size: 22,
                      ),
                      const SizedBox(height: AppSizes.paddingSm),
                      Text(
                        "التوصيل الآن",
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: _deliveryType == 'الآن'
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                      Text(
                        "(خلال 30-45 دقيقة)",
                        style: TextStyle(
                          fontSize: 10,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(width: AppSizes.paddingMd), // 16 مسافة بين الكارتين
            // الخيار الثاني: جدولة لوقت لاحق
            Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() => _deliveryType = 'وقت لاحق');
                  // إذا لم يكن قد اختار تاريخاً بعد، نفتح له الكالندر تلقائياً لتسهيل التجربة
                  if (_selectedDate == null) {
                    _pickDateTime(context);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSizes.paddingMd,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                    border: Border.all(
                      color: isLaterSelected
                          ? colors.primary
                          : Colors.grey.shade100,
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.calendar_month_outlined,
                        color: isLaterSelected
                            ? colors.primary
                            : colors.textSecondary,
                        size: 22,
                      ),
                      const SizedBox(height: AppSizes.paddingSm),
                      Text(
                        "وقت لاحق",
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isLaterSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                      Text(
                        "(جدولة الطلب)",
                        style: TextStyle(
                          fontSize: 10,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),

        // حركة ناعمة: إذا اختار "وقت لاحق"، يظهر كرت مخصص لعرض وتعديل التاريخ والوقت المختار
        if (isLaterSelected) ...[
          const SizedBox(height: AppSizes.paddingSm), // 8
          GestureDetector(
            onTap: () => _pickDateTime(context),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.paddingMd,
                vertical: AppSizes.paddingSm * 1.5,
              ),
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                border: Border.all(
                  color: colors.primary.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.edit_calendar_outlined,
                        size: 18,
                        color: colors.primary,
                      ),
                      const SizedBox(width: AppSizes.paddingSm),
                      Text(
                        _selectedDate == null
                            ? "اضغطي لتحديد موعد الاستلام..."
                            : "الموعد: ${_selectedDate!.year}/${_selectedDate!.month}/${_selectedDate!.day} الساعة ${_selectedTime?.format(context) ?? ''}",
                        style: TextStyle(
                          fontSize: 12,
                          color: _selectedDate == null
                              ? colors.textSecondary
                              : colors.textMain,
                          fontWeight: _selectedDate == null
                              ? FontWeight.normal
                              : FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 12,
                    color: colors.primary,
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  // دالة مخصصة لفتح الكالندر (DatePicker) ثم ساعة التوقيت (TimePicker) بالتوالي
  Future<void> _pickDateTime(BuildContext context) async {
    // 1. فتح اختيار التاريخ
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(), // يمنع اختيار تواريخ قديمة في الماضي
      lastDate: DateTime.now().add(
        const Duration(days: 7),
      ), // السماح بالجدولة لمدة أسبوع قادم كمثال
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary:
                  colors.primary, // لون الكالندر الأساسي المتناسق مع التطبيق
              onPrimary: Colors.white,
              onSurface: colors.textMain,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      // 2. فتح اختيار الوقت مباشرة بعد اختيار التاريخ بنجاح
      if (!mounted) return;
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
        builder: (context, child) {
          return Theme(
            data: Theme.of(
              context,
            ).copyWith(colorScheme: ColorScheme.light(primary: colors.primary)),
            child: child!,
          );
        },
      );

      if (pickedTime != null) {
        // تحديث الواجهة بالبيانات الجديدة
        setState(() {
          _selectedDate = pickedDate;
          _selectedTime = pickedTime;
        });
      }
    }
  }

  // خيارات الدفع
  Widget _buildPaymentMethodSelector() {
    // تعريف قائمة طرق الدفع مع الأيقونات والنصوص الفرعية التوضيحية لتعزيز الـ UX
    final List<Map<String, dynamic>> paymentMethods = [
      {
        'id': 'نقداً عند الاستلام',
        'title': 'نقداً عند الاستلام',
        'subtitle': 'الدفع للمندوب فور استلام الطلب',
        'icon': Icons.money_rounded,
      },
      {
        'id': 'ماستر كارد',
        'title': 'Mastercard (•••• 4321)', // محاكاة بطاقة مخزنة مسبقاً
        'subtitle': 'بطاقتك الشخصية المرتبطة بحسابك',
        'icon': Icons.credit_card_rounded,
      },
      {
        'id': 'زين كاش',
        'title': 'محفظة زين كاش',
        'subtitle': 'الدفع السريع عبر بوابة زين كاش الرقمية',
        'icon': Icons.account_balance_wallet_rounded,
      },
    ];

    return Column(
      children: paymentMethods.map((method) {
        final bool isSelected = _selectedPaymentMethod == method['id'];

        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedPaymentMethod = method['id'] as String;
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(
              bottom: AppSizes.paddingSm,
            ), // 8 مسافة ثابتة بين خيارات القائمة
            padding: const EdgeInsets.all(
              AppSizes.paddingMd,
            ), // 16 مسافة داخلية مريحة للنقر
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(
                AppSizes.radiusLg,
              ), // 16.0 حواف متناسقة
              border: Border.all(
                color: isSelected ? colors.primary : Colors.grey.shade100,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: isSelected
                      ? colors.primary.withValues(alpha: 0.04)
                      : Colors.black.withValues(alpha: 0.01),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                // أيقونة طريقة الدفع داخل حاوية دائرية ناعمة
                Container(
                  padding: const EdgeInsets.all(AppSizes.paddingSm),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? colors.primary.withValues(alpha: 0.08)
                        : colors.scaffoldBackground,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    method['icon'] as IconData,
                    color: isSelected ? colors.primary : colors.textSecondary,
                    size: 22,
                  ),
                ),

                const SizedBox(
                  width: AppSizes.paddingMd,
                ), // 16 مسافة بين الأيقونة والنصوص
                // تفاصيل طريقة الدفع (العنوان والنص الفرعي)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        method['title'] as String,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: colors.textMain,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        method['subtitle'] as String,
                        style: TextStyle(
                          fontSize: 11,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                // مؤشر الاختيار الدائري الأنيق (Radio-like indicator)
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? colors.primary : Colors.grey.shade300,
                      width: isSelected
                          ? 5.5
                          : 1.5, // لعمل تأثير الدائرة الممتلئة داخلياً بشكل يدوي ناعم
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // حقل كود الخصم (Promo Code)
  Widget _buildPromoCodeField() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingSm,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _promoController,
              enabled: !_isPromoApplied,
              decoration: const InputDecoration(
                hintText: "أدخلي رمز الخصم هنا...",
                hintStyle: TextStyle(fontSize: 13, color: Colors.grey),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: AppSizes.paddingSm,
                ),
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _isPromoApplied ? Colors.green : colors.primary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.paddingMd,
              ),
            ),
            onPressed: () {
              if (_promoController.text.isNotEmpty) {
                setState(() => _isPromoApplied = !_isPromoApplied);
              }
            },
            child: Text(
              _isPromoApplied ? "تم التطبيق" : "تطبيق",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // زر التأكيد السفلي المدمج والمحمي بصرياً
  Widget _buildBottomConfirmButton() {
    final double calculatedFinalPrice = _isPromoApplied
        ? widget.finalPrice *
              0.9
        : widget.finalPrice;

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSizes.paddingMd,
        AppSizes.paddingSm,
        AppSizes.paddingMd,
        AppSizes.paddingMd * 1.5,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.primary,
          minimumSize: const Size(double.infinity, 54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          ),
          elevation: 0,
        ),
        onPressed: () {
          final checkoutState = context.read<CheckoutBloc>().state;
          if (checkoutState is! AddressSavedSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("الرجاء تحديد عنوان التوصيل على الخريطة أولاً"),
                behavior: SnackBarBehavior.floating,
              ),
            );
            return;
          }

          final cartState = context.read<CartBloc>().state;

          if (cartState.products.isNotEmpty) {
            final String newOrderId = "${1000 + DateTime.now().second}#";

            final String finalDeliveryAddress =
                "${checkoutState.fullAddressLabel} (${checkoutState.detailedAddress})";

            final newOrder = OrderModel(
              id: newOrderId,
              date: DateTime.now(),
              status: "تم الاستلام",
              driverName: "جاري البحث عن مندوب...",
              totalPrice: calculatedFinalPrice,
              // تحويل المنتجات الحقيقية في السلة إلى قائمة عناصر الطلب
              items: cartState.products.map((product) {
                final qty = cartState.items[product.id] ?? 1;
                return OrderItem(name: product.name, quantity: qty);
              }).toList(),
            );
            context.read<OrdersBloc>().add(AddOrder(newOrder));

            context.read<CartBloc>().add(ClearCart());

            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) {
                  context.read<HomeBloc>().add(ChangeTabEvent(0));

                  return MainHomePage();
                },
              ),
              (route) =>
                  false,
            );

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => OrderTrackingView(orderId: newOrderId),
              ),
            );
          }
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "تأكيد وطلب الآن",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Row(
              children: [
                Container(
                  width: 1,
                  height: 22,
                  color: Colors.white.withOpacity(0.3),
                ),
                const SizedBox(width: AppSizes.paddingSm),
                Text(
                  "${calculatedFinalPrice.toInt()} د.ع",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
