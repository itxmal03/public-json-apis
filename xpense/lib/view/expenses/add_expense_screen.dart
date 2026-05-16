import 'package:flutter/material.dart';
import 'package:xpense/bindings/expense_bindings.dart';

class _Member {
  final String id;
  final String name;
  final String initials;
  double customAmount;
  bool isSelected;

  _Member({
    required this.id,
    required this.name,
    required this.initials,
    this.customAmount = 0,
    this.isSelected = false,
  });
}

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _description = TextEditingController();
  final TextEditingController _searchEmail = TextEditingController();

  String? _selectedGroupId;
  String? _selectedGroupName;
  String _selectedCategory = 'food';
  DateTime _selectedDate = DateTime.now();
  bool _isUnequalSplit = false;
  bool _isLoadingGroups = true;
  bool _isSearching = false;

  List<Map<String, dynamic>> _adminGroups = [];
  List<_Member> _members = [];

  @override
  void initState() {
    super.initState();
    _loadAdminGroups();
  }

  Future<void> _loadAdminGroups() async {
    setState(() => _isLoadingGroups = true);

    // TODO: Fetch groups where user is admin from Supabase
    await Future.delayed(const Duration(milliseconds: 500));

    _adminGroups = [
      {
        'id': '1',
        'name': 'Hostel Room 4',
        'members': [
          {'id': '1', 'name': 'Muhammad Aftab', 'initials': 'MA'},
          {'id': '2', 'name': 'Khalid Farooqi', 'initials': 'KF'},
          {'id': '3', 'name': 'Abdul Rehman', 'initials': 'AR'},
          {'id': '4', 'name': 'Asif Ahmed', 'initials': 'AA'},
        ],
      },
      {
        'id': '2',
        'name': 'Office Lunch',
        'members': [
          {'id': '1', 'name': 'Muhammad Aftab', 'initials': 'MA'},
          {'id': '4', 'name': 'Asif Ahmed', 'initials': 'AA'},
          {'id': '5', 'name': 'Ayyan', 'initials': 'AY'},
        ],
      },
    ];

    setState(() => _isLoadingGroups = false);

    if (_adminGroups.isNotEmpty) {
      _selectGroup(
        _adminGroups[0]['id'] as String,
        _adminGroups[0]['name'] as String,
      );
    }
  }

  void _selectGroup(String groupId, String groupName) {
    setState(() {
      _selectedGroupId = groupId;
      _selectedGroupName = groupName;
      _members = [];

      final group = _adminGroups.firstWhere((g) => g['id'] == groupId);
      final membersList = group['members'] as List<Map<String, dynamic>>;
      for (var member in membersList) {
        _members.add(
          _Member(
            id: member['id'] as String,
            name: member['name'] as String,
            initials: member['initials'] as String,
            isSelected: member['id'] != membersList.first['id'],
          ),
        );
      }
    });
  }

  Future<void> _searchMemberByEmail() async {
    final email = _searchEmail.text.trim();
    if (email.isEmpty) return;

    setState(() => _isSearching = true);

    // TODO: Search in Supabase profiles table
    await Future.delayed(const Duration(milliseconds: 500));

    setState(() => _isSearching = false);
    _searchEmail.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Member added to group!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  int get _selectedCount => _members.where((m) => m.isSelected).length;

  double get _totalCustomAmount {
    double total = 0;
    for (var m in _members) {
      if (m.isSelected) total += m.customAmount;
    }
    return total;
  }

  double get _equalShare {
    final total = double.tryParse(_amount.text) ?? 0;
    if (_selectedCount == 0) return 0;
    return ExpenseBindings.equalSplit(total, _selectedCount);
  }

  bool get _isTotalValid {
    if (!_isUnequalSplit) return true;
    final totalExpense = double.tryParse(_amount.text) ?? 0;
    return (_totalCustomAmount - totalExpense).abs() < 0.01;
  }

  IconData _categoryIcon(String cat) {
    switch (cat) {
      case 'food':
        return Icons.restaurant_outlined;
      case 'travel':
        return Icons.flight_outlined;
      case 'shopping':
        return Icons.shopping_bag_outlined;
      case 'utilities':
        return Icons.bolt_outlined;
      case 'entertainment':
        return Icons.movie_outlined;
      default:
        return Icons.category_outlined;
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    _searchEmail.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Row(
                children: [
                  const Text(
                    'Add Expense',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Record a shared expense',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _isLoadingGroups
                  ? const Center(child: CircularProgressIndicator())
                  : _adminGroups.isEmpty
                  ? _buildNoAdminGroups()
                  : SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildGroupSelector(),
                          const SizedBox(height: 20),
                          _buildAmountInput(),
                          const SizedBox(height: 20),
                          _buildCategorySelector(),
                          const SizedBox(height: 20),
                          _buildDatePicker(),
                          const SizedBox(height: 20),
                          _buildDescriptionInput(),
                          const SizedBox(height: 20),
                          _buildSplitTypeToggle(),
                          const SizedBox(height: 16),
                          _buildMemberSelection(),
                          const SizedBox(height: 28),
                          _buildSubmitButton(),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoAdminGroups() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.group_off_outlined, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text(
            'You are not an admin of any group',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          Text(
            'Only group admins can add expenses',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Select Group'),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedGroupId,
              isExpanded: true,
              icon: Icon(
                Icons.keyboard_arrow_down,
                color: Colors.grey.shade500,
              ),
              items: _adminGroups.map((g) {
                return DropdownMenuItem<String>(
                  value: g['id'] as String,
                  child: Text(
                    g['name'] as String,
                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                  ),
                );
              }).toList(),
              onChanged: (String? val) {
                if (val != null) {
                  final group = _adminGroups.firstWhere((g) => g['id'] == val);
                  _selectGroup(val, group['name'] as String);
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAmountInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Total Amount'),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                  'Rs.',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
              Expanded(
                child: TextField(
                  controller: _amount,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                  decoration: InputDecoration(
                    hintText: '0',
                    hintStyle: TextStyle(
                      fontSize: 22,
                      color: Colors.grey.shade400,
                      fontWeight: FontWeight.w700,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCategorySelector() {
    final categories = [
      'food',
      'travel',
      'shopping',
      'utilities',
      'entertainment',
      'other',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Category'),
        const SizedBox(height: 10),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final cat = categories[index];
              final isSelected = _selectedCategory == cat;
              return GestureDetector(
                onTap: () => setState(() => _selectedCategory = cat),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF005BEA)
                        : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF005BEA)
                          : Colors.grey.shade300,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _categoryIcon(cat),
                        size: 14,
                        color: isSelected ? Colors.white : Colors.grey.shade600,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        cat[0].toUpperCase() + cat.substring(1),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: isSelected
                              ? Colors.white
                              : Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDatePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Date'),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: _selectedDate,
              firstDate: DateTime(2024),
              lastDate: DateTime.now(),
              builder: (context, child) => Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: const ColorScheme.light(
                    primary: Color(0xFF005BEA),
                  ),
                ),
                child: child!,
              ),
            );
            if (picked != null) setState(() => _selectedDate = picked);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 18,
                  color: Colors.grey.shade500,
                ),
                const SizedBox(width: 10),
                Text(
                  '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                  style: const TextStyle(fontSize: 14, color: Colors.black87),
                ),
                const Spacer(),
                Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade500),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Description (Optional)'),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: TextField(
            controller: _description,
            style: const TextStyle(fontSize: 14, color: Colors.black87),
            decoration: InputDecoration(
              hintText: 'e.g. Pizza party, Birthday treat...',
              hintStyle: TextStyle(fontSize: 14, color: Colors.grey.shade400),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(14),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSplitTypeToggle() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _sectionLabel('Split Type'),
        Row(
          children: [
            _splitTypeChip(
              'Equal',
              !_isUnequalSplit,
              () => setState(() => _isUnequalSplit = false),
            ),
            const SizedBox(width: 8),
            _splitTypeChip(
              'Unequal',
              _isUnequalSplit,
              () => setState(() => _isUnequalSplit = true),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMemberSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _sectionLabel('Split Between'),
            Row(
              children: [
                _quickSelectBtn(
                  'All',
                  () => setState(() {
                    for (var m in _members) m.isSelected = true;
                  }),
                ),
                const SizedBox(width: 8),
                _quickSelectBtn(
                  'None',
                  () => setState(() {
                    for (var m in _members) m.isSelected = false;
                  }),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_isUnequalSplit && !_isTotalValid)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.red.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline, color: Colors.red.shade400, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Total of amounts (Rs. ${_totalCustomAmount.toStringAsFixed(0)}) does not match expense amount (Rs. ${double.tryParse(_amount.text) ?? 0})',
                    style: TextStyle(fontSize: 12, color: Colors.red.shade700),
                  ),
                ),
              ],
            ),
          ),
        if (!_isUnequalSplit && _equalShare > 0)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF005BEA).withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: const Color(0xFF005BEA).withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  size: 16,
                  color: Color(0xFF005BEA),
                ),
                const SizedBox(width: 8),
                Text(
                  'Rs. ${_equalShare.toStringAsFixed(0)} per person ($_selectedCount selected)',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF005BEA),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _members.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final member = _members[index];
            return _MemberTile(
              member: member,
              isUnequalSplit: _isUnequalSplit,
              equalShare: _equalShare,
              onTap: () => setState(() {
                member.isSelected = !member.isSelected;
                if (!member.isSelected) member.customAmount = 0;
              }),
              onAmountChanged: (value) =>
                  setState(() => member.customAmount = value),
            );
          },
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchEmail,
                decoration: const InputDecoration(
                  hintText: 'Add member by email',
                  prefixIcon: Icon(Icons.email_outlined),
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            _isSearching
                ? const SizedBox(
                    width: 40,
                    height: 40,
                    child: Center(child: CircularProgressIndicator()),
                  )
                : ElevatedButton(
                    onPressed: _searchMemberByEmail,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF005BEA),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Icon(Icons.search),
                  ),
          ],
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return Container(
      width: double.infinity,
      height: 50,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF005BEA), Color(0xFF00C6FB)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF005BEA).withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          splashColor: Colors.white24,
          onTap: () {
            if (_isUnequalSplit && !_isTotalValid) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Please ensure total amounts match the expense amount',
                  ),
                  backgroundColor: Colors.red,
                ),
              );
              return;
            }

            // TODO: Save expense to Supabase
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Expense added successfully!'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.pop(context);
          },
          child: const Center(
            child: Text(
              'Add Expense & Split',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) => Text(
    text,
    style: const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: Colors.black87,
    ),
  );

  Widget _quickSelectBtn(String label, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: Colors.grey.shade700,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
  );

  Widget _splitTypeChip(String label, bool isSelected, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF005BEA) : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFF005BEA)
                  : Colors.grey.shade300,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isSelected ? Colors.white : Colors.grey.shade700,
            ),
          ),
        ),
      );
}

class _MemberTile extends StatelessWidget {
  final _Member member;
  final bool isUnequalSplit;
  final double equalShare;
  final VoidCallback onTap;
  final Function(double) onAmountChanged;

  const _MemberTile({
    required this.member,
    required this.isUnequalSplit,
    required this.equalShare,
    required this.onTap,
    required this.onAmountChanged,
  });

  @override
  Widget build(BuildContext context) {
    final displayAmount = isUnequalSplit
        ? member.customAmount
        : (member.isSelected ? equalShare : 0);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: member.isSelected
              ? const Color(0xFF005BEA).withValues(alpha: 0.05)
              : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: member.isSelected
                ? const Color(0xFF005BEA).withValues(alpha: 0.3)
                : Colors.grey.shade300,
          ),
        ),
        child: Row(
          children: [
            Container(
              height: 36,
              width: 36,
              decoration: BoxDecoration(
                color: member.isSelected
                    ? const Color(0xFF005BEA).withValues(alpha: 0.15)
                    : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  member.initials,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: member.isSelected
                        ? const Color(0xFF005BEA)
                        : Colors.grey.shade600,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                member.name,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: member.isSelected
                      ? Colors.black87
                      : Colors.grey.shade600,
                ),
              ),
            ),
            if (member.isSelected && isUnequalSplit)
              SizedBox(
                width: 100,
                child: TextField(
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF005BEA),
                  ),
                  decoration: InputDecoration(
                    prefixText: 'Rs. ',
                    prefixStyle: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF005BEA),
                    ),
                    hintText: '0',
                    hintStyle: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade400,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                  onChanged: (value) =>
                      onAmountChanged(double.tryParse(value) ?? 0),
                ),
              ),
            if (member.isSelected && !isUnequalSplit && displayAmount > 0)
              Text(
                'Rs. ${displayAmount.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF005BEA),
                ),
              ),
            const SizedBox(width: 10),
            Container(
              height: 22,
              width: 22,
              decoration: BoxDecoration(
                color: member.isSelected
                    ? const Color(0xFF005BEA)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: member.isSelected
                      ? const Color(0xFF005BEA)
                      : Colors.grey.shade400,
                  width: 1.5,
                ),
              ),
              child: member.isSelected
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
