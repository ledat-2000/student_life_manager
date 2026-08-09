import 'package:flutter/material.dart';

class StudyScreen extends StatefulWidget {
  const StudyScreen({Key? key}) : super(key: key);

  @override
  _StudyScreenState createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  // Mock data cho thời khóa biểu
  final List<Map<String, String>> _timetable = [
    {'day': 'Thứ 2', 'time': '07:00 - 09:30', 'subject': 'Lập trình Web', 'room': 'Phòng 302-A'},
    {'day': 'Thứ 4', 'time': '13:00 - 15:30', 'subject': 'Cơ sở Dữ liệu', 'room': 'Phòng 104-B'},
  ];

  // Danh sách Khung giờ & Ghi chú quan trọng trong ngày (Có hẹn giờ thông báo)
  final List<Map<String, dynamic>> _importantTimeSlotsToday = [
    {
      'timeSlot': '07:00 - 09:30',
      'title': 'Kiểm tra 15p môn Lập trình Web',
      'note': 'Nhớ mang máy tính cá nhân và sạc dự phòng',
      'isNotifyEnabled': true,
    },
    {
      'timeSlot': '14:00 - 16:00',
      'title': 'Họp nhóm Đồ án Tốt nghiệp',
      'note': 'Phân chia lại công việc module Backend',
      'isNotifyEnabled': true,
    },
    {
      'timeSlot': '19:30 - 21:00',
      'title': 'Nộp bài tập lớn Cơ sở Dữ liệu',
      'note': 'Hạn cuối trên cổng thông tin trường',
      'isNotifyEnabled': true,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Học tập & Lịch trình 📚'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 0. Bảng Thời khóa biểu tuần (Grid/Table)
            _buildWeeklyTimetableTable(context),
            const SizedBox(height: 24),

            // 1. KHUNG GIỜ & GHI CHÚ QUAN TRỌNG HÔM NAY (Mới)
            _buildImportantTimeSlotsTodaySection(context),
            const SizedBox(height: 24),

            // 2. Đồng hồ Pomodoro & Thống kê tập trung
            _buildPomodoroCard(context),
            const SizedBox(height: 24),

            // 3. Thống kê thời gian tập trung (Bar chart)
            _buildFocusHistoryStats(context),
            const SizedBox(height: 24),

            // 4. Form thêm/sửa chi tiết lịch học
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Thời khóa biểu chi tiết',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 20),
                ),
                IconButton(
                  icon: const Icon(Icons.add_box, color: Colors.greenAccent),
                  onPressed: _showAddClassDialog,
                )
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Nhấn dấu + để tự điền lịch học các môn trên trường.',
              style: TextStyle(color: Colors.white54, fontSize: 13),
            ),
            const SizedBox(height: 16),
            
            // Danh sách các môn học (Table / List)
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _timetable.length,
              itemBuilder: (context, index) {
                final item = _timetable[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item['day']!,
                        style: TextStyle(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(item['subject']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${item['time']} • ${item['room']}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.warning_amber_rounded, color: Colors.orangeAccent),
                      tooltip: 'Đánh dấu nghỉ học',
                      onPressed: () => _showSkipClassWarning(item['subject']!),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImportantTimeSlotsTodaySection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: const [
                Icon(Icons.notification_important, color: Colors.amberAccent, size: 22),
                SizedBox(width: 8),
                Text(
                  'Ghi chú & Khung giờ quan trọng',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.amberAccent),
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: _showAddImportantSlotDialog,
              icon: const Icon(Icons.add_alarm, size: 16),
              label: const Text('Note khung giờ'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amberAccent,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              ),
            )
          ],
        ),
        const SizedBox(height: 12),
        ..._importantTimeSlotsToday.asMap().entries.map((entry) {
          int idx = entry.key;
          var item = entry.value;
          bool isNotify = item['isNotifyEnabled'] as bool;

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.amber.withOpacity(0.4)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.amber.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    item['timeSlot'],
                    style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 2),
                      Text(item['note'], style: const TextStyle(color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(
                    isNotify ? Icons.notifications_active : Icons.notifications_off,
                    color: isNotify ? Colors.greenAccent : Colors.white38,
                    size: 20,
                  ),
                  tooltip: isNotify ? 'Đã bật nhắc nhở trước 15p' : 'Bật nhắc nhở',
                  onPressed: () {
                    setState(() {
                      item['isNotifyEnabled'] = !isNotify;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(item['isNotifyEnabled'] ? 'Đã bật nhắc nhở cho khung giờ này!' : 'Đã tắt nhắc nhở')),
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 16, color: Colors.white38),
                  onPressed: () {
                    setState(() {
                      _importantTimeSlotsToday.removeAt(idx);
                    });
                  },
                )
              ],
            ),
          );
        }).toList(),
      ],
    );
  }

  void _showAddImportantSlotDialog() {
    final titleController = TextEditingController();
    final timeSlotController = TextEditingController(text: '10:00 - 11:30');
    final noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Note Khung giờ Quan trọng Hôm nay'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Tên việc / Môn quan trọng', hintText: 'VD: Kiểm tra giữa kỳ môn CSDL')),
              const SizedBox(height: 8),
              TextField(controller: timeSlotController, decoration: const InputDecoration(labelText: 'Khung giờ', hintText: '10:00 - 11:30')),
              const SizedBox(height: 8),
              TextField(controller: noteController, decoration: const InputDecoration(labelText: 'Ghi chú thêm', hintText: 'VD: Nhớ nộp file PDF')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.isNotEmpty) {
                  setState(() {
                    _importantTimeSlotsToday.add({
                      'timeSlot': timeSlotController.text,
                      'title': titleController.text,
                      'note': noteController.text.isEmpty ? 'Không có ghi chú' : noteController.text,
                      'isNotifyEnabled': true,
                    });
                  });
                }
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã thêm & Cài nhắc nhở cho khung giờ quan trọng!')),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.amberAccent, foregroundColor: Colors.black),
              child: const Text('Lưu & Bật thông báo'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildWeeklyTimetableTable(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bảng lịch học tuần',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 20),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white12),
          ),
          child: Table(
            border: TableBorder.symmetric(
              inside: const BorderSide(color: Colors.white12, width: 1),
            ),
            columnWidths: const {
              0: FixedColumnWidth(60),
            },
            children: [
              _buildTableRow(['Ca', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7'], isHeader: true),
              _buildTableRow(['Sáng', 'Toán', '', 'Lập trình', '', 'CSDL', '']),
              _buildTableRow(['Chiều', '', 'Tiếng Anh', '', 'Thể chất', '', 'CLB']),
              _buildTableRow(['Tối', 'Tự học', '', 'Tự học', '', '', 'Đi chơi']),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.edit, size: 16),
            label: const Text('Chỉnh sửa bảng'),
          ),
        ),
      ],
    );
  }

  TableRow _buildTableRow(List<String> cells, {bool isHeader = false}) {
    String todayCell = 'T2';

    return TableRow(
      decoration: BoxDecoration(
        color: isHeader ? Colors.white.withOpacity(0.05) : null,
      ),
      children: cells.map((cell) {
        bool isToday = cell == todayCell || (cells[1] == cell && cell.isNotEmpty && !isHeader);
        return Container(
          color: isToday ? Theme.of(context).primaryColor.withOpacity(0.15) : Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 4.0),
          child: Text(
            cell,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: (isHeader || isToday) ? FontWeight.bold : FontWeight.normal,
              color: cell == todayCell 
                  ? Theme.of(context).primaryColor 
                  : (isHeader ? Colors.greenAccent : (cell.isEmpty ? Colors.transparent : Colors.white)),
              fontSize: 13,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFocusHistoryStats(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text('Thống kê Tập trung (Tuần này) ⏱️', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text('Tổng: 12.5 giờ', style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _buildBarChartItem('T2', 0.8, '2.5h'),
              _buildBarChartItem('T3', 0.5, '1.5h'),
              _buildBarChartItem('T4', 0.9, '3.0h'),
              _buildBarChartItem('T5', 0.4, '1.0h'),
              _buildBarChartItem('T6', 0.7, '2.0h'),
              _buildBarChartItem('T7', 0.6, '1.8h'),
              _buildBarChartItem('CN', 0.3, '0.7h'),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildBarChartItem(String day, double heightRatio, String label) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.white54)),
        const SizedBox(height: 4),
        Container(
          width: 16,
          height: 80 * heightRatio,
          decoration: BoxDecoration(
            color: Colors.greenAccent,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(height: 6),
        Text(day, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildPomodoroCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Theme.of(context).primaryColor.withOpacity(0.5), width: 1.5),
      ),
      child: Column(
        children: [
          const Icon(Icons.timer, size: 40, color: Colors.white70),
          const SizedBox(height: 12),
          const Text(
            '25:00',
            style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, letterSpacing: 2),
          ),
          const SizedBox(height: 8),
          const Text('Focus Mode - Tập trung cao độ', style: TextStyle(color: Colors.white54)),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.play_arrow),
            label: const Text('Bắt đầu học'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            ),
          )
        ],
      ),
    );
  }

  void _showAddClassDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Thêm lịch học môn mới'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                TextField(decoration: InputDecoration(labelText: 'Tên môn học', hintText: 'VD: Toán cao cấp')),
                SizedBox(height: 8),
                TextField(decoration: InputDecoration(labelText: 'Thứ trong tuần', hintText: 'VD: Thứ 3')),
                SizedBox(height: 8),
                TextField(decoration: InputDecoration(labelText: 'Thời gian', hintText: 'VD: 07:00 - 09:00')),
                SizedBox(height: 8),
                TextField(decoration: InputDecoration(labelText: 'Phòng học', hintText: 'VD: Tòa A - P201')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã thêm môn học vào Thời khóa biểu!')),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).primaryColor, foregroundColor: Colors.black),
              child: const Text('Lưu lại'),
            ),
          ],
        );
      },
    );
  }

  void _showSkipClassWarning(String subject) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Row(
            children: const [
              Icon(Icons.warning, color: Colors.redAccent),
              SizedBox(width: 8),
              Text('Cảnh báo lãng phí!'),
            ],
          ),
          content: Text(
            'Bạn đang định đánh dấu nghỉ môn "$subject".\n\n'
            'Theo học phí bạn đã đóng, mỗi buổi nghỉ tương đương với việc bạn ném qua cửa sổ 200.000đ!\n\n'
            'Bạn có chắc chắn muốn nghỉ hôm nay không?',
            style: const TextStyle(height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Thôi, đi học vậy', style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Vẫn nghỉ', style: TextStyle(color: Colors.white38)),
            ),
          ],
        );
      },
    );
  }
}
