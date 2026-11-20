import 'package:fintech_workspace/services/auth_service.dart';
import 'package:fintech_workspace/services/secure_storage_service.dart';
import 'package:flutter/foundation.dart';
import '../services/biometric_auth_service.dart';
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';

class AuthViewModel extends ChangeNotifier{
  final AuthService _authService;
  final BiometricAuthService _biometricService;
  final SecureStorageService _secureStorage;

  StreamSubscription<User?>? _authSub;
  User? _currentUser;

  bool _isLoading = false;
  bool _isUnlocked = false;
  bool _isCheckingSession = true;
  String? _errorMessage;

  AuthViewModel({
    required AuthService authService,
    required BiometricAuthService biometricService,
    required SecureStorageService secureStorage,
  }) : _authService = authService,
        _biometricService = biometricService,
      _secureStorage = secureStorage{
    _currentUser = _authService.currentUser;
    _authSub = _authService.authStateChanges.listen((user){
      _currentUser = user;
      if(user == null){
        _isUnlocked = false;
      }
      notifyListeners();
    });
  }

  User? get currentUser => _currentUser;
  bool get hasActiveSession => _currentUser != null;
  bool get isLoading => _isLoading;
  bool get isAutheticated => _currentUser != null && _isUnlocked;
  bool get isCheckingSession => _isCheckingSession;
  String? get errorMessage => _errorMessage;

  Future<void> checkExistingSession() async{
    _currentUser = _authService.currentUser;
    final token = await _secureStorage.getSessionToken();

    if(_currentUser == null) {
      if (token != null) {
        await _secureStorage.deleteSession();
      }
      _isUnlocked = false;
    } else {
      await _persistSessionToken(_currentUser!);
      _isUnlocked = false;
    }
    _isCheckingSession = false;
    notifyListeners();
  }

  Future<bool> loginWithEmail({
    required String email,
    required String password,
}) async {
    return _runAuthAction(() async {
      final user = await _authService.signInWithEmail(email: email,
          password: password,
      );
      if(user == null) return false;

      await _persistSessionToken(user);
      _currentUser = user;
      _isUnlocked = true;
      return true;
    });
  }

  //registro de nueva cuenta gmail
  Future<bool> registerWithEmail({
    required String email,
    required String password,
}) async {
    return _runAuthAction(() async{
      final user = await _authService.registerWithEmail(email: email,
        password: password,
      );
      if(user == null) return false;

      await _persistSessionToken(user);
      _currentUser = user;
      _isUnlocked = true;
      return true;
    });
  }

  Future<bool> loginWithGoogle() async{
    return _runAuthAction(() async{
      final user = await _authService.signInWithGoogle();
      if(user == null) return false;

      await _persistSessionToken(user);
      _currentUser = user;
      _isUnlocked = true;
      return true;
    });
  }

  Future<bool> sendPasswordReset(String email) async{
    return _runAuthAction(() async {
      await _authService.sendPasswordReset(email);
      return true;
    });
  }
  Future<void> loginWithBiometrics() async{
    if(!hasActiveSession){
      _setError('Inicia sesion con tu correo');
      return;
    }
    _setLoading(true);
    _errorMessage = null;

    final isAvailable = await _biometricService.isBiometricAvailable();
    if(!isAvailable){
      _setError('Hardware biometrico no configurado o no disponible.');
      return;
    }

    final success = await _biometricService.authenticate();
    if (success) {
      _isUnlocked = true;
      _errorMessage = null;
      _setLoading(false);
      notifyListeners();
    } else {
      _setError('Huella no reconocida o autenticacion cancelada');
    }
  }

  void loginWithoutBiometrics(){
   if(!hasActiveSession){
     _setError('Debe iniciar sesion con tu cuenta');
     return;
   }
   _isUnlocked = true;
   _errorMessage = null;
    notifyListeners();
  }

  Future<void> logout() async{
    _setLoading(true);
    try{
      await _authService.signOut();
      await _secureStorage.deleteSession();
      _currentUser = null;
      _isUnlocked = false;
      _errorMessage = null;
    } catch (e){
      _errorMessage = e.toString();
    } finally{
      _setLoading(false);
    }
  }

  void clearError(){
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> _persistSessionToken(User user) async{
    try{
      final idToken = await user.getIdToken();
      await _secureStorage.saveSessionToken(idToken ?? user.uid);
    } catch (_){
      await _secureStorage.saveSessionToken(user.uid);
    }
  }

  Future<bool> _runAuthAction(Future<bool> Function() action) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      return await action();
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value){
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message){
    _errorMessage = message;
    _isLoading = false;
    notifyListeners();
  }
  @override
  void dispose(){
    _authSub?.cancel();
    super.dispose();
  }
}