import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return const FirebaseOptions(
        apiKey: 'AIzaSyCNnUQFChQjZ7lisSiDbcokRuswIH5BZis',
        authDomain: 'order-up-92a1a.firebaseapp.com',
        projectId: 'order-up-92a1a',
        storageBucket: 'order-up-92a1a.firebasestorage.app',
        messagingSenderId: '796235784026',
        appId: '1:796235784026:web:0a944354fbaf416a299d63',
      );
    } else {
      // Android and iOS configuration is handled by google-services.json / GoogleService-Info.plist
      return const FirebaseOptions(
        apiKey: 'AIzaSyCNnUQFChQjZ7lisSiDbcokRuswIH5BZis',
        appId: '1:796235784026:web:0a944354fbaf416a299d63',
        messagingSenderId: '796235784026',
        projectId: 'order-up-92a1a',
      );
    }
  }
}