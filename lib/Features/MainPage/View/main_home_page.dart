import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';

import '../../../Core/Colors/app_colors.dart';
import '../../Cart/View/cart_view.dart';
import '../../PreviousOrders/View/previous_orders_view.dart';
import '../../Products/View/products_view.dart';
import '../../Profile/View/profile_view.dart';
import '../BLoC/home_bloc.dart';
import '../BLoC/home_event.dart';
import '../BLoC/home_state.dart';

import '../../Cart/BLoC/cart_bloc.dart';
import '../../Cart/BLoC/cart_state.dart';

class MainHomePage extends StatelessWidget {
  MainHomePage({super.key});

  final List<Widget> _pages = [
    const ProductsView(),
    CartView(),
    const PreviousOrdersView(),
    const ProfileView(),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = AppColors();

    // نغلف الصفحة بـ BlocBuilder الخاص بالـ Home لتحديد التنقل أولاً
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, homeState) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: SafeArea(
            child: Scaffold(
              backgroundColor: colors.scaffoldBackground,
              body: _pages[homeState.currentIndex],
              bottomNavigationBar: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  // نغلف الـ SalomonBottomBar بـ BlocBuilder الخاص بالسلة لمراقبة الـ State باستمرار
                  child: BlocBuilder<CartBloc, CartState>(
                    builder: (context, cartState) {
                      final int uniqueProductsCount = cartState.products.length;

                      return SalomonBottomBar(
                        currentIndex: homeState.currentIndex,
                        onTap: (index) {
                          context.read<HomeBloc>().add(ChangeTabEvent(index));
                        },
                        selectedItemColor: colors.primary,
                        unselectedItemColor: colors.textSecondary,
                        items: [
                          /// 1. الرئسية
                          SalomonBottomBarItem(
                            icon: const Icon(Icons.home_outlined),
                            title: const Text("قائمتي", style: TextStyle(fontWeight: FontWeight.bold)),
                            selectedColor: colors.primary,
                          ),

                          /// 2. السلة (مع الـ Badge المتحرك فوق الأيقونة مباشرة)
                          SalomonBottomBarItem(
                            icon: Stack(
                              clipBehavior: Clip.none, // للسماح للـ Badge بالخروج قليلاً فوق حدود الأيقونة
                              children: [
                                const Icon(Icons.shopping_cart_outlined),
                                Positioned(
                                  top: -6,
                                  right: -8,
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 300),
                                    transitionBuilder: (Widget child, Animation<double> animation) {
                                      return ScaleTransition(
                                        scale: animation,
                                        child: FadeTransition(opacity: animation, child: child),
                                      );
                                    },
                                    child: uniqueProductsCount > 0
                                        ? Container(
                                      key: ValueKey<int>(uniqueProductsCount),
                                      padding: const EdgeInsets.all(4),
                                      constraints: const BoxConstraints(
                                        minWidth: 16,
                                        minHeight: 16,
                                      ),
                                      decoration: const BoxDecoration(
                                        color: Colors.orange,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Text(
                                        '$uniqueProductsCount',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    )
                                        : const SizedBox.shrink(key: ValueKey<int>(0)),
                                  ),
                                ),
                              ],
                            ),
                            title: const Text("سلتي", style: TextStyle(fontWeight: FontWeight.bold)),
                            selectedColor: colors.primary,
                          ),

                          /// 3. الطلبات
                          SalomonBottomBarItem(
                            icon: const Icon(Icons.format_list_bulleted_outlined),
                            title: const Text("طلباتي", style: TextStyle(fontWeight: FontWeight.bold)),
                            selectedColor: colors.primary,
                          ),

                          /// 4. الحساب
                          SalomonBottomBarItem(
                            icon: const Icon(Icons.person_outlined),
                            title: const Text("حسابي", style: TextStyle(fontWeight: FontWeight.bold)),
                            selectedColor: colors.primary,
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}