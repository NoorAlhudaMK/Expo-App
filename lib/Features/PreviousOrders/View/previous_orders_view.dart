import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' as intl;

import '../../../Core/Colors/app_colors.dart';
import '../../../Data/OrderModel.dart';
import '../../Tracking/View/tracking_view.dart';
import '../BLoC/previous_orders_bloc.dart';
import '../BLoC/previous_orders_state.dart';

class PreviousOrdersView extends StatefulWidget {
  const PreviousOrdersView({super.key});

  @override
  State<PreviousOrdersView> createState() => _PreviousOrdersViewState();
}

class _PreviousOrdersViewState extends State<PreviousOrdersView> {
  final AppColors colors = AppColors();

  final Set<String> _expandedOrderIds = {};

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: colors.scaffoldBackground,
        appBar: _buildAppBar(),
        body: BlocBuilder<OrdersBloc, OrdersState>(
          builder: (context, state) {
            if (state is OrdersLoaded) {
              return LayoutBuilder(
                builder: (context, constraints) {

                  if (constraints.maxWidth > 900) {
                    return _buildGridOrders(state.orders, constraints.maxWidth);
                  }
                  // للموبايل يتم العرض كقائمة عمودية بسيطة
                  return _buildListOrders(state.orders);
                },
              );
            }
            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }

  // --- الهيكل الرئيسي (Responsive) ---

  Widget _buildListOrders(List<OrderModel> orders) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      itemCount: orders.length,
      itemBuilder: (context, index) => _buildOrderCard(orders[index]),
    );
  }

  Widget _buildGridOrders(List<OrderModel> orders, double maxWidth) {
    return GridView.builder(
      padding: EdgeInsets.symmetric(horizontal: maxWidth * 0.1, vertical: 30),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 24,
        mainAxisSpacing: 24,
        mainAxisExtent: 380, // ارتفاع تقريبي للشاشات الكبيرة
      ),
      itemCount: orders.length,
      itemBuilder: (context, index) => _buildOrderCard(orders[index]),
    );
  }

  // --- ويدجت الكارد (Dynamic Height) ---

  Widget _buildOrderCard(OrderModel order) {
    final bool isReceived = order.status == "تم الاستلام";
    final bool isExpanded = _expandedOrderIds.contains(order.id);

    // منطق عرض المزيد: إذا لم يكن موسعاً، اعرض 3 منتجات فقط
    final displayItems = isExpanded
        ? order.items
        : order.items.take(3).toList();

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // لجعل الكارد يتمدد حسب المحتوى
        children: [
          // 1. الجزء العلوي: رقم الطلب والحالة
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "طلب #${order.id}",
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      intl.DateFormat('d MMMM yyyy').format(order.date),
                      style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                    ),
                  ],
                ),
                _buildStatusBadge(order.status, isReceived),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 0.5),

          // 2. قائمة المنتجات (Flexible)
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                ...displayItems.map((item) => _buildProductItem(item)).toList(),

                // زر عرض المزيد / عرض أقل
                if (order.items.length > 3)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          isExpanded
                              ? _expandedOrderIds.remove(order.id)
                              : _expandedOrderIds.add(order.id);
                        });
                      },
                      child: Row(
                        children: [
                          Text(
                            isExpanded ? "عرض أقل" : "عرض المزيد (+${order.items.length - 3})",
                            style: TextStyle(
                              color: colors.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          Icon(
                            isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                            color: colors.primary,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 0.5),

          // 3. الجزء السفلي: السعر والأزرار
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("إجمالي المبلغ", style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
                    const SizedBox(height: 2),
                    Text(
                      "${_formatPrice(order.totalPrice)} د.ع",
                      style: TextStyle(color: colors.primary, fontWeight: FontWeight.w900, fontSize: 18),
                    ),
                  ],
                ),
                _buildActionButtons(order, isReceived),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- عناصر فرعية ---

  Widget _buildStatusBadge(String status, bool isReceived) {
    final Color color = isReceived ? const Color(0xFF2196F3) : const Color(0xFF4CAF50);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        status,
        style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11),
      ),
    );
  }

  Widget _buildProductItem(dynamic item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              item.name,
              style: TextStyle(color: colors.textMain, fontSize: 14),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            "x${item.quantity}",
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(OrderModel order, bool isReceived) {
    return Row(
      children: [
        if (isReceived)
          _actionBtn(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => OrderTrackingView(orderId: order.id)),
            ),
            icon: Icons.location_on_outlined,
            label: "تتبع",
            color: colors.primary,
          ),
        const SizedBox(width: 10),
        _actionBtn(
          onTap: () {}, // منطق إعادة الطلب
          icon: Icons.refresh_rounded,
          label: "إعادة",
          color: colors.goldAccent,
        ),
      ],
    );
  }

  Widget _actionBtn({required VoidCallback onTap, required IconData icon, required String label, required Color color}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: colors.scaffoldBackground,
      elevation: 0,
      centerTitle: false,
      title: Text(
        "طلباتي السابقة",
        style: TextStyle(color: colors.textMain, fontWeight: FontWeight.w900, fontSize: 22),
      ),
      automaticallyImplyActions: false,
      automaticallyImplyLeading: false,
      actions: [
        BlocBuilder<OrdersBloc, OrdersState>(
          builder: (context, state) {
            String count = (state is OrdersLoaded) ? "${state.orders.length} طلب" : "0 طلب";
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: colors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.primary.withOpacity(0.2)),
              ),
              child: Center(
                child: Text(
                  count,
                  style: TextStyle(color: colors.primary, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  String _formatPrice(double price) {
    return price.toInt().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
    );
  }
}