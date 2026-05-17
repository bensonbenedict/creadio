import 'package:supabase_flutter/supabase_flutter.dart';

class WalletService {
  final _client = Supabase.instance.client;

  /// Fetch current wallet balance for a user
  Future<int> getWalletBalance(String userId) async {
    try {
      final res = await _client
          .from('wallets')
          .select('balance')
          .eq('user_id', userId)
          .maybeSingle();

      if (res == null) return 0;
      return res['balance'] as int;
    } catch (e) {
      throw Exception('Failed to fetch wallet balance.');
    }
  }

  /// STREAM: Real-time wallet balance (Total)
  Stream<int> getWalletBalanceStream(String userId) async* {
    yield await getWalletBalance(userId);
    yield* Stream.periodic(
      const Duration(seconds: 3),
      (i) => i,
    ).asyncMap((_) => getWalletBalance(userId));
  }

  /// STREAM: Real-time withdrawable balance
  Stream<int> getWithdrawableBalanceStream(String userId) async* {
    yield await getWithdrawableBalance();
    yield* Stream.periodic(
      const Duration(seconds: 3),
      (i) => i,
    ).asyncMap((_) => getWithdrawableBalance());
  }

  /// STREAM: Real-time transaction history
  Stream<List<Map<String, dynamic>>> getTransactionsStream(String userId) {
    return _client
        .from('transactions')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .asyncMap((data) async {
          // Note: Supabase Stream returns only the table data.
          // Isolate joins (foreign keys) are not directly supported in simple streams efficiently
          // without Supabase Realtime "Broadcast" or manual fetching.
          // For MVP simple: We will re-fetch the full list with joins when an update happens.
          // OR easier strategy: just reload the list on any change.
          return await getTransactions(userId);
        });
  }

  /// REST: Fetch transaction history (helper for stream)
  Future<List<Map<String, dynamic>>> getTransactions(String userId) async {
    try {
      final res = await _client
          .from('transactions')
          .select('''
            *,
            project:projects(title, status),
            milestone:milestones(title)
          ''')
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(res);
    } catch (e) {
      throw Exception('Failed to fetch transactions.');
    }
  }

  /// RPC: Get amount available for withdrawal
  Future<int> getWithdrawableBalance() async {
    try {
      final res = await _client.rpc('get_withdrawable_balance');
      return res as int;
    } catch (e) {
      throw Exception('Failed to get withdrawable balance.');
    }
  }

  /// RPC: Request a withdrawal
  Future<void> requestWithdrawal(int amount) async {
    try {
      await _client.rpc('request_withdrawal', params: {'amount_input': amount});
    } on PostgrestException catch (e) {
      throw Exception('Failed to request withdrawal: ${e.message}');
    } catch (e) {
      throw Exception('An unexpected error occurred requesting withdrawal.');
    }
  }
}
