import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:html_viewer/app/views/main_screen.dart';
import '../views/login_screen.dart';

enum UserType { google, facebook, guest }

class AuthController extends GetxController {
  final GetStorage box = GetStorage();

  late final GoogleSignIn _googleSignIn;

  final isLoggedIn = false.obs;
  final userType = UserType.guest.obs;
  final userEmail = ''.obs;
  final userName = ''.obs;
  final userPhoto = ''.obs;

  @override
  void onInit() {
    super.onInit();

    _googleSignIn = GoogleSignIn.instance;

    _googleSignIn.initialize(
      serverClientId:
      '888032308137-eelqnonpi5qt2f76g0ls0ntmsrv98uo5.apps.googleusercontent.com',
    );

    // Restore session
    isLoggedIn.value = box.read('isLoggedIn') ?? false;
    userType.value =
    UserType.values[box.read('userType') ?? UserType.guest.index];
    userEmail.value = box.read('email') ?? '';
    userName.value = box.read('name') ?? '';
    userPhoto.value = box.read('photo') ?? '';
  }

  Future<void> awaitGoogleInit() async {
    await _googleSignIn.initialize();
  }

  // ================= GOOGLE LOGIN =================
  Future<void> signInWithGoogle() async {
    try {
      /// ✅ Correct method in v7.x
      final GoogleSignInAccount? account =
      await _googleSignIn.authenticate();

      if (account == null) {
        return; // user cancelled
      }

      userType.value = UserType.google;
      userEmail.value = account.email;
      userName.value = account.displayName ?? 'Google User';
      userPhoto.value = account.photoUrl ?? '';

      _persistLogin();
    } catch (e, s) {
      print('Google Sign-In Error: $e');
      print(s);
      Get.snackbar(
        'Google Login Failed',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // ================= FACEBOOK LOGIN =================
  Future<void> signInWithFacebook() async {
    try {
      final LoginResult result = await FacebookAuth.instance.login(
        permissions: ['email', 'public_profile'],
      );

      if (result.status != LoginStatus.success) {
        Get.snackbar(
          'Facebook Login',
          result.message ?? 'Login cancelled',
        );
        return;
      }

      final userData = await FacebookAuth.instance.getUserData(
        fields: "name,email,picture.width(200)",
      );

      userType.value = UserType.facebook;
      userName.value = userData['name'] ?? 'Facebook User';
      userEmail.value = userData['email'] ?? '';
      userPhoto.value =
          userData['picture']?['data']?['url'] ?? '';

      _persistLogin();
    } catch (e, s) {
      print('Facebook Login Error: $e');
      print(s);
      Get.snackbar(
        'Facebook Login Failed',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // ================= GUEST LOGIN =================
  void loginAsGuest() {
    userType.value = UserType.guest;
    userEmail.value = '';
    userName.value = 'Guest';
    userPhoto.value = '';

    _persistLogin();
  }

  // ================= SAVE SESSION =================
  void _persistLogin() {
    isLoggedIn.value = true;

    box.write('isLoggedIn', true);
    box.write('userType', userType.value.index);
    box.write('email', userEmail.value);
    box.write('name', userName.value);
    box.write('photo', userPhoto.value);

    Get.offAll(() => MainScreen());
  }

  bool get isGuest => userType.value == UserType.guest;

  // ================= LOGOUT =================
  Future<void> logout() async {
    if (userType.value == UserType.google) {
      await _googleSignIn.signOut();
    }

    if (userType.value == UserType.facebook) {
      await FacebookAuth.instance.logOut();
    }

    box.erase();
    isLoggedIn.value = false;

    Get.offAll(() => LoginScreen());
  }
}
