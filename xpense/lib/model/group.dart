// lib/models/group.dart
class Group {
  final String id;
  final String name;
  final String category;
  final int memberCount;
  final double myBalance;
  final bool isAdmin;
  final String lastActivity;
  final String imageUrl;

  Group({
    required this.id,
    required this.name,
    required this.category,
    required this.memberCount,
    required this.myBalance,
    required this.isAdmin,
    required this.lastActivity,
    this.imageUrl = '',
  });
}