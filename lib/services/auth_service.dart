import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import './supabase_service.dart';

class AuthService {
  static AuthService? _instance;
  static AuthService get instance => _instance ??= AuthService._();
  AuthService._();

  final _client = SupabaseService.instance.client;

  // Auth state getters
  User? get currentUser => _client.auth.currentUser;
  bool get isSignedIn => _client.auth.currentUser != null;
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  // Sign up with email and password
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? fullName,
    String? displayName,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {
          'full_name': fullName ?? email.split('@')[0],
          'display_name': displayName ?? email.split('@')[0],
        },
      );
      return response;
    } catch (error) {
      throw Exception('Sign up failed: $error');
    }
  }

  // Sign in with email and password
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      return response;
    } catch (error) {
      throw Exception('Sign in failed: $error');
    }
  }

  // Sign in with Google OAuth
  Future<bool> signInWithGoogle() async {
    try {
      return await _client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: 'io.supabase.nightmap://login-callback/',
      );
    } catch (error) {
      throw Exception('Google sign in failed: $error');
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (error) {
      throw Exception('Sign out failed: $error');
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email);
    } catch (error) {
      throw Exception('Password reset failed: $error');
    }
  }

  // Update password
  Future<UserResponse> updatePassword(String newPassword) async {
    try {
      final response = await _client.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      return response;
    } catch (error) {
      throw Exception('Password update failed: $error');
    }
  }

  // Update user metadata
  Future<UserResponse> updateUserMetadata({
    String? fullName,
    String? displayName,
    String? avatarUrl,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (fullName != null) data['full_name'] = fullName;
      if (displayName != null) data['display_name'] = displayName;
      if (avatarUrl != null) data['avatar_url'] = avatarUrl;

      final response = await _client.auth.updateUser(
        UserAttributes(data: data),
      );
      return response;
    } catch (error) {
      throw Exception('User metadata update failed: $error');
    }
  }

  // Get current user profile
  Future<Map<String, dynamic>?> getCurrentUserProfile() async {
    try {
      if (!isSignedIn) return null;

      final response = await _client
          .from('user_profiles')
          .select('*')
          .eq('id', currentUser!.id)
          .maybeSingle();

      return response;
    } catch (error) {
      throw Exception('Failed to get user profile: $error');
    }
  }

  // Check if user profile exists
  Future<bool> hasUserProfile() async {
    try {
      if (!isSignedIn) return false;

      final response = await _client
          .from('user_profiles')
          .select('id')
          .eq('id', currentUser!.id)
          .maybeSingle();

      return response != null;
    } catch (error) {
      return false;
    }
  }

  // Create user profile if it doesn't exist
  Future<void> ensureUserProfile() async {
    try {
      if (!isSignedIn || await hasUserProfile()) return;

      final user = currentUser!;
      await _client.from('user_profiles').insert({
        'id': user.id,
        'email': user.email,
        'full_name': user.userMetadata?['full_name'] ??
            user.email?.split('@')[0] ??
            'User',
        'display_name': user.userMetadata?['display_name'] ??
            user.email?.split('@')[0] ??
            'User',
      });
    } catch (error) {
      throw Exception('Failed to create user profile: $error');
    }
  }

  // Delete account
  Future<void> deleteAccount() async {
    try {
      if (!isSignedIn) throw Exception('No user signed in');

      // Delete user profile (cascade will handle other data)
      await _client.from('user_profiles').delete().eq('id', currentUser!.id);

      // Sign out after deletion
      await signOut();
    } catch (error) {
      throw Exception('Account deletion failed: $error');
    }
  }
}
