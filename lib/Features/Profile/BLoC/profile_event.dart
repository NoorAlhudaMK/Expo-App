abstract class ProfileEvent {}

// حدث جلب بيانات البروفايل عند فتح الصفحة
class LoadProfileData extends ProfileEvent {}

// حدث تحديث بيانات المستخدم (اختياري)
class UpdateProfileData extends ProfileEvent {
  final String newName;
  UpdateProfileData(this.newName);
}