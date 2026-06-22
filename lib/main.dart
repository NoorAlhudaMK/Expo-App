import 'package:expo_app/Features/Auth/BLoC/auth_bloc.dart';
import 'package:expo_app/Features/Cart/BLoC/cart_bloc.dart';
import 'package:expo_app/Features/Profile/BLoC/profile_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_file.dart';

import 'Core/Colors/app_colors.dart';
import 'Features/Auth/View/login_view.dart';
import 'Features/Auth/View/registration_wizard.dart';
import 'Features/Checkout/BLoC/checkout_bloc.dart';
import 'Features/MainPage/BLoC/home_bloc.dart';
import 'Features/PreviousOrders/BLoC/previous_orders_bloc.dart';
import 'Features/PreviousOrders/BLoC/previous_orders_event.dart';
import 'Features/Products/BLoC/products_bloc.dart';
import 'Features/Products/BLoC/products_event.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());

}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<HomeBloc>(create: (context) => HomeBloc()),
        BlocProvider<AuthBloc>(create: (context) => AuthBloc()),
        BlocProvider<CartBloc>(create: (context) => CartBloc()),
        BlocProvider<ProfileBloc>(create: (context) => ProfileBloc()),
        BlocProvider<CheckoutBloc>(create: (context) => CheckoutBloc()),
        BlocProvider(
          create: (context) => OrdersBloc()..add(LoadOrders()),
        ),
        BlocProvider(
          create: (context) => ProductsBloc()..add(LoadProducts()),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Expo App',
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'Tajawal',
          textTheme: TextTheme(
            bodyLarge: TextStyle(color: AppColors().textMain),
            bodyMedium: TextStyle(color: AppColors().textMain),
            titleLarge: TextStyle(color: AppColors().textMain, fontWeight: FontWeight.bold),
          ),
        ),
        home: const RegistrationWizard(),
      ),
    );
  }
}
