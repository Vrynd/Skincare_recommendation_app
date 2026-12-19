import 'package:go_router/go_router.dart';
import 'package:recommendation_app/features/account/screens/account_profile_screen.dart';
import 'package:recommendation_app/features/auth/provider/auth_provider.dart';
import 'package:recommendation_app/features/auth/presentation/screens/auth_screen.dart';
import 'package:recommendation_app/features/auth/presentation/screens/splash_screen.dart';
import 'package:recommendation_app/features/evaluation/screens/evaluation_result_screen.dart';
import 'package:recommendation_app/features/home/screens/favorites_screen.dart';
import 'package:recommendation_app/features/home/screens/product_catalog_screen.dart';
import 'package:recommendation_app/features/home/screens/product_detail_screen.dart';
import 'package:recommendation_app/features/navigations/screens/navigation_screen.dart';
import 'package:recommendation_app/features/rekomendasi/screens/create_recommendation_screen.dart';
import 'package:recommendation_app/features/rekomendasi/screens/result_recommendation_screen.dart';
import 'package:recommendation_app/features/skin_profile/screens/skin_profile_screen.dart';

class AppRouter {
  // Rute Path Fisik
  static const String splashPath = '/splash';
  static const String loginPath = '/login';
  static const String registerPath = '/register';
  static const String forgotPasswordPath = '/forgot-password';
  static const String homePath = '/home';
  static const String productsPath = '/products';
  static const String productDetailPath = '/products';
  static const String favoritesPath = '/favorites';
  static const String createRecommendationPath = '/create-recommendation';
  static const String recommendationResultPath = '/recommendation-result';
  static const String evaluationResultPath = '/evaluation-result';
  static const String skinProfilePath = '/skin-profile';
  static const String accountProfilePath = '/account-profile';

  // Rute Nama Logis (Named Routing)
  static const String splashName = 'splash';
  static const String loginName = 'login';
  static const String registerName = 'register';
  static const String forgotPasswordName = 'forgot-password';
  static const String homeName = 'home';
  static const String productsName = 'products';
  static const String productDetailName = 'product-detail';
  static const String favoritesName = 'favorites';
  static const String createRecommendationName = 'create-recommendation';
  static const String recommendationResultName = 'recommendation-result';
  static const String evaluationResultName = 'evaluation-result';
  static const String skinProfileName = 'skin-profile';
  static const String accountProfileName = 'account-profile';

  static GoRouter createRouter(AuthProvider authProvider) {
    return GoRouter(
      initialLocation: splashPath,
      refreshListenable: authProvider,
      redirect: (context, state) {
        if (authProvider.isInitializing) {
          return splashPath;
        }

        final isLoggedIn = authProvider.isAuthenticated;

        if (isLoggedIn) {
          final isOnAuthPage = state.matchedLocation == loginPath ||
              state.matchedLocation == splashPath;
          return isOnAuthPage ? homePath : null;
        } else {
          final isOnLoginPage = state.matchedLocation == loginPath;
          return isOnLoginPage ? null : loginPath;
        }
      },
      routes: [
        GoRoute(
          path: splashPath,
          name: splashName,
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: loginPath,
          name: loginName,
          builder: (context, state) => const AuthScreen(),
        ),
        GoRoute(
          path: homePath,
          name: homeName,
          builder: (context, state) => const NavigationScreen(),
        ),
        GoRoute(
          path: productsPath,
          name: productsName,
          builder: (context, state) => const ProductCatalogScreen(),
        ),
        GoRoute(
          path: favoritesPath,
          name: favoritesName,
          builder: (context, state) => const FavoritesScreen(),
        ),
        GoRoute(
          path: '$productDetailPath/:productId',
          name: productDetailName,
          builder: (context, state) {
            final productId = state.pathParameters['productId']!;
            final extra = state.extra;
            return ProductDetailScreen(
              productId: productId,
              initialProduct: extra is Map<String, dynamic> ? extra : null,
            );
          },
        ),
        GoRoute(
          path: createRecommendationPath,
          name: createRecommendationName,
          builder: (context, state) => const CreateRecommendationScreen(),
        ),
        GoRoute(
          path: '$recommendationResultPath/:sessionId',
          name: recommendationResultName,
          builder: (context, state) {
            final sessionId = state.pathParameters['sessionId']!;
            return ResultRecommendationScreen(sessionId: sessionId);
          },
        ),
        GoRoute(
          path: evaluationResultPath,
          name: evaluationResultName,
          builder: (context, state) => const EvaluationResultScreen(),
        ),
        GoRoute(
          path: skinProfilePath,
          name: skinProfileName,
          builder: (context, state) => const SkinProfileScreen(),
        ),
        GoRoute(
          path: accountProfilePath,
          name: accountProfileName,
          builder: (context, state) => const AccountProfileScreen(),
        ),
      ],
    );
  }
}
