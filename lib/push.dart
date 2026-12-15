import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'push_web_notification_stub.dart'
    if (dart.library.html) 'push_web_notification_web.dart' as web_notifications;

const _webOptions = FirebaseOptions(
  apiKey: 'AIzaSyCm9PaG-aHdNiatVcsd6j2m5i7M0X_rghI',
  appId: '1:257455055808:web:5efa79d48d6476312c1e25',
  messagingSenderId: '257455055808',
  projectId: 'tombdo',
  authDomain: 'tombdo.firebaseapp.com',
  storageBucket: 'tombdo.firebasestorage.app',
);

const _androidOptions = FirebaseOptions(
  apiKey: 'AIzaSyA0uywOzdeJav0nKD5DYwt4bhvRbQvrKdM',
  appId: '1:257455055808:android:3992182b562967a02c1e25',
  messagingSenderId: '257455055808',
  projectId: 'tombdo',
  storageBucket: 'tombdo.firebasestorage.app',
);

const _vapidKey =
    'BCSZmoVDSjfs7I_CKmvwd-rtjJxBtccQvd0vXDLqdqx5utea1ra2IMhSTbSMV3KetzGqMp9bwfkgpyeGG76H13Y';
const _channel = AndroidNotificationChannel(
  'tombdo_orders',
  'Commandes Tombdo',
  description: 'Notifications des nouvelles commandes Tombdo',
  importance: Importance.max,
);

final FlutterLocalNotificationsPlugin _localNotifications =
    FlutterLocalNotificationsPlugin();
StreamSubscription<String>? _tokenSubscription;
StreamSubscription<RemoteMessage>? _foregroundSubscription;
bool _firebaseReady = false;

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (!kIsWeb) {
    await Firebase.initializeApp(options: _androidOptions);
  }
}

Future<void> initPush() async {
  try {
    await Firebase.initializeApp(
      options: kIsWeb ? _webOptions : _androidOptions,
    );
    _firebaseReady = true;

    if (!kIsWeb) {
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      await _localNotifications.initialize(
        const InitializationSettings(android: androidSettings),
      );
      await _localNotifications
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(_channel);
      await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    }

    await _foregroundSubscription?.cancel();
    _foregroundSubscription = FirebaseMessaging.onMessage.listen((message) async {
      final notification = message.notification;
      if (notification == null) return;
      if (kIsWeb) {
        web_notifications.showWebNotification(
          notification.title ?? 'Nouvelle commande Tombdo',
          notification.body ?? 'Une nouvelle commande vient d’être reçue.',
        );
      } else {
        await _localNotifications.show(
          notification.hashCode,
          notification.title ?? 'Nouvelle commande Tombdo',
          notification.body ?? 'Une nouvelle commande vient d’être reçue.',
          NotificationDetails(
            android: AndroidNotificationDetails(
              _channel.id,
              _channel.name,
              channelDescription: _channel.description,
              importance: Importance.max,
              priority: Priority.high,
              icon: '@mipmap/ic_launcher',
            ),
          ),
        );
      }
    });
  } catch (e, stack) {
    debugPrint('Initialisation Firebase/FCM impossible: $e\n$stack');
  }
}

Future<bool> isAdmin() async {
  final userId = Supabase.instance.client.auth.currentUser?.id;
  if (userId == null) return false;
  try {
    final row = await Supabase.instance.client
        .from('admins')
        .select('user_id')
        .eq('user_id', userId)
        .maybeSingle();
    return row != null;
  } catch (e) {
    debugPrint('Vérification administrateur impossible: $e');
    return false;
  }
}

Future<void> _saveToken(String token) async {
  final client = Supabase.instance.client;
  final userId = client.auth.currentUser?.id;
  if (userId == null) throw StateError('Connecte-toi avant d’activer les notifications.');
  final allowed = await isAdmin();
  if (!allowed) throw StateError('Ce compte n’est pas autorisé à recevoir les notifications administrateur.');
  await client.from('push_tokens').upsert(
    {'token': token, 'user_id': userId, 'platform': kIsWeb ? 'web' : 'android'},
    onConflict: 'token',
  );
}

/// À appeler depuis le bouton « Activer les notifications ».
Future<String> enablePush() async {
  if (!_firebaseReady) return 'Firebase n’a pas pu démarrer. Vérifie la configuration Firebase.';
  try {
    final settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    if (settings.authorizationStatus != AuthorizationStatus.authorized &&
        settings.authorizationStatus != AuthorizationStatus.provisional) {
      return 'Autorisation des notifications refusée. Active-la dans les paramètres de l’appareil.';
    }

    final token = kIsWeb
        ? await FirebaseMessaging.instance.getToken(vapidKey: _vapidKey)
        : await FirebaseMessaging.instance.getToken();
    if (token == null || token.isEmpty) return 'Firebase n’a fourni aucun jeton FCM.';
    await _saveToken(token);

    await _tokenSubscription?.cancel();
    _tokenSubscription = FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
      _saveToken(newToken).catchError((Object e) {
        debugPrint('Mise à jour du jeton FCM impossible: $e');
      });
    });
    return 'Notifications activées sur cet appareil.';
  } catch (e) {
    return 'Activation impossible : $e';
  }
}

Future<void> removeCurrentPushToken() async {
  try {
    final token = kIsWeb
        ? await FirebaseMessaging.instance.getToken(vapidKey: _vapidKey)
        : await FirebaseMessaging.instance.getToken();
    if (token != null) {
      await Supabase.instance.client.from('push_tokens').delete().eq('token', token);
    }
    await FirebaseMessaging.instance.deleteToken();
  } catch (e) {
    debugPrint('Suppression du jeton FCM impossible: $e');
  }
}
