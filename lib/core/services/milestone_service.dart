import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'notification_service.dart';

class MilestoneService {
  final _client = Supabase.instance.client;
  final _notificationService = NotificationService();

  Future<void> createMilestones(
    String projectId,
    List<Map<String, dynamic>> milestones,
  ) async {
    try {
      for (var m in milestones) {
        await _client.from('milestones').insert({
          'project_id': projectId,
          'title': m['title'],
          'amount': m['amount'],
        });
      }
    } on PostgrestException catch (e) {
      throw Exception('Failed to create milestones: ${e.message}');
    } catch (e) {
      throw Exception(
        'An unexpected error occurred while creating milestones.',
      );
    }
  }

  Future<void> updateMilestone(
    String milestoneId,
    String title,
    int amount,
  ) async {
    try {
      await _client
          .from('milestones')
          .update({'title': title, 'amount': amount})
          .eq('id', milestoneId);
    } on PostgrestException catch (e) {
      throw Exception('Failed to update milestone: ${e.message}');
    } catch (e) {
      throw Exception('An unexpected error occurred while updating milestone.');
    }
  }

  Future<List<Map<String, dynamic>>> getProjectMilestones(
    String projectId,
  ) async {
    try {
      final res = await _client
          .from('milestones')
          .select()
          .eq('project_id', projectId)
          .order('created_at', ascending: true);

      return List<Map<String, dynamic>>.from(res);
    } on PostgrestException catch (e) {
      throw Exception('Failed to get project milestones: ${e.message}');
    } catch (e) {
      throw Exception(
        'An unexpected error occurred while getting project milestones.',
      );
    }
  }

  Future<void> submitMilestone(
    String milestoneId,
    String submissionData,
  ) async {
    try {
      await _client
          .from('milestones')
          .update({'status': 'submitted', 'submission_data': submissionData})
          .eq('id', milestoneId);
    } on PostgrestException catch (e) {
      throw Exception('Failed to submit milestone: ${e.message}');
    } catch (e) {
      throw Exception(
        'An unexpected error occurred while submitting milestone.',
      );
    }

    // Notify Creator
    try {
      final milestone = await _client
          .from('milestones')
          .select('title, projects(title, creator_id)')
          .eq('id', milestoneId)
          .single();

      final project = milestone['projects'];

      if (project != null) {
        await _notificationService.createNotification(
          userId: project['creator_id'],
          title: 'Milestone Submitted',
          message:
              'Work submitted for "${milestone['title']}" in "${project['title']}"',
          type: 'milestone',
          relatedId: milestoneId,
        );
      }
    } catch (e) {
      debugPrint('Error sending notification: $e');
    }
  }

  Future<String> uploadProof(dynamic file) async {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_proof';
      await _client.storage.from('milestone_proofs').upload(fileName, file);
      return _client.storage.from('milestone_proofs').getPublicUrl(fileName);
    } catch (e) {
      throw Exception('Failed to upload proof.');
    }
  }

  Future<void> rejectMilestone(String milestoneId, String feedback) async {
    try {
      await _client
          .from('milestones')
          .update({'status': 'changes_requested', 'feedback': feedback})
          .eq('id', milestoneId);
    } on PostgrestException catch (e) {
      throw Exception('Failed to reject milestone: ${e.message}');
    } catch (e) {
      throw Exception(
        'An unexpected error occurred while rejecting milestone.',
      );
    }

    // Notify Provider
    try {
      final milestone = await _client
          .from('milestones')
          .select('title, projects(title, assigned_provider_id)')
          .eq('id', milestoneId)
          .single();

      final project = milestone['projects'];

      if (project != null && project['assigned_provider_id'] != null) {
        await _notificationService.createNotification(
          userId: project['assigned_provider_id'],
          title: 'Changes Requested',
          message: 'Feedback received on "${milestone['title']}"',
          type: 'milestone',
          relatedId: milestoneId,
        );
      }
    } catch (e) {
      debugPrint('Error sending notification: $e');
    }
  }

  Future<void> approveMilestone(String milestoneId) async {
    try {
      await _client.rpc(
        'approve_milestone',
        params: {'milestone_id_input': milestoneId},
      );
    } on PostgrestException catch (e) {
      throw Exception('Failed to approve milestone: ${e.message}');
    } catch (e) {
      throw Exception(
        'An unexpected error occurred while approving milestone.',
      );
    }

    // Notify Provider
    try {
      final milestone = await _client
          .from('milestones')
          .select('title, projects(title, assigned_provider_id)')
          .eq('id', milestoneId)
          .single();

      final project = milestone['projects'];

      if (project != null && project['assigned_provider_id'] != null) {
        await _notificationService.createNotification(
          userId: project['assigned_provider_id'],
          title: 'Milestone Approved',
          message: '"${milestone['title']}" has been approved!',
          type: 'milestone',
          relatedId: milestoneId,
        );
      }
    } catch (e) {
      debugPrint('Error sending notification: $e');
    }
  }
}
