import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  AuthService();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _usersRef =
      FirebaseDatabase.instance.ref('aerofleet/users');

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserCredential> signInWithEmail(String email, String password) async {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential> createUserWithEmail(
    String email,
    String password,
  ) async {
    return _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<UserCredential> signInWithGoogle() async {
    final GoogleSignIn googleSignIn = GoogleSignIn.instance;
    await googleSignIn.initialize();

    final googleUser = await googleSignIn.authenticate();

    final googleAuth = googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    return _auth.signInWithCredential(credential);
  }

  Future<void> saveUserProfile({
    required String uid,
    required String name,
    required String email,
    String vehicleName = '',
    String vehicleNumber = '',
    int safetyScore = 100,
  }) async {
    final now = ServerValue.timestamp;
    final ref = _usersRef.child(uid);
    final snapshot = await ref.get();

    final data = {
      'uid': uid,
      'name': name,
      'email': email,
      'vehicleName': vehicleName,
      'vehicleNumber': vehicleNumber,
      'safetyScore': safetyScore,
      'createdAt': snapshot.exists ? snapshot.child('createdAt').value ?? now : now,
      'lastLogin': now,
    };

    if (!snapshot.exists) {
      await ref.set(data);
    } else {
      await ref.update({
        'uid': uid,
        'name': name,
        'email': email,
        'vehicleName': vehicleName,
        'vehicleNumber': vehicleNumber,
        'lastLogin': now,
      });
    }
  }

  Future<void> updateLastLogin(String uid) async {
    await _usersRef.child(uid).update({
      'lastLogin': ServerValue.timestamp,
    });
  }

  Future<void> signOut() async {
    await GoogleSignIn.instance.signOut();
    await _auth.signOut();
  }
}
