import 'dart:io';

import '../services/notification_service.dart';
import 'package:flutter/foundation.dart';
import '../domain/models/subscription.dart';
import "../domain/models/mock_data.dart";
import "../services/firestore_subscription_service.dart";
import 'dart:async';

class SubscriptionViewModel extends ChangeNotifier {
  final FirestoreSubscriptionService _firestoreService;
  final NotificationService _notificationService;

  StreamSubscription<List<Subscription>>? _subscriptionsSub;
  String? _currentUid;
  List<Subscription> _subscriptions = [];
  bool _isLoading = false;
  bool _isDisposed = false;
  String? _errorMessage;
  
  SubscriptionViewModel({
    required this._firestoreService,
    required this._notificationService,
});

  List <Subscription> get subscriptions => List.unmodifiable(_subscriptions);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get totalMonthlyCost{
    return _subscriptions.fold<int>(0, (sum, item) => sum + item.monthlyCost);
  }
  ///Sincroniza los datos al cambiar de usuario
  void syncUser(String? uid, {bool seedDemoData = true}){
    if(_currentUid == uid) return;
    
    _currentUid = uid;
    unawaited(_notificationService.syncUserToken(uid));
    _subscriptionsSub?.cancel();
    _subscriptionsSub = null;
    _errorMessage = null;
    
    if(uid == null){
      _subscriptions = [];
      _isLoading = false;
      Future.microtask(_notifySafely);
      return;
    }
    
    _isLoading = true;
    Future.microtask(_notifySafely);
    
    if(seedDemoData){
      _firestoreService
        .seedMockDataIfNewUser(uid, mockSubscriptions)
          .catchError((e) {
            _errorMessage = 'No se pudieron cargar los datos: $e';
            _notifySafely();
      });
    }

    _subscriptionsSub = _firestoreService.watchSubscriptions(uid).listen(
        (items){
          unawaited(_notificationService.notifyUpcomingBillings(items));
          _subscriptions = items;
          _isLoading = false;
          _errorMessage = null;
          _notifySafely();
        },
        onError: (error){
          _isLoading = false;
          _errorMessage = 'Error al sincronizar suscripciones: $error';
          _notifySafely();
        },
    );
  }

  //Verificar conexion e impedir la creacion de suscripciones sin internet
  Future<bool> _hasInternetConnection()async {
    if(kIsWeb) return true;
    try{
      final result = await InternetAddress.lookup('firestore.googleapis.com')
          .timeout(const Duration(seconds: 3));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch(_){
      return false;
    }
  }
  Future<bool> addSubscription(Subscription subscription) async {
    final uid = _currentUid;
    if (uid == null) {
      _errorMessage = 'Debes iniciar sesion para guardar suscripciones.';
      _notifySafely();
      return false;
    }

    final isOnline = await _hasInternetConnection();
    if(!isOnline) {
      _errorMessage =
          'No estas conectado a la red. No puedes crear una nueva suscripcion';
      _notifySafely();
      return false;
    }

    try {
      _errorMessage = null;
      await _firestoreService
          .saveSubscription(uid, subscription)
          .timeout(const Duration(seconds: 8));
      return true;
    } on TimeoutException{
      _errorMessage =
          'La conexion tardo demasiado. Intente mas tarde';
      _notifySafely();
      return false;
    } catch (e) {
      _errorMessage = 'No se pudo guardar la suscripcion: $e';
      _notifySafely();
      return false;
    }
  }

  Future<void> removeSubscription(String id) async {
    final uid = _currentUid;
    if (uid == null) return;

    try {
      _errorMessage = null;
      await _firestoreService.deleteSubscription(uid, id);
    } catch (e) {
      _errorMessage = 'No se pudo eliminar la suscripcion: $e';
      _notifySafely();
    }
  }

  void _notifySafely() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _subscriptionsSub?.cancel();
    super.dispose();
  }

  void clearError(){
    _errorMessage = null;
    _notifySafely();
  }
}