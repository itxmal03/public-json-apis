import 'package:supabase_flutter/supabase_flutter.dart';

class GroupRepository {
  final supabase = Supabase.instance.client;

  // Get all groups where current user is a member
  Future<List<Map<String, dynamic>>> getUserGroups(String userId) async {
    final response = await supabase
        .from('group_members')
        .select('groups(*)')
        .eq('user_id', userId);
    return response.map((e) => e['groups'] as Map<String, dynamic>).toList();
  }

  // Get members of a specific group (with balances)
  Future<List<Map<String, dynamic>>> getGroupMembers(String groupId) async {
    return await supabase
        .from('group_members')
        .select('*, profiles(full_name, email)')
        .eq('group_id', groupId);
  }

  // Add member to group (email must already exist in profiles)
  Future<void> addMember(String groupId, String userId) async {
    await supabase.from('group_members').insert({
      'group_id': groupId,
      'user_id': userId,
      'balance': 0,
    });
  }

  // Remove member from group
  Future<void> removeMember(String groupId, String userId) async {
    await supabase
        .from('group_members')
        .delete()
        .match({'group_id': groupId, 'user_id': userId});
  }

  // Update a member's balance
  Future<void> updateBalance(String groupId, String userId, double newBalance) async {
    await supabase
        .from('group_members')
        .update({'balance': newBalance})
        .match({'group_id': groupId, 'user_id': userId});
  }

  // Delete a whole group (only if all balances are zero – check before calling)
  Future<void> deleteGroup(String groupId) async {
    await supabase.from('groups').delete().eq('id', groupId);
  }
}