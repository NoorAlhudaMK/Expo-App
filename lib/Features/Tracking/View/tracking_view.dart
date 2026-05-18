import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../Core/Colors/app_colors.dart';
import '../BLoC/tracking_bloc.dart';
import '../BLoC/tracking_event.dart';
import '../BLoC/tracking_state.dart';

class OrderTrackingView extends StatelessWidget {
  final String orderId;
  OrderTrackingView({super.key, required this.orderId});

  final AppColors colors = AppColors();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TrackingBloc()..add(GetTrackingDetails(orderId)),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: SafeArea(
          child: Scaffold(
            backgroundColor: colors.scaffoldBackground,
            appBar: _buildAppBar(context),
            body: BlocBuilder<TrackingBloc, TrackingState>(
              builder: (context, state) {
                if (state is TrackingLoaded) {
                  return LayoutBuilder(
                      builder: (context, constraints) {
                        // حساب العرض المناسب لضمان الـ Responsiveness على جميع الأجهزة
                        double maxWidth = constraints.maxWidth > 700 ? 600 : constraints.maxWidth;
          
                        return Center(
                          child: SizedBox(
                            width: maxWidth,
                            child: SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildMapSection(state.driverName),
                                  const SizedBox(height: 24),
                                  _buildStatusTimeline(state.currentStep),
                                  const SizedBox(height: 24),
                                  _buildGuaranteeBanner(),
                                  const SizedBox(height: 24),
                                  _buildContactButtons(constraints.maxWidth),
                                ],
                              ),
                            ),
                          ),
                        );
                      }
                  );
                }
                return const Center(child: CircularProgressIndicator());
              },
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      title: Text(
        "تتبع الطلب #$orderId",
        style: TextStyle(color: colors.textMain, fontWeight: FontWeight.bold, fontSize: 18),
      ),
      actions: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: CircleAvatar(
            backgroundColor: colors.primary.withOpacity(0.1),
            child: Icon(Icons.arrow_forward_ios, color: colors.primary, size: 16),
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildMapSection(String driverName) {
    return Container(
      height: 240,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.primary.withOpacity(0.1)),
      ),
      child: Stack(
        children: [
          CustomPaint(painter: MapGridPainter(), child: Container()),
          // Driver Indicator
          Positioned(
            top: 24,
            right: 24,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
              child: Row(
                children: [
                  CircleAvatar(radius: 12, backgroundColor: colors.primary, child: const Icon(Icons.person, color: Colors.white, size: 14)),
                  const SizedBox(width: 8),
                  Text(driverName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                ],
              ),
            ),
          ),
          Center(child: Icon(Icons.directions_bike, color: colors.primary, size: 48)),
          const Positioned(bottom: 40, left: 40, child: Icon(Icons.location_on, color: Colors.red, size: 40)),
        ],
      ),
    );
  }

  Widget _buildStatusTimeline(int currentStep) {
    final steps = [
      {"title": "تم الاستلام", "desc": "تلقينا طلبك وبدأنا العمل"},
      {"title": "جاري التجهيز", "desc": "يتم الآن شراء منتجاتك"},
      {"title": "في الطريق", "desc": "السائق في طريقه إليك"},
      {"title": "تم التوصيل", "desc": "نتمنى أن تستمتع بطلبك"},
    ];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        children: List.generate(steps.length, (index) {
          bool isActive = index <= currentStep;
          bool isLast = index == steps.length - 1;

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 500),
                    width: 32, height: 32,
                    decoration: BoxDecoration(
                      color: isActive ? colors.primary : Colors.grey.shade200,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.check, color: Colors.white, size: 16),
                  ),
                  if (!isLast)
                    Container(width: 2, height: 40, color: isActive ? colors.primary : Colors.grey.shade200),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(steps[index]["title"]!, style: TextStyle(fontWeight: FontWeight.bold, color: isActive ? colors.textMain : Colors.grey)),
                    const SizedBox(height: 4),
                    Text(steps[index]["desc"]!, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildGuaranteeBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [colors.primary, colors.primary.withOpacity(0.8)]),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.verified_user, color: colors.goldAccent, size: 32),
          const SizedBox(width: 16),
          const Expanded(
            child: Text(
              "نضمن لك سعر السوق الحقيقي مع إرفاق الفاتورة الأصلية عند الوصول.",
              style: TextStyle(color: Colors.white, fontSize: 13, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactButtons(double screenWidth) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        _contactBtn(colors.goldAccent, Icons.support_agent, "الدعم", screenWidth),
        _contactBtn(colors.primary, Icons.phone_in_talk, "السائق", screenWidth),
        _contactBtn(const Color(0xFF25D366), Icons.chat, "واتساب", screenWidth),
      ],
    );
  }

  Widget _contactBtn(Color color, IconData icon, String label, double width) {
    double btnWidth = (width - 64) / 3;

    return Container(
      width: btnWidth > 150 ? 150 : btnWidth,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    var paint = Paint()..color = Colors.white.withOpacity(0.4)..strokeWidth = 1;
    for (double i = 0; i < size.width; i += 30) { canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint); }
    for (double i = 0; i < size.height; i += 30) { canvas.drawLine(Offset(0, i), Offset(size.width, i), paint); }
  }
  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}