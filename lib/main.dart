import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'model/cart.dart';
import 'model/product.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/product_detail_screen.dart';
import 'theme/app_theme.dart';
import 'view_models/auth_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) {
          final cart = CartModel();
          cart.loadDummyItems([
            Product(
              name: "Adidas Ultraboost",
              description: "Lightweight sneakers",
              price: 18000,
              imageUrl: "assets/images/adidas.jpg",
            ),
            Product(
              name: "Jordan Retro",
              description: "Classic basketball shoes",
              price: 22000,
              imageUrl: "assets/images/jordan.jpg",
            ),
            Product(
              name: "Puma RS-X",
              description: "Bold retro style",
              price: 14000,
              imageUrl: "assets/images/puma.jpg",
            ),
          ]);
          return cart;
        }),
        ChangeNotifierProvider(create: (context) {
          return AuthViewModel(prefs: prefs)..loadUserFromStorage();
        }),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kigali Kicks',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AuthGate(),
      routes: {
        '/home': (context) => const AuthGuard(child: HomeScreen()),
        '/signup': (context) => const SignupScreen(),
        '/product-detail': (context) => ProductDetailScreen(product: ModalRoute.of(context)!.settings.arguments as Product),
        '/login': (context) => const LoginScreen(),
      },
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthViewModel>(
      builder: (context, authViewModel, child) {
        if (authViewModel.isInitializing) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }
        if (authViewModel.isLoggedIn) {
          return const HomeScreen();
        }
        return const LoginScreen();
      },
    );
  }
}

class AuthGuard extends StatelessWidget {
  final Widget child;
  const AuthGuard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.watch<AuthViewModel>();
    if (!authViewModel.isLoggedIn) {
      return const LoginScreen();
    }
    return child;
  }
}
