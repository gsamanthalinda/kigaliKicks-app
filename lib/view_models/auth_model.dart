import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:kigalikicks/service/auth.dart';
import 'package:kigalikicks/model/user.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthApi _authApi;
  final SharedPreferences _prefs;
  User? _user;
  String? _accessToken;
  String? _refreshToken;
  String? _errorMessage;
  bool _isLoading = false;
  bool _isInitializing = true;

  User? get currentUser => _user;
  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;
  bool get isLoggedIn => _user != null && _accessToken != null;
  bool get isLoading => _isLoading;
  bool get isInitializing => _isInitializing;
  String? get errorMessage => _errorMessage;

  AuthViewModel({AuthApi? authApi, SharedPreferences? prefs})
      : _authApi = authApi ?? AuthApi(),
        _prefs = prefs ?? (throw UnsupportedError('SharedPreferences must be provided'));

  Future<void> loadUserFromStorage() async {
    _errorMessage = null;
    try {
      final userJson = _prefs.getString('user');
      final token = _prefs.getString('accessToken');
      final refreshToken = _prefs.getString('refreshToken');
      if (userJson != null && token != null) {
        _user = User.fromJson(jsonDecode(userJson));
        _accessToken = token;
        _refreshToken = refreshToken;
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<AuthResult> login(String username, String password) async {
    _errorMessage = null;
    _isLoading = true;
    notifyListeners();

    AuthResult? result;
    try {
      result = await _authApi.login(username, password);
      await _saveUser(result);
      _user = result.user;
      _accessToken = result.accessToken;
      _refreshToken = result.refreshToken;
    } on AuthException catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    if (_errorMessage != null) {
      throw AuthException(_errorMessage!);
    }
    return result!;
  }

  Future<AuthResult> signup(String firstName, String lastName, String username, String email, String password) async {
    _errorMessage = null;
    _isLoading = true;
    notifyListeners();

    AuthResult? result;
    try {
      result = await _authApi.register(firstName, lastName, username, email, password);
      await _saveUser(result);
      _user = result.user;
      _accessToken = result.accessToken;
      _refreshToken = result.refreshToken;
    } on AuthException catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    if (_errorMessage != null) {
      throw AuthException(_errorMessage!);
    }
    return result!;
  }

  Future<void> logout() async {
    _user = null;
    _accessToken = null;
    _refreshToken = null;
    _errorMessage = null;
    await _prefs.remove('user');
    await _prefs.remove('accessToken');
    await _prefs.remove('refreshToken');
    notifyListeners();
  }

  Future<void> _saveUser(AuthResult result) async {
    await _prefs.setString('user', jsonEncode({
      'id': result.user.id,
      'username': result.user.username,
      'email': result.user.email,
      'firstName': result.user.firstName,
      'lastName': result.user.lastName,
      'gender': result.user.gender,
      'image': result.user.image,
    }));
    await _prefs.setString('accessToken', result.accessToken);
    await _prefs.setString('refreshToken', result.refreshToken);
  }
}
