import 'package:flutter_bloc/flutter_bloc.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc() : super(ProfileInitial()) {

    // التعامل مع حدث جلب البيانات
    on<LoadProfileData>((event, emit) async {
      emit(ProfileLoading());

      try {
        // محاكاة تأخير لجلب البيانات من API أو قاعدة بيانات
        await Future.delayed(const Duration(seconds: 1));

        // هنا يتم وضع البيانات الحقيقية
        emit(ProfileLoaded(
          name: "أحمد محمد",
          email: "ahmed.user@example.com",
          imageUrl: "https://via.placeholder.com/150",
        ));
      } catch (e) {
        emit(ProfileError("فشل في تحميل بيانات الملف الشخصي"));
      }
    });

    // التعامل مع حدث التحديث (مثال إضافي)
    on<UpdateProfileData>((event, emit) {
      if (state is ProfileLoaded) {
        final currentState = state as ProfileLoaded;
        emit(ProfileLoaded(
          name: event.newName,
          email: currentState.email,
          imageUrl: currentState.imageUrl,
        ));
      }
    });
  }
}