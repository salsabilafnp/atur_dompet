import 'package:atur_dompet/core/models/transaction_log.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TransactionLogRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Ambil semua log milik user (riwayat aktivitas global)
  Future<List<TransactionLog>> getAllLogs({int limit = 100}) async {
    try {
      final userId = _supabase.auth.currentUser!.id;

      final response = await _supabase
          .from('transaction_logs')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(limit);

      return response.map((data) => TransactionLog.fromJson(data)).toList();
    } catch (e) {
      throw Exception('Gagal mengambil log transaksi: $e');
    }
  }

  // Ambil log untuk 1 transaksi tertentu (riwayat perubahan transaksi itu)
  Future<List<TransactionLog>> getLogsByTransaction(
    String transactionId,
  ) async {
    try {
      final response = await _supabase
          .from('transaction_logs')
          .select()
          .eq('transaction_id', transactionId)
          .order('created_at', ascending: false);

      return response.map((data) => TransactionLog.fromJson(data)).toList();
    } catch (e) {
      throw Exception('Gagal mengambil riwayat transaksi: $e');
    }
  }

  // Catat log (create/update/delete). Dipanggil dari TransactionRepository.
  Future<void> writeLog({
    required String action, // 'create' | 'update' | 'delete'
    String? transactionId,
    Map<String, dynamic>? oldValue,
    Map<String, dynamic>? newValue,
    String? note,
  }) async {
    try {
      final userId = _supabase.auth.currentUser!.id;

      await _supabase.from('transaction_logs').insert({
        'transaction_id': transactionId,
        'user_id': userId,
        'action': action,
        'old_value': oldValue,
        'new_value': newValue,
        'note': note,
        'created_by': userId,
      });
    } catch (e) {
      // Kegagalan mencatat log tidak boleh menggagalkan transaksi utama,
      // cukup dicatat di console.
      // ignore: avoid_print
      print('Gagal mencatat log transaksi: $e');
    }
  }

  // Rollback: kembalikan transaksi ke old_value yang tercatat pada log
  // (dieksekusi lewat RPC di database agar atomic & tercatat kembali).
  Future<void> rollbackLog(String logId) async {
    try {
      await _supabase.rpc(
        'rollback_transaction_log',
        params: {'p_log_id': logId},
      );
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('Gagal melakukan rollback: $e');
    }
  }
}
