import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xpense/core/navigation_provider.dart';
import 'package:xpense/view/notifications/notification_screen.dart';
import 'package:xpense/view/settings/settings_screen.dart';

// ── Dummy Data Classes ──────────────────────────────────────────
class _GroupSummary {
  final String name;
  final String category;
  final int memberCount;
  final double myBalance;
  final bool isAdmin;
  const _GroupSummary({
    required this.name,
    required this.category,
    required this.memberCount,
    required this.myBalance,
    required this.isAdmin,
  });
}

class _RecentActivity {
  final String title;
  final String groupName;
  final double amount;
  final String date;
  final bool isExpense;
  const _RecentActivity({
    required this.title,
    required this.groupName,
    required this.amount,
    required this.date,
    required this.isExpense,
  });
}

// ── Dummy Data ──────────────────────────────────────────────────
const _groups = [
  _GroupSummary(
    name: 'Hostel Room 4',
    category: 'home',
    memberCount: 6,
    myBalance: -3200,
    isAdmin: true,
  ),
  _GroupSummary(
    name: 'Lahore Trip',
    category: 'travel',
    memberCount: 4,
    myBalance: 1500,
    isAdmin: false,
  ),
  _GroupSummary(
    name: 'Office Lunch',
    category: 'food',
    memberCount: 8,
    myBalance: 0,
    isAdmin: true,
  ),
  _GroupSummary(
    name: 'Flatmates',
    category: 'home',
    memberCount: 3,
    myBalance: -800,
    isAdmin: false,
  ),
];

const _activities = [
  _RecentActivity(
    title: 'Dinner — Pizza Party',
    groupName: 'Hostel Room 4',
    amount: -500,
    date: 'Today',
    isExpense: true,
  ),
  _RecentActivity(
    title: 'Advance Payment',
    groupName: 'Lahore Trip',
    amount: 2000,
    date: 'Yesterday',
    isExpense: false,
  ),
  _RecentActivity(
    title: 'Lunch',
    groupName: 'Office Lunch',
    amount: -350,
    date: 'Apr 28',
    isExpense: true,
  ),
];

// ── Currency Helper ──────────────────────────────────────────────
String rs(double amount) => 'Rs. ${amount.toStringAsFixed(0)}';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  double get _totalBalance => _groups.fold(0, (sum, g) => sum + g.myBalance);
  double get _totalOwed => _groups
      .where((g) => g.myBalance < 0)
      .fold(0, (s, g) => s + g.myBalance.abs());
  double get _totalCredit =>
      _groups.where((g) => g.myBalance > 0).fold(0, (s, g) => s + g.myBalance);

  @override
  Widget build(BuildContext context) {
    final navProvider = Provider.of<NavigationProvider>(context, listen: false);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              // ── Header ──────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Good morning 👋',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Muhammad Aftab',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      // Notification Icon
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const NotificationsScreen(),
                            ),
                          );
                        },
                        child: Container(
                          height: 42,
                          width: 42,
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF005BEA,
                            ).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.notifications_none_outlined,
                            color: Color(0xFF005BEA),
                            size: 22,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Avatar (taps to Settings)
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SettingsScreen(),
                            ),
                          );
                        },
                        child: Container(
                          height: 42,
                          width: 42,
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF005BEA,
                            ).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Center(
                            child: Text(
                              'MA',
                              style: TextStyle(
                                color: Color(0xFF005BEA),
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // ── Net Balance Card ─────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF005BEA), Color(0xFF00C6FB)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF005BEA).withValues(alpha: 0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Net Balance',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _totalBalance >= 0
                          ? '+ ${rs(_totalBalance)}'
                          : '- ${rs(_totalBalance.abs())}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _balancePill(
                          label: 'You owe',
                          amount: rs(_totalOwed),
                          icon: Icons.arrow_upward_rounded,
                          color: Colors.redAccent.shade100,
                        ),
                        const SizedBox(width: 12),
                        _balancePill(
                          label: 'Owed to you',
                          amount: rs(_totalCredit),
                          icon: Icons.arrow_downward_rounded,
                          color: Colors.greenAccent.shade100,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ── My Groups (FIXED: switches tab) ─────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'My Groups',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      // ✅ Switch to Groups tab (index 1)
                      navProvider.setTabIndex(1);
                    },
                    child: const Text(
                      'View all',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF005BEA),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              SizedBox(
                height: 140,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _groups.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (_, i) => _GroupCard(group: _groups[i]),
                ),
              ),

              const SizedBox(height: 28),

              // ── Stat Cards ───────────────────────────────────────
              Row(
                children: [
                  _StatCard(
                    label: 'Groups',
                    value: '${_groups.length}',
                    icon: Icons.group_outlined,
                    color: const Color(0xFF005BEA),
                  ),
                  const SizedBox(width: 12),
                  _StatCard(
                    label: 'You Owe',
                    value: rs(_totalOwed),
                    icon: Icons.arrow_upward_rounded,
                    color: Colors.redAccent,
                  ),
                  const SizedBox(width: 12),
                  _StatCard(
                    label: 'Owed to You',
                    value: rs(_totalCredit),
                    icon: Icons.arrow_downward_rounded,
                    color: Colors.green,
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // ── Recent Activity ──────────────────────────────────
              const Text(
                'Recent Activity',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 14),

              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _activities.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) => _ActivityTile(activity: _activities[i]),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _balancePill({
    required String label,
    required String amount,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(color: Colors.white60, fontSize: 10),
              ),
              Text(
                amount,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Group Card Widget ───────────────────────────────────────────
class _GroupCard extends StatelessWidget {
  final _GroupSummary group;
  const _GroupCard({required this.group});

  IconData get _icon {
    switch (group.category) {
      case 'travel':
        return Icons.flight_outlined;
      case 'food':
        return Icons.restaurant_outlined;
      default:
        return Icons.home_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final navProvider = Provider.of<NavigationProvider>(context, listen: false);
    final isOwed = group.myBalance > 0;
    final isZero = group.myBalance == 0;

    return GestureDetector(
      onTap: () {
        // ✅ Switch to Groups tab (index 1)
        navProvider.setTabIndex(1);
      },
      child: Container(
        width: 165,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade300, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  height: 36,
                  width: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFF005BEA).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(_icon, color: const Color(0xFF005BEA), size: 18),
                ),
                if (group.isAdmin)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF005BEA).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'Admin',
                      style: TextStyle(
                        fontSize: 9,
                        color: Color(0xFF005BEA),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              group.name,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              '${group.memberCount} members',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
            ),
            const Spacer(),
            Text(
              isZero
                  ? 'Settled up'
                  : isOwed
                  ? '+${rs(group.myBalance)}'
                  : '-${rs(group.myBalance.abs())}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isZero
                    ? Colors.grey
                    : isOwed
                    ? Colors.green
                    : Colors.redAccent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Stat Card Widget ────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade300, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: color,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Activity Tile Widget ────────────────────────────────────────
class _ActivityTile extends StatelessWidget {
  final _RecentActivity activity;
  const _ActivityTile({required this.activity});

  @override
  Widget build(BuildContext context) {
    final isPositive = activity.amount > 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300, width: 1),
      ),
      child: Row(
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: isPositive
                  ? Colors.green.withValues(alpha: 0.1)
                  : Colors.redAccent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              activity.isExpense
                  ? Icons.restaurant_outlined
                  : Icons.payments_outlined,
              color: isPositive ? Colors.green : Colors.redAccent,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${activity.groupName} · ${activity.date}',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                ),
              ],
            ),
          ),
          Text(
            isPositive
                ? '+${rs(activity.amount)}'
                : '-${rs(activity.amount.abs())}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: isPositive ? Colors.green : Colors.redAccent,
            ),
          ),
        ],
      ),
    );
  }
}
