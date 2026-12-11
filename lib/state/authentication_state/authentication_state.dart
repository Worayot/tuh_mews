import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuh_mews/state/secure_storage/secure_storage.dart';

final secureStorageProvider = Provider<SecureStorage>((ref) {
  return SecureStorage();
});

final authenticationProvider = Provider<AuthenticationService>((ref) {
  final secureStorage = ref.watch(secureStorageProvider);
  return AuthenticationService(secureStorage);
});

class AuthenticationService {
  final SecureStorage secureStorage;

  AuthenticationService(this.secureStorage);

  Future<bool> isAuthenticated() async {
    final prefs = await SharedPreferences.getInstance();
    final String sessionCookie = await secureStorage.read(key: 'session_cookie') ?? '';
    final name = prefs.getString('fullname') ?? '';
    final role = prefs.getString('role') ?? '';
    final nurseId = prefs.getString('nurseID') ?? '';

    return sessionCookie.isNotEmpty && name.isNotEmpty && role.isNotEmpty && nurseId.isNotEmpty;
  }
}
