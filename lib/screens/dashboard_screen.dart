import 'package:flutter/material.dart';
import 'weekly_planner_screen.dart';
import 'yearly_calendar_screen.dart';
import 'settings_screen.dart';
import 'onboarding_screen.dart';
import '../services/auth_service.dart';
import '../services/user_data_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final UserDataService _userDataService = UserDataService();
  final AuthService _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;
    final username = user?.username ?? 'guest';
    final displayName = user != null && user.displayName.isNotEmpty ? user.displayName : 'Bạn';
    final userData = _userDataService.getUserData(username);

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
            // 0. Banner Sự kiện đặc biệt (Chỉ hiện khi có sự kiện hoặc hiện hướng dẫn tạo)
            _buildSpecialEventBanner(context, userData),
            const SizedBox(height: 16),

            // 1. Morning Briefing Card (Bản tin chào mừng)
            _buildMorningBriefingCard(context, displayName, userData),
            const SizedBox(height: 20),

            // 2. Widget Sức khỏe nhanh (Calo thực tế)
            _buildHealthQuickWidget(context, userData),
            const SizedBox(height: 24),
            
            // 3. Tiêu điểm trong ngày (Timeline / Lịch trình thực tế)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Lịch trình hôm nay',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 20),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle, color: Colors.greenAccent),
                  tooltip: 'Thêm lịch trình mới',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const WeeklyPlannerScreen()),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildTimelineSection(context, userData),
            const SizedBox(height: 32),

            // 4. Financial Overview Card (Ngân sách thực tế)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Tổng quan Tài chính',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 20),
                ),
                TextButton.icon(
                  onPressed: () => _showEditBudgetDialog(username, userData),
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('Cài ngân sách'),
                )
              ],
            ),
            const SizedBox(height: 12),
            _buildFinancialOverviewCard(context, username, userData),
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

  Widget _buildSpecialEventBanner(BuildContext context, UserData userData) {
    final hasEvent = userData.events.isNotEmpty;
    final firstEvent = hasEvent ? userData.events.first : null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: hasEvent
              ? [Colors.pinkAccent, Colors.deepOrangeAccent]
              : [const Color(0xFF1E293B), const Color(0xFF0F172A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hasEvent ? Colors.pinkAccent.withOpacity(0.5) : Colors.white12,
        ),
        boxShadow: hasEvent
            ? [
                BoxShadow(
                  color: Colors.pinkAccent.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                )
              ]
            : [],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              hasEvent ? Icons.stars : Icons.event_note,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasEvent ? 'SỰ KIỆN SẮP TỚI' : 'CHƯA CÓ SỰ KIỆN NÀO',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  hasEvent ? (firstEvent?['title'] ?? 'Sự kiện mới') : 'Nhấp để thêm kỳ thi / sự kiện đầu tiên 📝',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  hasEvent ? (firstEvent?['date'] ?? 'Chưa cài ngày') : 'Lên lịch để app nhắc nhở bạn trước kỳ thi',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const YearlyCalendarScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMorningBriefingCard(BuildContext context, String displayName, UserData userData) {
    final countStudy = userData.studySlots.length;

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
                children: [
                  Text(
                    'Chào $displayName! ☀️',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    countStudy > 0
                        ? 'Hôm nay bạn có $countStudy lịch trình học/làm. Hãy theo dõi và hoàn thành nhé!'
                        : 'Không gian cá nhân của bạn hiện chưa có dữ liệu. Hãy bấm [+ Lên lịch tuần] hoặc [Cài ngân sách] bên dưới để bắt đầu điền!',
                    style: const TextStyle(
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

  Widget _buildHealthQuickWidget(BuildContext context, UserData userData) {
    final consumed = userData.calorieConsumed.round();
    final target = userData.calorieTarget.round();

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
            children: [
              const Icon(Icons.local_fire_department, color: Colors.orangeAccent, size: 28),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Calo Hôm nay', style: TextStyle(color: Colors.white70, fontSize: 13)),
                  const SizedBox(height: 2),
                  Text('$consumed / $target kcal', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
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
                    onCompleted: () {
                      setState(() {});
                      Navigator.pop(context);
                    },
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

  Widget _buildTimelineSection(BuildContext context, UserData userData) {
    if (userData.studySlots.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white12),
        ),
        child: Column(
          children: [
            const Icon(Icons.calendar_today_outlined, size: 40, color: Colors.white38),
            const SizedBox(height: 10),
            const Text(
              'Chưa có lịch trình cho hôm nay',
              style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              'Bấm nút bên dưới để bắt đầu nhập thời khóa biểu & lịch làm của bạn.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white38, fontSize: 12),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const WeeklyPlannerScreen()),
                );
              },
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Thêm lịch trình đầu tiên'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: Colors.black,
              ),
            )
          ],
        ),
      );
    }

    return Column(
      children: userData.studySlots.map((slot) {
        return _buildTimelineItem(
          slot['time'] ?? '08:00',
          slot['title'] ?? 'Nội dung học',
          Icons.school,
        );
      }).toList(),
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

  Widget _buildFinancialOverviewCard(BuildContext context, String username, UserData userData) {
    double budget = userData.weeklyBudget;
    double spent = userData.weeklySpent;
    double remaining = budget - spent;
    double progress = budget > 0 ? (spent / budget).clamp(0.0, 1.0) : 0.0;

    if (budget == 0) {
      return Card(
        color: Theme.of(context).cardTheme.color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: Colors.white12,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              const Icon(Icons.account_balance_wallet_outlined, size: 40, color: Colors.greenAccent),
              const SizedBox(height: 10),
              const Text(
                'Ngân sách tuần chưa được thiết lập (0 đ)',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 4),
              const Text(
                'Nhập số tiền bạn định chi tiêu tuần này để app quản lý giúp bạn.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white54, fontSize: 12),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => _showEditBudgetDialog(username, userData),
                icon: const Icon(Icons.edit),
                label: const Text('Nhập ngân sách tuần này'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.black,
                ),
              ),
            ],
          ),
        ),
      );
    }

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
                  onTap: () => _showEditBudgetDialog(username, userData),
                  child: const Icon(Icons.edit, size: 16, color: Colors.greenAccent),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${_formatCurrency(budget)} đ',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(height: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: Colors.white12,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      progress > 0.9 ? Colors.redAccent : Theme.of(context).primaryColor,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Đã tiêu: ${_formatCurrency(spent)} đ',
                      style: const TextStyle(fontSize: 12, color: Colors.white54),
                    ),
                    Text(
                      'Còn lại: ${_formatCurrency(remaining)} đ',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: remaining < 0 ? Colors.redAccent : Colors.greenAccent,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showEditBudgetDialog(String username, UserData userData) {
    final controller = TextEditingController(text: userData.weeklyBudget > 0 ? userData.weeklyBudget.round().toString() : '');
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Đặt Ngân sách Tuần 💰'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Số tiền ngân sách',
              hintText: 'VD: 1000000 hoặc 3000',
              suffixText: 'đ / NT\$',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () {
                final val = double.tryParse(controller.text.trim());
                if (val != null) {
                  _userDataService.updateUserData(username, (data) {
                    data.weeklyBudget = val;
                  });
                  setState(() {});
                }
                Navigator.pop(context);
              },
              child: const Text('Lưu'),
            ),
          ],
        );
      },
    );
  }

  String _formatCurrency(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }
}
