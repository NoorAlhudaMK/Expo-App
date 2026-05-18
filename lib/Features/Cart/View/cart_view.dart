import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';



import '../../../Core/Colors/app_colors.dart';
import '../../../Core/FormattedDateTime/formatted_price.dart';
import '../../../Core/Radius/AppRadius.dart';
import '../../../Data/OrderModel.dart';
import '../../../Data/ProductModel.dart';
import '../../Checkout/View/checkout_view.dart';
import '../../PreviousOrders/BLoC/previous_orders_bloc.dart';
import '../../PreviousOrders/BLoC/previous_orders_event.dart';
import '../../Tracking/View/tracking_view.dart';
import '../BLoC/cart_bloc.dart';
import '../BLoC/cart_event.dart';
import '../BLoC/cart_state.dart';

class CartView extends StatelessWidget {
  CartView({super.key});
  final AppColors colors = AppColors();

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocBuilder<CartBloc, CartState>(
        builder: (context, state) {
          final bool isCartEmpty = state.products.isEmpty;

          return Scaffold(
            backgroundColor: colors.scaffoldBackground,
            appBar: AppBar(
              backgroundColor: colors.scaffoldBackground,
              elevation: 0,
              scrolledUnderElevation: 0,
              centerTitle: false,
              automaticallyImplyActions: false,
              automaticallyImplyLeading: false,
              title: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingSm),
                child: Text(
                  "سلة التسوق",
                  style: TextStyle(
                    color: colors.textMain,
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                  ),
                ),
              ),
            ),
            body: isCartEmpty ? _buildEmptyState() : _buildResponsiveBody(state, context),
          );
        },
      ),
    );
  }

  Widget _buildResponsiveBody(CartState state, BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double horizontalPadding = constraints.maxWidth > 800
            ? constraints.maxWidth * 0.2
            : AppSizes.paddingMd; // 16.0

        return Stack(
          children: [
            CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // قائمة المنتجات داخل السلة
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      AppSizes.paddingMd,
                      horizontalPadding,
                      AppSizes.paddingSm
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                          (context, index) {
                        final product = state.products[index];
                        final qty = state.items[product.id] ?? 0;
                        return _buildCartItem(context, product, qty);
                      },
                      childCount: state.products.length,
                    ),
                  ),
                ),
                // لافتة التوفير وتفاصيل الفاتورة
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      children: [
                        _buildSavingBanner(state),
                        const SizedBox(height: AppSizes.paddingMd), // 16
                        _buildInvoiceDetails(state),
                        const SizedBox(height: 100), // مساحة كافية ومحسوبة تمنع تداخل الكروت مع الزر السفلي العائم
                      ],
                    ),
                  ),
                ),
              ],
            ),
            // زر التأكيد السفلي الملتصق بالخلفية البيضاء المحمية
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildBottomButtonResponsive(context, horizontalPadding),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCartItem(BuildContext context, Product product, int qty) {
    final double totalProductPrice = product.price * qty;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.paddingSm), // 8 مسافة متناسقة بين الكروت
      padding: const EdgeInsets.all(AppSizes.paddingSm), // 8 لتعزيز الطابع المينيمال النظيف
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg), // 16.0
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2)
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.radiusMd), // 12.0
            child: Container(
              width: 80,
              height: 80,
              color: colors.primary.withOpacity(0.06),
              child: Image.network(
                product.imageUrl,
                fit: BoxFit.contain,
                errorBuilder: (c, e, s) => Icon(Icons.shopping_basket, color: colors.textSecondary),
              ),
            ),
          ),
          const SizedBox(width: AppSizes.paddingMd), // 16
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        product.name,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () => context.read<CartBloc>().add(RemoveFromCart(product)),
                      icon: Icon(Icons.delete_outline, color: colors.deleteBtnBg, size: 22),
                    ),
                  ],
                ),
                const Text("علبة", style: TextStyle(color: Colors.grey, fontSize: 11)),
                const SizedBox(height: AppSizes.paddingSm), // 8
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "${formatPrice(totalProductPrice)} د.ع",
                      style: TextStyle(color: colors.primary, fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    _buildQtySelector(context, product, qty),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQtySelector(BuildContext context, Product product, int qty) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(AppSizes.radiusMd), // 12.0
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _qtyBtn(Icons.remove, () => context.read<CartBloc>().add(DecrementItem(product))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingSm), // 8
            child: Text("$qty", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          ),
          _qtyBtn(Icons.add, () => context.read<CartBloc>().add(AddToCart(product)), isAdd: true),
        ],
      ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap, {bool isAdd = false}) {
    return IconButton(
      constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
      padding: EdgeInsets.zero,
      splashRadius: 16,
      icon: Icon(icon, size: 16, color: colors.textMain),
      onPressed: onTap,
    );
  }

  Widget _buildInvoiceDetails(CartState state) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingMd), // 16
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg), // 16.0
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        children: [
          _rowInvoice("إجمالي المنتجات", "${formatPrice(state.subTotal)} د.ع"),
          const SizedBox(height: AppSizes.paddingSm), // 8
          _rowInvoice("أجرة التوصيل", "1,500 د.ع"),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSizes.paddingSm), // 8
            child: Divider(height: 1, thickness: 0.5),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("المجموع الكلي", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text(
                "${formatPrice(state.subTotal + 1500)} د.ع",
                style: TextStyle(fontSize: 18, color: colors.primary, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSavingBanner(CartState state) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingMd), // 16
      decoration: BoxDecoration(
        color: colors.goldAccent.withOpacity(0.12),
        borderRadius: BorderRadius.circular(AppSizes.radiusLg), // 16.0
        border: Border.all(color: colors.goldAccent.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          Icon(Icons.bolt, color: colors.goldAccent, size: 26),
          const SizedBox(width: AppSizes.paddingSm), // 8
          Expanded(
            child: Text(
              "أنت توفر ${10 * state.products.length} دقيقة من وقتك بطلبك الموحد!",
              style: TextStyle(color: colors.textMain, fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButtonResponsive(BuildContext context, double horizontalPadding) {
    final cartState = context.read<CartBloc>().state;
    final int totalItems = cartState.items.values.fold(0, (sum, qty) => sum + qty);
    final double finalPrice = cartState.subTotal + 1500; // الحساب الكلي مع التوصيل

    return Container(
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        AppSizes.paddingSm,
        horizontalPadding,
        AppSizes.paddingMd * 1.5, // مسافة أمان مريحة للهواتف الحديثة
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
          minimumSize: const Size(double.infinity, 54), // زيادة الارتفاع قليلاً لتستوعب البيانات بجانب النص
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          ),
          elevation: 0,
        ),
        onPressed: () => _handleConfirmOrder(context),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween, // لتوزيع النص على الطرفين
          children: [
            // الجانب الأيمن: نص الإجراء الرئيسي
            const Text(
              "تأكيد الطلب والانتقال للدفع",
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
            ),

            // الجانب الأيسر: ملخص السعر وعدد المواد (معزول بصرياً بفاصل عمودي خفيف)
            Row(
              children: [
                Container(
                  width: 1,
                  height: 24,
                  color: Colors.white.withOpacity(0.3), // فاصل ناعم
                ),
                const SizedBox(width: AppSizes.paddingSm),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end, // محاذاة النصوص لليمين
                  children: [
                    Text(
                      "${formatPrice(finalPrice)} د.ع",
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      "$totalItems ${totalItems > 10 ? 'مادة' : 'مواد'}",
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _handleConfirmOrder(BuildContext context) {


    final cartState = context.read<CartBloc>().state;
    Navigator.push(context, MaterialPageRoute(builder: (context) => CheckoutView(finalPrice: cartState.subTotal + 1500)));

    // if (cartState.products.isNotEmpty) {
    //   final String newOrderId = "${1000 + DateTime.now().second}#";
    //   final newOrder = OrderModel(
    //     id: newOrderId,
    //     date: DateTime.now(),
    //     status: "تم الاستلام",
    //     driverName: "جاري البحث...",
    //     totalPrice: cartState.subTotal + 1500,
    //     items: cartState.products.map((p) => OrderItem(name: p.name, quantity: cartState.items[p.id]!)).toList(),
    //   );
    //
    //   context.read<OrdersBloc>().add(AddOrder(newOrder));
    //   context.read<CartBloc>().add(ClearCart());
    //
    //   Navigator.push(context, MaterialPageRoute(builder: (context) => OrderTrackingView(orderId: newOrderId)));
    // }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingMd),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Opacity(opacity: 0.4, child: Icon(Icons.shopping_basket_outlined, size: 100, color: colors.primary)),
            const SizedBox(height: AppSizes.paddingMd), // 16
            const Text("السلة فارغة", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: AppSizes.paddingSm), // 8
            const Text("ابدئي بإضافة بعض المنتجات اللذيذة!", style: TextStyle(color: Colors.grey, fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _rowInvoice(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }
}