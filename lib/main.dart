import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:sahama_fashion/firebase_options.dart';
import 'package:sahama_fashion/providers/auth_provider.dart';
import 'package:sahama_fashion/providers/cart_provider.dart';
import 'package:sahama_fashion/providers/wishlist_provider.dart';
import 'package:sahama_fashion/providers/product_provider.dart';
import 'package:sahama_fashion/screens/splash_screen.dart';
import 'package:sahama_fashion/screens/main_navigator.dart';
import 'package:sahama_fashion/screens/product_listing_screen.dart';
import 'package:sahama_fashion/screens/product_details_screen.dart';
import 'package:sahama_fashion/screens/cart_screen.dart';
import 'package:sahama_fashion/screens/checkout_screen.dart';
import 'package:sahama_fashion/screens/profile_screen.dart';
import 'package:sahama_fashion/screens/login_screen.dart';
import 'package:sahama_fashion/screens/register_screen.dart';
import 'package:sahama_fashion/screens/orders_screen.dart';
import 'package:sahama_fashion/screens/addresses_screen.dart';
import 'package:sahama_fashion/screens/payment_methods_screen.dart';
import 'package:sahama_fashion/screens/notifications_screen.dart';
import 'package:sahama_fashion/services/notification_service.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize push notifications + local banners
  await NotificationService.initialize();

  GoogleFonts.config.allowRuntimeFetching = true;

  // Remove splash after a short delay to ensure UI is ready
  Future.delayed(const Duration(seconds: 1), () {
    FlutterNativeSplash.remove();
  });

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => WishlistProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
      ],
      child: const SahamaFashionApp(),
    ),
  );
}

class SahamaFashionApp extends StatelessWidget {
  const SahamaFashionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sahama Fashion',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF785A1A),
          primary: const Color(0xFF785A1A),
          secondary: const Color(0xFF6F5A5A),
          secondaryContainer: const Color(0xFFF9DCDC),
          surface: const Color(0xFFFBF9F5),
          onSurface: const Color(0xFF31332F),
        ),
        textTheme: GoogleFonts.manropeTextTheme().copyWith(
          displayLarge: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, textStyle: const TextStyle(inherit: true)),
          displayMedium: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, textStyle: const TextStyle(inherit: true)),
          displaySmall: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, textStyle: const TextStyle(inherit: true)),
          headlineLarge: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, textStyle: const TextStyle(inherit: true)),
          headlineMedium: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, textStyle: const TextStyle(inherit: true)),
          headlineSmall: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, textStyle: const TextStyle(inherit: true)),
          titleLarge: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, textStyle: const TextStyle(inherit: true)),
        ),
      ),
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/listing': (context) => const ProductListingScreen(),
        '/search': (context) => const ProductListingScreen(),
        '/cart': (context) => const CartScreen(),
        '/checkout': (context) => const CheckoutScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/orders': (context) => const OrdersScreen(),
        '/addresses': (context) => const AddressesScreen(),
        '/payment-methods': (context) => const PaymentMethodsScreen(),
        '/notifications': (context) => const NotificationsScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/product') {
          final int productId = (settings.arguments is int) ? (settings.arguments as int) : 1;
          return MaterialPageRoute(
            builder: (context) => ProductDetailsScreen(productId: productId),
          );
        }
        if (settings.name == '/login') {
          final int returnIndex = (settings.arguments as int?) ?? 0;
          return MaterialPageRoute(
            builder: (context) => LoginScreen(returnIndex: returnIndex),
          );
        }
        if (settings.name == '/register') {
          final int returnIndex = (settings.arguments as int?) ?? 0;
          return MaterialPageRoute(
            builder: (context) => RegisterScreen(returnIndex: returnIndex),
          );
        }
        if (settings.name == '/') {
          final int initialIndex = (settings.arguments as int?) ?? 0;
          return MaterialPageRoute(
            builder: (context) => MainNavigator(initialIndex: initialIndex),
          );
        }
        return null;
      },
    );
  }
}
