import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:order_up/firebase_options.dart';
import 'package:order_up/providers/auth_provider.dart';
import 'package:order_up/providers/cart_provider.dart';
import 'package:order_up/providers/order_provider.dart';
import 'package:order_up/providers/product_provider.dart';
import 'package:order_up/screens/splash_screen.dart';
import 'package:order_up/services/firebase_service.dart';
import 'package:order_up/theme/app_theme.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await FirebaseService().initialize();
  runApp(const OrderUpApp());
}

class OrderUpApp extends StatelessWidget {
  const OrderUpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
      ],
      child: MaterialApp(
        title: 'Order Up',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}