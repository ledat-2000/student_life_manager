import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'auth_screen.dart';

class SettingsScreen extends StatefulWidget {
  final VoidCallback? onLoggedOut;

  const SettingsScreen({Key? key, this.onLoggedOut}) : super(key: key);

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isBiometricsEnabled = true;
  bool _isCloudSyncEnabled = false;

  // 1. Tùy chỉnh Ngôn ngữ
  String _selectedLanguage = 'Tiếng Việt 🇻🇳';

  // 2. Cài đặt phát thông báo
  int _eventReminderDaysBefore = 3;
  int _subscriptionReminderDaysBefore = 3;
  
  // Mới: Thời gian phát thông báo trước khung giờ học / Lịch trình quan trọng (phút/giờ)
  String _studySlotReminderLeadTime = '15 phút';

  final AuthService _authService = AuthService();

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Đăng xuất tài khoản'),
          content: const Text('Bạn có chắc chắn muốn đăng xuất khỏi tài khoản này? Dữ liệu của bạn vẫn được lưu an toàn.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(context); // Đóng dialog
                _authService.logout();
                if (widget.onLoggedOut != null) {
                  widget.onLoggedOut!();
                } else {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AuthScreen(
                        onLoginSuccess: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                    (route) => false,
                  );
                }
              },
              child: const Text('Đăng xuất'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isVietnamese = _selectedLanguage == 'Tiếng Việt 🇻🇳';
    final user = _authService.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(isVietnamese ? 'Cài đặt & Bảo mật ⚙️' : '設定與安全性 ⚙️'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Section 0: Thông tin Tài khoản Đang đăng nhập
          if (user != null) ...[
            Text(
              isVietnamese ? 'TÀI KHOẢN HIỆN TẠI' : '目前帳號',
              style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).primaryColor,
                  child: Text(
                    user.displayName.isNotEmpty ? user.displayName[0].toUpperCase() : 'U',
                    style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                  ),
                ),
                title: Text(
                  user.displayName,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                subtitle: Text('Tài khoản: @${user.username} • Dữ liệu độc lập'),
                trailing: OutlinedButton.icon(
                  onPressed: _handleLogout,
                  icon: const Icon(Icons.logout, size: 16, color: Colors.redAccent),
                  label: const Text('Đăng xuất', style: TextStyle(color: Colors.redAccent, fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.redAccent),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Section 1: Tùy chỉnh Ngôn ngữ
          Text(
            isVietnamese ? 'NGÔN NGỮ HỆ THỐNG / 語言設定' : '語言設定 / NGÔN NGỮ',
            style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold, fontSize: 13),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.language, color: Colors.cyanAccent),
              title: Text(isVietnamese ? 'Ngôn ngữ hiển thị' : '顯示語言'),
              subtitle: Text(isVietnamese ? 'Chọn giữa Tiếng Việt và Tiếng Trung Phồn thể' : '選擇繁體中文或越南語'),
              trailing: DropdownButton<String>(
                value: _selectedLanguage,
                dropdownColor: Theme.of(context).cardTheme.color,
                underline: const SizedBox.shrink(),
                items: ['Tiếng Việt 🇻🇳', '繁體中文 (Phồn thể) 🇹🇼'].map((String val) {
                  return DropdownMenuItem<String>(
                    value: val,
                    child: Text(val, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() => _selectedLanguage = val!);
                },
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Section 2: Cài đặt Thông báo & Nhắc nhở
          Text(
            isVietnamese ? 'THÔNG BÁO & NHẮC NHỞ TỰ ĐỘNG' : '自動通知與提醒設定',
            style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold, fontSize: 13),
          ),
          const SizedBox(height: 8),

          // Nhắc nhở Khung giờ học tập quan trọng (Mới)
          Card(
            child: ListTile(
              leading: const Icon(Icons.alarm_on, color: Colors.greenAccent),
              title: Text(isVietnamese ? 'Nhắc trước khung giờ học / Lịch quan trọng' : '重要學習/日程時段前提醒'),
              subtitle: Text(isVietnamese ? 'Phát thông báo nhắc nhở trước khi đến giờ học/thi' : '在學習/考試時間前發出提醒通知'),
              trailing: DropdownButton<String>(
                value: _studySlotReminderLeadTime,
                dropdownColor: Theme.of(context).cardTheme.color,
                underline: const SizedBox.shrink(),
                items: ['5 phút', '15 phút', '30 phút', '1 giờ'].map((String timeStr) {
                  return DropdownMenuItem<String>(
                    value: timeStr,
                    child: Text(
                      timeStr,
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.greenAccent, fontSize: 13),
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() => _studySlotReminderLeadTime = val!);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(isVietnamese ? 'Đã cài đặt nhắc trước $_studySlotReminderLeadTime!' : '已設定提前 $_studySlotReminderLeadTime 提醒！')),
                  );
                },
              ),
            ),
          ),
          
          // Nhắc sự kiện quan trọng trước [N] ngày
          Card(
            child: ListTile(
              leading: const Icon(Icons.event_available, color: Colors.amberAccent),
              title: Text(isVietnamese ? 'Nhắc sự kiện quan trọng trước' : '重要事件 bão 前提醒'),
              subtitle: Text(isVietnamese ? 'Số ngày phát thông báo trước khi đến ngày lễ/sự kiện' : '在節日/事件發生前幾天發出通知'),
              trailing: DropdownButton<int>(
                value: _eventReminderDaysBefore,
                dropdownColor: Theme.of(context).cardTheme.color,
                underline: const SizedBox.shrink(),
                items: [1, 2, 3, 5, 7, 14].map((int days) {
                  return DropdownMenuItem<int>(
                    value: days,
                    child: Text(
                      isVietnamese ? '$days ngày trước' : '前 $days 天',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.amberAccent, fontSize: 13),
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() => _eventReminderDaysBefore = val!);
                },
              ),
            ),
          ),

          // Nhắc đóng phí dịch vụ trước [N] ngày
          Card(
            child: ListTile(
              leading: const Icon(Icons.notifications_active, color: Colors.orangeAccent),
              title: Text(isVietnamese ? 'Nhắc đóng phí dịch vụ (Subscription) trước' : '訂閱服務繳費前提醒'),
              subtitle: Text(isVietnamese ? 'Số ngày phát thông báo trước khi hết hạn Netflix, AI...' : '在 Netflix、AI 等過期前幾天提醒'),
              trailing: DropdownButton<int>(
                value: _subscriptionReminderDaysBefore,
                dropdownColor: Theme.of(context).cardTheme.color,
                underline: const SizedBox.shrink(),
                items: [1, 2, 3, 5, 7].map((int days) {
                  return DropdownMenuItem<int>(
                    value: days,
                    child: Text(
                      isVietnamese ? '$days ngày trước' : '前 $days 天',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orangeAccent, fontSize: 13),
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() => _subscriptionReminderDaysBefore = val!);
                },
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Section 3: Bảo mật
          Text(
            isVietnamese ? 'BẢO MẬT & QUYỀN RIÊNG TƯ' : '隱私與安全性',
            style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold, fontSize: 13),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            title: Text(isVietnamese ? 'Khóa ứng dụng bằng FaceID / Vân tay' : '使用 FaceID / 指紋鎖定應用程式'),
            subtitle: Text(isVietnamese ? 'Yêu cầu sinh trắc học mỗi khi mở ứng dụng' : '每次開啟時均需生物識別'),
            secondary: const Icon(Icons.fingerprint, color: Colors.greenAccent),
            value: _isBiometricsEnabled,
            onChanged: (val) => setState(() => _isBiometricsEnabled = val),
          ),
          const Divider(),

          // Section 4: Đồng bộ
          const SizedBox(height: 16),
          Text(
            isVietnamese ? 'ĐỒNG BỘ DỮ LIỆU' : '資料同步',
            style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold, fontSize: 13),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            title: Text(isVietnamese ? 'Đồng bộ Đám mây (Cloud Sync)' : '雲端自動同步'),
            subtitle: Text(isVietnamese ? 'Sao lưu tự động lên Firebase / Supabase' : '自動備份至 Firebase / Supabase'),
            secondary: const Icon(Icons.cloud_sync, color: Colors.cyanAccent),
            value: _isCloudSyncEnabled,
            onChanged: (val) => setState(() => _isCloudSyncEnabled = val),
          ),
          const SizedBox(height: 30),

          // Nút Đăng xuất ở chân trang
          Center(
            child: TextButton.icon(
              onPressed: _handleLogout,
              icon: const Icon(Icons.logout, color: Colors.redAccent),
              label: const Text(
                'Đăng xuất khỏi thiết bị này',
                style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
