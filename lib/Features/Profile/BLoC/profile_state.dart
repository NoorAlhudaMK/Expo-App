abstract class ProfileState {}

// الحالة الابتدائية
class ProfileInitial extends ProfileState {}

// حالة التحميل (Loading)
class ProfileLoading extends ProfileState {}

// حالة نجاح جلب البيانات
class ProfileLoaded extends ProfileState {
  final String name;
  final String email;
  final String imageUrl;

  ProfileLoaded({
    required this.name,
    required this.email,
    required this.imageUrl,
  });
}

// حالة حدوث خطأ
class ProfileError extends ProfileState {
  final String message;
  ProfileError(this.message);
}