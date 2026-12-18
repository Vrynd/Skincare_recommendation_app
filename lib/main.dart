import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:recommendation_app/core/localization/locale_provider.dart';
import 'package:recommendation_app/core/routes/app_router.dart';
import 'package:recommendation_app/core/themes/app_theme.dart';
import 'package:recommendation_app/features/auth/provider/auth_provider.dart';
import 'package:recommendation_app/features/evaluation/provider/evaluation_provider.dart';
import 'package:recommendation_app/features/home/provider/bookmark_provider.dart';
import 'package:recommendation_app/features/home/provider/home_location_provider.dart';
import 'package:recommendation_app/features/rekomendasi/provider/recommendation_provider.dart';
import 'package:recommendation_app/features/rekomendasi/provider/recommendation_form_provider.dart';
import 'package:recommendation_app/features/skin_profile/provider/skin_profile_provider.dart';
import 'package:recommendation_app/features/navigations/provider/navigation_provider.dart';
import 'package:recommendation_app/features/history/provider/history_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Supabase menggunakan URL proyek dan legacy anon API key
  await Supabase.initialize(
    url: 'https://dedqbqjsyykcfsqwpyag.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImRlZHFicWpzeXlrY2ZzcXdweWFnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzg1ODMxMjQsImV4cCI6MjA5NDE1OTEyNH0.Lsx3OXNd_nOl_rie-0wIeff_3q9PCvYYOzvd5mf_bxU',
  );

  // Buat instance AuthProvider agar bisa dipass ke Router dan Provider tree
  final authProvider = AuthProvider()..initializeAuth();

  final localeProvider = LocaleProvider();
  await localeProvider.loadLocale();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider.value(value: localeProvider),
        ChangeNotifierProvider(create: (_) => HomeLocationProvider()),
        ChangeNotifierProvider(create: (_) => RecommendationProvider()),
        ChangeNotifierProvider(create: (_) => RecommendationFormProvider()),
        ChangeNotifierProvider(create: (_) => EvaluationProvider()),
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
        ChangeNotifierProvider(create: (_) => HistoryProvider()),
        ChangeNotifierProxyProvider<AuthProvider, BookmarkProvider>(
          create: (_) => BookmarkProvider()..syncUser(authProvider.currentUser?.idUser),
          update: (_, auth, previous) {
            final provider = previous ?? BookmarkProvider();
            provider.syncUser(auth.currentUser?.idUser);
            return provider;
          },
        ),
        ChangeNotifierProxyProvider<AuthProvider, SkinProfileProvider>(
          create: (_) =>
              SkinProfileProvider()..syncUser(authProvider.currentUser?.idUser),
          update: (_, auth, previous) {
            final provider = previous ?? SkinProfileProvider();
            provider.syncUser(auth.currentUser?.idUser);
            return provider;
          },
        ),
      ],
      child: MyApp(authProvider: authProvider),
    ),
  );
}

class MyApp extends StatelessWidget {
  final AuthProvider authProvider;
  late final GoRouter _router = AppRouter.createRouter(authProvider);

  MyApp({super.key, required this.authProvider});

  @override
  Widget build(BuildContext context) {
    final activeLocale = context.watch<LocaleProvider>().locale;

    return MaterialApp.router(
      title: 'Dermacast',
      locale: activeLocale,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light, // Mengubah ke Light Mode untuk mereview gaya baru
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}

