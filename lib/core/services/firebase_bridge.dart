import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../firebase_options.dart';

class FirebaseBridge {
  FirebaseBridge._();
  static final FirebaseBridge instance = FirebaseBridge._();

  bool _initialized = false;

  Future<void> initialize({bool enableAnonymousSignIn = false}) async {
    if (_initialized) return;
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    if (enableAnonymousSignIn) {
      try {
        await _ensureSignedIn();
      } catch (_) {}
    }
    _initialized = true;
  }

  Future<void> _ensureSignedIn() async {
    final auth = FirebaseAuth.instance;
    if (auth.currentUser == null) {
      await auth.signInAnonymously();
    }
  }
}
