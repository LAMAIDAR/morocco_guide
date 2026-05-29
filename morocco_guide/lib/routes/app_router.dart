import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import '../screens/auth/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/onboarding_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/city/cities_screen.dart';
import '../screens/city/city_details_screen.dart';
import '../screens/city/monument_details_screen.dart';
import '../screens/map/map_screen.dart';
import '../screens/map/nearby_places_screen.dart';
import '../screens/ar/ar_screen.dart';
import '../screens/home/chatbot_screen.dart';
import '../screens/home/search_screen.dart';
import '../screens/intelligent/weather_screen.dart';
import '../screens/intelligent/recommendations_screen.dart';
import '../screens/profile/favorites_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../screens/profile/settings_screen.dart';
import '../screens/admin/admin_dashboard_screen.dart';
import '../screens/admin/admin_cities_screen.dart';
import '../screens/admin/admin_city_form_screen.dart';
import '../screens/admin/admin_places_screen.dart';
import '../screens/admin/admin_place_form_screen.dart';
import '../screens/admin/admin_users_screen.dart';
import '../models/city.dart';
import '../models/place.dart';
import '../services/api_service.dart';
class AppRouter {
  static final router = GoRouter(
    initialLocation: '/',
    refreshListenable: GoRouterRefreshStream(ApiService.authChanges),
redirect: (context, state) async {
  final user = ApiService.currentUser;
  final path = state.uri.path;
  final isPublic = path == '/' ||
    path == '/login' ||
    path == '/register' ||
    path == '/onboarding';

  if (user == null && !isPublic) {
    return '/login';
  }

  if (user != null && isPublic) {
    final role = await ApiService.getUserRole();
    if (role == 'admin') {
      return '/admin';
    }
    return '/home';
  }

  if (user != null && path == '/home') {
    final role = await ApiService.getUserRole();
    if (role == 'admin') {
      return '/admin';
    }
  }

  return null;
},
    routes: [
      GoRoute(path:'/', builder:(c,s) => const SplashScreen()),
      GoRoute(path:'/onboarding', builder:(c,s) => const OnboardingScreen()),
      GoRoute(path:'/login', builder:(c,s) => const LoginScreen()),
      GoRoute(path:'/register', builder:(c,s) => const RegisterScreen()),
      GoRoute(path:'/home', builder:(c,s) => const HomeScreen()),
      GoRoute(path:'/cities', builder:(c,s) => const CitiesScreen()),
      GoRoute(
        path:'/city/:id',
        builder:(c,s) => CityDetailsScreen(cityId: s.pathParameters['id']!),
      ),
      GoRoute(
        path:'/place/:id',
        builder:(c,s) => MonumentDetailsScreen(placeId: s.pathParameters['id']!),
      ),
      GoRoute(
        path:'/map',
        builder:(c,s) => MapScreen(
          placeId: s.uri.queryParameters['placeId'],
          cityId: s.uri.queryParameters['cityId'],
        ),
      ),
      GoRoute(path:'/nearby', builder:(c,s) => const NearbyPlacesScreen()),
      GoRoute(path:'/search', builder:(c,s) => const SearchScreen()),
      GoRoute(path:'/ar',
        builder:(c,s) => const ARScreen()),
         GoRoute(path:'/chatbot',
        builder:(c,s) => const ChatbotScreen()),
      GoRoute(path:'/weather', builder:(c,s) => const WeatherScreen()),
      GoRoute(path:'/recommendations', builder:(c,s) => const RecommendationsScreen()),
      GoRoute(path:'/favorites',
        builder:(c,s) => const FavoritesScreen()),
      GoRoute(path:'/profile',
        builder:(c,s) => const ProfileScreen()),
      GoRoute(path:'/edit-profile', builder:(c,s) => const EditProfileScreen()),
      GoRoute(path:'/settings', builder:(c,s) => const SettingsScreen()),
      GoRoute(path:'/admin', builder:(c,s) => const AdminDashboardScreen()),
      GoRoute(path:'/admin/cities', builder:(c,s) => const AdminCitiesScreen()),
      GoRoute(path:'/admin/cities/new', builder:(c,s) => const AdminCityFormScreen()),
      GoRoute(
        path:'/admin/cities/edit',
        builder:(c,s) => AdminCityFormScreen(city: s.extra as City?),
      ),
      GoRoute(path:'/admin/places', builder:(c,s) => const AdminPlacesScreen()),
      GoRoute(path:'/admin/places/new', builder:(c,s) => const AdminPlaceFormScreen()),
      GoRoute(
        path:'/admin/places/edit',
        builder:(c,s) => AdminPlaceFormScreen(place: s.extra as Place?),
      ),
      GoRoute(path:'/admin/users', builder:(c,s) => const AdminUsersScreen()),
    ],
  );
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.asBroadcastStream().listen((_) {
      notifyListeners();
    });
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}