import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    throw UnsupportedError('Plataforma no configurada aún.');
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'PEGA_AQUI_TU_API_KEY',
    appId: 'PEGA_AQUI_TU_APP_ID',
    messagingSenderId: 'PEGA_AQUI_TU_MESSAGING_SENDER_ID',
    projectId: 'PEGA_AQUI_TU_PROJECT_ID',
    authDomain: 'PEGA_AQUI_TU_AUTH_DOMAIN',
    storageBucket: 'PEGA_AQUI_TU_STORAGE_BUCKET',
  );
}
