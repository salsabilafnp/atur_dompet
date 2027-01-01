import 'package:atur_dompet/core/components/custom_notification.dart';
import 'package:atur_dompet/core/models/transaction_log.dart';
import 'package:atur_dompet/core/repositories/transaction_log_repository.dart';
import 'package:atur_dompet/modules/transactions/controllers/transaction_controller.dart';
import 'package:atur_dompet/modules/wallets/controllers/wallet_controller.dart';
import 'package:get/get.dart';

class TransactionLogController extends GetxController {
  final TransactionLogRepository _repository = TransactionLogRepository();

  var logs = <TransactionLog>[].obs;
  var isLoading = false.obs;
  var isRollingBack = false.obs;

  // Jika transactionId != null, controller hanya menampilkan riwayat 1 transaksi.
  String? transactionId;

  TransactionLogController({this.transactionId});

  @override
  void onInit() {
    super.onInit();
    fetchLogs();
  }

  Future<void> fetchLogs() async {
    isLoading.value = true;

    try {
      logs.value = transactionId == null
          ? await _repository.getAllLogs()
          : await _repository.getLogsByTransaction(transactionId!);
    } catch (e) {
      CustomNotification.showError(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // Rollback: kembalikan transaksi ke old_value milik log ini
  Future<void> rollback(TransactionLog log) async {
    isRollingBack.value = true;

    try {
      await _repository.rollbackLog(log.id);
      await fetchLogs();
      if (Get.isRegistered<TransactionController>()) {
        await Get.find<TransactionController>().fetchTransactions();
      }
      if (Get.isRegistered<WalletController>()) {
        await Get.find<WalletController>().fetchWallets();
      }

      CustomNotification.showSuccess(
        'Transaksi berhasil dikembalikan ke nilai sebelumnya',
      );
    } catch (e) {
      CustomNotification.showError(e.toString());
    } finally {
      isRollingBack.value = false;
    }
  }
}
