import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ReviewService {
  final _client = Supabase.instance.client;

  Future<void> submitReview({
    required String projectId,
    required String revieweeId,
    required int rating,
    required String comment,
  }) async {
    try {
      final userId = _client.auth.currentUser!.id;
      await _client.from('reviews').insert({
        'project_id': projectId,
        'reviewer_id': userId,
        'reviewee_id': revieweeId,
        'rating': rating,
        'comment': comment,
      });
    } on PostgrestException catch (e) {
      throw Exception('Failed to submit review: ${e.message}');
    } catch (e) {
      throw Exception('An unexpected error occurred while submitting review.');
    }
  }

  Future<List<Map<String, dynamic>>> getReviewsForUser(String userId) async {
    try {
      // 1. Fetch reviews
      final reviewsRes = await _client
          .from('reviews')
          .select()
          .eq('reviewee_id', userId)
          .order('created_at', ascending: false);

      final reviews = List<Map<String, dynamic>>.from(reviewsRes);
      if (reviews.isEmpty) return [];

      // 2. Fetch reviewer profiles
      Map<String, dynamic> profilesMap = {};
      try {
        final reviewerIds = reviews
            .map((r) => r['reviewer_id'] as String)
            .toSet()
            .toList();

        if (reviewerIds.isNotEmpty) {
          final profilesRes = await _client
              .from('profiles')
              .select('id, name')
              .filter('id', 'in', reviewerIds);

          profilesMap = {for (var p in profilesRes) p['id']: p};
        }
      } catch (e) {
        debugPrint('Error fetching reviewer profiles: $e');
        // Proceed without profiles
      }

      // 3. Merge
      final merged = reviews.map((r) {
        final pid = r['reviewer_id'];
        final profile = profilesMap[pid];
        return {
          ...r,
          'reviewer': profile ?? {'name': 'Unknown User'},
        };
      }).toList();

      return List<Map<String, dynamic>>.from(merged);
    } on PostgrestException catch (e) {
      throw Exception('Failed to fetch reviews: ${e.message}');
    } catch (e) {
      throw Exception('An unexpected error occurred fetching reviews.');
    }
  }

  Future<double> getAverageRating(String userId) async {
    try {
      final res = await _client
          .from('reviews')
          .select('rating')
          .eq('reviewee_id', userId);

      if (res.isEmpty) return 0.0;

      final total = res.fold<num>(
        0,
        (sum, item) => sum + (item['rating'] as num),
      );
      return total / res.length;
    } catch (e) {
      throw Exception('Failed to get average rating.');
    }
  }
}
