import 'package:supabase_flutter/supabase_flutter.dart';

class ExpenseRepository {
  final supabase = Supabase.instance.client;

  // Add new expense and its shares
  Future<String> addExpense({
    required String groupId,
    required String title,
    required double amount,
    required String description,
    required DateTime date,
    required String createdBy,
    required List<Map<String, dynamic>> shares, // each: {user_id, share_amount}
  }) async {
    final expenseId = await supabase.from('expenses').insert({
      'group_id': groupId,
      'title': title,
      'total_amount': amount,
      'description': description,
      'expense_date': date.toIso8601String().split('T')[0],
      'created_by': createdBy,
    }).select('id').single() as String;

    for (var share in shares) {
      await supabase.from('expense_shares').insert({
        'expense_id': expenseId,
        'user_id': share['user_id'],
        'share_amount': share['share_amount'],
      });
    }
    return expenseId;
  }

  // Get all expenses for a group (with creator name)
  Future<List<Map<String, dynamic>>> getGroupExpenses(String groupId) async {
    return await supabase
        .from('expenses')
        .select('*, profiles!created_by(full_name)')
        .eq('group_id', groupId)
        .order('expense_date', ascending: false);
  }

  // Delete expense (and its shares automatically due to CASCADE)
  Future<void> deleteExpense(String expenseId) async {
    await supabase.from('expenses').delete().eq('id', expenseId);
  }
}