import 'package:atur_dompet/core/services/home_widget_service.dart';
import 'dart:async';
import 'dart:developer';

import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/config/utils/route.dart';
import 'package:atur_dompet/core/components/custom_notification.dart';
import 'package:atur_dompet/core/models/user_profile.dart';
import 'package:atur_dompet/core/repositories/auth_repository.dart';
import 'package:atur_dompet/core/repositories/reminder_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthController extends GetxController {
  // repository
  final AuthRepository _authRepo;
  AuthController(this._authRepo);

  // state
  final Rx<User?> currentUser = Rx<User?>(null);
  final Rx<UserProfile?> userProfile = Rx<UserProfile?>(null);

  var isLoading = false.obs;
  var isObsecurePass = true.obs;
  var isObsecureConfirmPass = true.obs;
  StreamSubscription<AuthState>? _authSubscription;

  // text controller
  late TextEditingController nameC,
      emailC,
      passwordC,
      confirmPasswordC,
      newPasswordC,
      newConfirmPasswordC;

  // init
  @override
  Future<void> onInit() async {
    super.onInit();

    nameC = TextEditingController();
    emailC = TextEditingController();
    passwordC = TextEditingController();
    confirmPasswordC = TextEditingController();
    newPasswordC = TextEditingController();
    newConfirmPasswordC = TextEditingController();

    // Auth state changes
    currentUser.value = _authRepo.getCurrentUser();
    if (currentUser.value != null) {
      await fetchProfileData(currentUser.value!.id);
    }

    _authSubscription = _authRepo.authStateChanges.listen((data) async {
      if (data.event == AuthChangeEvent.passwordRecovery) {
        Get.toNamed(RouteNames.resetPassword);
      }
      currentUser.value = data.session?.user;

      // Jika statusnya login, ambil profilnya. Jika logout, kosongkan.
      if (currentUser.value != null) {
        await fetchProfileData(currentUser.value!.id);
      } else {
        userProfile.value = null;
        await HomeWidgetService.clear();
      }
    });
  }

  @override
  void onClose() {
    _authSubscription?.cancel();
    nameC.dispose();
    emailC.dispose();
    passwordC.dispose();
    confirmPasswordC.dispose();
    newPasswordC.dispose();
    newConfirmPasswordC.dispose();
    super.onClose();
  }

  // fetch profile data
  Future<void> fetchProfileData(String uid) async {
    isLoading.value = true;

    try {
      final data = await _authRepo.getUserProfile(uid);
      userProfile.value = data;

      isLoading.value = false;
    } catch (e) {
      log('Gagal mengambil data profil: $e');

      isLoading.value = false;
    }
  }

  // login (AUTH-02)
  Future<void> login() async {
    if (emailC.text.isEmpty || passwordC.text.isEmpty) {
      CustomNotification.showError(Dictionary.formIsRequired);
    }

    try {
      isLoading.value = true;
      await _authRepo.login(emailC.text, passwordC.text);
      clearControllers();

      CustomNotification.showSuccess(Dictionary.succLogin);
      Get.offAllNamed(RouteNames.home);
    } on AuthException catch (e) {
      CustomNotification.showError(e.message);
    } catch (e) {
      CustomNotification.showError(Dictionary.failLogin);
    } finally {
      isLoading.value = false;
    }
  }

  // register (AUTH-01)
  Future<void> register() async {
    if (nameC.text.isEmpty ||
        emailC.text.isEmpty ||
        passwordC.text.isEmpty ||
        confirmPasswordC.text.isEmpty) {
      CustomNotification.showError(Dictionary.formIsRequired);
      return;
    }

    // check password & confirm password
    if (passwordC.text != confirmPasswordC.text) {
      CustomNotification.showError(Dictionary.passwordNotMatch);
    }

    try {
      isLoading.value = true;

      final res = await _authRepo.register(
        nameC.text,
        emailC.text,
        passwordC.text,
      );

      if (res!.user != null) {
        clearControllers();

        Get.defaultDialog(
          title: Dictionary.success,
          middleText: Dictionary.succRegister,
          textConfirm: Dictionary.loginBtn,
          confirmTextColor: Colors.white,
          onConfirm: () {
            CustomNotification.showSuccess(Dictionary.succRegister);
            Get.offAllNamed(RouteNames.login);
          },
        );
      }
    } on AuthException catch (e) {
      CustomNotification.showError(e.message);
      log('Error Auth Supabase: ${e.message}');
    } on PostgrestException catch (e) {
      log('Error Database (Mungkin RLS/Insert Profiles): ${e.message}');
    } catch (e) {
      CustomNotification.showError(Dictionary.failRegister);
    } finally {
      isLoading.value = false;
    }
  }

  // edit profile
  Future<void> updateProfile(String name, String email) async {
    try {
      isLoading.value = true;

      await _authRepo.updateProfile(name, email);

      if (currentUser.value != null) {
        await fetchProfileData(currentUser.value!.id);
      }

      CustomNotification.showSuccess(Dictionary.succUpdateProfile);
    } on AuthException catch (e) {
      CustomNotification.showError(e.message);
    } catch (e) {
      CustomNotification.showError(Dictionary.failUpdateProfile);
    } finally {
      isLoading.value = false;
    }
  }

  // logout (AUTH-02)
  Future<void> logout() async {
    Get.defaultDialog(
      title: Dictionary.logout,
      middleText: Dictionary.logoutDialog,
      textConfirm: Dictionary.logoutBtn,
      buttonColor: Colors.red,
      textCancel: Dictionary.cancelBtn,
      confirmTextColor: Colors.white,
      onConfirm: () async {
        await _authRepo.logout();
        clearControllers();
        Get.offAllNamed(RouteNames.login);
      },
    );
  }

  // change password (AUTH-04)
  Future<bool> updatePassword({bool popOnSuccess = true}) async {
    final newPassword = newPasswordC.text;
    final confirmPassword = newConfirmPasswordC.text;

    if (newPassword.isEmpty || confirmPassword.isEmpty) {
      CustomNotification.showError(Dictionary.formIsRequired);
      return false;
    }
    if (newPassword.length < 6) {
      CustomNotification.showError(Dictionary.passwordTooShort);
      return false;
    }
    if (newPassword != confirmPassword) {
      CustomNotification.showError(Dictionary.passwordNotMatch);
      return false;
    }

    try {
      isLoading.value = true;
      await _authRepo.updatePassword(newPassword);
      newPasswordC.clear();
      newConfirmPasswordC.clear();
      isObsecurePass.value = true;
      isObsecureConfirmPass.value = true;

      if (popOnSuccess) Get.back();
      CustomNotification.showSuccess(Dictionary.succChangePassword);
      return true;
    } on AuthException catch (e) {
      CustomNotification.showError(e.message);
      return false;
    } catch (e) {
      CustomNotification.showError(Dictionary.failChangePassword);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // forgot password (AUTH-03)
  Future<void> forgotPassword() async {
    final email = emailC.text.trim();
    if (email.isEmpty) {
      CustomNotification.showError(Dictionary.formIsRequired);
      return;
    }
    if (!GetUtils.isEmail(email)) {
      CustomNotification.showError(Dictionary.invalidEmail);
      return;
    }

    try {
      isLoading.value = true;
      await _authRepo.resetPassword(email);
      emailC.clear();

      Get.back();
      CustomNotification.showSuccess(Dictionary.succPasswordResetEmail);
    } on AuthException catch (e) {
      CustomNotification.showError(e.message);
    } catch (e) {
      CustomNotification.showError(Dictionary.failResetPassword);
    } finally {
      isLoading.value = false;
    }
  }

  // Delete Account
  Future<void> deleteAccount() async {
    Get.defaultDialog(
      title: Dictionary.deleteAccount,
      middleText: Dictionary.deleteAccountDialog,
      textConfirm: Dictionary.confirmBtn,
      buttonColor: Colors.red,
      textCancel: Dictionary.cancelBtn,
      confirmTextColor: Colors.white,
      onConfirm: () async {
        try {
          Get.back();
          isLoading.value = true;
          final userId = currentUser.value?.id;

          await _authRepo.deleteAccount();
          if (userId != null) await ReminderRepository().clear(userId);
          clearControllers();

          CustomNotification.showSuccess('Akun berhasil dihapus');
          Get.offAllNamed(RouteNames.login);
        } on AuthException catch (e) {
          CustomNotification.showError(e.message);
        } catch (e) {
          CustomNotification.showError('Gagal menghapus akun.');
          log('Error Delete Account: $e');
        } finally {
          isLoading.value = false;
        }
      },
    );
  }

  /// helper
  // clear controllers
  void clearControllers() {
    emailC.clear();
    passwordC.clear();
    nameC.clear();
    confirmPasswordC.clear();
    newPasswordC.clear();
    newConfirmPasswordC.clear();

    // Reset visibility to hidden
    isObsecurePass.value = true;
    isObsecureConfirmPass.value = true;
  }

  // change password visibility
  void changePasswordVisibility() {
    isObsecurePass.value = !isObsecurePass.value;
  }

  void changeConfirmPasswordVisibility() {
    isObsecureConfirmPass.value = !isObsecureConfirmPass.value;
  }
}
