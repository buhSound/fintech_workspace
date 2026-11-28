import 'package:flutter/foundation.dart';
import '../domain/models/subscription.dart';
import "../domain/models/mock_data.dart";
import "../services/firestore_subscription_service.dart";
import 'dart:async';

class SubscriptionViewModel extends ChangeNotifier {
  final FirestoreSubscriptionService _firestoreService;

  StreamSubscription<List<Subscription>>? _subscriptionsSub;
  String? _currentUid;
  List<Subscription> _subscriptions = [];
  bool _isLoading = false;
  bool _isDisposed = false;
  String? _errorMessage;
  
  SubscriptionViewModel({
    required this._firestoreService,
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
  Future<void> addSubscription(Subscription subscription) async {
    final uid = _currentUid;
    if (uid == null) {
      _errorMessage = 'Debes iniciar sesion para guardar suscripciones.';
      _notifySafely();
      return;
    }

    try {
      _errorMessage = null;
      await _firestoreService.saveSubscription(uid, subscription);
    } catch (e) {
      _errorMessage = 'No se pudo guardar la suscripcion: $e';
      _notifySafely();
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
}