import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import './supabase_service.dart';

class FriendsService {
  static FriendsService? _instance;
  static FriendsService get instance => _instance ??= FriendsService._();
  FriendsService._();

  final _client = SupabaseService.instance.client;

  // Friend request operations
  Future<List<Map<String, dynamic>>> getFriendRequests() async {
    try {
      final response = await _client
          .from('friendships')
          .select('''
            id, status, created_at, updated_at,
            requester:requester_id(id, display_name, avatar_url, bio),
            addressee:addressee_id(id, display_name, avatar_url, bio)
          ''')
          .eq('addressee_id', _client.auth.currentUser!.id)
          .eq('status', 'pending')
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (error) {
      throw Exception('Failed to fetch friend requests: $error');
    }
  }

  Future<String> sendFriendRequest(String targetUserId) async {
    try {
      final response = await _client.rpc('send_friend_request', params: {
        'target_user_id': targetUserId,
      });
      return response.toString();
    } catch (error) {
      throw Exception('Failed to send friend request: $error');
    }
  }

  Future<bool> acceptFriendRequest(String requestId) async {
    try {
      final response = await _client.rpc('accept_friend_request', params: {
        'request_id': requestId,
      });
      return response == true;
    } catch (error) {
      throw Exception('Failed to accept friend request: $error');
    }
  }

  Future<void> declineFriendRequest(String requestId) async {
    try {
      await _client
          .from('friendships')
          .update({
            'status': 'declined',
            'updated_at': DateTime.now().toIso8601String()
          })
          .eq('id', requestId)
          .eq('addressee_id', _client.auth.currentUser!.id);
    } catch (error) {
      throw Exception('Failed to decline friend request: $error');
    }
  }

  // Friends list operations
  Future<List<Map<String, dynamic>>> getFriends() async {
    try {
      final currentUserId = _client.auth.currentUser!.id;

      final response = await _client
          .from('friendships')
          .select('''
            id, status, created_at,
            requester:requester_id(id, display_name, avatar_url, bio),
            addressee:addressee_id(id, display_name, avatar_url, bio)
          ''')
          .eq('status', 'accepted')
          .or('requester_id.eq.$currentUserId,addressee_id.eq.$currentUserId')
          .order('created_at', ascending: false);

      // Transform data to get friend info
      return response.map<Map<String, dynamic>>((friendship) {
        final isRequester = friendship['requester']['id'] == currentUserId;
        final friend =
            isRequester ? friendship['addressee'] : friendship['requester'];

        return {
          'friendship_id': friendship['id'],
          'friend': friend,
          'created_at': friendship['created_at'],
        };
      }).toList();
    } catch (error) {
      throw Exception('Failed to fetch friends: $error');
    }
  }

  Future<void> removeFriend(String friendshipId) async {
    try {
      await _client.from('friendships').delete().eq('id', friendshipId);
    } catch (error) {
      throw Exception('Failed to remove friend: $error');
    }
  }

  // User search and discovery
  Future<List<Map<String, dynamic>>> searchUsers(String query) async {
    try {
      if (query.trim().isEmpty) return [];

      final response = await _client
          .from('user_profiles')
          .select('id, display_name, full_name, avatar_url, bio')
          .or('display_name.ilike.%$query%,full_name.ilike.%$query%,email.ilike.%$query%')
          .neq('id', _client.auth.currentUser!.id)
          .limit(20);

      return List<Map<String, dynamic>>.from(response);
    } catch (error) {
      throw Exception('Failed to search users: $error');
    }
  }

  // Location sharing operations
  Future<void> updateLocation(double latitude, double longitude,
      {String? address}) async {
    try {
      await _client.rpc('update_user_location', params: {
        'lat': latitude,
        'lng': longitude,
        'addr': address,
      });
    } catch (error) {
      throw Exception('Failed to update location: $error');
    }
  }

  Future<List<Map<String, dynamic>>> getFriendsLocations() async {
    try {
      final response = await _client
          .from('user_locations')
          .select('''
            id, latitude, longitude, address, updated_at,
            user:user_id(id, display_name, avatar_url)
          ''')
          .eq('sharing_status', 'active')
          .gte(
              'updated_at',
              DateTime.now()
                  .subtract(const Duration(hours: 24))
                  .toIso8601String())
          .order('updated_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (error) {
      throw Exception('Failed to fetch friends locations: $error');
    }
  }

  Future<void> toggleLocationSharing(String status) async {
    try {
      await _client.from('user_locations').update({
        'sharing_status': status,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('user_id', _client.auth.currentUser!.id);
    } catch (error) {
      throw Exception('Failed to toggle location sharing: $error');
    }
  }

  // Real-time subscriptions
  RealtimeChannel subscribeFriendRequests(
      Function(Map<String, dynamic>) onUpdate) {
    return _client
        .channel('friend_requests_${_client.auth.currentUser!.id}')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'friendships',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'addressee_id',
            value: _client.auth.currentUser!.id,
          ),
          callback: (payload) => onUpdate(payload.newRecord),
        )
        .subscribe();
  }

  RealtimeChannel subscribeLocationUpdates(
      Function(Map<String, dynamic>) onUpdate) {
    return _client
        .channel('location_updates_${_client.auth.currentUser!.id}')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'user_locations',
          callback: (payload) => onUpdate(payload.newRecord),
        )
        .subscribe();
  }

  // Profile operations
  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    try {
      final response = await _client
          .from('user_profiles')
          .select('id, display_name, full_name, avatar_url, bio, created_at')
          .eq('id', userId)
          .maybeSingle();

      return response;
    } catch (error) {
      throw Exception('Failed to get user profile: $error');
    }
  }

  Future<void> updateProfile({
    String? displayName,
    String? fullName,
    String? bio,
    String? avatarUrl,
  }) async {
    try {
      final updateData = <String, dynamic>{
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (displayName != null) updateData['display_name'] = displayName;
      if (fullName != null) updateData['full_name'] = fullName;
      if (bio != null) updateData['bio'] = bio;
      if (avatarUrl != null) updateData['avatar_url'] = avatarUrl;

      await _client
          .from('user_profiles')
          .update(updateData)
          .eq('id', _client.auth.currentUser!.id);
    } catch (error) {
      throw Exception('Failed to update profile: $error');
    }
  }

  // Statistics
  Future<Map<String, dynamic>> getFriendStats() async {
    try {
      final currentUserId = _client.auth.currentUser!.id;

      final friendsData = await _client
          .from('friendships')
          .select('id')
          .eq('status', 'accepted')
          .or('requester_id.eq.$currentUserId,addressee_id.eq.$currentUserId')
          .count();

      final pendingData = await _client
          .from('friendships')
          .select('id')
          .eq('addressee_id', currentUserId)
          .eq('status', 'pending')
          .count();

      final activeFriendsData = await _client
          .from('user_locations')
          .select('user_id')
          .eq('sharing_status', 'active')
          .gte(
              'updated_at',
              DateTime.now()
                  .subtract(const Duration(hours: 1))
                  .toIso8601String())
          .count();

      return {
        'total_friends': friendsData.count ?? 0,
        'pending_requests': pendingData.count ?? 0,
        'active_friends': activeFriendsData.count ?? 0,
      };
    } catch (error) {
      throw Exception('Failed to fetch friend stats: $error');
    }
  }
}
