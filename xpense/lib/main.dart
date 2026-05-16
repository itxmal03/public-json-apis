import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:xpense/bindings/expense_bindings.dart';
import 'package:xpense/core/navigation_provider.dart';
import 'package:xpense/view/splashscreen.dart';
import 'package:xpense/viewmodel/auth_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // Load .env file
  await dotenv.load(fileName: ".env");

  // Initialize Supabase
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );

  // Test C++ bindings (remove after verification)
  _testCppBindings();

  runApp(const MyApp());
}

void _testCppBindings() {
  try {
    // Test 1: Equal split calculation
    double equalShare = ExpenseBindings.equalSplit(1000, 4);
    print('✅ C++: Equal share of Rs.1000 for 4 people = Rs.$equalShare');

    // Test 2: Unequal split validation
    List<double> shares = [300, 300, 400];
    bool isValid = ExpenseBindings.validateUnequalSplit(1000, shares);
    print('✅ C++: Unequal split validation (300+300+400=1000) = $isValid');

    // Test 3: Invalid unequal split
    List<double> invalidShares = [500, 500, 500];
    bool isInvalid = ExpenseBindings.validateUnequalSplit(1000, invalidShares);
    print(
      '✅ C++: Invalid split detection (500+500+500=1500) = $isInvalid (should be false)',
    );
  } catch (e) {
    print('❌ C++ Error: $e');
    print('⚠️ Make sure libxpense.so is compiled and loaded correctly');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
      ],
      child: MaterialApp(
        title: 'Xpense',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor : const Color(0xFF005BEA)),
          fontFamily: 'SF Pro Display', 
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
