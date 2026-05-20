import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/weather_provider.dart';
import 'pages/splash_page.dart';
import 'pages/login_page.dart';

// 全局 navigator key，用于在 Dio 拦截器等无 context 场景进行导航
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

// 绿色系配色
class AppColors {
  static const Color primary = Color(0xFF10B981);
  static const Color primaryLight = Color(0xFFD1FAE5);
  static const Color primaryDark = Color(0xFF059669);
  static const Color success = Color(0xFF22C55E);
  static const Color income = Color(0xFF10B981);
  static const Color expense = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color background = Color(0xFFF8FAFC);
  static const Color card = Colors.white;
  static const Color textPrimary = Color(0xFF1F2937);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color divider = Color(0xFFE5E7EB);
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => AuthProvider()),
            ChangeNotifierProvider(create: (_) => WeatherProvider()),
          ],
          child: MaterialApp(
            title: '消费统计',
            debugShowCheckedModeBanner: false,
            navigatorKey: navigatorKey,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: AppColors.primary,
                brightness: Brightness.light,
                primary: AppColors.primary,
                primaryContainer: AppColors.primaryLight,
                secondary: AppColors.primaryDark,
                secondaryContainer: const Color(0xFFECFDF5),
                error: AppColors.expense,
                errorContainer: const Color(0xFFFEF2F2),
                surface: Colors.white,
                surfaceContainerLowest: AppColors.background,
                onPrimary: Colors.white,
                onSecondary: Colors.white,
                onSurface: AppColors.textPrimary,
                onError: Colors.white,
              ),
              useMaterial3: true,
              textTheme: const TextTheme(
                displayLarge: TextStyle(fontWeight: FontWeight.bold),
                displayMedium: TextStyle(fontWeight: FontWeight.bold),
                displaySmall: TextStyle(fontWeight: FontWeight.bold),
                headlineLarge: TextStyle(fontWeight: FontWeight.bold),
                headlineMedium: TextStyle(fontWeight: FontWeight.bold),
                headlineSmall: TextStyle(fontWeight: FontWeight.w600),
                titleLarge: TextStyle(fontWeight: FontWeight.w600),
                titleMedium: TextStyle(fontWeight: FontWeight.w500),
                titleSmall: TextStyle(fontWeight: FontWeight.w500),
                bodyLarge: TextStyle(fontWeight: FontWeight.normal),
                bodyMedium: TextStyle(fontWeight: FontWeight.normal),
                bodySmall: TextStyle(fontWeight: FontWeight.normal),
                labelLarge: TextStyle(fontWeight: FontWeight.w500),
                labelMedium: TextStyle(fontWeight: FontWeight.w500),
                labelSmall: TextStyle(fontWeight: FontWeight.w500),
              ),
              cardTheme: const CardThemeData(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(16)),
                ),
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
              outlinedButtonTheme: OutlinedButtonThemeData(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.divider),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.divider),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.primary, width: 2),
                ),
                contentPadding: const EdgeInsets.all(16),
              ),
              appBarTheme: const AppBarTheme(
                backgroundColor: Colors.transparent,
                elevation: 0,
                centerTitle: true,
                titleTextStyle: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                iconTheme: IconThemeData(color: AppColors.textPrimary),
              ),
            ),
            home: const SplashPage(),
          ),
        );
      },
    );
  }
}
