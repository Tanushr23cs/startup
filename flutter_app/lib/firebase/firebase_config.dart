import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

const FirebaseOptions firebaseOptions = FirebaseOptions(
  apiKey: String.fromEnvironment(
    'FIREBASE_API_KEY',
    defaultValue: 'AIzaSyBbflm_TWW0_Q8vKVZhMGaLlLNglfxI-Ak',
  ),
  authDomain: String.fromEnvironment(
    'FIREBASE_AUTH_DOMAIN',
    defaultValue: 'smartsafety-41eeb.firebaseapp.com',
  ),
  databaseURL: String.fromEnvironment(
    'FIREBASE_DATABASE_URL',
    defaultValue:
        'https://smartsafety-41eeb-default-rtdb.asia-southeast1.firebasedatabase.app',
  ),
  projectId: String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
    defaultValue: 'smartsafety-41eeb',
  ),
  storageBucket: String.fromEnvironment(
    'FIREBASE_STORAGE_BUCKET',
    defaultValue: 'smartsafety-41eeb.firebasestorage.app',
  ),
  messagingSenderId: String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
    defaultValue: '10990419084',
  ),
  appId: String.fromEnvironment(
    'FIREBASE_APP_ID',
    defaultValue: '1:10990419084:web:e9df83a5e62425fb5bcfa9',
  ),
  measurementId: kIsWeb
      ? String.fromEnvironment(
          'FIREBASE_MEASUREMENT_ID',
          defaultValue: 'G-GGDHYWRFJ7',
        )
      : null,
);

