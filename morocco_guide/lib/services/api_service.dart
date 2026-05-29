import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../models/user.dart';
import '../models/session_user.dart';
import 'api_client.dart';

class ApiService {
  static bool get isReady => ApiClient.baseUrl.isNotEmpty;

  static bool _apiReachable = false;
  static bool get apiReachable => _apiReachable;

  static SessionUser? get currentUser => ApiClient.currentUser;

  static Stream<SessionUser?> get authChanges => ApiClient.authChanges;

  static Future<void> init() async {
    await ApiClient.init();
    // Test if API is reachable
    try {
      await http.get(Uri.parse('${ApiClient.baseUrl}/cities'), headers: {'Content-Type': 'application/json'}).timeout(const Duration(seconds: 3));
      _apiReachable = true;
      // ignore: avoid_print
      print('✓ API is reachable at ${ApiClient.baseUrl}');
    } catch (e) {
      _apiReachable = false;
      // ignore: avoid_print
      print('✗ API unreachable at ${ApiClient.baseUrl}: $e');
    }
  }

  static Future<String?> login(String email, String pass) async {
    try {
      final json = await ApiClient.postJson('/auth/login', body: {'email': email, 'password': pass}, auth: false);
      await ApiClient.setSession(
        json['token'].toString(),
        SessionUser.fromMap((json['user'] as Map).cast<String, dynamic>()),
      );
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  static Future<String?> register(String name, String email, String pass) async {
    try {
      final json = await ApiClient.postJson('/auth/register', body: {'name': name, 'email': email, 'password': pass}, auth: false);
      await ApiClient.setSession(
        json['token'].toString(),
        SessionUser.fromMap((json['user'] as Map).cast<String, dynamic>()),
      );
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  static Future<void> logout() async {
    try {
      if (currentUser != null) {
        await ApiClient.postJson('/auth/logout', auth: true);
      }
    } catch (_) {}
    await ApiClient.clearSession();
  }

  static Future<void> ensureUserDoc() async {
    await reloadCurrentUser();
  }

  static Future<String> getUserRole() async => currentUser?.role ?? 'visitor';

  static Future<bool> isAdmin() async => (currentUser?.role ?? 'visitor') == 'admin';

  static Future<List<String>> getFavorites() async {
    try {
      final json = await ApiClient.getJson('/favorites');
      return List<String>.from(json['favorites'] ?? const <String>[]);
    } catch (_) {
      return [];
    }
  }

  static Future<void> toggleFavorite(String placeId) async {
    await ApiClient.postJson('/favorites/$placeId');
  }

  static Future<bool> isFavorite(String placeId) async {
    final favs = await getFavorites();
    return favs.contains(placeId);
  }

  static Future<void> addReview(String placeId, double rating, String comment) async {
    await ApiClient.postJson('/reviews', body: {
      'placeId': placeId,
      'rating': rating,
      'comment': comment,
    });
  }

  static Future<String?> updateProfileName(String name) async {
    try {
      final json = await ApiClient.patchJson('/me', body: {'name': name});
      final user = (json['user'] as Map).cast<String, dynamic>();
      if (currentUser != null) {
        await ApiClient.updateCurrentUser(currentUser!.copyWith(name: user['name']?.toString() ?? name));
      }
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  static Future<String?> updateProfilePhoto(String photoUrl) async {
    try {
      final json = await ApiClient.patchJson('/me', body: {'photoUrl': photoUrl.trim()});
      final user = (json['user'] as Map).cast<String, dynamic>();
      if (currentUser != null) {
        await ApiClient.updateCurrentUser(currentUser!.copyWith(photoUrl: user['photoUrl']?.toString() ?? photoUrl.trim()));
      }
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  static Future<String?> changePasswordWithCurrentPassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await ApiClient.patchJson('/me/change-password', body: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      });
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  static Future<String?> sendPasswordReset(String email) async {
    try {
      await ApiClient.postJson('/auth/reset-password', body: {'email': email}, auth: false);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  static Future<String?> sendEmailVerification() async {
    try {
      await ApiClient.postJson('/me/verify-email');
      if (currentUser != null) {
        await ApiClient.updateCurrentUser(currentUser!.copyWith(emailVerified: true));
      }
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  static Future<void> reloadCurrentUser() async {
    if (currentUser == null) return;
    try {
      final json = await ApiClient.getJson('/me');
      final user = (json['user'] as Map).cast<String, dynamic>();
      await ApiClient.updateCurrentUser(SessionUser.fromMap(user));
    } catch (_) {}
  }

  static Stream<SimpleDocSnapshot<Map<String, dynamic>>> streamCurrentUserDoc() {
    if (currentUser == null) return const Stream<SimpleDocSnapshot<Map<String, dynamic>>>.empty();
    Future<SimpleDocSnapshot<Map<String, dynamic>>> fetchCurrentUser() async {
      try {
        final json = await ApiClient.getJson('/me');
        final user = (json['user'] as Map).cast<String, dynamic>();
        return SimpleDocSnapshot<Map<String, dynamic>>(user);
      } catch (_) {
        return SimpleDocSnapshot<Map<String, dynamic>>({
          'name': currentUser!.name,
          'email': currentUser!.email,
          'role': currentUser!.role,
          'photoUrl': currentUser!.photoUrl,
          'createdAt': currentUser!.createdAt,
        });
      }
    }

    return Stream.fromFuture(fetchCurrentUser()).asyncExpand((initial) {
      return Stream.periodic(const Duration(seconds: 5))
          .asyncMap((_) => fetchCurrentUser())
          .startWith(initial);
    });
  }

  static Stream<List<Map<String, dynamic>>> streamReviews(String placeId) {
    Future<List<Map<String, dynamic>>> fetchReviews() async {
      final json = await ApiClient.getJson('/reviews', query: {'placeId': placeId});
      return List<Map<String, dynamic>>.from((json['reviews'] as List? ?? const []).map((e) => (e as Map).cast<String, dynamic>()));
    }

    return Stream<List<Map<String, dynamic>>>.fromFuture(fetchReviews()).asyncExpand((initial) {
      return Stream.periodic(const Duration(seconds: 5))
          .asyncMap((_) => fetchReviews())
          .startWith(initial);
    });
  }

  static final StreamController<List<AppUser>> _usersController = StreamController<List<AppUser>>.broadcast();
  static List<AppUser>? _cachedUsers;
  static DateTime? _usersLastFetch;
  
  static Stream<List<AppUser>> streamUsers() {
    _loadUsersIfNeeded();
    return _usersController.stream;
  }
  
  static Future<void> _loadUsersIfNeeded() async {
    final now = DateTime.now();
    if (_cachedUsers != null && _usersLastFetch != null && 
        now.difference(_usersLastFetch!).inSeconds < 10) {
      return;
    }
    try {
      final json = await ApiClient.getJson('/admin/users');
      final items = List<Map<String, dynamic>>.from((json['users'] as List? ?? const []).map((e) => (e as Map).cast<String, dynamic>()));
      final users = items.map((m) => AppUser.fromMap(m['id'].toString(), m)).toList();
      _cachedUsers = users;
      _usersLastFetch = now;
      _usersController.add(users);
    } catch (e) {
      if (!_usersController.isClosed) {
        _usersController.addError(e);
      }
    }
  }

  static Future<String?> setUserRole(String uid, String role) async {
    try {
      await ApiClient.patchJson('/admin/users/$uid/role', body: {'role': role});
        _cachedUsers = null;
        _usersLastFetch = null;
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  static const int _maxImageBytes = 5 * 1024 * 1024;

  static String? validateImageUpload(Uint8List imageBytes, {required String fileName}) {
    if (imageBytes.isEmpty) return 'Image vide';
    if (imageBytes.lengthInBytes > _maxImageBytes) return 'Image trop grande (max 5 MB)';
    final lower = fileName.toLowerCase();
    final supported = lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.webp') ||
        lower.endsWith('.gif');
    if (!supported) return 'Format image non supporte';
    return null;
  }

  static Future<String?> uploadProfilePhoto(Uint8List imageBytes, {String fileName = 'profile.jpg'}) async {
    try {
      if (currentUser == null) return 'Utilisateur non connecté';
      final validationError = validateImageUpload(imageBytes, fileName: fileName);
      if (validationError != null) return validationError;
      final url = await _uploadFile(imageBytes, 'profiles/${currentUser!.id}', fileName);
      await updateProfilePhoto(url);
      return null;
    } catch (e) {
      return 'Erreur lors upload: ${e.toString()}';
    }
  }

  static Future<String?> uploadCityPhoto(Uint8List imageBytes, String cityId, {String fileName = 'city.jpg'}) async {
    if (!await isAdmin()) {
      throw Exception('Acces reserve a l admin');
    }
    final validationError = validateImageUpload(imageBytes, fileName: fileName);
    if (validationError != null) {
      throw Exception(validationError);
    }
    return _uploadFile(imageBytes, 'cities/$cityId', fileName);
  }

  static Future<String?> uploadPlacePhoto(Uint8List imageBytes, String placeId, {String fileName = 'place.jpg'}) async {
    if (!await isAdmin()) {
      throw Exception('Acces reserve a l admin');
    }
    final validationError = validateImageUpload(imageBytes, fileName: fileName);
    if (validationError != null) {
      throw Exception(validationError);
    }
    return _uploadFile(imageBytes, 'places/$placeId', fileName);
  }

  static Future<String> _uploadFile(Uint8List imageBytes, String folder, String fileName) async {
    final token = ApiClient.token;
    if (token == null || token.isEmpty) {
      throw Exception('Session expiree. Reconnecte-toi puis reessaie.');
    }
    final uri = Uri.parse('${ApiClient.baseUrl}/uploads');
    final request = http.MultipartRequest('POST', uri)
      ..headers['Authorization'] = 'Bearer $token'
      ..fields['folder'] = folder
      ..files.add(http.MultipartFile.fromBytes('file', imageBytes, filename: fileName));
    final streamed = await request.send();
    final resp = await http.Response.fromStream(streamed);
    if (resp.statusCode >= 400) {
      throw Exception(resp.body.isNotEmpty ? resp.body : 'Upload failed');
    }
    final json = jsonDecode(resp.body) as Map<String, dynamic>;
    return (json['url'] ?? '').toString();
  }

  static final StreamController<Map<String, dynamic>> _statsController = StreamController<Map<String, dynamic>>.broadcast();
  static Map<String, dynamic>? _cachedStats;
  static DateTime? _statsLastFetch;
  
  static Stream<Map<String, dynamic>> watchAdminStats() {
    _loadStatsIfNeeded();
    return _statsController.stream;
  }
  
  static Future<void> _loadStatsIfNeeded() async {
    final now = DateTime.now();
    if (_cachedStats != null && _statsLastFetch != null && 
        now.difference(_statsLastFetch!).inSeconds < 10) {
      return;
    }
    try {
      final stats = await getAdminStats();
      _cachedStats = stats;
      _statsLastFetch = now;
      _statsController.add(stats);
    } catch (e) {
      if (!_statsController.isClosed) {
        _statsController.addError(e);
      }
    }
  }

  static Future<Map<String, dynamic>> getAdminStats() async {
    try {
      final json = await ApiClient.getJson('/admin/stats');
      return json;
    } catch (_) {
      return {};
    }
  }

  static Future<String?> deletePlace(String placeId) async {
    try {
      await ApiClient.deleteJson('/admin/places/$placeId');
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  static Future<String?> deleteCity(String cityId) async {
    try {
      await ApiClient.deleteJson('/admin/cities/$cityId');
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  static Future<String?> deleteUser(String uid) async {
    try {
      await ApiClient.deleteJson('/admin/users/$uid');
      return null;
    } catch (e) {
      return e.toString();
    }
  }
}

class SimpleDocSnapshot<T> {
  final T _data;

  const SimpleDocSnapshot(this._data);

  T data() => _data;
}

extension _StreamStartWith<T> on Stream<T> {
  Stream<T> startWith(T value) async* {
    yield value;
    yield* this;
  }
}
