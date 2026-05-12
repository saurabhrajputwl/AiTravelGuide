import 'package:ai_travelguide/routes/app_routes.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';


class AuthController extends GetxController {
  final _auth = FirebaseAuth.instance;
  final _google = GoogleSignIn();

  final isLoading = false.obs;
  final errorMessage = ''.obs;
  Rxn<User> user = Rxn<User>();

  @override
  void onInit() {
    super.onInit();
    // Auto-listen to auth state changes
    user.bindStream(_auth.authStateChanges());
    ever(user, _handleAuthChange);
  }

  void _handleAuthChange(User? u) {
    if (u == null) {
      Get.offAllNamed(AppRoutes.login);
    } else {
      Get.offAllNamed(AppRoutes.home);
    }
  }

  // ── Email/Password Sign Up ────────────────────────────
  Future<void> signUp(String email, String password) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
    } on FirebaseAuthException catch (e) {
      errorMessage.value = e.message ?? 'Sign up failed';
    } finally {
      isLoading.value = false;
    }
  }

  // ── Email/Password Sign In ────────────────────────────
  Future<void> signIn(String email, String password) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
    } on FirebaseAuthException catch (e) {
      errorMessage.value = e.message ?? 'Sign in failed';
    } finally {
      isLoading.value = false;
    }
  }

  // ── Google Sign In ─────────────────────────────────────
  Future<void> signInWithGoogle() async {
    isLoading.value = true;
    try {
      final googleUser = await _google.signIn();
      if (googleUser == null) return;
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      await _auth.signInWithCredential(credential);
    } catch (e) {
      errorMessage.value = 'Google sign in failed';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signOut() async {
    await _google.signOut();
    await _auth.signOut();
  }

  String get userId => _auth.currentUser?.uid ?? '';
  String get userName => _auth.currentUser?.displayName
      ?? _auth.currentUser?.email?.split('@').first
      ?? 'Traveler';
}
