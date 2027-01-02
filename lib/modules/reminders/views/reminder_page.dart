import 'package:app_settings/app_settings.dart';
import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/core/components/custom_appbar.dart';
import 'package:atur_dompet/core/models/reminder.dart';
import 'package:atur_dompet/core/services/notification_service.dart';
import 'package:atur_dompet/modules/reminders/controller/reminder_controller.dart';
import 'package:atur_dompet/modules/reminders/views/reminder_form_page.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class ReminderPage extends GetView<ReminderController> {
  const ReminderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar.standard(title: Dictionary.setReminder),
      body: Container(
        padding: const EdgeInsets.all(8),
        child: !NotificationService.isSupported
            ? const Center(child: Text(Dictionary.reminderUnsupported))
            : Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!controller.hasPermission.value) return _permissionGate();
                if (controller.reminders.isEmpty) {
                  return const Center(child: Text(Dictionary.noReminder));
                }
                return ListView(
                  children: controller.reminders.map(_tile).toList(),
                );
              }),
      ),
      floatingActionButton: !NotificationService.isSupported
          ? null
          : Obx(
              () => controller.hasPermission.value
                  ? Container(
                      decoration: BoxDecoration(
                        color: Colors.black,
                        border: Border.all(color: Colors.black, width: 2),
                        boxShadow: const [
                          BoxShadow(color: Colors.grey, offset: Offset(4, 4)),
                        ],
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.notification_add_outlined,
                          color: Colors.white,
                        ),
                        tooltip: Dictionary.addTransaction,
                        onPressed: () => Get.to(() => const ReminderFormPage()),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
    );
  }

  Widget _permissionGate() => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Icon(Icons.notifications_off_outlined, size: 64),
          const SizedBox(height: 16),
          const Text(
            Dictionary.reminderPermissionBody,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () async {
              if (!await controller.requestPermission()) {
                await AppSettings.openAppSettings(
                  type: AppSettingsType.notification,
                );
              }
            },
            child: const Text(Dictionary.reminderAllowBtn),
          ),
        ],
      ),
    ),
  );

  Widget _tile(Reminder r) => Card(
    child: ListTile(
      title: Text(r.title, style: Get.textTheme.headlineSmall),
      subtitle: Text(
        [if (r.note.isNotEmpty) "\"${r.note}\"", _schedule(r)].join('\n'),
        style: Get.textTheme.bodySmall,
      ),
      onTap: () => Get.to(() => ReminderFormPage(reminder: r)),
      trailing: Switch(
        value: r.isActive && !r.isExpired,
        onChanged: (value) => controller.toggle(r, value),
      ),
    ),
  );

  String _schedule(Reminder r) {
    final time = DateFormat.Hm().format(r.dateTime);
    return switch (r.repeat) {
      ReminderRepeat.once =>
        '${DateFormat('d MMM yyyy').format(r.dateTime)}, $time',
      ReminderRepeat.daily => 'Daily, $time',
      ReminderRepeat.weekly =>
        '${r.weekdays.map((d) => Dictionary.weekdaysShort[d - 1]).join(', ')}, $time',
      ReminderRepeat.monthly => 'Monthly on day ${r.dateTime.day}, $time',
    };
  }
}
