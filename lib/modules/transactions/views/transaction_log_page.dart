import 'package:atur_dompet/config/theme/app_theme.dart';
import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/config/utils/format_helper.dart';
import 'package:atur_dompet/core/components/custom_appbar.dart';
import 'package:atur_dompet/core/components/scroll_to_top.dart';
import 'package:atur_dompet/core/models/transaction_log.dart';
import 'package:atur_dompet/modules/transactions/controllers/transaction_log_controller.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class TransactionLogPage extends StatelessWidget {
  final String? transactionId;
  final String? title;

  const TransactionLogPage({super.key, this.transactionId, this.title});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(
      TransactionLogController(transactionId: transactionId),
      tag: transactionId ?? 'all-logs',
    );

    return Scaffold(
      appBar: CustomAppBar.standard(
        title: title ?? 'Log Transaksi',
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.fetchLogs,
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.logs.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.black),
          );
        }

        if (controller.logs.isEmpty) {
          return const Center(
            child: Text('Belum ada riwayat perubahan transaksi.'),
          );
        }

        return ScrollToTop(
          builder: (scrollController) => RefreshIndicator(
            color: Colors.black,
            onRefresh: controller.fetchLogs,
            child: ListView.builder(
              controller: scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              itemCount: controller.logs.length,
              itemBuilder: (context, index) =>
                  _LogCard(log: controller.logs[index], controller: controller),
            ),
          ),
        );
      }),
    );
  }
}

class _LogCard extends StatelessWidget {
  final TransactionLog log;
  final TransactionLogController controller;

  const _LogCard({required this.log, required this.controller});

  Color get _actionColor {
    switch (log.action) {
      case 'create':
        return Theme.of(Get.context!).colorScheme.tertiary;
      case 'delete':
        return Theme.of(Get.context!).colorScheme.error;
      case 'rollback':
        return AppTheme.info;
      default:
        return AppTheme.warning;
    }
  }

  String get _actionLabel {
    switch (log.action) {
      case 'create':
        return Dictionary.created;
      case 'update':
        return Dictionary.updated;
      case 'delete':
        return Dictionary.deleted;
      case 'rollback':
        return Dictionary.rollback;
      default:
        return log.action.toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy, HH:mm');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: action badge + waktu
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  color: _actionColor,
                  child: Text(
                    _actionLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    log.displayTitle,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 6),
            Text(
              dateFormat.format(log.createdAt.toLocal()),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),

            const SizedBox(height: 10),
            // Perbandingan nilai lama vs baru
            if (log.oldValue != null || log.newValue != null)
              _buildDiff(context),

            if (log.note != null && log.note!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                log.note!,
                style: const TextStyle(
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                  color: Colors.grey,
                ),
              ),
            ],

            // Rollback button
            if (log.canRollback) ...[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: Obx(
                  () => OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.black,
                      side: const BorderSide(color: Colors.black, width: 2),
                    ),
                    onPressed: controller.isRollingBack.value
                        ? null
                        : () => _confirmRollback(context),
                    icon: const Icon(Icons.undo, size: 16),
                    label: const Text('ROLLBACK'),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDiff(BuildContext context) {
    final rows = <Widget>[];

    void addRow(
      String label,
      dynamic oldVal,
      dynamic newVal, {
      bool isAmount = false,
      String Function(String)? text,
    }) {
      if (oldVal == newVal) return;

      String fmt(dynamic v) {
        if (v == null || v.toString().isEmpty) return '-';
        if (isAmount) {
          final num amt = v is num ? v : num.tryParse(v.toString()) ?? 0;
          return FormatHelper.currencyFormatter.format(amt);
        }
        return text?.call(v.toString()) ?? v.toString();
      }

      rows.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 1,
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Expanded(
                flex: 4,
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (log.oldValue != null)
                      Text(
                        fmt(oldVal),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.red,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    if (log.oldValue != null && log.newValue != null)
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6),
                        child: Icon(
                          Icons.arrow_right_alt,
                          size: 14,
                          color: Colors.grey,
                        ),
                      ),
                    if (log.newValue != null)
                      Text(
                        fmt(newVal),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    final old = log.oldValue;
    final neu = log.newValue;

    addRow('Judul', old?['title'], neu?['title']);
    addRow('Nominal', old?['amount'], neu?['amount'], isAmount: true);
    String wallet(String id) =>
        controller.walletNames[id] ?? 'Dompet tidak ditemukan';
    String category(String id) =>
        controller.categoryNames[id] ?? 'Kategori tidak ditemukan';
    String type(String value) => switch (value) {
      'income' => 'Pemasukan',
      'expense' => 'Pengeluaran',
      'transfer' => 'Transfer',
      _ => value,
    };
    String date(String value) {
      final parsed = DateTime.tryParse(value);
      return parsed == null ? value : DateFormat('dd MMM yyyy').format(parsed);
    }

    addRow('Jenis', old?['type'], neu?['type'], text: type);
    addRow('Dompet sumber', old?['wallet_id'], neu?['wallet_id'], text: wallet);
    addRow(
      'Dompet tujuan',
      old?['destination_wallet_id'],
      neu?['destination_wallet_id'],
      text: wallet,
    );
    addRow(
      'Kategori',
      old?['category_id'],
      neu?['category_id'],
      text: category,
    );
    addRow('Catatan', old?['note'], neu?['note']);
    addRow(
      'Tanggal',
      old?['transaction_date'],
      neu?['transaction_date'],
      text: date,
    );

    if (rows.isEmpty) {
      return const Text(
        'Tidak ada perubahan nilai yang terdeteksi.',
        style: TextStyle(fontSize: 12, color: Colors.grey),
      );
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: rows);
  }

  void _confirmRollback(BuildContext context) {
    Get.defaultDialog(
      title: 'Rollback Transaksi',
      middleText:
          'Transaksi akan dikembalikan ke nilai sebelumnya. Aksi ini akan dicatat sebagai riwayat baru. Lanjutkan?',
      textCancel: 'Batal',
      textConfirm: 'Rollback',
      buttonColor: AppTheme.info,
      confirmTextColor: Colors.white,
      onConfirm: () {
        Get.back();
        controller.rollback(log);
      },
    );
  }
}
