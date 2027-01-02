import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/config/utils/route.dart';
import 'package:atur_dompet/core/components/auth_template.dart';
import 'package:atur_dompet/core/components/custom_notification.dart';
import 'package:atur_dompet/modules/auth/controller/auth_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

class ResetPasswordPage extends GetView<AuthController> {
  const ResetPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    controller.newPasswordC.clear();
    controller.newConfirmPasswordC.clear();

    return AuthTemplate(
      header: const Text(Dictionary.resetPassword),
      child: Column(
        children: [
          const Text(
            Dictionary.resetPasswordInstructions,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),

          // New Password
          Obx(
            () => TextField(
              controller: controller.newPasswordC,
              obscureText: controller.isObsecurePass.value,
              decoration: InputDecoration(
                labelText: Dictionary.newPassword,
                prefixIcon: const Icon(Icons.lock_outline),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(
                    controller.isObsecurePass.value
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                  onPressed: () => controller.changePasswordVisibility(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 15),

          // Confirm Password
          Obx(
            () => TextField(
              controller: controller.newConfirmPasswordC,
              obscureText: controller.isObsecureConfirmPass.value,
              decoration: InputDecoration(
                labelText: Dictionary.confirmPassword,
                prefixIcon: const Icon(Icons.lock_reset),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(
                    controller.isObsecureConfirmPass.value
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                  onPressed: () => controller.changeConfirmPasswordVisibility(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Submit
          SizedBox(
            width: double.infinity,
            height: 50,
            child: Obx(
              () => ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
                onPressed: controller.isLoading.value
                    ? null
                    : () async {
                        if (controller.newPasswordC.text.isEmpty ||
                            controller.newConfirmPasswordC.text.isEmpty) {
                          CustomNotification.showError(
                            Dictionary.formIsRequired,
                          );
                          return;
                        }
                        if (controller.newPasswordC.text !=
                            controller.newConfirmPasswordC.text) {
                          CustomNotification.showError(
                            Dictionary.passwordNotMatch,
                          );
                          return;
                        }

                        final updated = await controller.updatePassword(
                          popOnSuccess: false,
                        );
                        if (updated) Get.offAllNamed(RouteNames.login);
                      },
                child: controller.isLoading.value
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        Dictionary.resetPasswordBtn,
                        style: TextStyle(color: Colors.white),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
