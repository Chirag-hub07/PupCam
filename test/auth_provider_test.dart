import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';
import 'package:pupcam/firebase_options.dart';
import 'package:pupcam/providers/auth_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  });

  test('AuthProvider can initialize and reflect the Firebase auth state', () async {
    final provider = AuthProvider();

    await provider.initialize();

    expect(provider.isLoggedIn, isFalse);
    expect(provider.error, isNull);
  });
}
