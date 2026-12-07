import 'package:hive_flutter/hive_flutter.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/user.dart';

class AuthLocalDataSource {
  final Box<dynamic> _box;

  AuthLocalDataSource(this._box);

  Future<void> saveToken(String token) async {
    await _box.put(AppConstants.accessTokenKey, token);
    await _box.flush();
  }

  String? getToken() {
    return _box.get(AppConstants.accessTokenKey) as String?;
  }

  Future<void> deleteToken() async {
    await _box.delete(AppConstants.accessTokenKey);
  }

  Future<void> saveUser(User user) async {
    await _box.put(AppConstants.userKey, {
      'id': user.id,
      'name': user.name,
      'email': user.email,
      'phone': user.phone,
      'isVerified': user.isVerified,
      'photoUrl': user.photoUrl,
    });
    await _box.flush();
  }

  User? getUser() {
    final data = _box.get(AppConstants.userKey) as Map<dynamic, dynamic>?;
    if (data == null) return null;

    return User(
      id: data['id'] as String,
      name: data['name'] as String,
      email: data['email'] as String,
      phone: data['phone'] as String,
      isVerified: data['isVerified'] as bool? ?? false,
      photoUrl: data['photoUrl'] as String?,
    );
  }

  Future<void> deleteUser() async {
    await _box.delete(AppConstants.userKey);
  }

  Future<void> clear() async {
    await _box.delete(AppConstants.accessTokenKey);
    await _box.delete(AppConstants.userKey);
    await _box.flush();
  }

  Future<void> saveRegisteredUser(User user, String password) async {
    final users = _getRegisteredUsers();
    users.removeWhere(
      (u) =>
          (u['email'] as String).toLowerCase() == user.email.toLowerCase() ||
          u['phone'] == user.phone,
    );
    users.add({
      'id': user.id,
      'name': user.name,
      'email': user.email,
      'phone': user.phone,
      'isVerified': user.isVerified,
      'photoUrl': user.photoUrl,
      'password': password,
    });
    await _box.put(AppConstants.registeredUsersKey, users);
    await _box.flush();
  }

  Map<String, dynamic>? findRegisteredUser(String identifier) {
    final users = _getRegisteredUsers();
    final lower = identifier.toLowerCase();
    for (final user in users) {
      if ((user['email'] as String).toLowerCase() == lower ||
          user['phone'] == identifier) {
        return Map<String, dynamic>.from(user);
      }
    }
    return null;
  }

  Future<void> markRegisteredUserVerified(String email) async {
    final users = _getRegisteredUsers();
    final lower = email.toLowerCase();
    for (final user in users) {
      if ((user['email'] as String).toLowerCase() == lower) {
        user['isVerified'] = true;
        break;
      }
    }
    await _box.put(AppConstants.registeredUsersKey, users);
    await _box.flush();
  }

  Future<void> updateRegisteredUser(User user) async {
    final users = _getRegisteredUsers();
    final lower = user.email.toLowerCase();
    for (int i = 0; i < users.length; i++) {
      if ((users[i]['email'] as String).toLowerCase() == lower) {
        users[i] = {
          ...users[i],
          'name': user.name,
          'photoUrl': user.photoUrl,
        };
        break;
      }
    }
    await _box.put(AppConstants.registeredUsersKey, users);
    await _box.flush();
  }

  List<Map<String, dynamic>> _getRegisteredUsers() {
    final raw = _box.get(AppConstants.registeredUsersKey) as List<dynamic>?;
    if (raw == null) return [];
    return raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }
}
