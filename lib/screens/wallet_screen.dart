import 'package:flutter/material.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({Key? key}) : super(key: key);

  @override
  _WalletScreenState createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  // Mock State dữ liệu có thể Thêm/Sửa/Xóa
  double _totalIncome = 4500000;
  double _totalExpense = 1200000;
  double _weeklyBudget = 1050000;
  double _weeklySpent = 420000;

  final List<Map<String, dynamic>> _savingsGoals = [
    {
      'title': 'Mua Laptop mới 💻',
      'current': 9000000.0,
      'target': 15000000.0,
    },
  ];

  final List<Map<String, dynamic>> _subscriptions = [
    {
      'name': 'ChatGPT Plus AI',
      'price': '450.000 đ/tháng',
      'daysLeft': 'Còn 3 ngày gia hạn',
      'icon': Icons.smart_toy,
      'color': Colors.greenAccent,
    },
    {
      'name': 'Netflix Student',
      'price': '70.000 đ/tháng',
      'daysLeft': 'Còn 12 ngày gia hạn',
      'icon': Icons.movie,
      'color': Colors.redAccent,
    },
    {
      'name': 'CapCut Pro',
      'price': '110.000 đ/tháng',
      'daysLeft': 'Còn 20 ngày gia hạn',
      'icon': Icons.video_camera_back,
      'color': Colors.purpleAccent,
    },
  ];

  final List<Map<String, dynamic>> _incomeSources = [
    {'name': 'Trợ cấp gia đình', 'amount': '3.000.000 đ', 'icon': Icons.family_restroom, 'color': Colors.greenAccent},
    {'name': 'Công việc 1 (Quán Cafe)', 'amount': '1.200.000 đ', 'icon': Icons.coffee, 'color': Colors.tealAccent},
    {'name': 'Công việc 2 (Gia sư)', 'amount': '300.000 đ', 'icon': Icons.menu_book, 'color': Colors.lightGreenAccent},
  ];

  final List<Map<String, dynamic>> _transactionHistory = [
    {
      'title': 'Trích tiền mua Laptop mới',
      'amount': '-500.000 đ',
      'time': 'Hôm qua 18:30',
      'isIncome': false,
    },
    {
      'title': 'Lương làm part-time Quán Cafe',
      'amount': '+1.200.000 đ',
      'time': '01/08/2026',
      'isIncome': true,
    },
  ];

  @override
  Widget build(BuildContext context) {
    double budgetProgress = (_weeklySpent / _weeklyBudget).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý Tài chính 💰'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_card, color: Colors.greenAccent),
            tooltip: 'Nhập Giao dịch mới',
            onPressed: _showAddTransactionDialog,
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Ô Thu nhập & Chi tiêu
            Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    context,
                    'Thu nhập (Lương)',
                    '+${_formatCurrency(_totalIncome)} đ',
                    Icons.arrow_downward,
                    Colors.greenAccent,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSummaryCard(
                    context,
                    'Đã chi tiêu',
                    '-${_formatCurrency(_totalExpense)} đ',
                    Icons.arrow_upward,
                    Colors.redAccent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 2. Tiêu điểm Ngân sách Tuần (Có thể tùy chỉnh con số)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Theme.of(context).primaryColor.withOpacity(0.3)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Ngân sách còn lại tuần này', style: TextStyle(color: Colors.white70, fontSize: 14)),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: _showEditWeeklyBudgetDialog,
                        child: const Icon(Icons.edit, size: 16, color: Colors.greenAccent),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${_formatCurrency(_weeklyBudget - _weeklySpent)} đ',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tổng ngân sách tuần: ${_formatCurrency(_weeklyBudget)} đ',
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: (_weeklySpent / _weeklyBudget).clamp(0.0, 1.0),
                      minHeight: 10,
                      backgroundColor: Colors.white10,
                      valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Đã dùng ${((_weeklySpent / _weeklyBudget).clamp(0.0, 1.0) * 100).round()}% ngân sách tuần',
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // 3. Mục tiêu Tích góp (Có thể thêm/xóa)
            _buildSavingsGoalSection(context),
            const SizedBox(height: 32),

            // 4. Quản lý Subscriptions (Có thể thêm/xóa)
            _buildSubscriptionSection(context),
            const SizedBox(height: 32),

            // 5. Thống kê nguồn Thu Nhập
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Nguồn Thu Nhập (Tháng này)',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 18, color: Theme.of(context).primaryColor),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline, color: Colors.greenAccent, size: 20),
                  onPressed: _showAddIncomeSourceDialog,
                )
              ],
            ),
            const SizedBox(height: 12),
            ..._incomeSources.map((source) {
              return _buildIncomeSourceRow(source['name'], source['amount'], source['icon'], source['color']);
            }).toList(),
            
            const SizedBox(height: 32),

            // 6. Bảng thống kê Chi Tiêu theo nhóm
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Thống kê Chi Tiêu',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 18),
                ),
                DropdownButton<String>(
                  value: 'Tháng này',
                  dropdownColor: Theme.of(context).cardTheme.color,
                  underline: const SizedBox.shrink(),
                  items: ['Hôm nay', 'Tuần này', 'Tháng này'].map((String val) {
                    return DropdownMenuItem<String>(
                      value: val,
                      child: Text(val, style: TextStyle(color: Theme.of(context).primaryColor, fontSize: 13)),
                    );
                  }).toList(),
                  onChanged: (val) {},
                )
              ],
            ),
            const SizedBox(height: 16),
            // 7. Lịch sử Giao dịch (Tích góp & Mua sắm)
            Text(
              'Lịch sử Giao dịch & Mua sắm',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 18),
            ),
            const SizedBox(height: 12),
            ..._transactionHistory.map((item) {
              bool isInc = item['isIncome'] ?? false;
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Icon(
                    isInc ? Icons.add_circle : Icons.shopping_bag,
                    color: isInc ? Colors.greenAccent : Colors.amberAccent,
                  ),
                  title: Text(item['title']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: Text(item['time']!, style: const TextStyle(fontSize: 11, color: Colors.white38)),
                  trailing: Text(
                    item['amount']!,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isInc ? Colors.greenAccent : Colors.redAccent,
                      fontSize: 14,
                    ),
                  ),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, String title, String amount, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(title, style: const TextStyle(fontSize: 12, color: Colors.white70), maxLines: 1),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            amount,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildSavingsGoalSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Mục tiêu Tích góp 🎯',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 18, color: Colors.amberAccent),
            ),
            TextButton.icon(
              onPressed: _showAddGoalDialog,
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Thêm mục tiêu'),
            )
          ],
        ),
        const SizedBox(height: 12),
        ..._savingsGoals.asMap().entries.map((entry) {
          int idx = entry.key;
          var goal = entry.value;
          double current = goal['current'];
          double target = goal['target'];
          double progress = (current / target).clamp(0.0, 1.0);

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.amber.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(goal['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    Text('${(progress * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.amberAccent, fontSize: 15)),
                  ],
                ),
                const SizedBox(height: 6),
                Text('Hiện có: ${_formatCurrency(current)} / ${_formatCurrency(target)} đ', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: Colors.white10,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.amberAccent),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: () => _showAddMoneyToGoalDialog(idx),
                    icon: const Icon(Icons.move_to_inbox, size: 14, color: Colors.amberAccent),
                    label: const Text('Trích thêm tiền', style: TextStyle(color: Colors.amberAccent, fontSize: 12)),
                  ),
                  ElevatedButton.icon(
                    onPressed: progress >= 1.0 || current > 0
                        ? () {
                            setState(() {
                              // 1. Tự động trừ tổng tiền chi tiêu / trừ quỹ tích lũy
                              _totalExpense += current;
                              
                              // 2. Thêm vào Lịch sử giao dịch mua sắm
                              _transactionHistory.add({
                                'title': 'Hoàn thành tích góp: ${goal['title']}',
                                'amount': '-${_formatCurrency(current)} đ',
                                'time': 'Vừa xong',
                                'isIncome': false,
                              });

                              // 3. Xóa hoặc lưu mục tiêu đã hoàn thành vào lịch sử
                              _savingsGoals.removeAt(idx);
                            });

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: Colors.amber,
                                content: Text(
                                  '🎉 CHÚC MỪNG! Bạn đã tích đủ vốn và mua thành công "${goal['title']}". Số tiền ${_formatCurrency(current)} đ đã được tự động trừ và lưu vào Lịch sử giao dịch!',
                                  style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                                ),
                              ),
                            );
                          }
                        : null,
                    icon: const Icon(Icons.check_circle, size: 14),
                    label: const Text('Lưu lịch sử & Trừ quỹ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      foregroundColor: Colors.black,
                    ),
                  )
                ],
              ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildSubscriptionSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Quản lý Subscriptions 🔄',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 18, color: Colors.cyanAccent),
            ),
            IconButton(
              icon: const Icon(Icons.add_circle_outline, color: Colors.cyanAccent),
              onPressed: _showAddSubscriptionDialog,
            )
          ],
        ),
        const SizedBox(height: 8),
        ..._subscriptions.asMap().entries.map((entry) {
          int idx = entry.key;
          var sub = entry.value;
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Icon(sub['icon'], color: sub['color']),
              title: Text(sub['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              subtitle: Text(sub['daysLeft'], style: const TextStyle(color: Colors.orangeAccent, fontSize: 11)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(sub['price'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  IconButton(
                    icon: const Icon(Icons.close, size: 16, color: Colors.white38),
                    onPressed: () {
                      setState(() => _subscriptions.removeAt(idx));
                    },
                  )
                ],
              ),
            ),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildIncomeSourceRow(String name, String amount, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white12),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            ),
            Text(amount, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.greenAccent)),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryRow(String name, String amount, double percentage, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name, style: const TextStyle(fontSize: 14)),
              Text(amount, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percentage,
              minHeight: 6,
              backgroundColor: Colors.white10,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }

  String _formatCurrency(double val) {
    return val.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.');
  }

  // --- DIALOGS TƯƠNG TÁC THÊM/SỬA/XÓA ---

  void _showEditWeeklyBudgetDialog() {
    final controller = TextEditingController(text: _weeklyBudget.toStringAsFixed(0));
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Tùy chỉnh Ngân sách Tuần'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Hạn mức ngân sách tuần (VNĐ)',
              hintText: 'VD: 1050000',
              suffixText: 'VNĐ',
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
            ElevatedButton(
              onPressed: () {
                double val = double.tryParse(controller.text) ?? _weeklyBudget;
                if (val > 0) {
                  setState(() {
                    _weeklyBudget = val;
                  });
                }
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Đã cập nhật Ngân sách tuần: ${_formatCurrency(_weeklyBudget)} đ')),
                );
              },
              child: const Text('Cập nhật'),
            ),
          ],
        );
      },
    );
  }

  void _showAddTransactionDialog() {
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    bool isIncome = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Nhập Giao dịch mới'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: const Center(child: Text('Chi tiêu 🔴')),
                          selected: !isIncome,
                          onSelected: (val) => setDialogState(() => isIncome = false),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ChoiceChip(
                          label: const Center(child: Text('Thu nhập 🟢')),
                          selected: isIncome,
                          onSelected: (val) => setDialogState(() => isIncome = true),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'Tên giao dịch', hintText: 'VD: Mua cơm, Lương cafe...'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Số tiền (VNĐ)', hintText: 'VD: 50000'),
                  ),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
                ElevatedButton(
                  onPressed: () {
                    double amt = double.tryParse(amountController.text) ?? 0;
                    if (amt > 0) {
                      setState(() {
                        if (isIncome) {
                          _totalIncome += amt;
                        } else {
                          _totalExpense += amt;
                          _weeklySpent += amt;
                        }
                      });
                    }
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Đã thêm ${isIncome ? "Thu nhập" : "Chi tiêu"}: ${_formatCurrency(amt)} đ')),
                    );
                  },
                  child: const Text('Lưu giao dịch'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAddGoalDialog() {
    final titleController = TextEditingController();
    final targetController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Thêm Mục tiêu Tích góp mới'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Tên mục tiêu', hintText: 'VD: Mua xe máy 🛵')),
              const SizedBox(height: 8),
              TextField(controller: targetController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Số tiền cần tích (VNĐ)', hintText: '20000000')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
            ElevatedButton(
              onPressed: () {
                double target = double.tryParse(targetController.text) ?? 0;
                if (titleController.text.isNotEmpty && target > 0) {
                  setState(() {
                    _savingsGoals.add({
                      'title': titleController.text,
                      'current': 0.0,
                      'target': target,
                    });
                  });
                }
                Navigator.pop(context);
              },
              child: const Text('Tạo mục tiêu'),
            ),
          ],
        );
      },
    );
  }

  void _showAddMoneyToGoalDialog(int index) {
    final amountController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Trích tiền cho: ${_savingsGoals[index]['title']}'),
          content: TextField(
            controller: amountController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Số tiền nạp thêm (VNĐ)', hintText: '500000'),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
            ElevatedButton(
              onPressed: () {
                double amt = double.tryParse(amountController.text) ?? 0;
                if (amt > 0) {
                  setState(() {
                    _savingsGoals[index]['current'] = (_savingsGoals[index]['current'] as double) + amt;
                  });
                }
                Navigator.pop(context);
              },
              child: const Text('Nạp tiền'),
            ),
          ],
        );
      },
    );
  }

  void _showAddSubscriptionDialog() {
    final nameController = TextEditingController();
    final priceController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Thêm Subscription mới'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Tên dịch vụ', hintText: 'VD: Spotify Student')),
              const SizedBox(height: 8),
              TextField(controller: priceController, decoration: const InputDecoration(labelText: 'Giá tiền (VNĐ/tháng)', hintText: '59.000 đ/tháng')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty) {
                  setState(() {
                    _subscriptions.add({
                      'name': nameController.text,
                      'price': priceController.text,
                      'daysLeft': 'Còn 30 ngày gia hạn',
                      'icon': Icons.subscriptions,
                      'color': Colors.cyanAccent,
                    });
                  });
                }
                Navigator.pop(context);
              },
              child: const Text('Thêm dịch vụ'),
            ),
          ],
        );
      },
    );
  }

  void _showAddIncomeSourceDialog() {
    final nameController = TextEditingController();
    final amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Thêm Nguồn thu nhập mới'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Tên nguồn thu', hintText: 'VD: Thưởng dự án')),
              const SizedBox(height: 8),
              TextField(controller: amountController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Số tiền (VNĐ)', hintText: '1000000')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
            ElevatedButton(
              onPressed: () {
                double amt = double.tryParse(amountController.text) ?? 0;
                if (nameController.text.isNotEmpty) {
                  setState(() {
                    _incomeSources.add({
                      'name': nameController.text,
                      'amount': '${_formatCurrency(amt)} đ',
                      'icon': Icons.attach_money,
                      'color': Colors.greenAccent,
                    });
                    _totalIncome += amt;
                  });
                }
                Navigator.pop(context);
              },
              child: const Text('Thêm nguồn thu'),
            ),
          ],
        );
      },
    );
  }
}
