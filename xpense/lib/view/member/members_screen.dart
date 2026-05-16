import 'package:flutter/material.dart';

class Member {
  final String id;
  final String name;
  final String initials;
  final double balance;
  final String group;
  final String phone;
  final String email;

  Member({
    required this.id,
    required this.name,
    required this.initials,
    required this.balance,
    required this.group,
    required this.phone,
    required this.email,
  });
}

final List<Member> _members = [
  Member(
    id: '1',
    name: 'Khalid Farooqi',
    initials: 'KF',
    balance: -2295,
    group: 'Hostel Room 4',
    phone: '+92 300 1234567',
    email: 'khalid@example.com',
  ),
  Member(
    id: '2',
    name: 'Abdul Rehman',
    initials: 'AR',
    balance: -1667,
    group: 'Hostel Room 4',
    phone: '+92 300 1234568',
    email: 'rehman@example.com',
  ),
  Member(
    id: '3',
    name: 'Asif Ahmed',
    initials: 'AA',
    balance: -500,
    group: 'Hostel Room 4',
    phone: '+92 300 1234569',
    email: 'asif@example.com',
  ),
  Member(
    id: '4',
    name: 'Ayyan',
    initials: 'AY',
    balance: -917,
    group: 'Hostel Room 4',
    phone: '+92 300 1234570',
    email: 'ayyan@example.com',
  ),
  Member(
    id: '5',
    name: 'Rehan Uddin',
    initials: 'RU',
    balance: -917,
    group: 'Hostel Room 4',
    phone: '+92 300 1234571',
    email: 'rehan@example.com',
  ),
];

String rs(double amount) => 'Rs. ${amount.toStringAsFixed(0)}';

class MembersScreen extends StatelessWidget {
  const MembersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Members',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      // Navigate to Add Member screen
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF005BEA), Color(0xFF00C6FB)],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.add, color: Colors.white, size: 16),
                          SizedBox(width: 4),
                          Text(
                            'Add Member',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300, width: 1),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _summaryItem(
                      label: 'Total Members',
                      value: '${_members.length}',
                      color: const Color(0xFF005BEA),
                    ),
                    _divider(),
                    _summaryItem(
                      label: 'You Owe',
                      value: rs(_members.where((m) => m.balance < 0).fold(0, (s, m) => s + m.balance.abs())),
                      color: Colors.redAccent,
                    ),
                    _divider(),
                    _summaryItem(
                      label: 'Owed to You',
                      value: rs(_members.where((m) => m.balance > 0).fold(0, (s, m) => s + m.balance)),
                      color: Colors.green,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _members.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  return _MemberTile(member: _members[index]);
                },
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _summaryItem({
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
        ),
      ],
    );
  }

  Widget _divider() {
    return Container(height: 30, width: 1, color: Colors.grey.shade300);
  }
}

class _MemberTile extends StatelessWidget {
  final Member member;
  const _MemberTile({required this.member});

  @override
  Widget build(BuildContext context) {
    final isOwed = member.balance > 0;
    final isZero = member.balance == 0;

    return GestureDetector(
      onTap: () {
        // Navigate to member detail screen
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade300, width: 1),
        ),
        child: Row(
          children: [
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: const Color(0xFF005BEA).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(
                  member.initials,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF005BEA),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    member.group,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  isZero
                      ? 'Settled'
                      : isOwed
                          ? '+${rs(member.balance)}'
                          : '-${rs(member.balance.abs())}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: isZero
                        ? Colors.grey
                        : isOwed
                            ? Colors.green
                            : Colors.redAccent,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isZero ? 'All clear' : isOwed ? 'to collect' : 'you owe',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
                ),
              ],
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right, color: Colors.grey.shade400, size: 20),
          ],
        ),
      ),
    );
  }
}