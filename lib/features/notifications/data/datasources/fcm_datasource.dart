import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../../../../core/constants/firestore_paths.dart';

class FCMDatasource {
  FCMDatasource({FirebaseFirestore? firestore, FirebaseMessaging? messaging})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _messaging = messaging ?? FirebaseMessaging.instance;

  final FirebaseFirestore _firestore;
  final FirebaseMessaging _messaging;

  /// Guarda el token FCM actual del usuario en Firestore.
  /// Se usa el deviceId (si se pudiera obtener) o el propio token como ID para soportar multi-device.
  /// Ruta: users/{uid}/fcm_tokens/{token}
  Future<void> saveToken(String userId) async {
    try {
      final token = await _messaging.getToken();
      if (token == null) return;

      // Usamos el mismo token como ID del documento para evitar duplicados
      // y facilitar el borrado si cambia.
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('fcm_tokens')
          .doc(token)
          .set({
            'token': token,
            'createdAt': FieldValue.serverTimestamp(),
            'platform': 'flutter', // Podríamos detectar OS si fuera necesario
            'lastRefreshedAt': FieldValue.serverTimestamp(),
          });
    } catch (e) {
      // Manejar error silenciosamente o loggear en Crashlytics
    }
  }

  /// Borra el token al hacer logout para evitar notificaciones no deseadas.
  Future<void> deleteToken(String userId) async {
    try {
      final token = await _messaging.getToken();
      if (token == null) return;

      await _firestore
          .collection('users')
          .doc(userId)
          .collection('fcm_tokens')
          .doc(token)
          .delete();
    } catch (e) {
      // Error silencioso
    }
  }
}
