import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../Core/Colors/app_colors.dart';
import '../BLoC/profile_bloc.dart';
import '../BLoC/profile_state.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors();

    return Scaffold(
      backgroundColor: colors.scaffoldBackground,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        automaticallyImplyActions: false,
        automaticallyImplyLeading: false,
        title: Text(
          "الملف الشخصي",
          style: TextStyle(color: colors.textMain, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          // إذا كان العرض أكبر من 600 بكسل (تابلت أو لابتوب)
          double horizontalPadding = constraints.maxWidth > 600
              ? constraints.maxWidth * 0.25
              : 20.0;

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
            child: Center(
              child: BlocBuilder<ProfileBloc, ProfileState>(
                builder: (context, state) {
                  // بيانات افتراضية للتوضيح إذا لم يكن الـ Bloc جاهزاً
                  String name = "مستخدم جديد";
                  String email = "example@mail.com";

                  if (state is ProfileLoaded) {
                    name = state.name;
                    email = state.email;
                  }

                  return Column(
                    children: [
                      _buildProfileHeader(colors, name, email),
                      const SizedBox(height: 32), // مسافة UX مدروسة
                      _buildProfileMenu(colors),
                      const SizedBox(height: 40),
                      _buildLogoutButton(colors),
                    ],
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  // الجزء العلوي: الصورة والبيانات الأساسية
  Widget _buildProfileHeader(AppColors colors, String name, String email) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            CircleAvatar(
              radius: 60,
              backgroundColor: colors.primary.withOpacity(0.1),
              child: Icon(Icons.person, size: 60, color: colors.primary),
            ),
            CircleAvatar(
              radius: 18,
              backgroundColor: colors.primary,
              child: const Icon(Icons.edit, size: 18, color: Colors.white),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          name,
          style: TextStyle(
            color: colors.textMain,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          email,
          style: TextStyle(color: colors.textSecondary, fontSize: 14),
        ),
      ],
    );
  }

  // قائمة الخيارات (Cards)
  Widget _buildProfileMenu(AppColors colors) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Column(
        children: [
          _menuItem(colors, Icons.settings_outlined, "إعدادات الحساب", false),
          Divider(height: 1, color: colors.inputBorder.withOpacity(0.5)),
          _menuItem(colors, Icons.notifications_none_rounded, "التنبيهات", false),
          Divider(height: 1, color: colors.inputBorder.withOpacity(0.5)),
          _menuItem(colors, Icons.shield_outlined, "الخصوصية والأمان", false),
          Divider(height: 1, color: colors.inputBorder.withOpacity(0.5)),
          _menuItem(colors, Icons.help_outline_rounded, "مركز المساعدة", true),
        ],
      ),
    );
  }

  Widget _menuItem(AppColors colors, IconData icon, String title, bool isLast) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: colors.primary.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: colors.primary, size: 22),
      ),
      title: Text(
        title,
        style: TextStyle(color: colors.textMain, fontWeight: FontWeight.w500),
      ),
      trailing: Icon(Icons.arrow_forward_ios, size: 16, color: colors.textSecondary),
      onTap: () {},
    );
  }

  Widget _buildLogoutButton(AppColors colors) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.deleteBtnBg.withOpacity(0.1),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
        onPressed: () {},
        child: Text(
          "تسجيل الخروج",
          style: TextStyle(color: colors.deleteBtnBg, fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
    );
  }
}