import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../domain/models/subscription.dart';
import '../firebase_options.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  debugPrint(
    '[FCM Background] Mensaje recibido: ${message.messageId} | '
        'Titulo: ${message.notification?.title}',
  );
}

class NotificationService {
  static const String channelId = 'merxsell_billing_channel';
  static const String channelName = 'Alertas y Cobros Merxsell';
  static const String channelDescription = 'Notificaciones Push y Recordatorios';

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotification =
      FlutterLocalNotificationsPlugin();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onMessageOpenedSub;
  StreamSubscription<String>? _tokenRefreshSub;

  final Set<String> _notifiedBillingIds = {};
  bool _isInitialized = false;

  Future<void> initialize() async {
    if(_isInitialized) return;

    //Permisos
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    debugPrint('[FCM] Estado de permiso: ${settings.authorizationStatus}');

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    await _localNotification.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        debugPrint('[Notificación tocada] payload: ${response.payload}');
      },
    );

    const androidChannel = AndroidNotificationChannel(
      channelId,
      channelName,
      description: channelDescription,
      importance: Importance.high,
    );

    await _localNotification
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);

    _onMessageSub = FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final notification = message.notification;
      final title = notification?.title ?? message.data['title'] as String?;
      final body = notification?.body ?? message.data['body'] as String?;

      if (title != null || body != null) {
        showLocalNotification(
          id: message.hashCode,
          title: title ?? 'Merxsell',
          body: body ?? '',
          payload: message.data['route'] as String?,
        );
      }
    });

    _onMessageOpenedSub =
        FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
          debugPrint('[FCM] App abierta desde notificación: ${message.messageId}');
        });

    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      debugPrint(
        '[FCM] App iniciada desde estado cerrado por push: ${initialMessage.messageId}',
      );
    }

    _isInitialized = true;
  }
  Future<void> syncUserToken(String? uid) async {
    await _tokenRefreshSub?.cancel();
    _tokenRefreshSub = null;

    if (uid == null) {
      _notifiedBillingIds.clear();
      return;
    }

    try {
      _tokenRefreshSub = _messaging.onRegistered.listen(
          (token) async {
            debugPrint('[FCM Token] $token');
            await _saveTokenToFirestore(uid, token);
          },
          onError: (error){
            debugPrint('[FCM] Error en onRegistered: $error');
          },
      );
      await _messaging.register();
    } catch (e) {
      debugPrint('[FCM] Error al obtener/guardar token: $e');
    }
  }

  Future<void> _saveTokenToFirestore(String uid, String token) async {
    await _firestore.collection('users').doc(uid).set(
      {
        'fcmToken': token,
        'fcmUpdatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> showLocalNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDescription,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    await _localNotification.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: details,
      payload: payload,
    );
  }

  /// Notifica los cobros que se aproximan en 3 dias
  Future<void> notifyUpcomingBillings(List<Subscription> subscriptions) async {
    for (final sub in subscriptions) {
      if (sub.daysUntilBilling <= 3 && !_notifiedBillingIds.contains(sub.id)) {
        _notifiedBillingIds.add(sub.id);

        final whenText = switch (sub.daysUntilBilling) {
          0 => 'hoy',
          1 => 'mañana',
          _ => 'en ${sub.daysUntilBilling} días',
        };

        await showLocalNotification(
          id: sub.id.hashCode,
          title: 'Cobro proximo: ${sub.name}',
          body: 'Se cobrara \$ ${sub.monthlyCost} $whenText.',
          payload: sub.id,
        );
      }
    }
  }

  Future<void> dispose() async {
    await _onMessageSub?.cancel();
    await _onMessageOpenedSub?.cancel();
    await _tokenRefreshSub?.cancel();
  }
}