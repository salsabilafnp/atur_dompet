import 'package:atur_dompet/core/models/transaction.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TransactionRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Get All Transactions (TRX-04)
  Future<List<Transaction>> getTransactions() async {
    try {
      final userId = _supabase.auth.currentUser!.id;

      final response = await _supabase
          .from('transactions')
          .select('''
*,
categories(id, name, icon, color),
wallet:wallets!transactions_wallet_id_fkey (*),
destination_wallet:wallets!transactions_destination_wallet_id_fkey (*)
            ''')
          .eq('user_id', userId)
          .order('transaction_date', ascending: false)
          .order('created_at', ascending: false);

      return response.map((data) => Transaction.fromJson(data)).toList();
    } catch (e) {
      throw Exception('Gagal mengambil riwayat transaksi: $e');
    }
  }

  // Create Transaction - Income, Expense, Transfer (TRX-01, TRX-02, TRX-03)
  Future<void> recordTransaction({
    required String walletId,
    String? destinationWalletId,
    String? categoryId,
    required String type,
    required double amount,
    String? note,
    String? title,
    required DateTime date,
  }) async {
    try {
      final userId = _supabase.auth.currentUser!.id;

      await _supabase.from('transactions').insert({
        'user_id': userId,
        'wallet_id': walletId,
        'destination_wallet_id': destinationWalletId,
        'category_id': categoryId,
        'type': type,
        'amount': amount,
        'note': note,
        'title': title ?? '',
        'transaction_date': _dateOnly(date),
      });
    } catch (e) {
      throw Exception('Gagal mencatat transaksi: $e');
    }
  }

  //  Update Transaction (TRX-05)
  Future<void> updateTransaction(
    String transactionId, {
    required String walletId,
    String? destinationWalletId,
    String? categoryId,
    required String type,
    required double amount,
    String? note,
    String? title,
    required DateTime date,
  }) async {
    try {
      await _supabase.rpc(
        'update_transaction_with_log',
        params: {
          'p_transaction_id': transactionId,
          'p_wallet_id': walletId,
          'p_destination_wallet_id': destinationWalletId,
          'p_category_id': categoryId,
          'p_type': type,
          'p_amount': amount,
          'p_note': note,
          'p_title': title ?? '',
          'p_transaction_date': _dateOnly(date),
        },
      );
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('Gagal memperbarui transaksi: $e');
    }
  }

  // Delete Transaction (TRX-06)
  Future<void> deleteTransaction(String transactionId) async {
    try {
      await _supabase.rpc(
        'delete_transaction_with_log',
        params: {'p_transaction_id': transactionId},
      );
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('Gagal menghapus transaksi: $e');
    }
  }

  String _dateOnly(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
