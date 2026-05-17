import 'package:supabase_flutter/supabase_flutter.dart';

class ProjectService {
  final SupabaseClient _client = Supabase.instance.client;

  /// 🟢 Create a new project (Creator only) → RETURNS projectId
  Future<String> createProject({
    required String title,
    required String description,
    required int budget,
    String? platform,
    String? projectType,
  }) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) throw Exception("User not logged in");

      final response = await _client
          .from('projects')
          .insert({
            'creator_id': user.id,
            'title': title,
            'description': description,
            'budget': budget,
            'status': 'open',
            'platform': platform,
            'project_type': projectType,
          })
          .select()
          .single();

      return response['id']; // 🔥 Needed for milestones
    } on PostgrestException catch (e) {
      throw Exception('Failed to create project: ${e.message}');
    } catch (e) {
      throw Exception('An unexpected error occurred while creating project.');
    }
  }

  /// 🔵 Fetch ALL projects (for providers)
  Future<List<Map<String, dynamic>>> fetchProjects() async {
    try {
      final res = await _client
          .from('projects')
          .select()
          .eq('status', 'open')
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(res);
    } on PostgrestException catch (e) {
      throw Exception('Failed to fetch projects: ${e.message}');
    } catch (e) {
      throw Exception('An error occurred fetching projects.');
    }
  }

  /// 🟣 Fetch ONLY projects created by current creator
  Future<List<Map<String, dynamic>>> fetchCreatorProjects() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) throw Exception("User not logged in");

      final res = await _client
          .from('projects')
          .select()
          .eq('creator_id', user.id)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(res);
    } on PostgrestException catch (e) {
      throw Exception('Failed to fetch your projects: ${e.message}');
    } catch (e) {
      throw Exception('An error occurred fetching your projects.');
    }
  }

  /// 🔥 Update project status (open → in_progress → completed)
  Future<void> updateProjectStatus(String projectId, String status) async {
    try {
      await _client
          .from('projects')
          .update({'status': status})
          .eq('id', projectId);
    } on PostgrestException catch (e) {
      throw Exception('Failed to update project status: ${e.message}');
    } catch (e) {
      throw Exception('An error occurred updating project status.');
    }
  }

  /// ✏️ Update project details
  Future<void> updateProject(
    String projectId,
    Map<String, dynamic> updates,
  ) async {
    try {
      await _client.from('projects').update(updates).eq('id', projectId);
    } on PostgrestException catch (e) {
      throw Exception('Failed to update project: ${e.message}');
    } catch (e) {
      throw Exception('An error occurred updating the project.');
    }
  }

  /// 🗑️ Delete project
  Future<void> deleteProject(String projectId) async {
    try {
      await _client.from('projects').delete().eq('id', projectId);
    } on PostgrestException catch (e) {
      throw Exception('Failed to delete project: ${e.message}');
    } catch (e) {
      throw Exception('An error occurred while deleting the project.');
    }
  }
}
