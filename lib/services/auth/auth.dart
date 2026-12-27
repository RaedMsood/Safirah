import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import '../../core/local/secure_storage.dart';
import '../../core/monitoring/firebase_monitoring_service.dart';
import '../../features/user/data/model/auth_model.dart';
import '../../injection.dart';

class Auth {
  factory Auth() {
    _instance ??= Auth._();

    return _instance!;
  }

  static Auth? _instance;

  final String _key = 'user';
  final String _lastAppShellKey = 'LAST_APP_SHELL_V1';
  final String _pendingLeagueVisitsKey = 'PENDING_LEAGUE_LINK_VISITS_V1';
  final WingsSecureStorage secureStorage = sl<WingsSecureStorage>();

  Auth._();

  Future<void> onInit() async {
    try {
      var read = await secureStorage.read(
        key: _key,
      );

      if (read != null) {
        Map<String, dynamic> map = jsonDecode(read);
        AuthModel authModel = AuthModel.fromJson(map);
        user = authModel;
        if (user.token.isNotEmpty) {
          FirebaseMonitoringService.setUser(
            id: user.user.id.toString(),
            name: user.user.name,
            phone: user.user.phoneNumber,
          );
        }
      }
      log("token: ${user.token}", name: 'auth');
    } catch (ex) {
      throw '$ex';
    }
  }

  AuthModel user = AuthModel.empty();

  /// Hook اختياري يُستدعى فور نجاح تسجيل الدخول (مثل إرسال زيارات الروابط المعلّقة).
  FutureOr<void> Function()? onLoggedIn;

  bool get loggedIn => user.token.isNotEmpty;

  String get token => user.token;

  String get name => user.user.name;

  String get phoneNumber => user.user.phoneNumber;

  Future<void> login(AuthModel data) async {
    user = data;
    if (user.token.isNotEmpty) {
      FirebaseMonitoringService.setUser(
        id: user.user.id.toString(),
        name: user.user.name,
        phone: user.user.phoneNumber,
      );
    }
    _writeToCache();
    final callback = onLoggedIn;
    if (user.token.isNotEmpty && callback != null) {
      Future.microtask(callback);
    }
  }

  _writeToCache() {
    log(jsonEncode(user), name: 'user');
    secureStorage.write(key: _key, value: jsonEncode(user));
  }

  Future logout() async {
    FirebaseMonitoringService.clearUser();
    // await secureStorage.delete(key: 'fcmToken');
    user = AuthModel.empty();
    await secureStorage.delete(key: _key);
    await clearLastAppShell();
  }

  Future<void> setLastAppShell(String shell) async {
    await secureStorage.write(key: _lastAppShellKey, value: shell);
  }

  Future<String?> getLastAppShell() async {
    return secureStorage.read(key: _lastAppShellKey);
  }

  Future<void> clearLastAppShell() async {
    await secureStorage.delete(key: _lastAppShellKey);
  }

  Future<void> setFcmToken(String fcmToken) async {
    await secureStorage.write(key: "fcm_token", value: fcmToken);
  }

  Future<String> getFcmToken() async {
    final fcmToken = await secureStorage.read(key: "fcm_token");
    return fcmToken ?? "";
  }

  Future<void> setCurrency(String currencyCode) async {
    await secureStorage.write(key: "CURRENCY", value: currencyCode);
  }

  Future<String> getCurrency() async {
    final language = await secureStorage.read(key: "CURRENCY");
    return language ?? "YER";
  }

  Future<void> setLanguage(String languageCode) async {
    await secureStorage.write(key: "LANGUAGE", value: languageCode);
  }

  Future<String> getLanguage() async {
    final language = await secureStorage.read(key: "LANGUAGE");
    return language ?? "ar";
  }

  Future<void> setThemeMode(String mode) async {
    await secureStorage.write(key: "THEME_MODE", value: mode);
  }

  Future<String> getThemeMode() async {
    final mode = await secureStorage.read(key: "THEME_MODE");
    return mode ?? "system";
  }

  Future<void> cacheOnBoarding(bool value) async {
    await secureStorage.write(key: "SPLASH_SCREEN", value: jsonEncode(value));
  }

  Future<bool> getOnBoarding() async {
    final fingerprintValue = await secureStorage.read(key: "SPLASH_SCREEN");
    if (fingerprintValue != null) {
      return jsonDecode(fingerprintValue) as bool;
    }
    return false;
  }

  Future<Set<String>> getPendingLeagueLinkVisits() async {
    try {
      final raw = await secureStorage.read(key: _pendingLeagueVisitsKey);
      if (raw == null || raw.trim().isEmpty) return <String>{};
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toSet();
      }
    } catch (_) {
      // ignore corrupted storage
    }
    return <String>{};
  }

  Future<void> addPendingLeagueLinkVisit(String leagueSyncId) async {
    final normalized = leagueSyncId.trim();
    if (normalized.isEmpty) return;
    final current = await getPendingLeagueLinkVisits();
    if (current.add(normalized)) {
      await secureStorage.write(
        key: _pendingLeagueVisitsKey,
        value: jsonEncode(current.toList()),
      );
    }
  }

  Future<void> removePendingLeagueLinkVisit(String leagueSyncId) async {
    final normalized = leagueSyncId.trim();
    if (normalized.isEmpty) return;
    final current = await getPendingLeagueLinkVisits();
    if (current.remove(normalized)) {
      if (current.isEmpty) {
        await secureStorage.delete(key: _pendingLeagueVisitsKey);
      } else {
        await secureStorage.write(
          key: _pendingLeagueVisitsKey,
          value: jsonEncode(current.toList()),
        );
      }
    }
  }

  Future<void> clearPendingLeagueLinkVisits() async {
    await secureStorage.delete(key: _pendingLeagueVisitsKey);
  }

  Future<void> cachePrintingIntroSeen(bool value) async {
    await secureStorage.write(
        key: "PRINTING_INTRO_SEEN_V1", value: jsonEncode(value));
  }

  Future<bool> getPrintingIntroSeen() async {
    final v = await secureStorage.read(key: "PRINTING_INTRO_SEEN_V1");
    if (v != null) {
      return jsonDecode(v) as bool;
    }
    return false;
  }
}
