import 'package:atur_dompet/core/models/budget_setting.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BudgetRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Ambil overall monthly budget milik user. Null jika belum pernah di-set.
  Future<BudgetSetting?> getBudgetSetting() async {
    try {
      final userId = _supabase.auth.currentUser!.id;

      final response = await _supabase
          .from('budget_settings')
          .select()
          .eq('user_id', userId)
          .maybeSingle();

      if (response == null) return null;
      return BudgetSetting.fromJson(response);
    } catch (e) {
      throw Exception('Gagal mengambil pengaturan budget: $e');
    }
  }

  // Simpan / perbarui overall monthly budget (upsert - 1 baris per user)
  Future<void> setMonthlyBudget(double amount) async {
    try {
      final userId = _supabase.auth.currentUser!.id;

      await _supabase.from('budget_settings').upsert({
        'user_id': userId,
        'monthly_budget': amount,
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Gagal menyimpan budget bulanan: $e');
    }
  }
}
