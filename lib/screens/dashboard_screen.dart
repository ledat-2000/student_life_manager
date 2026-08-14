import 'package:flutter/material.dart';
import 'weekly_planner_screen.dart';
import 'yearly_calendar_screen.dart';
import 'settings_screen.dart';
import 'onboarding_screen.dart';
import '../services/auth_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // State Ngân sách Tuần có thể điều chỉnh con số theo ý thích
  double _weeklyBudget = 1050000;
  double _weeklySpent = 420000;

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;
    final displayName = user != null && user.displayName.isNotEmpty ? user.displayName : 'Bạn';

    return Scaffold(
      appBar: AppBar(
        title: Text('Chào buổi sáng, $displayName! 👋'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month),
            tooltip: 'Lịch Sự kiện',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const YearlyCalendarScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Cài đặt',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 0. Banner Sự kiện đặc biệt (Nhiều ngày)
            _buildSpecialEventBanner(context),
            const SizedBox(height: 16),

            // 1. Morning Briefing Card (Các việc quan trọng / Note)
            _buildMorningBriefingCard(context),
            const SizedBox(height: 20),

            // 2. Widget Sức khỏe nhanh (Calo hôm nay)
            _buildHealthQuickWidget(context),
            const SizedBox(height: 24),
            
            // 3. Tiêu điểm trong ngày (Timeline / Lịch trình)
            Text(
              'Lịch trình hôm nay',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 20),
            ),
            const SizedBox(height: 12),
            _buildTimelineItem('07:00 - 09:00', 'Học môn Lập trình Web', Icons.school),
            _buildTimelineItem('13:00 - 17:00', 'Làm part-time tại quán Cafe', Icons.work),
            _buildTimelineItem('20:00 - 22:00', 'Tự học Flutter', Icons.computer),
            const SizedBox(height: 32),

            // 4. Financial Overview Card (Ngân sách Tuần có nút Edit)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Tổng quan Tài chính',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 20),
                ),
                TextButton.icon(
                  onPressed: _showEditBudgetDialog,
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('Đổi ngân sách'),
                )
              ],
            ),
            const SizedBox(height: 12),
            _buildFinancialOverviewCard(context),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const WeeklyPlannerScreen()),
          );
        },
        icon: const Icon(Icons.edit_calendar),
        label: const Text('Lên lịch tuần'),
      ),
    );
  }

  Widget _buildHealthQuickWidget(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.orangeAccent.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: const [
              Icon(Icons.local_fire_department, color: Colors.orangeAccent, size: 28),
              SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Calo Hôm nay', style: TextStyle(color: Colors.white70, fontSize: 13)),
                  SizedBox(height: 2),
                  Text('1.450 / 2.100 kcal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
            ],
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => OnboardingScreen(
                    onCompleted: () => Navigator.pop(context),
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orangeAccent.withOpacity(0.2),
              foregroundColor: Colors.orangeAccent,
              elevation: 0,
            ),
            child: const Text('Cài chỉ số', style: TextStyle(fontSize: 12)),
          )
        ],
      ),
    );
  }

  Widget _buildSpecialEventBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.pinkAccent, Colors.deepOrangeAccent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.pinkAccent.withOpacity(0.4),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.stars, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'SỰ KIỆN ĐANG DIỄN RA (Ngày 2 / 6 ngày)',
                  style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1),
                ),
                SizedBox(height: 4),
                Text(
                  'Kỳ thi Giữa Kỳ 📝',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 2),
                Text(
                  'Thời gian: 15/08 - 20/08/2026',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMorningBriefingCard(BuildContext context) {
    return Card(
      color: Theme.of(context).primaryColor.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Theme.of(context).primaryColor.withOpacity(0.3),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(
              Icons.wb_sunny_outlined,
              size: 36,
              color: Theme.of(context).primaryColor,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Bản tin Sáng ☀️',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Hôm nay bạn có 1 buổi học (07:00) & 1 ca làm (13:00). Ngân sách còn lại tuần này: 630k.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineItem(String time, String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Theme.of(context).primaryColor, size: 20),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                time,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white54,
                ),
              ),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialOverviewCard(BuildContext context) {
    double remaining = _weeklyBudget - _weeklySpent;
    double progress = (_weeklySpent / _weeklyBudget).clamp(0.0, 1.0);

    return Card(
      color: Theme.of(context).cardTheme.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: Theme.of(context).primaryColor.withOpacity(0.3),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Tổng ngân sách tuần này',
                  style: TextStyle(fontSize: 14, color: Colors.white70),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: _showEditBudgetDialog,
                  child: const Icon(Icons.edit, size: 16, color: Colors.greenAccent),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${_formatCurrency(_weeklyBudget)} đ',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(height: 16),
            // Progress Bar Ngân sách tuần
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: Colors.white10,
                    valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
                  ),
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text('Đã dùng ${(progress * 100).round()}% ngân sách tuần', style: const TextStyle(fontSize: 11, color: Colors.white38)),
                )
              ],
            ),
            const SizedBox(height: 20),
            // 2 cột ở dưới: Số tiền đã tiêu & Số tiền còn lại trong tuần
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.redAccent.withOpacity(0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Đã tiêu trong tuần', style: TextStyle(fontSize: 12, color: Colors.white70)),
                        const SizedBox(height: 4),
                        Text(
                          '${_formatCurrency(_weeklySpent)} đ',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.redAccent),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.greenAccent.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.greenAccent.withOpacity(0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Còn lại trong tuần', style: TextStyle(fontSize: 12, color: Colors.white70)),
                        const SizedBox(height: 4),
                        Text(
                          '${_formatCurrency(remaining)} đ',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.greenAccent),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showEditBudgetDialog() {
    final controller = TextEditingController(text: _weeklyBudget.toStringAsFixed(0));
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Đổi Ngân sách Tuần này'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Nhập số tiền ngân sách mới (VNĐ)',
              hintText: 'VD: 1500000',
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
                  SnackBar(content: Text('Đã đổi ngân sách tuần thành: ${_formatCurrency(_weeklyBudget)} đ')),
                );
              },
              child: const Text('Lưu thay đổi'),
            ),
          ],
        );
      },
    );
  }

  String _formatCurrency(double val) {
    return val.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.');
  }
}
