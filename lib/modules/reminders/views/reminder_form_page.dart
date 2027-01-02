import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/core/components/custom_appbar.dart';
import 'package:atur_dompet/core/models/reminder.dart';
import 'package:atur_dompet/modules/reminders/controller/reminder_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class ReminderFormPage extends StatefulWidget {
  final Reminder? reminder;
  const ReminderFormPage({super.key, this.reminder});

  @override
  State<ReminderFormPage> createState() => _ReminderFormPageState();
}

class _ReminderFormPageState extends State<ReminderFormPage> {
  final controller = Get.find<ReminderController>();
  late final titleC = TextEditingController(text: widget.reminder?.title);
  late final noteC = TextEditingController(text: widget.reminder?.note);
  late ReminderRepeat repeat = widget.reminder?.repeat ?? ReminderRepeat.daily;
  late DateTime date =
      widget.reminder?.dateTime ?? DateTime.now().add(const Duration(hours: 1));
  late TimeOfDay time = TimeOfDay.fromDateTime(date);
  late final weekdays = <int>{...?widget.reminder?.weekdays};
  bool isSaving = false;

  @override
  void dispose() {
    titleC.dispose();
    noteC.dispose();
    super.dispose();
  }

  // Save Reminder
  Future<void> _save() async {
    setState(() => isSaving = true);
    final saved = await controller.save(
      id: widget.reminder?.id,
      title: titleC.text,
      note: noteC.text,
      dateTime: DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
      repeat: repeat,
      weekdays: weekdays.toList(),
    );
    if (!mounted) return;
    if (saved) {
      Navigator.of(context).pop();
    } else {
      setState(() => isSaving = false);
    }
  }

  // Date Picker
  Future<void> _pickDate() async {
    final now = DateTime.now();
    final first = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: date.isBefore(first) ? first : date,
      firstDate: first,
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null) setState(() => date = picked);
  }

  // Time Picker
  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: time);
    if (picked != null) setState(() => time = picked);
  }

  // Chip Widget
  Widget _chip(String label, bool selected, VoidCallback onTap) => ChoiceChip(
    label: Text(
      label,
      style: Theme.of(context).textTheme.labelSmall!.copyWith(
        color: selected ? Colors.white : Colors.black,
      ),
    ),
    labelPadding: const EdgeInsets.symmetric(horizontal: 2, vertical: 0),
    checkmarkColor: Colors.white,
    selected: selected,
    onSelected: (_) => setState(onTap),
  );

  // Delete Confirmation Dialog
  void _confirmDelete() {
    Get.defaultDialog(
      title: Dictionary.reminderDelete,
      middleText: widget.reminder!.title,
      textConfirm: Dictionary.deleteBtn,
      textCancel: Dictionary.cancelBtn,
      buttonColor: Colors.red,
      cancelTextColor: Colors.black,
      confirmTextColor: Colors.white,
      onConfirm: () async {
        Get.back();
        setState(() => isSaving = true);
        final removed = await controller.remove(widget.reminder!);
        if (!mounted) return;
        if (removed) {
          Navigator.of(context).pop();
        } else {
          setState(() => isSaving = false);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final needsDate =
        repeat == ReminderRepeat.once || repeat == ReminderRepeat.monthly;

    return Scaffold(
      appBar: CustomAppBar.standard(
        title: Dictionary.setReminderBtn,
        actions: [
          if (widget.reminder != null)
            IconButton(
              tooltip: Dictionary.deleteBtn,
              icon: Icon(
                Icons.delete_outline,
                color: Theme.of(context).colorScheme.error,
              ),
              onPressed: isSaving ? null : _confirmDelete,
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            // Title Field
            TextField(
              controller: titleC,
              maxLength: 50,
              decoration: const InputDecoration(
                labelText: Dictionary.reminderTitle,
              ),
            ),
            const SizedBox(height: 8),

            // Note Field
            TextField(
              controller: noteC,
              maxLength: 150,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: Dictionary.reminderNote,
              ),
            ),
            const SizedBox(height: 4),

            // Repeat Options
            Wrap(
              spacing: 8,
              children: [
                for (final value in ReminderRepeat.values)
                  _chip(
                    Dictionary.repeatLabels[value.index],
                    repeat == value,
                    () => repeat = value,
                  ),
              ],
            ),
            if (repeat == ReminderRepeat.weekly) ...[
              const Divider(),
              Wrap(
                spacing: 8,
                children: [
                  for (var day = 1; day <= 7; day++)
                    _chip(
                      Dictionary.weekdaysShort[day - 1],
                      weekdays.contains(day),
                      () => weekdays.contains(day)
                          ? weekdays.remove(day)
                          : weekdays.add(day),
                    ),
                ],
              ),
            ],

            // Date & Time Pickers
            if (needsDate) ...[
              const SizedBox(height: 8),
              InkWell(
                onTap: _pickDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.black, width: 3),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat('dd MMMM yyyy').format(date),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const Icon(Icons.calendar_month, color: Colors.black),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 8),
            InkWell(
              onTap: _pickTime,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.black, width: 3),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      time.format(context),
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const Icon(Icons.access_time, color: Colors.black),
                  ],
                ),
              ),
            ),

            // Save Button
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: isSaving ? null : _save,
              child: Text(Dictionary.saveBtn),
            ),
          ],
        ),
      ),
    );
  }
}
