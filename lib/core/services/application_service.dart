import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'notification_service.dart';

class ApplicationService {
  final _client = Supabase.instance.client;
  final _notificationService = NotificationService();

  // 🟢 PROVIDER → Apply to project
  Future<void> applyToProject({
    required String projectId,
    required String message,
  }) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) throw Exception('User not logged in');

      final existing = await _client
          .from('applications')
          .select()
          .eq('project_id', projectId)
          .eq('provider_id', user.id);

      if (existing.isNotEmpty) {
        throw Exception('You have already applied to this project');
      }

      final app = await _client
          .from('applications')
          .insert({
            'project_id': projectId,
            'provider_id': user.id,
            'message': message,
            'status': 'applied',
          })
          .select()
          .single();

      // Notify Creator
      try {
        final project = await _client
            .from('projects')
            .select('title, creator_id')
            .eq('id', projectId)
            .single();

        // Fetch applicant name
        final profile = await _client
            .from('profiles')
            .select('name')
            .eq('id', user.id)
            .single();
        final applicantName = profile['name'] ?? 'Someone';

        await _notificationService.createNotification(
          userId: project['creator_id'],
          title: 'New Application',
          message: '$applicantName applied to "${project['title']}"',
          type: 'application',
          relatedId: app['id'],
        );
      } catch (e) {
        // Ignore notification errors to not block application flow
        debugPrint('Error sending notification: $e');
      }
    } on PostgrestException catch (e) {
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  // 🔵 CREATOR → Fetch applications
  Future<List<Map<String, dynamic>>> getApplicationsForProject(
    String projectId,
  ) async {
    try {
      final res = await _client
          .from('applications')
          .select('''
            id,
            project_id,
            message,
            status,
            provider:profiles!applications_provider_id_profiles_fkey (
              id,
              name,
              avatar_url
            )
          ''')
          .eq('project_id', projectId)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(res);
    } on PostgrestException catch (e) {
      throw Exception('Failed to fetch applications: ${e.message}');
    } catch (e) {
      throw Exception('An error occurred fetching applications.');
    }
  }

  // 🟡 CREATOR → Accept / Reject
  Future<void> updateApplicationStatus({
    required String applicationId,
    required String status,
    required String projectId,
    required String providerId,
  }) async {
    try {
      debugPrint(
        'Starting updateApplicationStatus: appId=$applicationId, status=$status, prjId=$projectId, provId=$providerId',
      );

      // Update application status
      debugPrint('Updating application status...');
      await _client
          .from('applications')
          .update({'status': status})
          .eq('id', applicationId);
      debugPrint('Application status updated.');

      // If accepted → assign project to provider
      if (status == 'accepted') {
        debugPrint(
          'Updating project status to active and assigning provider...',
        );
        await _client
            .from('projects')
            .update({'assigned_provider_id': providerId, 'status': 'active'})
            .eq('id', projectId);
        debugPrint('Project updated.');
      }

      // Notify Provider
      try {
        final project = await _client
            .from('projects')
            .select('title')
            .eq('id', projectId)
            .single();

        await _notificationService.createNotification(
          userId: providerId,
          title: 'Application Update',
          message: 'Your application for "${project['title']}" was $status',
          type: 'application',
          relatedId: projectId,
        );
      } catch (e) {
        debugPrint('Error sending notification: $e');
      }
    } on PostgrestException catch (e) {
      throw Exception('Failed to update application status: ${e.message}');
    } catch (e, stackTrace) {
      debugPrint(
        'Error interacting with Supabase in updateApplicationStatus: $e',
      );
      debugPrint('Stack trace: $stackTrace');
      throw Exception(
        'An unexpected error occurred while updating the application.',
      );
    }
  }

  // 🟣 PROVIDER → Get active projects
  Future<List<Map<String, dynamic>>> getActiveProjectsForProvider() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) throw Exception('User not logged in');

      final res = await _client
          .from('projects')
          .select()
          .eq('assigned_provider_id', user.id)
          .or('status.eq.active,status.eq.completed')
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(res);
    } on PostgrestException catch (e) {
      throw Exception('Failed to fetch active projects: ${e.message}');
    } catch (e) {
      throw Exception('An error occurred fetching active projects.');
    }
  }
}
