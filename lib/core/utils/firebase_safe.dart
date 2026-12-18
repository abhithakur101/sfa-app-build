import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

bool? _firebaseReady;
Future<bool>? _firebaseInit;

/// Initializes Firebase once. Returns false (never throws) when Firebase is
/// not configured, e.g. an iOS build without GoogleService-Info.plist.
Future<bool> ensureFirebase() {
  final cached = _firebaseReady;
  if (cached != null) return Future.value(cached);
  return _firebaseInit ??= _initFirebase();
}

Future<bool> _initFirebase() async {
  try {
    await Firebase.initializeApp();
    _firebaseReady = true;
  } catch (e) {
    debugPrint('Firebase unavailable, push notifications disabled: $e');
    _firebaseReady = false;
  }
  return _firebaseReady!;
}
