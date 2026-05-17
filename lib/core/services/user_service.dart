import 'package:supabase_flutter/supabase_flutter.dart';

class UserService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<Map<String, dynamic>?> getProfile(String userId) async {
    try {
      final response = await _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();
      return response;
    } catch (e) {
      // Return null if profile doesn't exist yet
      return null;
    }
  }

  Future<void> updateProfile({
    required String name,
    required String bio,
    String? role,
    List<String>? skills,
    String? portfolioLink,
    int? experienceYears,
    String? achievements,
  }) async {
    try {
      final userId = _client.auth.currentUser!.id;

      final updates = <String, dynamic>{
        'id': userId,
        'name': name,
        'bio': bio,
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (role != null) updates['role'] = role;
      if (skills != null) updates['skills'] = skills;
      if (portfolioLink != null) updates['portfolio_link'] = portfolioLink;
      if (experienceYears != null)
        updates['experience_years'] = experienceYears;
      if (achievements != null) updates['achievements'] = achievements;

      await _client.from('profiles').upsert(updates);
    } on PostgrestException catch (e) {
      throw Exception('Failed to update profile: ${e.message}');
    } catch (e) {
      throw Exception('An error occurred while updating the profile.');
    }
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }
}
