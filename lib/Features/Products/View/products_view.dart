import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:showcaseview/showcaseview.dart';
import '../../../Core/Colors/app_colors.dart';
import '../../../Data/ProductModel.dart';
import '../../Cart/BLoC/cart_bloc.dart';
import '../../Cart/BLoC/cart_event.dart';
import '../../Cart/BLoC/cart_state.dart';
import '../BLoC/products_bloc.dart';
import '../BLoC/products_event.dart';
import '../BLoC/products_state.dart';

class ProductsView extends StatefulWidget {
  const ProductsView({super.key});

  @override
  State<ProductsView> createState() => _ProductsViewState();
}

class _ProductsViewState extends State<ProductsView> {
  final AppColors colors = AppColors();
  String selectedFilter = 'الكل';
  String? selectedSubstitution = 'أي نوع مشابه';

  final GlobalKey _searchKey = GlobalKey();
  final GlobalKey _categoriesKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return ShowCaseWidget(
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: BlocBuilder<ProductsBloc, ProductsState>(
            builder: (context, state) {
              return Scaffold(
                backgroundColor: colors.scaffoldBackground,
                appBar: AppBar(
                  backgroundColor: colors.scaffoldBackground,
                  elevation: 0,
                  scrolledUnderElevation: 0,
                  centerTitle: false,
                  automaticallyImplyActions: false,
                  automaticallyImplyLeading: false,
                  title: Text(
                    'ويــــاك',
                    style: TextStyle(
                      color: colors.textMain,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  actions: [
                    IconButton(
                      onPressed: () {},
                      icon: Icon(Icons.notifications_active_outlined, color: colors.textMain, size: 26),
                    ),
                    const SizedBox(width: 4),
                  ],
                  bottom: PreferredSize(
                    preferredSize: const Size.fromHeight(70),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                      child: Showcase(
                        key: _searchKey,
                        title: 'البحث الذكي',
                        description: 'اكتب اللي تحتاجه ومساعدنا راح يتسوقلك أحسن الأنواع',
                        child: _buildSearchBar(),
                      ),
                    ),
                  ),
                ),
                body: _buildBody(state),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildBody(ProductsState state) {
    if (state is ProductsLoaded) {
      final isCategorySelected = state.selectedCategoryName != null;
      List<Product> displayedProducts = _processProducts(state);

      return LayoutBuilder(
        builder: (context, constraints) {
          int crossAxisCount = _getCrossAxisCount(constraints.maxWidth);

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // --- التصنيفات ---
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: _buildSectionTitle('التصنيفات', showViewAll: false),
                ),
              ),
              SliverToBoxAdapter(
                child: Showcase(
                  key: _categoriesKey,
                  title: 'تصنيف المنتجات',
                  description: 'اختار التصنيف الي تريده وحتظهرلك المنتجات',
                  child: _buildHorizontalCategories(state),
                ),
              ),

              if (!isCategorySelected) ...[
                // --- الصفحة الرئيسية ---
                const SliverToBoxAdapter(child: SizedBox(height: 8)),
                SliverToBoxAdapter(child: _buildPromoBanner(constraints.maxWidth)),

                const SliverToBoxAdapter(child: SizedBox(height: 16)),
                SliverToBoxAdapter(child: _buildSectionTitle('وصل حديثاً', showViewAll: true)),

                const SliverToBoxAdapter(child: SizedBox(height: 8)),
                SliverToBoxAdapter(child: _buildHorizontalProductList(displayedProducts.take(5).toList())),

                const SliverToBoxAdapter(child: SizedBox(height: 16)),
                SliverToBoxAdapter(child: _buildSectionTitle('عروض خاصة', showViewAll: true)),

                const SliverToBoxAdapter(child: SizedBox(height: 8)),
                SliverToBoxAdapter(child: _buildHorizontalProductList(displayedProducts.skip(5).toList())),
              ] else ...[
                const SliverToBoxAdapter(child: SizedBox(height: 8)),
                SliverToBoxAdapter(child: _buildMiniPromoBanner()),
                SliverToBoxAdapter(child: _buildFilterChips()),
                const SliverToBoxAdapter(child: SizedBox(height: 8)),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      childAspectRatio: 0.7,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    delegate: SliverChildBuilderDelegate(
                          (context, index) => _buildProductCard(context, displayedProducts[index]),
                      childCount: displayedProducts.length,
                    ),
                  ),
                ),
              ],
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          );
        },
      );
    }
    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildSearchBar() {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))],
      ),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'ابحث عن منتجاتك...',
          hintStyle: const TextStyle(fontSize: 14),
          prefixIcon: Icon(Icons.search, color: colors.mintAccent, size: 24),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, {bool showViewAll = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8), // مسافة جانبية 8
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: colors.textMain),
          ),
          if (showViewAll)
            Text(
              'عرض الكل',
              style: TextStyle(color: colors.primary, fontWeight: FontWeight.bold, fontSize: 13),
            ),
        ],
      ),
    );
  }

  Widget _buildHorizontalCategories(ProductsLoaded state) {
    return SizedBox(
      height: 135,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        scrollDirection: Axis.horizontal,
        itemCount: state.categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cat = state.categories[index];
          final bool isSelected = state.selectedCategoryName == cat.name;
          return GestureDetector(
            onTap: () => context.read<ProductsBloc>().add(SelectCategory(isSelected ? null : cat.name)),
            child: Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.white : Colors.white.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: isSelected ? colors.primary : Colors.transparent, width: 1.5),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Image.asset('assets/icons/${cat.name}.png',
                        errorBuilder: (c, e, s) => Icon(Icons.category, color: isSelected ? colors.primary : Colors.grey)),
                  ),
                ),
                const SizedBox(height: 4),
                Text(cat.name, style: TextStyle(fontSize: 11, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, Product product) {
    return BlocBuilder<CartBloc, CartState>(
      builder: (context, cartState) {
        final int quantity = cartState.items[product.id] ?? 0;
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.black.withOpacity(0.05)),
          ),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Center(child: Image.network(product.imageUrl, fit: BoxFit.contain))),
                    const SizedBox(height: 4),
                    Text(product.name, style: const TextStyle(fontSize: 13), maxLines: 1),
                    Text('${product.price.toInt()} د.ع', style: TextStyle(fontWeight: FontWeight.bold, color: colors.primary, fontSize: 13)),
                  ],
                ),
              ),
              Positioned(bottom: 6, left: 6, child: _buildCircularAddButton(context, product, quantity)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHorizontalProductList(List<Product> products) {
    return SizedBox(
      height: 200,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 8), // مسافة جانبية 8
        scrollDirection: Axis.horizontal,
        itemCount: products.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8), // مسافة بين العناصر 8
        itemBuilder: (context, index) => SizedBox(width: 140, child: _buildProductCard(context, products[index])),
      ),
    );
  }

  Widget _buildPromoBanner(double width) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [colors.goldAccent.withOpacity(0.4), colors.goldAccent.withOpacity(0.2)]),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('أول طلب توصيله مجاني', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text('وفر الوقت والجهد مع ويــــاك', style: TextStyle(fontSize: 12, color: colors.textMain.withOpacity(0.7))),
              ],
            ),
          ),
          // SizedBox(
          //   width: 75,
          //   height: 75,
          //   child: Image.asset(
          //     "assets/icons/bee_logo.png",
          //     fit: BoxFit.contain,
          //   ),
          // ),
          Icon(Icons.delivery_dining_rounded, size: 50, color: colors.primary),
        ],
      ),
    );
  }

  List<Product> _processProducts(ProductsLoaded state) {
    List<Product> products = state.selectedCategoryName == null
        ? state.categories.expand((cat) => cat.products).toList()
        : state.categories.firstWhere((cat) => cat.name == state.selectedCategoryName).products;
    if (selectedFilter == 'الأرخص أولاً') products.sort((a, b) => a.price.compareTo(b.price));
    return products;
  }

  int _getCrossAxisCount(double width) {
    if (width > 900) return 4;
    if (width > 600) return 3;
    return 2;
  }

  Widget _buildMiniPromoBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(color: colors.goldAccent.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.stars, color: Colors.orange, size: 14),
          SizedBox(width: 6),
          Text('توصيل مجاني لأول طلب!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = ['الكل', 'الأكثر طلباً', 'الأرخص أولاً', 'عروض فقط'];
    return SizedBox(
      height: 60,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final f = filters[index];
          final bool isSelected = selectedFilter == f;
          return FilterChip(
            label: Text(f),
            labelStyle: TextStyle(
              color: isSelected ? colors.primary : Colors.black87,
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
            selected: isSelected,
            onSelected: (val) => setState(() => selectedFilter = f),
            backgroundColor: Colors.white,
            selectedColor: colors.primary.withOpacity(0.1),
            checkmarkColor: colors.primary,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: BorderSide(
                color: isSelected ? colors.primary : Colors.black12,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCircularAddButton(BuildContext context, Product product, int quantity) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: quantity == 0
          ? GestureDetector(
        onTap: () => context.read<CartBloc>().add(AddToCart(product)),
        child: Container(
          key: const ValueKey('add_btn'),
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: colors.primary,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.add, color: Colors.white, size: 22),
        ),
      )
          : Container(
        key: const ValueKey('qty_controls'),
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        decoration: BoxDecoration(
          color: colors.primary,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: () => context.read<CartBloc>().add(AddToCart(product)),
              child: const Icon(Icons.add, color: Colors.white, size: 18),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                '$quantity',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            GestureDetector(
              onTap: () => context.read<CartBloc>().add(DecrementItem(product)),
              child: const Icon(Icons.remove, color: Colors.white, size: 18),
            ),
          ],
        ),
      ),
    );
  }
}